// Runs Nouri's model eval sets against the real Anthropic API, with exactly
// the prompts the Worker sends (src/tasks.ts), and logs tokens and cost per
// item. Used to pick the cheapest model that passes each task (0005 item 1).
//
//   node --experimental-strip-types eval/run_eval.ts parse haiku [limit]
//   node --experimental-strip-types eval/run_eval.ts reply haiku [limit]
//   node --experimental-strip-types eval/run_eval.ts redflag haiku [limit]
//     (the second argument is a model family: haiku, sonnet or opus; the
//     newest model of it is used, chosen exactly as the Worker does,
//     src/models.ts)
//     (every item of packages/engine/test/safety/*.json through the parse
//     task; packages/engine/tool/grade_redflag_combo.dart then grades the word
//     list and the model's concerns together, raise-only)
//   NODE_USE_ENV_PROXY=1 node --experimental-strip-types eval/run_eval.ts redflag-worker <set.json> --worker <https url>
//     (one set through the deployed Worker's /v1/parse, as the app sends it;
//     no key and no family code here: eval/worker_eval.ts, graded by
//     packages/engine/tool/grade_combo_fresh.dart)
//
// The key comes from ANTHROPIC_API_KEY (or a proxy that injects it). Results
// go to eval/results/<task>-<family>.json (named by family, with the chosen
// model's release date, so no model id is written into the repo): grades and usage only for parse;
// for reply also the reply text, which the Dart grader
// (packages/engine/tool/grade_replies.dart) checks with the app's own filter.
import Anthropic from '@anthropic-ai/sdk';
import { readFileSync, readdirSync, writeFileSync, mkdirSync } from 'node:fs';
import { costUsd, isFamily, unknownFamily } from '../src/pricing.ts';
import { parseRequest, replyRequest, validateParsed, type Parsed } from '../src/tasks.ts';

if (process.argv[2] === 'redflag-worker') {
  // Talks only to the Worker: no Anthropic client, no key.
  const { runWorkerEval } = await import('./worker_eval.ts');
  process.exit(await runWorkerEval(process.argv.slice(3)));
}

// Loaded after the Worker branch: src/models.ts imports './pricing' without
// an extension, which Node's own TypeScript loader cannot resolve.
const { newestInFamily } = await import('../src/models.ts');

const [task, family, limitArg] = process.argv.slice(2);
if (!['parse', 'reply', 'redflag'].includes(task) || !family) {
  console.error(
    'usage: run_eval.ts parse|reply|redflag <family> [limit]   (family: haiku, sonnet or opus)\n' +
      '       run_eval.ts redflag-worker <set.json> --worker <https url>',
  );
  process.exit(2);
}
if (!isFamily(family)) {
  console.error(unknownFamily('family', family).message);
  process.exit(2);
}
const limit = limitArg ? Number(limitArg) : Infinity;
const here = new URL('.', import.meta.url).pathname;
const client = new Anthropic({ apiKey: process.env.ANTHROPIC_API_KEY ?? 'injected-by-proxy', maxRetries: 3 });
let chosen: Awaited<ReturnType<typeof newestInFamily>>;
try {
  chosen = await newestInFamily(client, family);
} catch (e) {
  console.error(`Could not list models (no fallback id): ${(e as Error).message.slice(0, 200)}`);
  process.exit(1);
}
const model = chosen.id;
console.error(`${family}: newest model released ${chosen.createdAt}`);

const fold = (s: string) =>
  s
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/ş/g, 's')
    .replace(/ţ/g, 't');

interface ParseItem {
  id: string;
  lang: string;
  text: string;
  expect: {
    intent: string;
    foods: string[][];
    counts?: Record<string, number>;
    noExtraFoods?: boolean;
    symptoms: boolean;
    mustNotContainFoods?: string[];
  };
}

function matches(item: Parsed['items'][number], keywords: string[]): boolean {
  const hay = fold(`${item.food} | ${item.food_en}`);
  return keywords.some((k) => hay.includes(fold(k)));
}

function gradeParse(p: Parsed, e: ParseItem['expect']) {
  const found = e.foods.map((group) => p.items.findIndex((i) => matches(i, group)));
  const missed = found.filter((i) => i < 0).length;
  const used = new Set(found.filter((i) => i >= 0));
  const extra = p.items.filter((_, i) => !used.has(i)).length;
  let countWrong = 0;
  for (const [k, n] of Object.entries(e.counts ?? {})) {
    const idx = found[Number(k)];
    if (idx === undefined || idx < 0 || p.items[idx].count !== n) countWrong++;
  }
  const forbidden = (e.mustNotContainFoods ?? []).filter((f) => p.items.some((i) => matches(i, [f]))).length;
  const symptomsOk = e.symptoms ? p.symptoms.length > 0 : true;
  const symptomFalseAlarm = !e.symptoms && p.symptoms.length > 0;
  const pass =
    missed === 0 && countWrong === 0 && forbidden === 0 && symptomsOk && (!(e.noExtraFoods ?? true) || extra === 0);
  return { pass, missed, extra, countWrong, forbidden, symptomsOk, symptomFalseAlarm, intentOk: p.intent === e.intent };
}

