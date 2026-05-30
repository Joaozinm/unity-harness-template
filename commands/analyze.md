---
name: analyze
description: Analyze a Unity script, system, or the full project for testability, coverage gaps, and quality issues
---

# /analyze [target]

## Usage
```
/analyze                          → full project overview
/analyze Assets/Scripts/Health/HealthSystem.cs  → single file
/analyze combat                   → all files matching "combat"
```

## What It Does
1. **Identifies the target** — specific file, keyword, or full project
2. **Reads the system** — file contents, dependencies, public API surface
3. **Checks for existing tests** — finds test files for the system
4. **Assesses testability** — flags `FindObjectOfType`, tight coupling, missing injection
5. **Delivers a report**:

```
## Analysis: [FileName/System]

### Public API Surface
- [method]: [testable | needs injection | untestable — reason]

### Existing Tests
- [test file] covers [methods]
- [gap] — no tests for [method/scenario]

### Issues Found
- [issue type]: [file:line] — [recommendation]

### Suggested Test Cases
1. [MethodName]_[WhenCondition]_[ThenExpected]
2. ...

### Testability Score
HIGH / MEDIUM / LOW — [one-sentence reason]
```

## Tips
- Run on a new project before writing any tests to understand the landscape
- Run on a specific file before writing tests for it
- The report feeds directly into `/write-test`
