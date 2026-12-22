---
name: performance-profiling
description: Find and fix CPU, memory, latency, or throughput bottlenecks using measurements. Use when something is slow, uses too much CPU or memory, leaks memory, or got slower after a change, or when asked to profile or optimise code.
---

# Performance Profiling

No optimisation without a measurement before and after.

## Procedure

1. Define the metric and target, for example "p99 of `GET /orders` under 300 ms".
2. Reproduce the problem with realistic data volume and concurrency. Record the baseline, and repeat the run to see how much the numbers vary.
3. Find out where the time goes before choosing a profiler: CPU, database, network, locks, or garbage collection. High latency with low CPU means waiting, and a CPU profile will not show it.
4. Collect data:

   | Stack | CPU | Memory |
   |---|---|---|
   | Node.js | `node --cpu-prof` | `node --heapsnapshot-signal=SIGUSR2` |
   | Python | `py-spy record` | `memray run` |
   | Go | `pprof` CPU profile | `pprof` heap profile |
   | .NET | `dotnet-trace collect` | `dotnet-gcdump collect` |
   | JVM | `async-profiler` | `jcmd <pid> GC.heap_dump <file>` |
   | Database | `EXPLAIN (ANALYZE, BUFFERS)`, `pg_stat_statements` | — |

5. Pick the largest contributor and explain why it is expensive.
6. Make one change, repeat the same measurement, and keep the change only if the gain is larger than the variation between runs.
7. Run the tests, and check that the bottleneck did not just move somewhere else.

## Output format

```
## Target and baseline
<Metric, target, baseline, how it was measured>

## Bottleneck
| Function / query | Share | Evidence |
|---|---|---|

## Root cause
<Why it is expensive>

## Change and result
| Change | Before | After |
|---|---|---|

## Risks
<Correctness or secondary effects, or "none found">
```

Label a result that has not been measured as an estimate.

## Common pitfalls
- A memory leak needs at least two snapshots under steady load. Compare what grew.
- Caching adds invalidation bugs. Fix the query or the algorithm first.
- Heap dumps pause the process and can contain secrets and personal data. Ask before taking one in production.

## Example

**Input**: `GET /orders` has a p99 of 2.1 s, and the trace shows 150 separate `SELECT ... FROM products WHERE id = $1` queries.

**Output**:
```
## Bottleneck
| Function / query | Share | Evidence |
|---|---|---|
| `ProductRepository.findById` | 87% of request time | 150 sequential calls in the trace |

## Root cause
N+1 query: `OrderService` loads each line item's product separately.

## Change and result
| Change | Before | After |
|---|---|---|
| One query with `WHERE id = ANY($1)` | p99 2.1 s | Not measured yet; estimated under 300 ms |
```
