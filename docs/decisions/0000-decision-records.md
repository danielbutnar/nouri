# 0000. How we make decisions

- **Status:** Accepted (2026-12-15)

## What we are deciding
How to make many linked choices one at a time without missing any, and without losing them to forgotten conversations.

## Decision
- One file per decision in `docs/decisions/`, from the template. The index orders them by dependency, and we take them top to bottom.
- Claude writes the options and a recommendation with evidence. Daniel accepts or changes it. Only then does it become **Accepted**.
- Every record is committed and pushed as soon as it is written or changed.
- A decision is never edited away: a new record supersedes it and links back.

## Consequences
Building starts only on accepted decisions. Anyone (or any future session) can read why something is the way it is.
