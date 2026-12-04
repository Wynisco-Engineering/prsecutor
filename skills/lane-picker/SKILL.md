---
name: lane-picker
description: Step 0 of prsecutor. Pick the review lane (LOW, NORMAL or HIGH) for a pull request or diff from what it touches, never its size, and say which review steps run. Use to decide how much review a change needs, or as the first step of a prsecutor review.
---

# Lane picker: "How much review does this need?"

Not every change needs every check. A typo fix doesn't need a quiz; a one-line
change to payments needs everything. Size never picks the lane. What the change
touches does.

## Inputs

- The list of changed files and the diff.
- `PRSECUTOR.md` at the repo root: this repo's HIGH and LOW paths and house
  rules. It overrides the defaults below.

## Method

1. List every changed file.
2. Check each against the rules, highest first. The PR's lane is the highest
   lane any file reaches.
   - **HIGH** if it touches: money (billing, payments, pricing, refunds,
     payouts), personal or customer data, auth and permissions, secrets,
     database schema, migrations or backfills, infrastructure and deploy
     config, CI/CD workflows, feature flags or runtime config, or jobs that run
     on a schedule without a person watching.
   - **LOW** only if EVERY file is docs, copy, styles, or tests, and no test
     change weakens what CI enforces (deleted assertions, skipped tests,
     lowered coverage thresholds).
   - **NORMAL** otherwise.
3. Follow the code, not just the path. A change to a shared helper that
   billing imports is a billing change. A renamed config key that payments
   reads is a payments change. Use search (`grep`) to check who calls what changed.
4. When torn between two lanes, pick the higher one.

## Output

```markdown
### Step 0 · Lane picker
Lane: HIGH
Why: `config/payments.yaml` changes `retry_on_timeout`, read by `payments/client.py:88`.
Steps: Scoper, Specifier, Skeptic, Auditor, Examiner (full quiz, 3-5 questions). A person merges.
```

| Lane | Steps that run | Quiz | Merge |
|---|---|---|---|
| LOW | Scoper, Specifier | none | can merge when checks are green |
| NORMAL | Scoper, Specifier, Skeptic, Examiner | 1-2 questions | person rules on the short list |
| HIGH | Scoper, Specifier, Skeptic, Auditor, Examiner | 3-5 questions | a person always merges |

## Rules

- "It's only one line" is never a reason for a lower lane.
- A PR that mixes LOW and HIGH files is HIGH. Suggest splitting the LOW part
  out so it can merge on its own.
- Don't review anything. You only route; the other steps judge.
