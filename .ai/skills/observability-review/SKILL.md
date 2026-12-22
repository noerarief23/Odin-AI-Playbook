---
name: observability-review
description: Review a service's logging, metrics, tracing, dashboards, and alerts, and recommend what to add. Use when preparing a service for production, after an incident that was hard to diagnose, or when asked about SLOs, alert noise, or missing monitoring.
---

# Observability Review

Judge everything by two questions: would someone be told that users are affected, and could they find out why?

## Procedure

1. Inventory what exists: log library, metrics, tracing, dashboards, alert rules.
2. Take the 2–3 most important user journeys and imagine each one failing. Which alert fires, and which log or trace shows the cause? The gaps are your main findings.
3. Check each pillar:
   - **Logs**: structured, with trace or request IDs that cross service boundaries. No tokens, passwords, or personal data.
   - **Metrics**: rate, errors, and duration per endpoint, plus saturation of pools and queues. No unbounded labels such as `user_id`.
   - **Traces**: context passed through HTTP calls *and* queues, spans on database and outbound calls, sampling configured.
   - **Alerts**: based on user impact, routed to an owner, and linked to a runbook.
4. Check that availability and latency SLIs are defined and measured.

Severity: `critical` if a user-facing failure would go unnoticed or sensitive data is logged, `high` if diagnosis would be blind, then `medium` and `low`.

## Output format

```
## Inventory
- Logs / Metrics / Traces / Dashboards / Alerts: <what exists, or "none">

## Findings
### Critical / High / Medium / Low
- **[Pillar, service]** <Gap and what it would hide>. **Recommendation**: <action>.

## SLI coverage
| SLI | Target | Measured? | Alert? |
|---|---|---|---|

## Quick wins
- <Improvement that takes less than a day>
```

## Common pitfalls
- Do not recommend an alert nobody would act on.
- Static thresholds are fine for hard limits such as disk space or certificate expiry. For error rate and latency, prefer burn-rate alerts.

## Example

**Input**: PaymentService has a 99.9% availability SLO and no alert on 5xx responses.

**Output**:
````
### Critical
- **Alerts, PaymentService** A payment outage would go unnoticed until customers complain.
  **Recommendation**: page when the error budget burns 14.4 times too fast, over a long and a short window:
```yaml
- alert: PaymentErrorBudgetBurn
  expr: |
    (
      sum(rate(http_requests_total{service="payment",status=~"5.."}[1h]))
      / sum(rate(http_requests_total{service="payment"}[1h]))
    ) > (14.4 * 0.001)
    and
    (
      sum(rate(http_requests_total{service="payment",status=~"5.."}[5m]))
      / sum(rate(http_requests_total{service="payment"}[5m]))
    ) > (14.4 * 0.001)
  labels:
    severity: page
```
````
