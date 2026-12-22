---
name: debugging
description: Diagnose the root cause of a bug, crash, failing test, or wrong output and apply a minimal, verified fix. Use when the user reports an error, shares a stack trace, or says something is broken, flaky, or behaving unexpectedly.
---

# Debugging

Do not change code to fix the bug until you can explain the failure.

## Procedure

1. **Reproduce it.** Find the shortest command that shows the failure. If you cannot reproduce it, say so and collect more evidence instead of guessing.
2. **Locate it.** Read the whole stack trace and the code it points to. For regressions, check `git log` on those files, or use `git bisect`.
3. **List 2–5 hypotheses** in order of likelihood, each with an observation that would rule it out.
4. **Test them one at a time** with logs, a debugger, or a small script. Change one thing per test.
5. **State the root cause** in one sentence that explains every symptom. If something is left unexplained, keep looking.
6. **Write a failing regression test**, apply the smallest fix, and watch the test pass.
7. **Search for the same mistake elsewhere** and report what you find. Remove your temporary logging.

## Output format

````
## Symptom
<What happens, and how to reproduce it>

## Root cause
<One sentence, with file:line>

## Fix
```diff
<Minimal change>
```

## Verification
<Command run and its result>

## Regression test
<Test name and location>
````

## Common pitfalls
- A `try/catch` or null check at the crash site often hides the cause. Ask why the value was wrong in the first place.
- Suspect your use of a library before the library itself.
- For intermittent failures, look first at concurrency, time and time zones, test order, and shared state.

## Example

**Input**: `fatal error: concurrent map writes` (Go)

**Output**:
````
## Symptom
The service crashes under parallel requests. Reproduced with `go test -race ./cache`.

## Root cause
`cache.go:18` writes to a plain `map` from several goroutines without synchronisation.

## Fix
Guard `items` with a `sync.RWMutex` in `Get` and `Set`.

## Verification
`go test -race -count=20 ./cache` passes. It failed before the fix.

## Regression test
`TestCacheConcurrentAccess` in `cache_test.go`
````
