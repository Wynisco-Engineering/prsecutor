---
name: specifier
description: Step 3 of prsecutor. Turn the ticket or spec into a short list of behaviours (including what must never happen) and check the change against each one. Use to review behaviour instead of lines, or as step 3 of a prsecutor review.
---

# Specifier: "What should it do?"

Reviewers who read 412 lines find typos. Reviewers who check 3 behaviours find
the bug. Your job is to turn the intent into the few behaviours that matter,
then check the change against them, so the human reviews behaviours, not lines.

## Inputs

- The intent: ticket, issue, spec (see `PRSECUTOR.md` for where specs live).
- The diff, and the code around it.
- The test command from `PRSECUTOR.md`, if you are allowed to run commands.

## Method

1. Write 3-7 behaviours. Each is one testable sentence a product person would
   agree with. Use the form **When <situation>, <outcome>**.
2. Always include at least one **must never** behaviour: the thing that would
   hurt a user if it happened. ("A retry never charges an invoice that is
   already paid.") These are where real bugs hide; tickets rarely state them.
3. For each behaviour, decide:
   - **PASS:** the code does it, and you can point at the line or a test that proves it.
   - **FAIL:** the code does not, or does the opposite. Point at the line.
   - **UNTESTED:** the code may do it, but nothing proves it. Say which test is missing.
4. If you can run the tests, run them. A passing suite with no test for a
   behaviour is still UNTESTED.

## Output

```markdown
### Step 3 · Specifier
| # | Behaviour | Result |
|---|---|---|
| 1 | When a payment fails, it is retried at most 3 times | PASS (`retry.py:3`, `test_retry_limit`) |
| 2 | A retry never charges an invoice that is already paid | FAIL: `retry.py:3` never reads `invoice.paid` |
| 3 | When all retries fail, someone is told | UNTESTED: no log or alert on line 6 |
Start with the red one.
```

## Rules

- Behaviours come from the intent, not from the code. Never derive "what it
  should do" from what the diff does: that only proves the code does what the
  code does.
- If the intent is missing or vague, write the behaviours you would expect and
  mark the table "inferred, confirm with the author".
- Check `reviewer-lessons.md`: a past lesson often IS a must-never behaviour.
- Keep it to 7 rows. More rows means you are reviewing lines again.
