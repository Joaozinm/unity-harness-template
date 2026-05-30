---
paths:
  - "**/*Test*.cs"
  - "**/*Tests*.cs"
  - "**/Tests/**/*.cs"
  - "**/*.Tests/*.cs"
---

# Unity Test Framework Rules

## Test Types
- `[UnityTest]` + `IEnumerator` — Play Mode tests that need frame execution
- `[Test]` — synchronous tests, no frame dependency
- Edit Mode tests: run without entering Play Mode, for pure logic
- Play Mode tests: scene is loaded, physics and coroutines run

## Test Structure
```csharp
[TestFixture]
public class SystemNameTests
{
    private GameObject _root;
    private SystemUnderTest _system;

    [SetUp]
    public void SetUp()
    {
        _root = new GameObject("TestRoot");
        _system = _root.AddComponent<SystemUnderTest>();
    }

    [TearDown]
    public void TearDown()
    {
        Object.Destroy(_root);
    }

    [UnityTest]
    public IEnumerator DoSomething_WhenCondition_ExpectedResult()
    {
        // Arrange
        _system.Initialize();

        // Act
        yield return null; // wait one frame

        // Assert
        Assert.That(_system.State, Is.EqualTo(ExpectedState));
    }
}
```

## Naming Convention
`MethodUnderTest_WhenScenario_ThenExpectedBehavior`
- `Initialize_WhenCalledTwice_DoesNotDuplicateListeners`
- `TakeDamage_WhenHealthReachesZero_TriggersDeathEvent`

## Assertions
- Prefer `Assert.That` with constraint model:
  - `Assert.That(value, Is.EqualTo(expected))`
  - `Assert.That(value, Is.GreaterThan(0))`
  - `Assert.That(collection, Has.Count.EqualTo(3))`
  - `Assert.That(action, Throws.TypeOf<ArgumentException>())`
- Never use: `Assert.AreEqual`, `Assert.IsTrue`, `Assert.IsNull` (legacy API)

## Forbidden Patterns
- `FindObjectOfType<T>()` in tests — inject the dependency instead
- `GameObject.Find("Name")` — fragile, breaks on rename
- `Thread.Sleep(ms)` — never, blocks editor thread
- `Task.Delay(ms)` — use `yield return new WaitForSeconds(n)`
- Leaving GameObjects in scene after test (causes test pollution)
- `Object.DestroyImmediate` in async context — use `Object.Destroy`

## Timing Patterns
```csharp
// Wait one frame
yield return null;

// Wait N frames
for (int i = 0; i < 5; i++) yield return null;

// Wait for condition (max 5 seconds)
yield return new WaitUntil(() => _system.IsReady);

// Wait for fixed time
yield return new WaitForSeconds(0.5f);

// Wait for next FixedUpdate
yield return new WaitForFixedUpdate();
```

## Assembly Definition Requirements
- Test assemblies must reference `UnityEngine.TestRunner` and `UnityEditor.TestRunner`
- `"includePlatforms": []` for Edit Mode tests
- `"includePlatforms": [""]` for Play Mode tests (empty = all platforms)
- Test assembly must reference the assembly under test explicitly

## Flakiness Prevention
- Never depend on frame-perfect timing — use `WaitUntil` with conditions
- Initialize all state in `[SetUp]`, never assume clean state
- Destroy all objects in `[TearDown]` — even on failure
- Avoid `Time.time` comparisons — use event-driven assertions
