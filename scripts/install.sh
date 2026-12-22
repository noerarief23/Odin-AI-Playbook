#!/usr/bin/env bash
# install.sh — copy playbook files from a package into the current working directory.
#
# Usage (run from your target repo root):
#   bash /path/to/odin-ai-playbook/scripts/install.sh --package all [--force]
#
# Options:
#   --package <name>   Package profile to install (e.g. all). Required.
#   --force            Overwrite existing playbook files. Project-owned files
#                      (see PROJECT_OWNED below) are never overwritten.
#
# Skills and agents are always installed, whatever the package. Their single
# source is .ai/skills/ and .ai/agents/ in this repo; they are copied to the
# folders each tool actually scans (see SKILL_TARGETS and AGENT_TARGETS below).

set -euo pipefail

# Written once as a starting point, then edited by the target project.
PROJECT_OWNED=(
  ".kiro/steering/project.md"
  ".kiro/settings/mcp.json"
)

# .claude/skills → GitHub Copilot and Claude Code; .kiro/skills → Kiro.
SKILL_TARGETS=(
  ".claude/skills"
  ".kiro/skills"
)

# <folder>:<file extension>, for Claude Code, GitHub Copilot, and Kiro.
AGENT_TARGETS=(
  ".claude/agents:.md"
  ".github/agents:.agent.md"
  ".kiro/agents:.md"
)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLAYBOOK_ROOT="$(dirname "$SCRIPT_DIR")"
TARGET_DIR="$(pwd)"

PACKAGE=""
FORCE=false

usage() { echo "Usage: $0 --package <name> [--force]" >&2; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --package)
      if [[ $# -lt 2 || -z "$2" || "$2" == --* ]]; then
        echo "Error: --package requires a non-empty value." >&2
        usage
        exit 1
      fi
      PACKAGE="$2"
      shift 2
      ;;
    --force)
      FORCE=true
      shift
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$PACKAGE" ]]; then
  echo "Error: --package is required." >&2
  usage
  exit 1
fi

PACKAGE_DIR="$PLAYBOOK_ROOT/packages/$PACKAGE"
if [[ ! -d "$PACKAGE_DIR" ]]; then
  echo "Error: package '$PACKAGE' not found at $PACKAGE_DIR" >&2
  exit 1
fi

is_project_owned() {
  local owned
  for owned in "${PROJECT_OWNED[@]}"; do
    [[ "$1" == "$owned" ]] && return 0
  done
  return 1
}

# install_file <source file> <path relative to the target repo>
install_file() {
  local src_file="$1" rel_path="$2"
  local dest_file="$TARGET_DIR/$rel_path"

  if [[ -e "$dest_file" ]]; then
    if is_project_owned "$rel_path"; then
      echo "  KEEP (project-owned): $rel_path"
      return
    fi
    if [[ "$FORCE" != "true" ]]; then
      echo "  SKIP (exists, use --force to overwrite): $rel_path"
      return
    fi
  fi

  mkdir -p -- "$(dirname "$dest_file")"
  cp -- "$src_file" "$dest_file"
  echo "  WRITE: $rel_path"
}

echo "Installing package '$PACKAGE' into $TARGET_DIR ..."
while IFS= read -r -d '' src_file; do
  install_file "$src_file" "${src_file#"$PACKAGE_DIR"/}"
done < <(find "$PACKAGE_DIR" -type f -print0)

SKILLS_DIR="$PLAYBOOK_ROOT/.ai/skills"
for skill_target in "${SKILL_TARGETS[@]}"; do
  echo "Installing skills into $skill_target/ ..."
  # -mindepth 2 leaves out .ai/skills/README.md, which is for playbook authors.
  while IFS= read -r -d '' src_file; do
    install_file "$src_file" "$skill_target/${src_file#"$SKILLS_DIR"/}"
  done < <(find "$SKILLS_DIR" -mindepth 2 -type f -print0)
done

for agent_target in "${AGENT_TARGETS[@]}"; do
  agent_dir="${agent_target%%:*}"
  echo "Installing agents into $agent_dir/ ..."
  for src_file in "$PLAYBOOK_ROOT"/.ai/agents/*.md; do
    install_file "$src_file" "$agent_dir/$(basename "$src_file" .md)${agent_target#*:}"
  done
done

if [[ -d "$TARGET_DIR/.ai/skills" && "$TARGET_DIR" != "$PLAYBOOK_ROOT" ]]; then
  echo "Note: .ai/skills/ is left over from an older playbook version and no agent scans it."
  echo "      Delete it once you have moved any skills of your own out of it."
fi

echo "Done."
