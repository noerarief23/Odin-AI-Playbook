# odin-ai-playbook

Reusable AI instructions and skills to install into your repositories:

- GitHub Copilot repository instructions (`.github/`)
- AWS Kiro steering and MCP settings (`.kiro/`)
- A library of [Agent Skills](https://agentskills.io) for GitHub Copilot, Claude Code, and Kiro
- Custom agents for the same three tools

## Install into a target repository

Run the installer from the root of the target repo.

macOS / Linux:

```bash
bash /path/to/odin-ai-playbook/scripts/install.sh --package all
```

Windows (PowerShell):

```powershell
powershell -ExecutionPolicy Bypass -File C:\path\to\odin-ai-playbook\scripts\install.ps1 -Package all
```

Then fill in `.kiro/steering/project.md`. It is a template, and Kiro reads it in every session.

### What gets installed

| Path | Read by | On update |
|---|---|---|
| `.github/copilot-instructions.md` | GitHub Copilot | Overwritten with `--force` |
| `.kiro/steering/architecture.md`, `coding.md` | Kiro | Overwritten with `--force` |
| `.kiro/steering/project.md` | Kiro | Never overwritten; yours to edit |
| `.kiro/settings/mcp.json` | Kiro | Never overwritten; yours to edit |
| `.claude/skills/` | GitHub Copilot, Claude Code | Overwritten with `--force` |
| `.kiro/skills/` | Kiro | Overwritten with `--force` |
| `.claude/agents/` | Claude Code | Overwritten with `--force` |
| `.github/agents/` | GitHub Copilot | Overwritten with `--force` |
| `.kiro/agents/` | Kiro | Overwritten with `--force` |

The MCP servers need `npx` (Node.js) and `uvx` ([uv](https://docs.astral.sh/uv/)) on your machine.

### Update an existing installation

Existing files are skipped by default. To take the latest version, commit your work, run the installer again with `--force` (`-Force` on Windows), and review the result with `git diff`.

If you installed an earlier version of this playbook:

- **Fix `.kiro/settings/mcp.json` by hand.** The old `filesystem` entry runs `uvx mcp-server-filesystem@0.6.2`, a package that does not exist on PyPI. Replace it with the entry in [`packages/all/.kiro/settings/mcp.json`](packages/all/.kiro/settings/mcp.json).
- **Delete `.ai/skills/`** from the target repo. Agents do not scan that folder; skills now go to `.claude/skills/` and `.kiro/skills/`.

## Skills

| Skill | What it does |
|---|---|
| [`code-review`](.ai/skills/code-review/SKILL.md) | Review PRs and diffs for correctness, security, tests, and maintainability |
| [`debugging`](.ai/skills/debugging/SKILL.md) | Find the root cause of a bug and apply a minimal, verified fix |
| [`testing`](.ai/skills/testing/SKILL.md) | Design and write unit, integration, and E2E tests |
| [`refactoring`](.ai/skills/refactoring/SKILL.md) | Improve code structure without changing behaviour |
| [`cicd-troubleshooting`](.ai/skills/cicd-troubleshooting/SKILL.md) | Diagnose and fix failing CI/CD pipelines |
| [`security-review`](.ai/skills/security-review/SKILL.md) | OWASP-aligned security audit of code and config |
| [`api-design`](.ai/skills/api-design/SKILL.md) | Design or review REST, GraphQL, and gRPC APIs |
| [`incident-response`](.ai/skills/incident-response/SKILL.md) | Triage, contain, and document production incidents |
| [`terraform-iac-review`](.ai/skills/terraform-iac-review/SKILL.md) | Review Terraform code and plans for safety and security |
| [`docker-container-hardening`](.ai/skills/docker-container-hardening/SKILL.md) | Audit and harden Dockerfiles and container runtime config |
| [`dotnet-upgrade`](.ai/skills/dotnet-upgrade/SKILL.md) | Upgrade a .NET solution to .NET 10 |
| [`architecture-review`](.ai/skills/architecture-review/SKILL.md) | Review an architecture for scalability, resilience, and readiness |
| [`performance-profiling`](.ai/skills/performance-profiling/SKILL.md) | Find and fix bottlenecks using measurements |
| [`observability-review`](.ai/skills/observability-review/SKILL.md) | Review logging, metrics, tracing, and alerting |
| [`dependency-supply-chain-audit`](.ai/skills/dependency-supply-chain-audit/SKILL.md) | Audit dependencies for CVEs, pinning, licences, and supply-chain risk |
| [`release-versioning-changelog`](.ai/skills/release-versioning-changelog/SKILL.md) | Choose a version, write the changelog, and tag a release |
| [`documentation-adr-writer`](.ai/skills/documentation-adr-writer/SKILL.md) | Write READMEs, runbooks, and ADRs that match the code |
| [`repo-onboarding-discovery`](.ai/skills/repo-onboarding-discovery/SKILL.md) | Map an unfamiliar repository |
| [`data-sql-migration-review`](.ai/skills/data-sql-migration-review/SKILL.md) | Review queries, migrations, locking, and rollback plans |

Agents choose a skill from its `description`, so no extra wiring is needed. You can also name one: "Use the `security-review` skill on `src/auth/`."

See [`.ai/skills/README.md`](.ai/skills/README.md) to write or change a skill.

## Agents

A skill is a procedure any session can follow. An agent is a separate role with its own instructions that you start on purpose.

| Agent | What it does |
|---|---|
| [`bolt`](.ai/agents/bolt.md) | Finds and implements one small, measurable performance improvement, then opens a PR |
| [`palette`](.ai/agents/palette.md) | Finds and implements one small usability or accessibility improvement, then opens a PR |
| [`sentinel`](.ai/agents/sentinel.md) | Finds and fixes one small security issue, or adds one enhancement, then opens a PR |

Start it by name, for example "Use the bolt agent on this repo", or pick it in the agent list in Copilot or Kiro. Each agent keeps its learnings in `.jules/<agent>.md` in the target repo.

To add an agent, create `.ai/agents/<name>.md` with `name` and `description` in the frontmatter, and add a row to the table above.

## Development

`.ai/skills/` and `.ai/agents/` are the only places to edit skills and agents; the installer makes the copies. Check your changes with:

```bash
python3 scripts/validate.py
bash scripts/test-install.sh
```

To add a profile (backend, frontend, infra), create another folder under `packages/`.
