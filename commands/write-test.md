---
name: write-test
description: Generate Unity Test Framework tests for a given file or system
---

# /write-test [file]

## Usage
```
/write-test Assets/Scripts/Combat/DamageCalculator.cs
/write-test Assets/Scripts/UI/InventoryPanel.cs
/write-test HealthSystem        → find and test the HealthSystem class
```

## What It Does
1. **Reads the target file** — identifies public methods and dependencies
2. **Finds existing test file** — checks if a test file already exists
3. **Checks the .asmdef** — confirms test assembly references production assembly
4. **Designs test cases** — happy path, edge cases, failure cases, event tests
5. **Writes tests** following:
   - `[UnityTest]` + `IEnumerator` for Play Mode / coroutine tests
   - `[Test]` for synchronous logic
   - `Method_WhenCondition_ThenExpected` naming
   - Full `[SetUp]` + `[TearDown]` with proper cleanup
   - `Assert.That` constraint model

## Output
Creates or adds to `Assets/Tests/[Module]/[ClassName]Tests.cs`

## Important Notes
- If the class is tightly coupled (uses `FindObjectOfType`, `GetComponent` without injection), the command will flag it and suggest a testability refactor before writing tests
- Always reviews the assembly definition — you may need to add a reference manually
- Declares confidence level on any Unity API used
