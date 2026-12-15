# 0004. Knowledge format

- **Status:** Proposed
- **Depends on:** 0002

## What we are deciding
How medical and nutrition knowledge is stored: rules, targets, interactions and red flags as data files separate from app code, each with its source, evidence grade, population and version.

## Options and notes so far
- Proposed: versioned files in the repo (for example YAML or JSON with a schema), checked automatically on every change (schema valid, every rule has a source, no conflicting rules without a priority).
- Rule priority order to decide: safety > clinician-set targets > medical conditions > life stage > goals > preferences.
- When new research lands, we update the knowledge, not the app.

## Decision
Pending.
