// Whether typed chat reaches the family build (0005 part 1 release gate).
// Set to true only after the red-flag matcher missed no emergency on every
// test set in packages/engine/test/safety (docs/safety/red-flags.md §4).
// The gate runs in CI and before every Pages deploy, so a later miss blocks
// the release even with this on.
const typedChatReleased = false;
