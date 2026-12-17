// The repo names only a model family; the Worker calls the newest model of
// that family (src/models.ts). Prices are per million tokens, in US dollars
// (Anthropic first-party API, current generation, from the Claude API reference
// cache of 2026-11-03).
//
// Each price covers the models of its family released up to `pricedThrough`.
// A model released later is never chosen (src/models.ts) until someone checks
// its price on Anthropic's pricing page and moves the date, so a newer, dearer
// generation cannot slip past the cap. They are used to reserve the worst case
// before a call and to settle the real cost after it, so the monthly cap is a
// hard stop; the spend limit set in the Anthropic Console backs it as well.

export const FAMILIES = ['haiku', 'sonnet', 'opus'] as const;
export type Family = (typeof FAMILIES)[number];

export interface Price {
  inputPerMTok: number;
  outputPerMTok: number;
  /** Last release date (YYYY-MM-DD, UTC) this price was checked for. */
  pricedThrough: string;
}

export const PRICES: Record<Family, Price> = {
  haiku: { inputPerMTok: 0.1, outputPerMTok: 0.5, pricedThrough: '2026-12-17' },
  sonnet: { inputPerMTok: 2, outputPerMTok: 10, pricedThrough: '2026-12-17' },
  opus: { inputPerMTok: 4, outputPerMTok: 20, pricedThrough: '2026-12-17' },
};

export function isFamily(value: unknown): value is Family {
  return typeof value === 'string' && (FAMILIES as readonly string[]).includes(value);
}

/** The error for a setting that names no known family. */
export function unknownFamily(setting: string, value: unknown): Error {
  return new Error(`${setting} is "${String(value)}"; it must be one of ${FAMILIES.join(', ')}`);
}

/** Cost in US dollars of [input] and [output] tokens on [family]. An unknown family throws: no call without a price. */
export function costUsd(family: Family, input: number, output: number): number {
  if (!isFamily(family)) throw unknownFamily('model family', family);
  const price = PRICES[family];
  return (input * price.inputPerMTok + output * price.outputPerMTok) / 1_000_000;
}

/**
 * The most a call can cost: an upper bound on its input tokens
 * (tasks.ts, promptTokenBound) and the full output allowance.
 */
export function worstCaseUsd(family: Family, inputTokenBound: number, maxOutputTokens: number): number {
  return costUsd(family, inputTokenBound, maxOutputTokens);
}
