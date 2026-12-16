# 0000. How we make decisions

- **Status:** Accepted (2026-12-15)

## What we are deciding
How to make many linked choices one at a time without missing any, and without losing them to forgotten conversations.

## Decision
- One file per decision in `docs/decisions/`, from the template. The index orders them by dependency, and we take them top to bottom.
- Claude writes the options and a recommendation with evidence. Daniel accepts or changes it. Only then does it become **Accepted**.
- Every record is committed and pushed as soon as it is written or changed.
- A decision is never edited away: a new record supersedes it and links back.
- **Premises must be checked (added 2026-12-16, after the recipe claim in 0008 turned out to be unresearched).** Every record lists the facts it rests on, each marked **verified** (primary source opened), **secondary** (summary/snippet) or **unresearched**. A decision can't be accepted while a premise that matters is unresearched. "Nobody found X" counts as unresearched unless someone actually searched for X.

## Consequences
Building starts only on accepted decisions. Anyone (or any future session) can read why something is the way it is.
