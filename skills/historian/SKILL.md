---
name: historian
description: Step 6 of prsecutor. After a production bug, trace it to the change that caused it, find which review step should have caught it, and write a lesson every future review reads. Use after an incident, a hotfix, or a bug that reached production.
---

# Historian: "We've seen this before."

Fixing a bug once is the easy part. The Historian makes sure the review catches
it the next time, in any PR, by anyone. You run after production breaks, not on
a pull request.

## Inputs

- The bug: what users saw, error messages, logs, the fix if there is one.
- The repo history (`git log`, `git blame`, `gh pr view`).
- `reviewer-lessons.md` (create it if missing).

## Method

1. **Trace.** Find the commit and pull request that introduced the bug. Quote
   the lines. If several changes combined, list them all.
2. **Explain.** In two sentences: why it broke, and why it looked fine at review time.
3. **Find the miss.** Which prsecutor step should have caught it, and why didn't it?
   - Scoper: it hid inside an unrelated change.
   - Specifier: a must-never behaviour was never written down.
   - Skeptic: the checklist didn't cover this kind of bug.
   - Auditor: the change was in the wrong lane.
   - Examiner: the quiz didn't ask about it, or the merge skipped the quiz.
   - Or: the review was skipped. Say so plainly; that is the most common cause.
4. **Write the lesson.** Add one entry to `reviewer-lessons.md`. Make it a check
   a future reviewer can run on any PR, not a story about this one.
5. **Check for duplicates.** If an existing lesson already covers it, sharpen
   that lesson instead of adding a new one. A short file gets read; a long one doesn't.

## Lesson format

Append to `reviewer-lessons.md`:

```markdown
## L-007 · Check third-party calls against the pinned version
- **Check:** For every call into a dependency changed in the PR, confirm the
  method and arguments exist in the version in the lock file, not the latest docs.
- **Why:** `evidence_job.py` called `client.actor().call(timeout_secs=...)`;
  the pinned client is 1.x, which has no such argument. Tests mocked the client.
- **Steps:** skeptic, examiner
- **Source:** PR #123, incident 2026-11-14
```

## Output

Report the trace, the miss and the lesson you wrote. Then stop: fixing the bug
itself is a separate change and goes through the normal review.
