---
name: documentation-adr-writer
description: Write, update, or review READMEs, runbooks, and Architecture Decision Records (ADRs) so they match the codebase. Use when asked to document something, record a technical decision, write a README or runbook, or fix outdated docs.
---

# Documentation & ADR Writer

## Procedure

### ADR
1. Find the existing ADR folder (`docs/adr/`, `adr/`, or similar). Copy its format and use the next number.
2. Get the real reasons from the user, the issue, or the PR. Never invent a rationale, benchmark, or rejected alternative. Mark gaps as `TBD`.
3. Write the ADR with the template below.
4. Do not rewrite an accepted ADR. Write a new one and set the old one's status to `Superseded by ADR-<n>`.

### README, runbook, or guide
1. Decide who the reader is and what they need to do.
2. Take commands, paths, variables, and versions from the code, not from the old docs.
3. Run every command you document. List the ones you could not run.
4. Link to the authoritative source (OpenAPI spec, config file) instead of copying it.

## Output format

ADR:

```markdown
# ADR-<number>: <Title>

**Date**: <YYYY-MM-DD>
**Status**: Proposed | Accepted | Deprecated | Superseded by ADR-<n>
**Deciders**: <people or team>

## Context
<Problem and constraints; why a decision is needed now>

## Options considered
### <Option>
<Pros and cons>

## Decision
We will <chosen approach>, because <main reason>.

## Consequences
**Positive**: <outcomes>
**Negative**: <trade-offs accepted>
```

README sections, in order: one-sentence description, requirements, installation, usage, configuration (table of variables), development, licence. Leave out any that do not apply.

Runbook: symptom, how to confirm it, steps to fix, how to verify, who to escalate to.

## Example

**Input**: "Record that we chose Kafka over RabbitMQ because the audit service has to replay events."

**Output** (excerpt):
```markdown
# ADR-0007: Use Kafka for domain events

**Status**: Proposed

## Context
The audit service must be able to replay past domain events.

## Decision
We will use Kafka, because replay from a retained log is a hard requirement and RabbitMQ's classic queues delete messages once they are consumed.

## Consequences
**Negative**: more to operate than RabbitMQ. Hosting (managed or self-run): TBD.
```
