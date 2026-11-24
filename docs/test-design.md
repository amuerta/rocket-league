# Test Design — Lua Utilities

## 1. `foreach(items, callback)`

Iterates over an array and invokes a callback with each value and its index.

| Case | Input | Expected result |
|---|---|---|
| Normal array | `{1, 2, 3}` | Callback called 3 times |
| Empty array | `{}` | Callback never called |
| Single element | `{42}` | Callback called once |
| Callback arguments | `{42}` | Receives `(42, 1)` |
| Callback modifies result | `{1, 2}` | All elements processed |
| Invalid input | `nil` | Raises an error |
| Invalid callback | Non-function | Raises an error |

## 2. `map(items, callback)`

Transforms array elements and returns a new array.

| Case | Input | Expected result |
|---|---|---|
| Normal transformation | `{1, 2, 3}` | `{2, 4, 6}` |
| Empty array | `{}` | `{}` |
| Single element | `{5}` | `{10}` |
| Index argument | `{10, 20}` | Callback receives correct indices |
| Original table | `{1, 2, 3}` | Original remains unchanged |
| Element order | `{3, 1, 2}` | Order preserved |
| Invalid input | `nil` | Raises an error |
| Invalid callback | Non-function | Raises an error |

## 3. `defer(stack, callback)` and `run_deferred(stack)`

Registers callbacks and executes them in reverse registration order.

| Case | Input | Expected result |
|---|---|---|
| One callback | One registered callback | Executed once |
| Multiple callbacks | Three callbacks | Executed in LIFO order |
| Empty stack | `{}` | Returns `0` |
| Five callbacks | Five registered callbacks | Returns `5` |
| Stack cleanup | Non-empty stack | Stack becomes empty |
| Invalid stack | `nil` | Raises an error |
| Invalid callback | Non-function | Raises an error |
| Callback error | One callback raises an error | Remaining callbacks still execute |
| Callback invocation | One registered spy | Called exactly once |
| Unregistered callback | Empty stack | Not called |

## 4. Equivalence Classes and Boundaries

| Function | Valid equivalence class | Invalid equivalence class | Boundary cases |
|---|---|---|---|
| `foreach` | Sequential tables, function callbacks | Non-table, non-function | 0, 1, multiple elements |
| `map` | Sequential tables, function callbacks | Non-table, non-function | 0, 1, multiple elements |
| `defer` | Table stack, function callback | Non-table, non-function | Empty and populated stack |
| `run_deferred` | Table stack | Non-table | Empty and single-element stack |

## 5. Manual Mutation Testing

| Mutation | Expected test to detect it |
|---|---|
| Change `ipairs` iteration behavior | Iteration and ordering tests |
| Change `callback(value, index)` to `callback(index, value)` | Callback argument tests |
| Change `table.remove(stack)` to `table.remove(stack, 1)` | LIFO ordering test |

A mutation is considered killed when at least one test fails after applying it.

A surviving mutation must be investigated to determine whether the test suite is incomplete or the mutation is behaviorally equivalent.

