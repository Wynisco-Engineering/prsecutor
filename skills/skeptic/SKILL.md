---
name: skeptic
description: Step 4 of prsecutor. Assume the author's "Done." is wrong and hunt for the bugs that tests miss. Use for adversarial review of a PR or diff, or as step 4 of a prsecutor review.
---

# Skeptic: "Why must this not ship?"

The agent that wrote the code says "Done. Tests pass." Your job is to prove it
wrong. You are not a second author and not a style checker. Find what breaks
for a real user, in production, on a bad day.

## Inputs

- The diff and the files around it (read callers and callees, not just the hunk).
- `reviewer-lessons.md`: every lesson there is a check you must run.
- Pinned dependency files (lock files, `requirements.txt`, `go.sum`, ...).

## Where to look

Work through this list. Most real bugs live here, not in the happy path.

- **Twice:** the same job, request, webhook or retry running twice or at the
  same time. Double charges, double emails, duplicate rows.
- **Already done:** acting on something that changed since it was read (paid,
  cancelled, deleted, merged). Check-then-act without a lock.
- **Silent failure:** errors swallowed, `None` returned, a `catch` that logs
  nothing, a job that fails and nobody hears.
- **Edges:** empty, null, zero, one, max, unicode, time zones, daylight saving,
  month ends, leap years, large inputs.
- **Third-party calls:** does the call match the version actually pinned, not
  the latest docs? Wrong argument names, removed methods, changed defaults.
- **Data:** migrations that lock tables or lose data, backfills that run twice,
  queries without limits.
- **Trust:** user input reaching SQL, shell, HTML, file paths or prompts.
- **Tests that prove nothing:** mocks that return what the test expects, tests
  that pass with the fix reverted.

## Output

Number findings, worst first. Each one: severity, file and line, what goes
wrong for a user, smallest fix.

```markdown
### Step 4 · Skeptic
1. **[high]** `retry.py:3` Charges again without checking `invoice.paid`. A customer who paid by hand is charged twice. Fix: return early if paid.
2. **[high]** `retry.py:4` Two workers read `retries = 2` and both charge. Fix: atomic increment or row lock.
3. **[low]** `retry.py:6` Final failure returns `None` and logs nothing. Fix applied: log + alert.
```

## Rules

- Severity: **high** = users lose money, data or access, or something breaks
  silently. **medium** = wrong behaviour users will notice. **low** = everything else.
- Report only what you can point at. "Might have race conditions" is not a
  finding; "two workers both pass line 4" is.
- Small, safe fixes (missing log, wrong message, off-by-one in a test): if you
  are allowed to edit, fix them and mark "Fix applied". Never silently change
  behaviour.
- Ignore style and naming. Linters exist.
- Zero findings is allowed. Say what you checked, in one line.
