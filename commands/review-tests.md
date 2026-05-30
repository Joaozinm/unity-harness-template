---
name: review-tests
description: Review existing Unity tests for anti-patterns, flakiness risks, missing cleanup, and assertion quality
---

# /review-tests [file or folder]

## Usage
```
/review-tests Assets/Tests/Combat/DamageCalculatorTests.cs  → single file
/review-tests Assets/Tests/                                 → all tests
/review-tests                                               → all tests in project
```

## What It Does
Reviews test files and flags:

### Anti-Patterns Checklist
- `FindObjectOfType` in test code → fragile, order-dependent
- `GameObject.Find("Name")` → breaks on rename
- `Thread.Sleep(ms)` → timing assumption, flaky on CI
- `Task.Delay(ms)` → wrong async pattern for Unity
- Missing `[TearDown]` with `Object.Destroy` → scene pollution
- Objects instantiated in `[OneTimeSetUp]` not destroyed in `[OneTimeTearDown]`

### Assertion Quality
- Legacy assertion API (`Assert.AreEqual`, `Assert.IsTrue`) → recommend `Assert.That`
- Empty tests (no assertions) → not actually testing anything
- Single assertion for complex state → may hide partial failures

### Flakiness Risks
- `WaitForSeconds` with short fixed durations → can fail on slow CI
- Time.time comparisons → frame-rate dependent
- Tests that depend on execution order (shared static state)

### Naming Review
- Verifies `Method_WhenCondition_ThenExpected` convention
- Flags vague names like `Test1`, `ItWorks`, `CheckHealth`

## Output Format
```
## Test Review: [File/Folder]

### Summary
- Total tests: N
- Tests with issues: N
- Estimated flakiness risk: LOW / MEDIUM / HIGH

### Issues Found
[CRITICAL] file.cs:42 — Missing TearDown: GameObject leaked after each test
[WARNING]  file.cs:67 — Thread.Sleep(200): replace with WaitUntil condition
[INFO]     file.cs:89 — Legacy assertion: Assert.AreEqual → Assert.That

### Recommendations
1. [most impactful fix first]
```
