---
name: repo-onboarding-discovery
description: Map an unfamiliar repository, including its entry points, main modules, configuration, how to run it, and where changes are risky. Use when new to a codebase, asked how a project works or is structured, or writing an onboarding guide.
---

# Repo Onboarding & Discovery

Report what the code shows, not what the README claims. Say so where they disagree.

## Procedure

1. Read `README.md`, `CONTRIBUTING.md`, `AGENTS.md`, `CLAUDE.md`, and `CODEOWNERS`. In a monorepo, read the per-package ones too.
2. Read the manifests, `docker-compose.yml`, and CI workflows. CI holds the build and test commands that actually work.
3. Find the entry points: servers, CLIs, workers, scheduled jobs, function handlers.
4. Trace one important request from entry point to database, noting files and functions.
5. List the environment variables the code reads, and compare them with `.env.example`.
6. Find the risky areas: files that change most often (`git log --since='1 year ago' --format= --name-only | sort | uniq -c | sort -rn | head -20`), large files without tests, and global state.
7. Install, run, and test the project. Note every step the docs left out.

## Output format

````
## Overview
<Purpose, languages, frameworks, owner>

## Directory map
```
<Top two levels, annotated>
```

## Entry points
- `<file:line>`: <what starts here>

## Critical path: <scenario>
1. `<file>` → `<function>`: <what it does>

## Configuration
| Variable | Required | Purpose |
|---|---|---|

## Run, test, deploy
<Commands, each marked verified or not run>

## How to make common changes
<Endpoint, migration, and so on, each pointing to an existing example in the repo>

## Risks and surprises
- <Area>: <note>
````

## Common pitfalls
- Do not list every file. Cover what a newcomer needs for a first change.
- Never print values from a real `.env` file. List names only.
- Before running setup scripts or migrations, check which database and services they point to.
