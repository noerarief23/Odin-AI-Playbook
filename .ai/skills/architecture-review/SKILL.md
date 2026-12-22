---
name: architecture-review
description: Review a system or service architecture for scalability, resilience, security, and operational readiness, with prioritised findings. Use when evaluating a design document, RFC, or system diagram, before building a new service, or when planning a migration or scale-up.
---

# Architecture Review

Stay at component and interface level. Leave code style to `code-review`.

## Procedure

1. State the system's purpose and its target numbers: availability, latency, throughput, data volume. If they are missing, list them as open questions, because most findings depend on them.
2. Map components and boundaries: services, datastores, queues, external dependencies, sync or async.
3. Trace the critical read path and write path end to end.
4. Check each boundary on those paths:
   - What happens when the other side is slow, down, or returns the same message twice?
   - Is there a timeout? Are retries bounded and safe to repeat?
   - Who authenticates and authorises the call, and what can a compromised component reach?
5. Check data: one owner per dataset, stated consistency (read-after-write, cross-service), and a backup that has been restored at least once.
6. Check operations: deploy and rollback path, alerts, and who responds.
7. For each major decision, record the alternative and the rationale, or note that the rationale is missing.

Severity: `critical` blocks launch, `high` must be fixed before general availability, `medium` should be scheduled, `low` is optional.

## Output format

```
## Summary
<What is being built, target numbers, overall assessment>

## Component map
- <Component>: <responsibility>

## Findings
### Critical / High / Medium / Low
- **[Component]** <Finding and its consequence>. **Recommendation**: <concrete action>.

## Trade-off log
| Decision | Chosen | Alternative | Rationale |
|---|---|---|---|

## Open questions
- <Question that must be answered before proceeding>
```

## Common pitfalls
- A read replica is not failover, and replication is not backup. A bad `DELETE` replicates too.
- Do not recommend extra infrastructure (queue, cache, new service) without naming the target it is needed to meet.
- Prefer incremental changes over a rewrite.

## Example

**Input**: `OrderService` calls `PaymentService` synchronously over HTTP with no timeout.

**Output**:
```
### High
- **OrderService → PaymentService** No timeout, so a slow PaymentService exhausts OrderService's workers and stalls every order.
  **Recommendation**: add a 2–5 s timeout and a circuit breaker. Retry only with an idempotency key, otherwise a timeout can charge the customer twice.
```
