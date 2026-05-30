---
name: unity-test-writer
description: Write Unity Test Framework Play Mode or Edit Mode tests for a given system or method
triggers:
  - "write a test for"
  - "create Play Mode test"
  - "create Edit Mode test"
  - "add tests to"
  - "test this system"
  - "generate tests for"
  - "I need tests for"
tools:
  - Read
  - Grep
  - Glob
  - Write
  - Edit
  - mcp__unity__
  - WebSearch
---

# Skill: Unity Test Writer

## When to Use
When asked to write new tests for an existing Unity system, MonoBehaviour, ScriptableObject, or utility class.

## Process (AAPEV)

### Phase 1: Assess — Clarify the Test Target
Before writing anything:
- What is the system under test? Read the file.
- Play Mode or Edit Mode? (Does the test need a scene, physics, or coroutines?)
- What behavior specifically needs to be tested?
- Are there existing tests to match style? Find them.

### Phase 2: Analyze — Read the System
1. Read the full file of the class under test
2. List all `public` methods and properties — these are testable surface
3. Identify dependencies: `GetComponent`, `FindObjectOfType`, injected fields
4. Find existing test files: `Glob("**/*[ClassName]*Test*.cs")`
5. Read the `.asmdef` for the test assembly — confirm it references the production assembly
6. Check if `[SerializeField]` fields need to be set via `GetComponent` or direct assignment

Identify dependency injection patterns:
```csharp
// INJECTABLE (easy to test)
public class HealthSystem {
    public void TakeDamage(int amount) { ... }
}

// TIGHTLY COUPLED (hard — needs scene setup)
public class Enemy : MonoBehaviour {
    void Update() { FindObjectOfType<Player>().TakeDamage(10); }
}
```

### Phase 3: Plan — Design Test Cases
For each public method, design:
- **Happy path**: normal inputs, expected outcome
- **Edge cases**: zero, negative, max values, empty collections
- **Failure cases**: invalid state, null references, boundary violations
- **Event tests**: verify events fire (or don't) under conditions

Name each test: `MethodName_WhenScenario_ThenExpectedBehavior`

### Phase 4: Execute — Write the Tests
Follow this exact structure:

```csharp
using NUnit.Framework;
using UnityEngine;
using UnityEngine.TestTools;
using System.Collections;

namespace [ProjectNamespace].Tests
{
    [TestFixture]
    public class [ClassName]Tests
    {
        private GameObject _root;
        private [ClassName] _system;

        [SetUp]
        public void SetUp()
        {
            _root = new GameObject("[ClassName]Tests_Root");
            _system = _root.AddComponent<[ClassName]>();
            // Add required components, set required fields
        }

        [TearDown]
        public void TearDown()
        {
            Object.Destroy(_root);
        }

        [Test]
        public void [Method]_[WhenCondition]_[ThenResult]()
        {
            // Arrange
            
            // Act
            
            // Assert
            Assert.That(actual, Is.EqualTo(expected));
        }

        [UnityTest]
        public IEnumerator [Method]_[WhenCondition]_[ThenResult]()
        {
            // Arrange

            // Act
            yield return null;

            // Assert
            Assert.That(actual, Is.EqualTo(expected));
        }
    }
}
```

Place test file in `Assets/Tests/[Module]/[ClassName]Tests.cs` matching project convention.

### Phase 5: Validate — Review the Tests
Before presenting:
- Every `Instantiate` or `AddComponent<T>` has a matching `Destroy` in `[TearDown]`
- No `FindObjectOfType` in any test
- No `Thread.Sleep` — only `yield return` patterns
- Assertions use `Assert.That` constraint model
- Test names follow `Method_When_Then` convention
- The `.asmdef` reference is noted (user must add it if missing)
- Declare confidence level on any Unity API used
