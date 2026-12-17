# V7: Honey and infants under 12 months (0003 part 5)

Verification date: 2026-12-17. Read by an agent; not yet re-checked by a person.

**Why this note exists.** The engine models eaters under 1 year (a 500 mg salt ceiling, `dailySaltMaxMgFor`), but nothing stopped a planned dish with honey for them (the independent review found `sultana-and-walnut-loaf` allowed at age 0). 0003 is tightened (2026-12-17): infants are left out of planning, and honey is refused for anyone under 1 as defence in depth.

## Source read

- **NHS, "Foods to avoid giving babies and young children"**, https://www.nhs.uk/conditions/baby/weaning-and-feeding/foods-to-avoid-giving-babies-and-young-children/ , page "last reviewed 18 February 2026", fetched 2026-12-17. Section "Honey": "Do not give your child honey until they're over 1 year old." Why: honey can occasionally contain bacteria that produce toxins in a baby's intestines, "leading to infant botulism", which the page calls "a very serious illness".

## Could not be read here

- cdc.gov (host not resolvable in this container; no workaround tried). WHO and EFSA pages on honey and infant botulism were not opened. The rule rests on the NHS page alone; the advice is the same everywhere we know of (grade: one official national source, read).

## How the engine applies it

- `packages/engine/lib/src/recipes/eaters.dart`: `infantAgeYears` (1), `isInfant`, `honeySources` (food-list id `honey`, a food made of it, a CIQUAL food named honey or "miel", or a line with no CIQUAL food, failing closed), `householdEaters` and `householdEaterMembers` leave members under 1 out, `infantPlanningNote` is the plain note (no numbers, no advice beyond who to ask).
- `RecipeLibrary.eaterAllows` refuses a dish with a honey source for an eater under 1.
- Tests: `packages/engine/test/review_engine_safety_test.dart`, group "finding 3: infants".
- Not covered: a member recorded without an age is not taken as an infant.
