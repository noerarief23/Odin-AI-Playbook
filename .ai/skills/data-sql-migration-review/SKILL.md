---
name: data-sql-migration-review
description: Review SQL queries, schema changes, backfills, and rollback plans for correctness, locking, performance, and reversibility. Use when a change adds or edits a database migration, ALTER TABLE, index, bulk UPDATE or DELETE, or a slow or complex query.
---

# Data & SQL Migration Review

Lock behaviour below is for PostgreSQL. For other engines, check the documentation for the exact version before stating what a statement locks.

## Procedure

1. Establish the engine and version, the table sizes, and whether the migration tool wraps each file in a transaction. Severity depends on all three.
2. Check correctness: `WHERE` clauses, join types that drop rows, implicit casts, and `NOT NULL` columns added to non-empty tables without a default.
3. Check locking against the table below.
4. Check the deploy order. Old and new application code both run during a deploy, so use expand → migrate → contract: add the new column, write to both, backfill, switch reads, and drop the old column in a later release.
5. Check backfills: batched, committed per batch, safe to re-run, row counts checked before and after.
6. Check rollback: is there a down migration, and does it bring the data back or only the schema?
7. For slow queries, ask for `EXPLAIN (ANALYZE, BUFFERS)` instead of guessing which index is missing. `ANALYZE` executes the statement, so wrap writes in a transaction and roll back.

## PostgreSQL locking

| Operation | Effect | Safer alternative |
|---|---|---|
| `CREATE INDEX` | `SHARE` lock: blocks writes, allows reads | `CREATE INDEX CONCURRENTLY`, outside a transaction. If it fails, drop the `INVALID` index it leaves behind |
| `ADD COLUMN` with a constant default | Metadata only on 11+; rewrites the table before 11 | — |
| `ADD COLUMN` with a volatile default, e.g. `gen_random_uuid()` | Rewrites the table under `ACCESS EXCLUSIVE` on every version | Add the column as nullable, set the default, then backfill in batches |
| `SET NOT NULL` | Scans the table under `ACCESS EXCLUSIVE` | Add `CHECK (col IS NOT NULL) NOT VALID`, then `VALIDATE CONSTRAINT`, then `SET NOT NULL`, which skips the scan on 12+ |
| `ADD FOREIGN KEY` | Blocks writes on both tables while checking rows | Add it `NOT VALID`, then `VALIDATE CONSTRAINT` separately |
| `ALTER COLUMN TYPE` | Usually a full rewrite under `ACCESS EXCLUSIVE`. Widening `varchar(n)` or changing it to `text` does not rewrite | New column, backfill, then swap |

Set `lock_timeout` (for example `SET lock_timeout = '5s'`) before any DDL. A statement that only waits for `ACCESS EXCLUSIVE` already blocks every query queued behind it.

Severity: `critical` for data loss or an outage, `high` for blocked traffic or a major slowdown, then `medium` and `low`.

## Output format

````
## Migration summary
- **Operation**: DDL / DML / backfill
- **Tables and size**: <table (rows)>
- **Engine**: <engine + version>

## Findings
### Critical / High / Medium / Low
- **[File:line]** <Issue and its effect>. **Fix**: <change>.

## Rollback
- **Schema reversible**: yes / no
- **Data recoverable**: yes / no, and how

## Recommended execution plan
```sql
<steps in order>
```
````

## Common pitfalls
- A loop inside a single transaction is not batching: row locks are held, and dead rows are kept, until the final commit.
- PostgreSQL has no `DELETE ... LIMIT`. Select a batch of keys in a subquery.
- Test on production-sized data. A migration that is instant on a dev database proves nothing about locking.

## Example

**Input**: `UPDATE orders SET status = 'legacy' WHERE created_at < '2022-01-01';` on 50 million rows.

**Output**:
````
### Critical
- **backfill.sql:1** One `UPDATE` holds locks on every matching row until it finishes, bloats the table, and loses all progress if it fails.
  **Fix**: commit after each batch:
```sql
DO $$
DECLARE
  updated bigint;
BEGIN
  LOOP
    UPDATE orders SET status = 'legacy'
    WHERE id IN (
      SELECT id FROM orders
      WHERE created_at < '2022-01-01' AND status IS DISTINCT FROM 'legacy'
      LIMIT 10000
    );
    GET DIAGNOSTICS updated = ROW_COUNT;
    EXIT WHEN updated = 0;
    COMMIT;  -- releases this batch's locks
    PERFORM pg_sleep(0.1);
  END LOOP;
END $$;
```
  `COMMIT` inside `DO` needs PostgreSQL 11+ and fails inside an outer transaction, so turn off the migration tool's transaction wrapper for this file.
````
