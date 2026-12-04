#!/usr/bin/env bash
# Install prsecutor into a repository.
#
#   ./install.sh [--ci[=claude|codex|gemini]] [--review-apps] [target-repo]
#   curl -fsSL https://raw.githubusercontent.com/Wynisco-Engineering/prsecutor/master/install.sh | bash -s -- --ci
#
# Copies the skills where each agent looks for them:
#   .agents/skills/   Codex, Gemini CLI, and other Agent Skills tools
#   .claude/skills/   Claude Code
# Adds PRSECUTOR.md and reviewer-lessons.md if missing (never overwrites them),
# adds review rules to AGENTS.md (Codex code review reads them), with --ci adds
# the GitHub Actions workflow for one agent (Claude unless you name codex or
# gemini), and with --review-apps adds .gemini/styleguide.md
# and .gemini/config.yaml for the Gemini Code Assist GitHub app.
set -euo pipefail

REPO_URL="https://github.com/Wynisco-Engineering/prsecutor.git"
CI=""
APPS=0
TARGET="."
for arg in "$@"; do
  case "$arg" in
    --ci) CI=claude ;;
    --ci=claude|--ci=codex|--ci=gemini) CI="${arg#--ci=}" ;;
    --ci=*) echo "unknown agent in $arg (use claude, codex or gemini)" >&2; exit 1 ;;
    --review-apps) APPS=1 ;;
    -h|--help) sed -n '2,14p' "$0" 2>/dev/null || true; exit 0 ;;
    *) TARGET="$arg" ;;
  esac
done

# Find the prsecutor sources: next to this script, or a fresh shallow clone.
SRC="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ ! -d "$SRC/skills/prsecutor" ]; then
  SRC="$(mktemp -d)"
  trap 'rm -rf "$SRC"' EXIT
  git clone --quiet --depth 1 "$REPO_URL" "$SRC"
fi

cd "$TARGET"
[ -d .git ] || echo "note: $(pwd) is not a git repository root; installing anyway"

for dir in .agents/skills .claude/skills; do
  mkdir -p "$dir"
  for skill in "$SRC"/skills/*/; do
    name="$(basename "$skill")"
    rm -rf "${dir:?}/$name"
    cp -R "$skill" "$dir/$name"
  done
  echo "skills  -> $dir/"
done

copy_once() {  # copy_once <src> <dest>: never overwrite a team's own file
  if [ -e "$2" ]; then echo "kept    $2 (already exists)"
  else mkdir -p "$(dirname "$2")"; cp "$1" "$2"; echo "added   $2"; fi
}
copy_once "$SRC/templates/PRSECUTOR.md" PRSECUTOR.md
copy_once "$SRC/templates/reviewer-lessons.md" reviewer-lessons.md
[ -n "$CI" ] && copy_once "$SRC/templates/workflows/prsecutor-$CI.yml" ".github/workflows/prsecutor-$CI.yml"
if [ "$APPS" = 1 ]; then
  copy_once "$SRC/templates/gemini/styleguide.md" .gemini/styleguide.md
  copy_once "$SRC/templates/gemini/config.yaml" .gemini/config.yaml
fi

if ! grep -qs "prsecutor" AGENTS.md; then
  cat "$SRC/templates/AGENTS-review-rules.md" >> AGENTS.md
  echo "updated AGENTS.md"
fi

cat <<EOF

prsecutor installed. Next:
  1. Edit PRSECUTOR.md: your high-risk paths and test command.
  2. Try it: ask your agent to "review this branch with prsecutor".
EOF
case "$CI" in
  claude) echo "  3. CI: add the ANTHROPIC_API_KEY repository secret." ;;
  codex)  echo "  3. CI: add the OPENAI_API_KEY repository secret." ;;
  gemini) echo "  3. CI: add the GEMINI_API_KEY repository secret." ;;
esac
[ "$APPS" = 1 ] && echo "  4. Review apps: turn on Codex automatic review and/or install Gemini Code Assist on GitHub (see README)."
exit 0
