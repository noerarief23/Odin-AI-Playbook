# GitHub Copilot Repository Instructions

## General Principles

- Make **incremental edits** only; never produce duplicate backup files (`*_backup`, `*_fixed`, `*_old`, etc.).
- **Never commit secrets**, credentials, API keys, tokens, or environment-specific values — use environment variables or secret managers.
- Follow the **existing conventions** already in this repository (naming, formatting, folder layout).
- Prefer editing the existing file over creating a new one when the purpose is the same.

## Multi-Stack Guidance

### Node / TypeScript
- Use `strict` TypeScript config; avoid `any` unless unavoidable.
- Prefer `async/await` over raw Promises or callbacks.
- Use named exports; avoid default exports except for framework entry points.
- Test with Jest or Vitest; keep unit tests co-located (`*.test.ts`).

### Python
- Target Python 3.10+ unless the project specifies otherwise.
- Use type hints on all public functions and classes.
- Format with `black` and lint with `ruff`; follow PEP 8.
- Tests live in `tests/` and use `pytest`.

### Go
- Follow `gofmt` style; use `golangci-lint` for static analysis.
- Return explicit errors; do not `panic` in library code.
- Keep packages small and focused; avoid circular imports.
- Tests are in the same package with `_test.go` suffix.

### .NET (C#)
- Use nullable reference types and latest language features for the target framework.
- Follow Microsoft's naming conventions (PascalCase for types/members, camelCase for locals).
- Use `xunit` for tests; place them in a `*.Tests` project.
- Prefer dependency injection; avoid static state.

## Skills

Procedures for common tasks (code review, debugging, migrations, releases, and more) are in `.claude/skills/`. When a skill matches the task, follow it, including its output format.

## Output Expectations

After a code change, report:

1. **What changed and why** — a short summary, with the files involved.
2. **How it was verified** — the commands you ran and their results. Say so if something was not run.
3. **What is left** — follow-up work, risks, or decisions for the user.
