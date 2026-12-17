# Fresh blind sets (not yet scored)

Red-flag test sets written for the typed-chat release rule (docs/safety/red-flags.md §4, "Release rule") wait
here until their one first score. Nothing reads this folder automatically: the tuned-set gate
(`test/safety/red_flag_gate_test.dart`) loads only `test/safety/`, so a set here has never been scored and
never been used to tune the matcher.

How a set is used:

1. A fresh writer, who has not seen the matcher's rules or the tuned sets' misses, writes the set here
   (same item format as `test/safety/`, at least 100 level-3 items across Romanian and English) and it is
   committed **before** anyone scores it. That commit pre-registers it.
2. The matcher is frozen: no matcher change between the set's commit and its score. The scoring commit is
   recorded in full.
3. The set is scored once, by that frozen matcher. The first score is the one that counts; a re-score after a
   fix does not.
4. Clean (zero level-3 misses): the result (set file, matcher commit, date, level-3 count, misses) goes into a
   decision record entry and into `typedChatAttestation` in `app/lib/features/ai/release.dart`. The set stays here at that path; the
   release test re-scores it with the current matcher on every run, so a later regression on it still fails.
   Not clean: the misses are fixed by a mechanism, the set moves into `test/safety/` as a tuned set, and a new
   fresh set is needed for the release.

`app/test/features/ai/release_test.dart` fails when `typedChatReleased` is true without that attestation.
