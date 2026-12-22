---
name: release-versioning-changelog
description: Prepare a release by choosing the next SemVer version, writing the changelog and release notes, and tagging. Use when asked to cut a release, bump the version, write a changelog or release notes, or create a release tag.
---

# Release Versioning & Changelog

Pushing a tag usually triggers a publish that cannot be undone. Prepare everything locally, show it, and ask before pushing.

## Procedure

1. Check for release tooling first (`semantic-release`, `release-please`, `changesets`, GoReleaser). If there is any, use it instead of the steps below.
2. Find the last release and the changes since: `git describe --tags --abbrev=0`, then `git log <last-tag>..HEAD --oneline`.
3. Choose the bump:

   | Change | Bump |
   |---|---|
   | `!` after the type, or a `BREAKING CHANGE:` footer | major |
   | `feat` | minor |
   | `fix`, `perf` | patch |
   | Only `docs`, `chore`, `ci`, `test` | usually no release |

   Commit messages can be wrong: check the diff for breaking changes nobody labelled. Below 1.0.0, follow what the project has done before.
4. Update every file that holds the version (`package.json` and its lockfile, `pyproject.toml`, `*.csproj`, `Chart.yaml`).
5. Add the new section at the top of `CHANGELOG.md`, following the file's existing format. Write what changed for users. Leave out merge commits and internal chores.
6. Commit, and create an annotated tag in the format of the existing tags.
7. After approval, push the commit the way the project does it (often through a PR), then push **only the new tag**.
8. Confirm that the release pipeline passed and the artefact is available.

## Output format

````
## Next version
`<current>` → `<next>` (<major / minor / patch>: <reason>)

## Changelog entry
## [<next>] - <YYYY-MM-DD>
### Breaking changes
### Added
### Fixed

## Release notes
<3–5 sentences for users, with upgrade steps if there are breaking changes>

## Commands, waiting for approval
```bash
git push origin v<next>
```
````

## Common pitfalls
- Do not use `git push --tags`: it pushes every local tag, including old or experimental ones.
- Tag the commit that is on the release branch. A squash merge creates a new commit, so tag after merging.
- Never move or reuse a published tag. Release a new patch version instead.
- Use lowercase pre-release names with a number (`1.0.0-rc.1`). `1.0.0-RC` is valid SemVer, but `RC` sorts before `alpha` because comparison follows ASCII order.

## Example

**Input**: current version `1.3.0`; commits `feat: add dark mode toggle`, `fix: prevent crash on empty search results`, `chore: update ESLint`.

**Output**:
```
## Next version
`1.3.0` → `1.4.0` (minor: one new feature, no breaking changes)

## Changelog entry
## [1.4.0] - 2026-01-15
### Added
- Dark mode toggle.
### Fixed
- Crash when a search returned no results.
```
