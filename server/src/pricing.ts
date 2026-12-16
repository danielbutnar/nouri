// Prices per million tokens, in US dollars (Anthropic first-party API,
// cached from the claude-api skill on 2026-11-03; check the pricing page
// before changing models). Used to reserve the worst case before a call
// and to settle the real cost after it, so the monthly cap is a hard stop.

export interface Price {
  inputPerMTok: number;
  outputPerMTok: number;
}

export const PRICES: Record<string, Price> = {
  'claude-haiku-5-5': { inputPerMTok: 0.1, outputPerMTok: 0.5 },
  'claude-sonnet-5-5': { inputPerMTok: 2, outputPerMTok: 10 },
  'claude-opus-5-5': { inputPerMTok: 4, outputPerMTok: 20 },
};

/** Cost in US dollars of [input] and [output] tokens on [model]. Unknown models throw: no call without a price. */
export function costUsd(model: string, input: number, output: number): number {
  const price = PRICES[model];
  if (!price) throw new Error(`No price for model ${model}`);
  return (input * price.inputPerMTok + output * price.outputPerMTok) / 1_000_000;
}

/**
 * The most a call can cost: every input character counted as a token (a
 * safe over-estimate) plus the fixed prompt, and the full output allowance.
 */
export function worstCaseUsd(model: string, promptChars: number, maxOutputTokens: number): number {
  return costUsd(model, promptChars, maxOutputTokens);
}
