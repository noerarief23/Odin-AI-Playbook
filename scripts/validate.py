#!/usr/bin/env python3
"""Validate the playbook: skills, Markdown fences and links, README table, JSON.

Usage: python3 scripts/validate.py [playbook root]

Standard library only. Exits with 1 if there is any problem.
"""

import json
import re
import sys
from pathlib import Path

ALLOWED_FIELDS = {
    "name", "description", "license", "compatibility", "metadata", "allowed-tools",
}
NAME = re.compile(r"[a-z0-9]+(-[a-z0-9]+)*")
FENCE = re.compile(r" {0,3}(?:[-*] +|\d+\. +)?\s*(`{3,}|~{3,})(.*)$")
LINK = re.compile(r"\]\(([^)\s]+)\)")


def parse_frontmatter(text):
    """Return top-level fields, or None if there is no frontmatter block."""
    match = re.match(r"---\n(.*?)\n---\n", text, re.S)
    if not match:
        return None
    fields = {}
    for line in match[1].splitlines():
        if line[:1] in (" ", "\t", "#", ""):
            continue  # nested value, comment, or blank line
        key, _, value = line.partition(":")
        fields[key.strip()] = value.strip()
    return fields


def scan_markdown(text):
    """Return (fence problems, text outside code blocks)."""
    problems, prose = [], []
    fence = None
    opened_at = 0
    for number, line in enumerate(text.splitlines(), 1):
        match = FENCE.match(line)
        if fence is None:
            if match:
                fence, opened_at = match[1], number
            else:
                prose.append(line)
            continue
        if match and match[1][0] == fence[0] and len(match[1]) >= len(fence):
            if match[2].strip():
                problems.append(
                    f"line {number}: fence inside the block opened on line "
                    f"{opened_at}; give the outer block more backticks"
                )
            else:
                fence = None
    if fence is not None:
        problems.append(f"line {opened_at}: code block is never closed")
    return problems, "\n".join(prose)


def check_skill(folder):
    path = folder / "SKILL.md"
    if not path.is_file():
        return ["SKILL.md is missing"]
    fields = parse_frontmatter(path.read_text(encoding="utf-8"))
    if fields is None:
        return ["frontmatter is missing"]

    problems = []
    name = fields.get("name", "")
    description = fields.get("description", "")
    if name != folder.name:
        problems.append(f"name '{name}' does not match the folder")
    if not NAME.fullmatch(name) or len(name) > 64:
        problems.append("name must be kebab-case, at most 64 characters")
    if not description:
        problems.append("description is missing")
    if len(description) > 1024:
        problems.append("description is longer than 1024 characters")
    if not re.search(r"\bUse (when|before)\b", description):
        problems.append("description must say when to use the skill ('Use when ...')")
    if re.search(r": | #", description) and description[:1] not in "\"'":
        problems.append("description contains ': ' or ' #', which breaks YAML; quote it")
    for field in sorted(set(fields) - ALLOWED_FIELDS):
        problems.append(f"'{field}' is not a field in the Agent Skills specification")
    return problems


def validate(root):
    problems = []
    skills_dir = root / ".ai" / "skills"
    skills = sorted(p for p in skills_dir.iterdir() if p.is_dir())
    for folder in skills:
        rel = folder.relative_to(root)
        problems += [f"{rel}: {p}" for p in check_skill(folder)]

    for path in sorted(root.rglob("*.md")):
        rel = path.relative_to(root)
        if ".git" in rel.parts:
            continue
        fence_problems, prose = scan_markdown(path.read_text(encoding="utf-8"))
        problems += [f"{rel}: {p}" for p in fence_problems]
        for target in LINK.findall(prose):
            file_part = target.split("#")[0]
            if re.match(r"[a-z]+:", target) or not file_part:
                continue
            if not (path.parent / file_part).exists():
                problems.append(f"{rel}: broken link {target}")

    readme = (root / "README.md").read_text(encoding="utf-8")
    listed = set(re.findall(r"^\| \[`([a-z0-9-]+)`\]", readme, re.M))
    actual = {p.name for p in skills}
    problems += [f"README.md: skill '{s}' is not listed" for s in sorted(actual - listed)]
    problems += [f"README.md: '{s}' does not exist" for s in sorted(listed - actual)]

    for path in sorted((root / "packages").rglob("*.json")):
        try:
            json.loads(path.read_text(encoding="utf-8"))
        except ValueError as error:
            problems.append(f"{path.relative_to(root)}: invalid JSON: {error}")

    return len(skills), problems


def main():
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parent.parent
    count, problems = validate(root.resolve())
    for problem in problems:
        print(f"ERROR {problem}")
    print(f"{count} skills checked, {len(problems)} problem(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
