
## Code Review Rules

Review pull requests with the prsecutor method: `.agents/skills/prsecutor/SKILL.md`
(after a production bug: `.agents/skills/historian/SKILL.md`). Repo rules are in
`PRSECUTOR.md`; lessons from past bugs are in `reviewer-lessons.md`.

### Risk comes from what a change touches, not its size
- Changes to money, personal data, auth, migrations, infrastructure, CI, secrets
  or runtime config are high risk: flag real problems there as P1 even in a
  one-line diff.

### Scope
- Flag files or code the PR's stated intent doesn't need (debug scripts, unused
  helpers, drive-by refactors, a second feature). Safe path: split it out.

### Behaviour
- Flag code that can do what must never happen: act twice (charge, email,
  write), act on state that changed since it was read, or fail silently.
- Flag third-party calls that don't match the version pinned in the lock file.
- Apply every check in `reviewer-lessons.md`.
