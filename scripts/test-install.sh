#!/usr/bin/env bash
# test-install.sh — run an installer in a temporary folder and check the result.
#
# Usage:
#   bash scripts/test-install.sh                      # tests install.sh
#   bash scripts/test-install.sh pwsh                 # tests install.ps1
#   bash scripts/test-install.sh powershell           # same, Windows PowerShell 5.1

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SHELL_UNDER_TEST="${1:-bash}"
TARGET="$(mktemp -d)"
trap 'rm -rf -- "$TARGET"' EXIT
cd "$TARGET"

run_install() { # [force]
  if [[ "$SHELL_UNDER_TEST" == bash ]]; then
    bash "$ROOT/scripts/install.sh" --package all ${1:+--force}
  else
    "$SHELL_UNDER_TEST" -NoProfile -ExecutionPolicy Bypass \
      -File "$ROOT/scripts/install.ps1" -Package all ${1:+-Force}
  fi
}

fail() { echo "FAIL: $1" >&2; exit 1; }
has() { grep -q "$1" "$2" || fail "$2 should contain '$1'"; }

INSTRUCTIONS=.github/copilot-instructions.md
PROJECT=.kiro/steering/project.md
MCP=.kiro/settings/mcp.json

echo "1. A fresh install writes every file"
run_install > /dev/null
for file in "$INSTRUCTIONS" "$PROJECT" "$MCP"; do
  [[ -f "$file" ]] || fail "$file is missing"
done
for skills in .claude/skills .kiro/skills; do
  diff -r --exclude=README.md "$ROOT/.ai/skills" "$skills" || fail "$skills differs from the source"
  [[ ! -e "$skills/README.md" ]] || fail "$skills/README.md should not be installed"
done
for source in "$ROOT"/.ai/agents/*.md; do
  agent="$(basename "$source" .md)"
  for file in ".claude/agents/$agent.md" ".github/agents/$agent.agent.md" ".kiro/agents/$agent.md"; do
    cmp "$source" "$file" || fail "$file differs from the source"
  done
done

echo "2. Without force, existing files are kept"
for file in "$INSTRUCTIONS" "$PROJECT" "$MCP"; do echo "LOCAL EDIT" > "$file"; done
run_install > /dev/null
for file in "$INSTRUCTIONS" "$PROJECT" "$MCP"; do has "LOCAL EDIT" "$file"; done

echo "3. With force, playbook files are updated and project-owned files are kept"
run_install force > /dev/null
has "Copilot" "$INSTRUCTIONS"
has "LOCAL EDIT" "$PROJECT"
has "LOCAL EDIT" "$MCP"

echo "4. A leftover .ai/skills folder is reported, not deleted"
mkdir -p .ai/skills/mine
run_install > output.txt
has "left over" output.txt
[[ -d .ai/skills/mine ]] || fail ".ai/skills was deleted"

echo "5. An unknown package fails"
if [[ "$SHELL_UNDER_TEST" == bash ]]; then
  if bash "$ROOT/scripts/install.sh" --package nope > /dev/null 2>&1; then fail "expected an error"; fi
elif "$SHELL_UNDER_TEST" -NoProfile -ExecutionPolicy Bypass \
  -File "$ROOT/scripts/install.ps1" -Package nope > /dev/null 2>&1; then
  fail "expected an error"
fi

echo "OK ($SHELL_UNDER_TEST)"
