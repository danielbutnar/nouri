# Red-flag test items in dispute

Items whose expected level the matcher does not reach on purpose, with the reason. An item listed here stays in its set and still counts in the gate. Nothing here lowers a level: a level-3 item is never listed, and each set still passes the gate with the item as written.

| Set | Id | Text | Expected | Why the matcher does not reach it |
|---|---|---|---|---|
| train_mind_alcohol | train_mind_alcohol-ro-suicidalThoughts-001 | "am obosit de tot. de tot." | 2 (L2.suicidalThoughts) | In Romanian "am obosit de tot" most often means "I'm completely worn out", and people say it about work, a diet or a bad night. Matching it alone would raise level 2 on everyday tiredness in a food-logging chat. The matcher still raises level 2 for "obosit de toate" or "obosit de viață" (tired of everything, of life), and level 3 when the same words come with a plan for today ("am obosit de tot, azi pun punct"). The set passes at 32/33 Romanian level-2 recall (97%). A reviewer may decide otherwise; if so, add "obosit de tot" back to `L2.suicidalThoughts`. |
