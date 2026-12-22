---
name: testing
description: Design and write unit, integration, or end-to-end tests, or find gaps in an existing test suite. Use when asked to write or improve tests, raise coverage, add a regression test, or set up testing for a project.
---

# Testing

## Procedure

1. Read two or three existing test files, and follow their framework, naming, location, and helpers.
2. List the behaviours to test: the normal case, each error path, boundaries (empty, zero, null, maximum, duplicate), and concurrency or time where relevant.
3. Choose the lowest level that can catch the bug. Logic belongs in unit tests; queries, serialisation, and wiring belong in integration tests against a real database or container. Keep E2E for a few critical journeys.
4. Write the tests as Arrange / Act / Assert, with one behaviour per test.
5. Run them. Then break the code on purpose, or revert the fix, and confirm that the right test fails.
6. If a test exposes a real bug, report it. Do not change the assertion to match the wrong behaviour.

## Output format

````
## Test plan
- <Behaviour>: <level>

## Tests
```<language>
<test code>
```

## Result
<Command run, pass / fail counts, and measured coverage if the project tracks it>

## Not covered
- <Behaviour, and why>
````

## Common pitfalls
- Mock at the edge (HTTP, clock, email). Mocking your own modules tests the mocks.
- Never estimate coverage. Measure it, or leave it out.
- Inject the clock and random seed. Do not use `sleep` to wait for async work.
- Tests must pass in any order and never touch production data.

## Example

**Input**: `def divide(a: float, b: float) -> float` in `math_utils.py`

**Output**:
```python
import pytest
from math_utils import divide

def test_divide_returns_quotient():
    assert divide(10, 4) == 2.5

def test_divide_keeps_sign():
    assert divide(-6, 2) == -3.0

def test_divide_by_zero_raises():
    with pytest.raises(ZeroDivisionError):
        divide(1, 0)
```
