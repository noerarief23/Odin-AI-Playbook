---
name: refactoring
description: Improve the structure of existing code (duplication, long functions, naming, coupling) without changing its behaviour. Use when asked to refactor, clean up, simplify, extract, rename, or reorganise code, or to prepare code for a new feature.
---

# Refactoring

## Procedure

1. Run the existing tests. If they fail, stop and report it.
2. If the code has no tests, first write tests that capture what it does **now**, including behaviour that looks wrong.
3. List the problems worth fixing and what each one costs, such as "this rule is duplicated in three places". Skip changes that are only a matter of taste.
4. Make one change at a time and run the tests after each.
5. Find every use before renaming or moving something, including strings, config, reflection, templates, and docs that a compiler will not check.
6. Report bugs you find separately. Do not fix them inside the refactoring.

## Output format

````
## Problems addressed
1. **[File:line]** <Problem and its cost>

## Changes
```diff
<diff>
```

## Verification
<Test command and result, before and after>

## Noticed but not changed
- <Bug or risk outside the scope>
````

## Common pitfalls
- Keep public signatures, exported names, error types, and log formats unless told otherwise. Callers and alerts may depend on them.
- Similar code is not always duplicate code. Merge it only if it changes for the same reason.
- "Simplified" arithmetic can change results: `total + total * 0.1` and `total * 1.1` can differ in floating point.
- Keep refactoring and feature work in separate commits.

## Example

**Before**:
```python
def process_order(order):
    total = 0
    for item in order["items"]:
        if item["type"] == "discount":
            total -= item["amount"]
        else:
            total += item["amount"]
    tax = total * 0.1
    return total + tax
```

**After**:
```python
TAX_RATE = 0.1

def _subtotal(items):
    total = 0
    for item in items:
        if item["type"] == "discount":
            total -= item["amount"]
        else:
            total += item["amount"]
    return total

def process_order(order):
    subtotal = _subtotal(order["items"])
    return subtotal + subtotal * TAX_RATE
```

The subtotal can now be tested on its own, the tax rate has a name, and the arithmetic is unchanged.
