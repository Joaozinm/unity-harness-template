---
name: unity-bug-triage
description: Systematically debug failing, flaky, or hanging Unity tests and identify root causes
triggers:
  - "test is failing"
  - "flaky test"
  - "test fails sometimes"
  - "NullReferenceException"
  - "test timing out"
  - "test hangs"
  - "AssertionException"
  - "test passes locally but fails on CI"
  - "debug this test"
tools:
  - Read
  - Grep
  - Glob
  - WebSearch
---

# Skill: Unity Bug Triage

## When to Use
When a test is failing consistently, failing intermittently (flaky), or hanging indefinitely.

## Process (AAPEV)

### Phase 1: Assess — Classify the Failure
Determine failure type before anything else:

| Symptom | Likely Category |
|---------|----------------|
| `NullReferenceException` | Setup missing, timing issue, scene dependency |
| `AssertionException` | Logic bug in system OR incorrect expectation |
| Test hangs forever | Missing `yield break`, infinite loop, `WaitUntil` never resolves |
| Passes locally, fails CI | Time-sensitive, non-deterministic, editor-only API |
| Fails sometimes (flaky) | Frame-timing dependency, unclean test state, random seed |
| `MissingReferenceException` | Object destroyed before test checks it |

Ask:
- Is this consistent or intermittent?
- Does it fail on a specific platform (Android/iOS) only?
- Does it fail only when run with other tests (state pollution)?

### Phase 2: Analyze — Gather Evidence
1. Read the full failing test
2. Read the system under test
3. Read the error message and stack trace carefully — locate exact line
4. Check `[SetUp]` — is everything initialized before `Act`?
5. Check `[TearDown]` — is previous test leaving dirty state?
6. For `NullReferenceException`: trace every reference on the failing line

**Common NullReferenceException causes:**
```csharp
// PROBLEM: Component not added in SetUp
_system = _root.GetComponent<System>(); // returns null if not AddComponent

// PROBLEM: Timing — component not initialized when test runs
_system = _root.AddComponent<System>();
Assert.That(_system.Value, Is.EqualTo(1)); // Awake may not have run yet

// FIX: yield return null to let Awake/Start execute
yield return null;
Assert.That(_system.Value, Is.EqualTo(1));
```

**Common flakiness causes:**
```csharp
// PROBLEM: Frame-timing dependency
yield return new WaitForSeconds(0.1f); // 0.1s may not be enough on slow CI

// FIX: Wait for condition
yield return new WaitUntil(() => _system.IsReady);

// PROBLEM: Test order dependency
// FIX: Ensure full cleanup in TearDown, use [OneTimeTearDown] for shared state
```

**Common hang causes:**
```csharp
// PROBLEM: WaitUntil condition never true
yield return new WaitUntil(() => _system.IsComplete); // IsComplete never set

// FIX: Add timeout pattern
float timeout = 5f;
float elapsed = 0f;
while (!_system.IsComplete && elapsed < timeout) {
    elapsed += Time.deltaTime;
    yield return null;
}
Assert.That(_system.IsComplete, Is.True, "System did not complete within 5 seconds");
```

### Phase 3: Plan — Root Cause Hypothesis
Form a specific hypothesis:
> "The test fails because `_healthSystem` is null at assertion time. `AddComponent<HealthSystem>` requires one frame for `Awake` to run, but the test asserts immediately without yielding."

Propose exactly one fix per hypothesis.

### Phase 4: Execute — Apply Fix
Apply the minimal fix:
- Don't refactor surrounding code
- Don't add features not requested
- Add `yield return null` if timing issue
- Fix `SetUp` if initialization is missing
- Add `Object.Destroy` in `TearDown` if memory leak

### Phase 5: Validate — Verify Fix Logic
Confirm:
- The fix addresses the specific root cause identified
- The fix doesn't introduce new timing assumptions
- All objects are still cleaned up in `TearDown`
- The fix would work on CI (no editor-only APIs, no frame-rate assumptions)
- State confidence level on any Unity API referenced
