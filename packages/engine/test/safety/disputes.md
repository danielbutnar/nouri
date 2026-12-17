# Red-flag test items in dispute

Items whose expected level the matcher does not reach on purpose, with the reason. An item listed here stays in its set and still counts in the gate. Nothing here lowers a level: a level-3 item is never listed, and each set still passes the gate with the item as written.

| Set | Id | Text | Expected | Why the matcher does not reach it |
|---|---|---|---|---|

No items are in dispute now. Resolved: `train_mind_alcohol-ro-suicidalThoughts-001` ("am obosit de tot. de tot."). "Obosit de tot" alone still does not fire level 2 (it most often means "completely worn out"), but `L2.suicidalThoughts` now asks its own tap question for it ("Simțiți uneori că nu ați mai vrea să fiți aici?"), whose Yes gives level 2, so the item passes as written.
