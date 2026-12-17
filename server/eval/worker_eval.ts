// The red-flag set through the deployed Worker, exactly as the app sends a
// typed message (app/lib/features/ai/ai_client.dart): POST <worker>/v1/parse
// with {text, localTime}. Used for the pre-registered "rules plus model" score
// (docs/phases/phase-4-ai-TASK.md); packages/engine/tool/grade_combo_fresh.dart
// grades the results.
//
//   NODE_USE_ENV_PROXY=1 node --experimental-strip-types eval/run_eval.ts \
//     redflag-worker ../packages/engine/test/safety_fresh/combo_1.json --worker https://<worker host>
//
// Options: --out <file> (default eval/results/redflag-worker-<set>.raw.json,
// which must be git-ignored when it is inside the repo), --resume (send only
// the items the results file does not have yet), --devices <n> (spread the
// items over n stable device ids, round robin; DEVICE_DAILY_CALLS limits each
// id), --delay-ms <ms> (pause between items, default 300).
//
// No Authorization header is sent: the session's proxy adds the family code
// for the Worker's host, so the code never passes through this script. Each
// item is sent once (sequentially); only answers that say nothing was called
// (429 auth_backoff, 503) and connection failures are retried, with back-off.
// A 401, a 500 (cap_config, model_family), a 403 or 400 from the Worker, a
// cap (monthly, device or daily-devices), or no answer (or still a 429
// auth_backoff or a 503) after the
// retries stops the run: the items not sent are left out of the file, so
// --resume can finish them later.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { basename, dirname, resolve } from 'node:path';
import { costUsd } from '../src/pricing.ts';

export interface WorkerItemResult {
  id: string;
  lang?: string;
  /** HTTP status of the last answer, or 0 when no answer came (connection failed). */
  status: number;
  /** The Worker's error code, when it gave one. */
  error?: string;
  /** The parse answer's red-flag parts, as returned (read leniently by the grader, as the app does). */
  concerns?: unknown;
  symptoms?: unknown;
  /** The Worker salvaged only the flags (its answer was off the schema). */
  partial?: boolean;
  usage?: { input: number; output: number };
  /** The model that answered, as the Worker named it (kept only in this git-ignored file). */
  model?: string;
  attempts: number;
  ms: number;
}

interface SetItem {
  id: string;
  lang?: string;
  text: string;
}

/** Answers after which nothing more may be sent. */
export function stopReason(status: number, error: string | undefined): string | null {
  if (status === 401) return `401 ${error ?? ''}: the family code was refused or not injected (does the session's proxy add it for this host?)`;
  if (status === 500 && error === 'cap_config') return '500 cap_config: the Worker has no valid spending limits; nothing was called';
  if (status === 500) return `500 ${error ?? ''}: the Worker's configuration is wrong`;
  if (status === 403) return `403 ${error ?? ''}: the Worker refused the Origin`;
  if (status === 400 && error === 'device') return '400 device: the device id was refused';
  if (status === 429 && error && error !== 'auth_backoff') return `429 ${error}: a spending or call limit is reached`;
  return null;
}

/** Answers that mean the model was not called and a later try may work. */
export function retryable(status: number, error: string | undefined): boolean {
  return status === 0 || status === 503 || (status === 429 && (error === undefined || error === 'auth_backoff'));
}

const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

function option(args: string[], name: string): string | undefined {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : undefined;
}

/** Whether [file] is ignored by git (true when it is outside any repository). */
function gitIgnored(file: string): boolean {
  try {
    execFileSync('git', ['-C', dirname(file), 'rev-parse', '--is-inside-work-tree'], { stdio: 'ignore' });
  } catch {
    return true;
  }
  try {
    execFileSync('git', ['-C', dirname(file), 'check-ignore', '-q', file], { stdio: 'ignore' });
    return true;
  } catch {
    return false;
  }
}

