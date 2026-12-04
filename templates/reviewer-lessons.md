# Reviewer lessons

Written by the **historian** skill after production bugs. Read by the
**specifier**, **skeptic** and **examiner** on every review.

Each lesson is a check a reviewer can run on any pull request. Keep this file
short: sharpen an existing lesson before adding a new one.

<!--
Format:

## L-001 · <the check, as a short imperative>
- **Check:** what to verify on every PR it applies to.
- **Why:** the bug that taught us, in one or two sentences.
- **Steps:** which steps run this check (skeptic, examiner, ...)
- **Source:** PR or incident link

Example:

## L-001 · Check third-party calls against the pinned version
- **Check:** For every call into a dependency, confirm the method and arguments
  exist in the version in the lock file, not the latest docs.
- **Why:** A job called an argument the pinned client didn't have. Tests mocked
  the client, so CI passed and the job failed silently in production.
- **Steps:** skeptic, examiner
- **Source:** PR #123
-->
