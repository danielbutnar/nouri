// Picks the model to call from a family name ("haiku", "sonnet", "opus"), so
// the repo never names a model id: the Models API lists what the account can
// use, and the newest active model of the family (by release date) is chosen.
// A model released after the family's pricedThrough date (src/pricing.ts) is
// skipped until its price is checked. The answer is cached per isolate for 24
// hours. If the listing fails, there
// is no fallback id: the caller answers 503 upstream_busy.
import type Anthropic from '@anthropic-ai/sdk';
import { PRICES, type Family } from './pricing';

/** The part of the Anthropic client the resolver uses; tests pass a fake. */
export interface ModelLister {
  models: { list(params?: Anthropic.ModelListParams): AsyncIterable<Anthropic.ModelInfo> };
}

export interface ResolvedModel {
  id: string;
  /** Release date (RFC 3339) of the chosen model. */
  createdAt: string;
}

export class NoModelError extends Error {}

export const CACHE_MS = 24 * 3600 * 1000;

/**
 * True when [m] belongs to [family], by its `line` field only. The API says a
 * line must not be inferred from the id, so a model without a line (null or
 * missing) belongs to no family: no match means 503, never a guessed model.
 */
export function inFamily(m: Anthropic.ModelInfo, family: Family): boolean {
  return m.line === family;
}

/** End of the day [date] (YYYY-MM-DD, UTC), in ms. */
export function endOfDay(date: string): number {
  return Date.parse(`${date}T23:59:59.999Z`);
}

/**
 * The newest active model of [family] in the account's model list, released no
 * later than the family's `pricedThrough` date (so its price is known and the
 * cap holds). Throws NoModelError when there is none.
 */
export async function newestInFamily(
  client: ModelLister,
  family: Family,
  notAfter: number = endOfDay(PRICES[family].pricedThrough),
): Promise<ResolvedModel> {
  let best: { m: Anthropic.ModelInfo; t: number } | null = null;
  for await (const m of client.models.list({ lifecycle: ['active'] })) {
    if (m.lifecycle !== undefined && m.lifecycle !== 'active') continue;
    if (!inFamily(m, family)) continue;
    const t = Date.parse(m.created_at);
    if (!Number.isFinite(t) || t > notAfter) continue;
    if (!best || t > best.t) best = { m, t };
  }
  if (!best) throw new NoModelError(`No active model in the ${family} family`);
  return { id: best.m.id, createdAt: best.m.created_at };
}

/**
 * A resolver with its own cache (one per isolate in the Worker). Failures are
 * not cached, so the next request lists again.
 */
export function createModelResolver(clock: () => number = () => Date.now(), ttlMs = CACHE_MS) {
  const cache = new Map<Family, { model: ResolvedModel; at: number }>();
  return async function resolve(client: ModelLister, family: Family): Promise<ResolvedModel> {
    const hit = cache.get(family);
    const now = clock();
    if (hit && now - hit.at < ttlMs) return hit.model;
    const model = await newestInFamily(client, family);
    cache.set(family, { model, at: now });
    return model;
  };
}
