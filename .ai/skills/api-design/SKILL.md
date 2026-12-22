---
name: api-design
description: Design or review a REST, GraphQL, or gRPC API for consistency, security, and evolvability. Use when adding or changing endpoints, reviewing an OpenAPI spec, GraphQL schema, or Protobuf file, or planning API versioning, pagination, or error formats.
---

# API Design

Match the project's existing APIs first. The defaults below apply only where the project has no convention.

## Procedure

1. Read the existing endpoints or specs and note their naming, error, pagination, auth, and versioning conventions.
2. List the resources and the operations callers need.
3. Design or review against the defaults below.
4. Mark every change to a published API as compatible or breaking. Removing or renaming a field, tightening validation, and adding a required input are all breaking.
5. Check authorisation per object, not just per endpoint: can caller A read caller B's resource by changing the ID?

## Defaults (REST)

| Topic | Default |
|---|---|
| Paths | Plural nouns, `kebab-case`, at most two levels of nesting |
| JSON fields | `camelCase` |
| Update | `PATCH` for partial, `PUT` for full replacement |
| Collections | `{ "data": [...], "pagination": { "nextCursor": "..." } }` |
| Pagination | Cursor-based, with a server-enforced maximum `limit` |
| Errors | `{ "error": { "code": "NOT_FOUND", "message": "...", "requestId": "..." } }` with a matching 4xx/5xx status |
| Identifiers | Opaque strings or UUIDs, not auto-increment integers |
| Versioning | URL prefix (`/v1/`) |
| Retried writes | `Idempotency-Key` header on `POST` calls that must not run twice, such as payments |

## Output format

New API: an OpenAPI 3.1 document (or GraphQL schema / `.proto`), followed by the decisions that departed from the defaults and why.

Review:

```
## Summary
<What the API does and its overall quality>

## Breaking / Critical
- **[Endpoint]** <Issue>. **Recommendation**: <fix>.

## Security
- **[Endpoint]** <Issue>. **Recommendation**: <fix>.

## Consistency / Usability
- **[Endpoint]** <Issue>. **Recommendation**: <fix>.
```

## Example

**Input**: some endpoints return `{ "message": "not found" }`, others return `200` with `{ "error": "404" }`.

**Output**:
```
## Breaking / Critical
- **GET /v1/orders/{id}** Returns `200 OK` for a missing order, so clients and monitoring treat it as success.
  **Recommendation**: return `404` with the standard error envelope. This is breaking for clients that parse the body; announce it or ship it in `/v2`.
```
