---
name: security-review
description: Audit code and configuration for security vulnerabilities, following the OWASP Top 10, with prioritised findings and fixes. Use when a change touches authentication, authorisation, user input, file uploads, payments, or secrets, or when asked for a security audit.
---

# Security Review

## Procedure

1. Map the entry points: HTTP routes, webhooks, queue consumers, file uploads, CLI arguments, admin pages.
2. For each one, follow untrusted input to where it is used.
3. Check, roughly in order of how often it goes wrong:
   - **Authorisation**: can a user read or change another user's or tenant's records by changing an ID? Is the check on the server?
   - **Authentication**: token signature, algorithm, expiry, and audience are verified. Sessions end on logout and password change.
   - **Injection**: SQL, shell, template, path traversal, XSS, and SSRF, including cloud metadata addresses.
   - **Mass assignment**: can a request set fields such as `role` or `isAdmin`?
   - **Secrets**: in code, config, logs, client bundles, or git history.
   - **Webhooks**: signature verified, and replays rejected.
   - **Abuse**: rate limits on login, password reset, and expensive endpoints.
   - **Data exposure**: stack traces and unneeded fields in responses.
4. Confirm each finding by tracing the full path from input to impact. Check that middleware or the framework does not already handle it.
5. Scan dependencies with `dependency-supply-chain-audit`.

Severity follows exploitability and impact: `critical` is exploitable remotely with serious impact and little or no access, `high` needs an account or specific conditions, then `medium` and `low`.

## Output format

```
## Attack surface
- <Entry point>: <who can reach it>

## Findings
### Critical / High / Medium / Low
- **[File:line]** <Vulnerability>. **Attack**: <request or steps and result>. **Fix**: <change>.

## Not reviewed
- <Area, and why>
```

## Common pitfalls
- A committed secret is compromised even in a private repo. Recommend rotation first, removal second. Never repeat the value in the report.
- Do not test against production or third-party systems without explicit permission.
- "No findings" means none found in the reviewed scope, not that the code is secure.

## Example

**Input**:
```typescript
router.get('/invoices/:id', requireAuth, async (req, res) => {
  res.json(await db.invoices.findById(req.params.id));
});
```

**Output**:
```
### High
- **routes/invoices.ts:1** Missing object-level authorisation. **Attack**: any logged-in user requests `/invoices/<other id>` and reads another customer's invoice.
  **Fix**: filter by owner, `findOne({ id: req.params.id, customerId: req.user.customerId })`, and return `404` when nothing matches.
```
