# prsecutor

**Who checks the AI?** A code review pipeline for AI-written code: six cheap,
different checks run by AI agents, and one human who makes the calls that matter.

AI made writing code cheap. Reviewing it didn't get any cheaper. "A human reads
every line" stopped working for us at five times the code with the same
reviewers. prsecutor is what we replaced it with.

```diff
- Read every line.
+ Question every change. Delete what it doesn't need.   (Scoper)
+ Review the behaviour, not the lines.                  (Specifier)
+ Give reviewers different jobs.                        (Skeptic + Auditor)
+ Pass the quiz before you merge.                       (Examiner)
+ Turn every production bug into a lesson.              (Historian)
```

It ships as **[Agent Skills](https://agentskills.io)**: plain `SKILL.md` files
that Claude Code, Codex and Gemini CLI all read. No server, no SDK, no lock-in.

> From the TechBrews talk *"From AI-Generated Code to AI-Powered Reviews; Who's
> Checking the AI?"* (Pune, December 2026) by Mohammad Tauqeer and Sanket Dofe,
> Wynisco. We're engineers, not review experts. This is Phase 1: what we tested
> on our own repos, shared so you can try it and tell us what breaks.

## How it works

```mermaid
sequenceDiagram
    autonumber
    actor Dev as Developer (+ AI builder)
    participant GH as GitHub PR
    participant CI as prsecutor workflow
    participant R as Reviewer agent<br/>(Claude, Codex or Gemini)
    participant X as Second model<br/>(a different CLI)
    actor You as Person merging

    Dev->>GH: Opens a pull request
    GH->>CI: pull_request event
    CI->>R: PR as files + skills + PRSECUTOR.md + reviewer-lessons.md
    Note over R: Lane picker picks the lane<br/>(LOW / NORMAL / HIGH)
    R->>R: Scoper, then Specifier
    R->>X: Skeptic step, read-only
    X-->>R: Findings
    R->>R: Examiner writes the quiz
    R-->>CI: One report
    CI->>GH: Posts it as a comment
    You->>GH: Reads the short list, fixes or rules on it
    You->>GH: "/answers 1) ... 2) ..." (no AI)
    GH->>CI: issue_comment event
    CI->>R: Grade the answers
    R-->>GH: PASS or FAIL
    You->>GH: Merge
    Note over GH,You: Later, a production bug:<br/>Historian traces it and adds a lesson<br/>to reviewer-lessons.md, which every<br/>future review reads.
```

Locally it's the same, minus GitHub: you ask your agent to "review this branch
with prsecutor" and get the same report in your terminal.

## The six steps

```mermaid
flowchart LR
    PR([Pull request]) --> A{Step 0<br/>Lane picker}
    A --> S1[Steps 1-2<br/>Scoper<br/>question, delete]
    S1 --> S3[Step 3<br/>Specifier<br/>behaviours]
    S3 --> S4[Step 4<br/>Skeptic + Auditor<br/>find what breaks]
    S4 --> S5[Step 5<br/>Examiner<br/>quiz the merger]
    S5 --> H((You<br/>merge or block))
    H -.-> P[(Production)]
    P -. bug .-> S6[Step 6<br/>Historian]
    S6 -. lesson .-> L[[reviewer-lessons.md]]
    L -.-> S3
    L -.-> S4
    L -.-> S5
```

| Step | Skill | Asks | What you (the human) do |
|---|---|---|---|
| 0 | [`lane-picker`](skills/lane-picker/SKILL.md) | "How much review does this need?" | Nothing; it routes by what the change touches |
| 1-2 | [`scoper`](skills/scoper/SKILL.md) | "Does this need to exist?" | Review 2 files, not 9; decide the split |
| 3 | [`specifier`](skills/specifier/SKILL.md) | "What should it do?" | Check 3 behaviours, not 412 lines; start with the red one |
| 4 | [`skeptic`](skills/skeptic/SKILL.md) | "Why must this not ship?" | Rule on the short list of findings |
| 4 | [`auditor`](skills/auditor/SKILL.md) | "What does it really touch?" | HIGH lane: read the blast radius before you merge |
| 5 | [`examiner`](skills/examiner/SKILL.md) | "Explain it to me." | Pass the quiz without AI, then merge |
| 6 | [`historian`](skills/historian/SKILL.md) | "We've seen this before." | Runs after a production bug, writes the lesson |

[`prsecutor`](skills/prsecutor/SKILL.md) runs them in order and writes one report.
Six steps, eight skills: the lane picker routes, the orchestrator runs the rest.

### Not every PR climbs every step

The [`lane-picker`](skills/lane-picker/SKILL.md) routes every change. What it touches picks the lane, never its size. A one-line config change
to payments is HIGH.

| Lane | Touches | Steps | Human |
|---|---|---|---|
| LOW | Docs, copy, styles, tests only | Scoper, Specifier | Nothing; merges when green |
| NORMAL | Product code and features | + Skeptic, Examiner (1-2 questions) | Rules on the short list |
| HIGH | Money, data, auth, infra, migrations, CI | + Auditor, full quiz (3-5 questions) | A person always merges |

You set what counts as high-risk in [`PRSECUTOR.md`](templates/PRSECUTOR.md).

## Install

Two ways, depending on who it's for:

- **Just you, on your machine:** install it as a plugin or extension. The skills
  follow you into every repo.
- **Your whole team and CI:** run the installer in the repo. The skills, your
  review rules and the workflow get committed, so everyone reviews the same way.

### As a plugin (just you)

**Claude Code** (2.1.275 or later):

```text
/plugin install prsecutor --marketplace Wynisco-Engineering/prsecutor
```

On older versions: `/plugin marketplace add Wynisco-Engineering/prsecutor`,
then `/plugin install prsecutor@prsecutor`. The skills show up as
`prsecutor:skeptic`, `prsecutor:examiner` and so on.

**Gemini CLI:**

```bash
gemini extensions install https://github.com/Wynisco-Engineering/prsecutor
```

**Codex:**

```bash
codex plugin marketplace add Wynisco-Engineering/prsecutor
codex plugin add prsecutor@prsecutor
```

Restart Codex to pick up the skills.

### Let your AI install it in a repo (team + CI)

Paste this into Claude Code, Codex or Gemini CLI, inside the repo you want to
protect:

```text
Install prsecutor (https://github.com/Wynisco-Engineering/prsecutor) in this repo:
1. Run: curl -fsSL https://raw.githubusercontent.com/Wynisco-Engineering/prsecutor/master/install.sh | bash -s -- --ci=claude
   (use --ci=codex or --ci=gemini instead if this repo should be reviewed by that agent)
2. Read the code in this repo and fill in PRSECUTOR.md: the real high-risk paths
   (money, data, auth, infra, migrations, CI), where specs or tickets live, and
   the real test and lint commands. Delete the example lines that don't apply.
3. Tell me which secret to add for CI, and show me the diff. Don't commit.
```

Read [`install.sh`](install.sh) first if you don't run scripts you haven't seen;
it is under 90 lines and only copies files.

### Or by hand (team + CI)

```bash
git clone https://github.com/Wynisco-Engineering/prsecutor.git
./prsecutor/install.sh --ci=claude path/to/your-repo   # or --ci=codex, --ci=gemini
```

What it adds to your repo:

| Path | For |
|---|---|
| `.agents/skills/*` | Codex, Gemini CLI and other Agent Skills tools |
| `.claude/skills/*` | Claude Code |
| `PRSECUTOR.md` | Your lanes, high-risk paths, test command (never overwritten) |
| `reviewer-lessons.md` | Lessons the Historian writes (never overwritten) |
| `AGENTS.md` | `## Code Review Rules`: points agents at the skills; Codex code review reads it (appended once) |
| `.github/workflows/prsecutor-<agent>.yml` | With `--ci=claude`, `--ci=codex` or `--ci=gemini` (`--ci` alone means Claude) |
| `.gemini/styleguide.md`, `.gemini/config.yaml` | With `--review-apps` only, for Gemini Code Assist |

Gemini CLI: Agent Skills may need enabling in your Gemini settings. If it
doesn't see them, run `gemini skills list`, or just tell it to follow
`.agents/skills/prsecutor/SKILL.md`.

## Use it

In your agent, on a branch:

```text
Review this branch with prsecutor.
```

```text
Production bug: customers were charged twice on 14 Nov. Run the historian.
```

Each step also works alone: "run the skeptic on this diff", "write the
examiner quiz for PR 42".

## Claude, Codex and Gemini check each other

A model is worst at finding its own mistakes. We build with one model and
review with another. The `prsecutor` skill does this for you: if another agent
CLI is installed and signed in, it hands the **Skeptic** step (and the
**Auditor** in the HIGH lane) to that tool and merges the findings into one report.

| Reviewing in | Calls for the Skeptic |
|---|---|
| Claude Code | `codex exec --sandbox read-only ...` or `gemini -p ...` |
| Codex | `claude -p ... --allowedTools "Read,Grep,Glob,Bash(git diff:*)"` or `gemini -p ...` |
| Gemini CLI | `claude -p ...` or `codex exec --sandbox read-only ...` |

The second reviewer runs read-only. If none is installed, the same agent runs
the step and the report says so. Want a different split? Edit the table in
[`skills/prsecutor/SKILL.md`](skills/prsecutor/SKILL.md).

## Run it on every pull request

Pick one, or combine them. Only the GitHub Actions workflows run every step
and grade the quiz. The other three are switched on in each vendor's settings
and read their instructions from files in your repo.

| | GitHub Actions workflow | Claude routine | Codex code review | Gemini Code Assist |
|---|---|---|---|---|
| Setup | `install.sh --ci=<agent>` + its API key | A Claude scheduled task | A toggle in Codex settings | Install the GitHub app |
| Runs | All six steps | All six steps | Its own review, with our rules | Its own review, with our rules |
| Reads | The skills | The skills | `AGENTS.md` review rules | `.gemini/styleguide.md` |
| Quiz | Posted and graded (`/answers`) | Posted, not graded | No | Questions in the summary |
| Belongs to | The repo | One Claude account | Each person who turns it on | The repo |

### GitHub Actions workflow (team)

One workflow per agent. Install the one your team uses; each needs one secret.

| Agent | Install | Workflow | Secret |
|---|---|---|---|
| Claude | `install.sh --ci=claude` | [`prsecutor-claude.yml`](templates/workflows/prsecutor-claude.yml) | `ANTHROPIC_API_KEY` |
| Codex | `install.sh --ci=codex` | [`prsecutor-codex.yml`](templates/workflows/prsecutor-codex.yml) | `OPENAI_API_KEY` |
| Gemini | `install.sh --ci=gemini` | [`prsecutor-gemini.yml`](templates/workflows/prsecutor-gemini.yml) | `GEMINI_API_KEY` |

Each runs on every non-draft pull request and posts one comment per push:
lane, scope, behaviours, findings and the quiz.
The person merging answers on the PR without AI:

```text
/answers 1) It returns early because invoice.paid is checked first. 2) ...
```

and the Examiner replies PASS or FAIL. A person still clicks merge.

Safety: the agent never gets a GitHub token to act with. The workflow hands it the PR as
files and posts the report itself. PRs from forks are skipped (they get no
secrets), and only people with write access can trigger grading.

### Claude routine

Claude Code's cloud [scheduled tasks](https://code.claude.com/docs/en/routines)
(formerly routines) can start on a GitHub event. You set it up in Claude, not in
GitHub Actions, so it runs on Anthropic's cloud through the Claude GitHub App. Each new pull request gets its
own cloud session, which reads the skills committed in the repo.

1. Commit the skills to the repo: `install.sh` (no `--ci` needed).
2. Install the [Claude GitHub App](https://github.com/apps/claude) on the repo.
3. At [claude.ai/code/routines](https://claude.ai/code/routines), create a task
   for the repo with this prompt:

   ```text
   A pull request was just opened. Review it with the prsecutor skill
   (.claude/skills/prsecutor/SKILL.md), following PRSECUTOR.md and
   reviewer-lessons.md. Post the report as ONE comment on the pull request
   with `gh pr comment`. Do not push commits, approve, or merge.
   ```

4. Add a trigger: **GitHub event** → **Pull request** → `pull_request.opened`,
   with the filter **Is draft** = `false`. Add `pull_request.ready_for_review`
   too if your team opens drafts first.
5. Remove the connectors the task doesn't need (all are included by default).

Or from the CLI (Claude Code v2.1.225+): `/schedule`, then ask it to add a
GitHub trigger for pull requests opened in `your-org/your-repo`.

Know before you rely on it:

- It's a research preview; behaviour and limits may change.
- It runs on one person's account and usage, and its comments appear as that
  person on GitHub. If they leave, the review stops.
- On Team and Enterprise plans, an Owner must have scheduled tasks turned on
  (Organization settings → Capabilities → Remote sessions).
- Quiz grading: answer on the PR, then ask Claude in any session to "grade the
  prsecutor quiz on PR 42", or add the Claude workflow for that part.

### Codex code review and Gemini Code Assist

Both review every new pull request on their own, from OpenAI's and Google's
side through their GitHub apps; you switch them on in their settings. They don't run skills, so
`install.sh` writes a condensed prsecutor method into the files each one reads.
You get our lanes, scope, behaviour and skeptic checks inside their review; you
don't get the separate steps, the lane report, or quiz grading.

**Codex**

1. Connect the repo to Codex, then in
   [Codex settings](https://chatgpt.com/settings/code-review) turn on
   **Automatic review** and pick a **Review trigger**.
2. `install.sh` already added a `## Code Review Rules` section to `AGENTS.md`,
   which Codex review follows. Tune it with your own house rules.

Codex posts only serious (P0/P1) findings on GitHub, so expect fewer, sharper
comments. `@codex review` on any PR runs it by hand.

**Gemini**

1. Install [Gemini Code Assist on GitHub](https://developers.google.com/gemini-code-assist/docs/set-up-code-assist-github)
   for the repo.
2. Run `install.sh --review-apps`. It adds `.gemini/styleguide.md` (the method)
   and `.gemini/config.yaml` (review and summary on PR open, skip drafts,
   medium severity and up).

[Customise further](https://developers.google.com/gemini-code-assist/docs/customize-gemini-behavior-github)
in `config.yaml`; the style guide is plain English, edit it freely.

## What we haven't figured out

- **Numbers.** We're measuring escaped bugs and review time now. No results to
  claim yet.
- **Auto-approval.** Phase 2: earn it lane by lane, in shadow mode next to
  people first. Money, data and infra keep a person at the end.
- **The quiz as a required check.** It's a comment today. Make it required only
  once your team trusts it.
- **Teams without written specs.** The Specifier infers behaviours and asks you
  to confirm. That works, but a real ticket works better.

Found something that breaks? Open an issue or a PR. Real failure stories are
the most useful contribution: they become lessons.

## License

[MIT](LICENSE)
