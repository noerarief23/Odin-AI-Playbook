# Writing skills

This folder is the single source for the playbook's skills. The installer copies each one to `.claude/skills/` (GitHub Copilot, Claude Code) and `.kiro/skills/` (Kiro) in the target repo. The list of skills is in the [main README](../../README.md#skills).

Skills follow the [Agent Skills specification](https://agentskills.io/specification).

## How agents use a skill

1. At the start of a session, the agent sees only each skill's `name` and `description`.
2. When a request matches a description, it loads the full `SKILL.md`.
3. It opens files in `references/`, `scripts/`, or `assets/` only when the skill points to them.

A skill with a vague description never gets loaded, however good its content is.

## Add a skill

1. Create `.ai/skills/<name>/SKILL.md`:

   ```markdown
   ---
   name: my-skill
   description: What it does, in one sentence. Use when <situations, and words the user is likely to say>.
   ---

   # My Skill

   ## Procedure
   ## Output format
   ## Common pitfalls
   ## Example
   ```

2. Add a row to the table in the main README.
3. Run `python3 scripts/validate.py`.
4. Install it into a real repo and try it: does the agent pick it without being told, and is the result better than without the skill?

## What belongs in a skill

- **Keep** what the model would not do by itself: your conventions, your output format, exact commands, traps, and when to stop and ask.
- **Leave out** general advice such as "check for null values". It costs context in every use and changes nothing.
- **Make the agent act.** "Run the tests and report the result", not "suggest a test command".
- **Require approval** before anything that is hard to undo: pushing, deploying, deleting, changing production.
- **Verify facts** such as versions, lock behaviour, and CVEs in the official documentation, and link to it when they change often.
- Aim for under 150 lines. Move long reference material to `references/`.

## Rules checked by `scripts/validate.py`

- `name` matches the folder, in kebab-case, at most 64 characters.
- `description` is at most 1024 characters and contains "Use when" or "Use before".
- Frontmatter has only fields from the specification.
- Code fences are closed. If a block contains another fence, the outer one needs more backticks.
- Relative links point to existing files.
- The main README lists every skill.
- JSON files under `packages/` are valid.
