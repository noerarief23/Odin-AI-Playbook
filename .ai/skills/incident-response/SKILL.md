---
name: incident-response
description: Triage, contain, and investigate a production incident, then draft status updates and a post-mortem. Use when production is down or degraded, an alert fires, users report an outage, or when writing a post-mortem.
---

# Incident Response

Contain first, explain later. Ask for approval before running anything that changes production (rollback, restart, scaling, flag change), unless the user has already told you to act.

## Procedure

1. **Record** the start time in UTC, the symptom, and who is leading.
2. **Classify**:
   - *SEV-1*: full outage, data loss, or a security breach.
   - *SEV-2*: a major feature is broken, or many users are affected.
   - *SEV-3*: degraded, or a minor feature is broken.
3. **Contain** with the fastest reversible option: roll back the last deploy, turn off the feature flag, shift traffic, or rate-limit. Before a rollback, check whether a database migration shipped with the release, because the old code may not work with the new schema.
4. **Confirm** recovery from metrics, not from the command succeeding.
5. **Preserve evidence** before restarting anything: logs, a heap or thread dump, and the database's active queries.
6. **Investigate.** Line up the start time with deploys, config changes, traffic, cron jobs, expired certificates, and dependency status pages.
7. **Resolve** through the normal pipeline. Keep watching for at least one full traffic cycle of the affected feature.
8. **Draft the post-mortem** within 48 hours.

## Output format

Status update:

```
**[HH:MM UTC] SEV-<n>: <title>**
Status: Investigating / Mitigated / Resolved
Impact: <who is affected and how>
Now: <current action>
Next update: <HH:MM UTC>
```

Post-mortem:

```
# Post-mortem: <Title>
**Date**: <YYYY-MM-DD> | **Severity**: SEV-<n> | **Duration**: <h m>

## Summary
<What happened, who was affected, how it was resolved>

## Impact
<Users, duration, data loss>

## Timeline (UTC)
| Time | Event |
|---|---|

## Root cause
<Technical cause, and why it was not caught earlier>

## Contributing factors
- <Factor>

## Action items
| Action | Type (prevent / detect / mitigate) | Owner | Due |
|---|---|---|---|
```

## Common pitfalls
- Write about systems and conditions, not about who made the mistake.
- Never fill timeline gaps with guesses. Mark them `unknown`.
- An action item without an owner and a due date will not get done.

## Example

```
**[14:32 UTC] SEV-2: Checkout timing out**
Status: Investigating
Impact: about 30% of checkouts fail; browsing is unaffected
Now: database connection pool is exhausted; capturing active queries before restarting the pods
Next update: 14:45 UTC
```
