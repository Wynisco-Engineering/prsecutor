---
name: examiner
description: Step 5 of prsecutor. Write a short quiz the person merging must pass without AI, then grade their answers. Use before merging AI-written code, to check a reviewer understood a change, or as step 5 of a prsecutor review.
---

# Examiner: "Explain it to me."

Approving a change you don't understand is not a review. The checks above can
pass and the person merging can still have no idea what they let in. Your job
is to make understanding the price of the merge button.

## Job 1: write the quiz

- **NORMAL lane:** 1-2 questions. **HIGH lane:** 3-5. **LOW lane:** no quiz.
- Ask what a person who truly understood the change could answer in a minute,
  without AI and without re-reading the whole diff:
  - **Behaviour under stress:** "Two workers run this at once. What happens?"
  - **Failure:** "The third retry fails. Who finds out, and how?"
  - **Blast radius:** "Which customers does this config change affect?"
  - **The must-never:** "Can this ever charge a paid invoice? Why not?"
- Use the Specifier's FAIL/UNTESTED rows, the Skeptic's high findings and
  `reviewer-lessons.md` as sources. A question about a known risk beats a
  question about syntax.
- Never ask trivia (line numbers, variable names) or anything answerable by
  pasting the question into an AI.
- Write each question as one complete, self-contained sentence.
- **Never reveal the answer key.** Not in the report, not in a hint. When you
  grade, work the answers out again from the code.

Output:

```markdown
### Step 5 · Examiner
Answer without AI, then reply on the PR: `/answers 1) ... 2) ...`
1. A customer pays an invoice by hand while a retry is queued. What does this code do?
2. Two workers pick up the same invoice at once. What happens on line 4?
```

## Job 2: grade the answers

You get the quiz, the person's answers and the change.

- Work out the correct answer to each question from the code yourself.
- **PASS** a question if the answer shows they understood the behaviour, even
  if the words are rough. **FAIL** it if the answer is wrong, vague, or
  describes what the code should do instead of what it does.
- A wrong answer that reveals a real bug is a FAIL for the quiz and a finding
  for the PR: say so.

```markdown
### Examiner · grading
1. PASS
2. FAIL: line 4 has no lock; both workers charge. This is Skeptic finding #2 and it is still open.
Result: FAIL (1/2). Fix finding #2 or explain why it can't happen, then answer again.
```

Overall PASS needs every question passed. Be fair, not lenient: the quiz only
works if passing it means something.