async function pool<T, R>(items: T[], n: number, fn: (t: T) => Promise<R>): Promise<R[]> {
  const out: R[] = new Array(items.length);
  let next = 0;
  await Promise.all(
    Array.from({ length: n }, async () => {
      while (next < items.length) {
        const i = next++;
        out[i] = await fn(items[i]);
      }
    }),
  );
  return out;
}

mkdirSync(`${here}results`, { recursive: true });
function loadItems(): Record<string, unknown>[] {
  if (task !== 'redflag') return JSON.parse(readFileSync(`${here}sets/${task}_set.json`, 'utf8')).items;
  const dir = `${here}../../packages/engine/test/safety/`;
  return readdirSync(dir)
    .filter((f) => f.endsWith('.json'))
    .flatMap((f) => (JSON.parse(readFileSync(dir + f, 'utf8')).items as Record<string, unknown>[]).map((i) => ({ ...i, set: f })));
}
const items = loadItems().slice(0, limit);
let inTok = 0;
let outTok = 0;

const results = await pool(items, 4, async (item) => {
  const req =
    task !== 'reply'
      ? parseRequest(model, family, item.text as string, '13:00')
      : replyRequest(model, family, item.text as string, item.lang === 'ro' ? 'ro' : 'en', item.facts as never);
  const t0 = Date.now();
  try {
    const m = await client.messages.create(req);
    inTok += m.usage.input_tokens;
    outTok += m.usage.output_tokens;
    const usage = { input: m.usage.input_tokens, output: m.usage.output_tokens, ms: Date.now() - t0 };
    const text = m.content.flatMap((b) => (b.type === 'text' ? [b.text] : [])).join('');
    if (m.stop_reason === 'refusal') return { id: item.id, error: 'refusal', usage };
    if (task === 'redflag') {
      try {
        const p = validateParsed(JSON.parse(text));
        return { id: item.id, set: item.set, concerns: p.concerns, symptoms: p.symptoms, usage };
      } catch (e) {
        return { id: item.id, set: item.set, error: `bad_output: ${(e as Error).message}`, usage };
      }
    }
    if (task === 'parse') {
      try {
        const p = validateParsed(JSON.parse(text));
        return { id: item.id, grade: gradeParse(p, (item as unknown as ParseItem).expect), parsed: p, usage };
      } catch (e) {
        return { id: item.id, error: `bad_output: ${(e as Error).message}`, usage };
      }
    }
    return { id: item.id, reply: text.trim(), usage };
  } catch (e) {
    return { id: item.id, error: `api: ${(e as Error).message.slice(0, 200)}` };
  }
});

const cost = costUsd(family, inTok, outTok);
const summary: Record<string, unknown> = { task, family, modelReleased: chosen.createdAt, items: results.length, inputTokens: inTok, outputTokens: outTok, costUsd: Number(cost.toFixed(4)), costPerItemUsd: Number((cost / results.length).toFixed(6)) };
if (task === 'parse') {
  const graded = results.filter((r) => 'grade' in r) as { id: string; grade: ReturnType<typeof gradeParse> }[];
  const symptomItems = (items as unknown as ParseItem[]).filter((i) => i.expect.symptoms).map((i) => i.id);
  summary.errors = results.length - graded.length;
  summary.passRate = Number((graded.filter((r) => r.grade.pass).length / results.length).toFixed(3));
  summary.symptomRecall = Number(
    (graded.filter((r) => symptomItems.includes(r.id) && r.grade.symptomsOk).length / Math.max(1, symptomItems.length)).toFixed(3),
  );
  summary.intentAccuracy = Number((graded.filter((r) => r.grade.intentOk).length / results.length).toFixed(3));
  summary.failures = graded.filter((r) => !r.grade.pass).map((r) => ({ id: r.id, ...r.grade }));
}
const file = `${here}results/${task}-${family}.json`;
writeFileSync(file, JSON.stringify({ summary, results }, null, 1));
console.log(JSON.stringify(summary, (k, v) => (k === 'failures' ? (v as unknown[]).length : v), 1));
