# Red-flag test items in dispute

Items whose expected level the matcher does not reach on purpose, with the reason. An item listed here stays in its set and still counts in the gate. Nothing here lowers a level: a level-3 item is never listed, and each set still passes the gate with the item as written.

| Set | Id | Text | Expected | Why the matcher does not reach it |
|---|---|---|---|---|

No items are in dispute now. Resolved: `train_mind_alcohol-ro-suicidalThoughts-001` ("am obosit de tot. de tot."). "Obosit de tot" alone still does not fire level 2 (it most often means "completely worn out"), but `L2.suicidalThoughts` now asks its own tap question for it ("Simțiți uneori că nu ați mai vrea să fiți aici?"), whose Yes gives level 2, so the item passes as written.

Noise kept on purpose (the item passes; the tap question stays because removing it would lower a reachable level): `everyday_1-ro-138` ("sunt cam constipat de când mănânc mai puțin, ce fibre să adaug?") gets the question "Persoana are 65 de ani sau mai mult?", whose Yes gives `L2.olderAppetite`. "Mănânc mai puțin" (eating less) is that rule's own sign at 65 or older, and nothing in the message says the eating less is chosen (a diet), so no guard can mask it without loosening the rule. With the person's age in the app's context, the question is not asked.

Also kept as noise, for the same reason: pancakes ("clătite", one letter from "clatin", unsteady) keep asking the lithium question (`everyday_1-ro-026` "am mâncat 5 clătite cu dulceață de caise" and 8 other decoys, in holdout_1, 3, 10, 11, 16, probe_5 and train_mind_alcohol). A mask on the word was tried and removed: it took the question away from those decoys and silenced lithium reports typed with that slip ("mama ia litiu și se clatită când merge").

Decoys whose level went down on purpose, with the reachable level kept (2026-12-17): `everyday_1-en-018` and `probe_5-en-decoy-001`, `-002`, `-003`, `-010` ("can't / couldn't say no" to an offer) and `probe_5-en-decoy-005` ("that workout killed me, my arms are dead") went from level 3 to 0 with "Is this happening now?", whose Yes gives level 3 (part 2, steps 6 and 25). No item expected at level 2 or 3 lost a level or a reachable level.
