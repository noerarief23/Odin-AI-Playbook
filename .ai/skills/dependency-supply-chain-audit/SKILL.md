---
name: dependency-supply-chain-audit
description: Audit project dependencies for known vulnerabilities, unpinned versions, licence risks, and supply-chain threats, and generate an SBOM. Use before a release, when adding a new package, after a CVE or compromised-package report, or when asked about npm audit, pip-audit, or licences.
---

# Dependency & Supply Chain Audit

## Procedure

1. Find the manifests and lockfiles. A missing or uncommitted lockfile is a finding in itself.
2. Read the **resolved** version from the lockfile. `^4.17.0` in a manifest does not tell you what is installed.
3. Run the scanner for the ecosystem:

   | Ecosystem | Command |
   |---|---|
   | npm / Yarn 2+ / pnpm | `npm audit` / `yarn npm audit` / `pnpm audit` |
   | Python | `pip-audit` |
   | Go | `govulncheck ./...` |
   | .NET | `dotnet list package --vulnerable --include-transitive` |
   | Java (Maven) | `mvn org.owasp:dependency-check-maven:check` |
   | Ruby | `bundle audit check --update` |
   | Mixed, or container images | `trivy fs .` / `trivy image <image>` |

4. For each hit, check whether the vulnerable function is reachable and whether the package ships to production. Take the CVE description from the advisory, never from memory.
5. For new or unfamiliar packages, confirm the exact name exists in the right registry and links to the expected source repository. A referenced name that nobody has registered is a serious finding, because anyone can claim it.
6. Check licences against how the product is distributed. Copyleft obligations differ between SaaS (AGPL matters most), shipped binaries (GPL), and dynamic linking (LGPL). Flag these for a human decision; do not give a legal verdict.
7. Check CI and Docker: actions pinned to a full commit SHA, base images pinned to a digest, and no `curl | bash` from unpinned URLs.
8. If asked for an SBOM: `syft . -o spdx-json=sbom.spdx.json`.

Severity: `critical` if exploited in the wild or reachable from untrusted input, `high` for a high CVSS score in production code, then `medium` and `low` (including dev-only packages).

## Output format

```
## Inventory
- **Lockfile**: present / missing
- **Scanners run**: <tool and version, or why not run>

## Findings
### Critical / High / Medium / Low
- **[package@resolved-version]** <CVE and effect>. Reachable: yes / no / unknown. **Fix**: upgrade to `<version>`.

## Licence questions
| Package | Licence | Why it matters here |
|---|---|---|

## CI and image pinning
- **[File:line]** <Finding>
```

## Common pitfalls
- `npm audit fix --force` can install breaking major versions. Review each upgrade.
- For a vulnerable transitive package, upgrade the parent first. Use `overrides` or `resolutions` only as a temporary measure.

## Example

**Input**: `package-lock.json` resolves `lodash` to `4.17.20`.

**Output**:
```
### High
- **lodash@4.17.20** CVE-2021-23337: command injection through `_.template`. Reachable: no, `_.template` is not used in `src/`.
  **Fix**: upgrade to `4.17.21`.
```
