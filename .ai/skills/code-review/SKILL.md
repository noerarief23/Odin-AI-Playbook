---
name: code-review
description: Review a pull request, branch, or diff for correctness, security, test coverage, and maintainability, with prioritised findings and patches. Use when asked to review a PR or diff, check changes before merge, or give feedback on code.
---

# Code Review

## Procedure

1. Read the diff, the PR description, and any linked issue. Summarise what changed and why.
2. Read the surrounding code, not just the changed lines. Check the callers of every changed function.
3. Look for, in this order:
   - **Correctness**: logic, boundaries, null handling, error paths, concurrency.
   - **Security**: injection, missing authorisation, secrets, SSRF, path traversal. For a deep audit use `security-review`.
   - **Tests**: is the new behaviour covered, including its error path? Would the test fail without the change?
   - **Performance**: N+1 queries, unbounded result sets.
   - **Maintainability**: duplication, unclear names, departures from the repo's conventions.
4. Try to disprove each finding before reporting it. Drop it if you cannot name an input or state that triggers it.
5. Assign severity: `must-fix` (bug, vulnerability, or data loss), `should-fix`, `nice-to-have`.
6. Include a patch for each `must-fix` whose fix is 20 lines or fewer.

## Output format

````
## Summary
<2–4 sentences>

## Must-fix
- [ ] **[File:line]** <Problem and what triggers it>. <Fix>

## Should-fix
- [ ] **[File:line]** <Finding>

## Nice-to-have
- [ ] **[File:line]** <Suggestion>

## Suggested patches
```diff
<patch>
```
````

Omit empty sections. If there are no findings, say so plainly.

## Common pitfalls
- Style is never `must-fix`. Leave it out if a formatter or linter covers it.
- If the diff is too large to review fully, say which files you did not review.
- Do not propose rewriting whole files.

## Example

**Input**:
```diff
+const data = await fetch(url).then(r => r.json());
```

**Output**:
```
## Must-fix
- [ ] **api.ts:12** HTTP errors are treated as success: `fetch` only rejects on network failure, so a 500 with a JSON body is returned as `data`.
  Check `response.ok` and throw before calling `.json()`.
```
