# prsecutor rules for this repo

Every prsecutor skill reads this file. Edit it to fit your repo; delete what
doesn't apply. Plain English is fine: agents read it, not a parser.

## Where the intent lives

- The PR description must link the ticket or issue it implements.
- Specs live in: `docs/specs/`

## HIGH lane: always, whatever the size

A person always merges, and the full quiz runs.

- `**/billing/**`, `**/payments/**`, anything that moves money
- `**/auth/**`, permissions, sessions, tokens
- `migrations/**`, schema changes, backfills
- `infra/**`, `Dockerfile`, `.github/workflows/**`, deploy config
- `config/**` values that change runtime behaviour, feature flags
- Scheduled jobs and workers that run without a person watching

## LOW lane: only if the change touches nothing else

- `docs/**`, `*.md`
- Styles and copy
- Tests only (and the test change doesn't weaken what CI enforces)

Everything else is NORMAL.

## Running things

- Tests: `make test`
- Lint: `make lint`
- Dependency pins: `package-lock.json`, `requirements.txt`

## House rules reviewers should know

- (Example) Money amounts are integers in cents; never floats.
- (Example) Every background job must be safe to run twice.