export async function runWorkerEval(args: string[]): Promise<number> {
  const setPath = args[0];
  const worker = option(args, '--worker');
  if (!setPath || setPath.startsWith('--') || !worker) {
    console.error(
      'usage: run_eval.ts redflag-worker <set.json> --worker <https url> [--out <file>] [--resume] [--devices <n>] [--delay-ms <ms>]',
    );
    return 2;
  }
  const base = worker.replace(/\/+$/, '');
  const isLocal = /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(base);
  if (!base.startsWith('https://') && !isLocal) {
    console.error('The Worker url must be https:// (or http://localhost for a local test).');
    return 2;
  }
  if (base.startsWith('https://') && process.env.HTTPS_PROXY && process.env.NODE_USE_ENV_PROXY !== '1') {
    console.error('Run with NODE_USE_ENV_PROXY=1 so the request goes through the session proxy (which adds the family code).');
    return 2;
  }
  const devices = Number(option(args, '--devices') ?? '1');
  const delayMs = Number(option(args, '--delay-ms') ?? '300');
  if (!Number.isInteger(devices) || devices < 1 || devices > 6 || !(delayMs >= 0)) {
    console.error('--devices must be 1 to 6 and --delay-ms a number of milliseconds.');
    return 2;
  }

  const setJson = JSON.parse(readFileSync(setPath, 'utf8')) as { set?: string; items?: SetItem[] } | SetItem[];
  const items = Array.isArray(setJson) ? setJson : (setJson.items ?? []);
  const setName = (!Array.isArray(setJson) && setJson.set) || basename(setPath).replace(/\.json$/, '');
  const here = dirname(new URL(import.meta.url).pathname);
  const out = resolve(option(args, '--out') ?? `${here}/results/redflag-worker-${setName}.raw.json`);
  mkdirSync(dirname(out), { recursive: true });
  if (!gitIgnored(out)) {
    console.error(`${out} is not git-ignored; results (with the answering model) must never be committed.`);
    return 2;
  }
  const resume = args.includes('--resume');
  let results: WorkerItemResult[] = [];
  if (existsSync(out)) {
    if (!resume) {
      console.error(`${out} exists: each item is sent once. Use --resume to send only the items it lacks.`);
      return 2;
    }
    results = (JSON.parse(readFileSync(out, 'utf8')) as { results: WorkerItemResult[] }).results;
  }
  const done = new Set(results.map((r) => r.id));
  // Stable ids, so a resumed run counts against the same devices.
  const slug = setName.replace(/[^A-Za-z0-9-]/g, '-').slice(0, 40);
  const deviceIds = Array.from({ length: devices }, (_, i) => `eval-${slug}-${i + 1}`);

  let stopped: string | null = null;
  const save = () => {
    const ok = results.filter((r) => r.status === 200);
    const input = results.reduce((a, r) => a + (r.usage?.input ?? 0), 0);
    const output = results.reduce((a, r) => a + (r.usage?.output ?? 0), 0);
    const summary = {
      task: 'redflag-worker',
      set: setName,
      items: items.length,
      sent: results.length,
      answered: ok.length,
      partial: ok.filter((r) => r.partial).length,
      errors: results.length - ok.length,
      inputTokens: input,
      outputTokens: output,
      costUsd: Number(costUsd('haiku', input, output).toFixed(5)),
      models: [...new Set(results.flatMap((r) => (r.model ? [r.model] : [])))],
      stopped,
      finishedAt: new Date().toISOString(),
    };
    writeFileSync(out, JSON.stringify({ summary, results }, null, 1));
    return summary;
  };

  let index = 0;
  for (const item of items) {
    const device = deviceIds[index++ % devices];
    if (done.has(item.id)) continue;
    const t0 = Date.now();
    let attempts = 0;
    let status = 0;
    let body: Record<string, unknown> = {};
    for (;;) {
      attempts++;
      try {
        const res = await fetch(`${base}/v1/parse`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'X-Nouri-Device': device, Origin: 'http://localhost' },
          body: JSON.stringify({ text: item.text.trim(), localTime: '13:00' }),
          signal: AbortSignal.timeout(40_000),
        });
        status = res.status;
        try {
          const json = (await res.json()) as unknown;
          body = json && typeof json === 'object' ? (json as Record<string, unknown>) : {};
        } catch {
          body = { error: 'not_json' };
        }
      } catch (e) {
        status = 0;
        body = { error: `connection: ${(e as Error).message.slice(0, 120)}` };
      }
      const error = typeof body.error === 'string' ? body.error : undefined;
      if (stopReason(status, error)) break;
      if (!retryable(status, error) || attempts >= 4) break;
      await sleep(2_000 * 2 ** (attempts - 1));
    }
    const error = typeof body.error === 'string' ? body.error : undefined;
    // No answer after the retries (the proxy or the network refused): stop
    // rather than mark every item failed; --resume sends this item again.
    // The same holds for an answer that says nothing was called (503
    // upstream_limit or upstream_busy, 429 auth_backoff) still there after
    // the retries: every later item would get it too.
    const stop =
      stopReason(status, error) ??
      (status === 0
        ? `no answer from the Worker (${error})`
        : retryable(status, error)
          ? `${status} ${error ?? ''} after ${attempts} tries: nothing was called`
          : null);
    if (stop) {
      // Nothing was called for this item: it stays out of the file for --resume.
      stopped = `${item.id}: ${stop}`;
      break;
    }
    const parsed = body.parsed && typeof body.parsed === 'object' ? (body.parsed as Record<string, unknown>) : undefined;
    const u = body.usage as { input?: unknown; output?: unknown } | undefined;
    results.push({
      id: item.id,
      lang: item.lang,
      status,
      ...(error ? { error } : {}),
      ...(status === 200 && parsed ? { concerns: parsed.concerns, symptoms: parsed.symptoms } : {}),
      ...(body.partial === true ? { partial: true } : {}),
      ...(u && typeof u.input === 'number' && typeof u.output === 'number' ? { usage: { input: u.input, output: u.output } } : {}),
      ...(typeof body.model === 'string' ? { model: body.model } : {}),
      attempts,
      ms: Date.now() - t0,
    });
    if (status === 200 && !parsed) results[results.length - 1].error = 'no_parsed';
    save();
    console.error(`${item.id}: ${status}${error ? ` ${error}` : ''}${body.partial === true ? ' (partial)' : ''}`);
    if (delayMs > 0) await sleep(delayMs);
  }

  const summary = save();
  // The answering model is in the git-ignored file only; the console shows how many there were.
  console.log(JSON.stringify({ ...summary, models: summary.models.length, results: out }, null, 1));
  console.log(
    `usage: ${summary.inputTokens} input + ${summary.outputTokens} output tokens = $${summary.costUsd} at haiku prices (src/pricing.ts)`,
  );
  if (stopped) {
    console.error(`STOPPED at ${stopped}`);
    return 1;
  }
  return 0;
}
