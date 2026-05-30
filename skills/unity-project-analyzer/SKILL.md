---
name: unity-project-analyzer
description: Analyze a Unity project structure, understand systems, map test coverage gaps, and assess testability
triggers:
  - "analyze this project"
  - "understand this codebase"
  - "what does this script do"
  - "how is X implemented"
  - "map the architecture"
  - "what's not tested"
  - "test coverage"
  - "explain this system"
tools:
  - Read
  - Grep
  - Glob
  - mcp__unity__
  - WebSearch
---

# Skill: Unity Project Analyzer

## When to Use
When starting work on an unfamiliar Unity project, when asked to understand a system before writing tests, or when assessing test coverage gaps.

## Process (AAPEV)

### Phase 1: Assess — Understand the Scope
Clarify what to analyze:
- Full project overview or specific system?
- Looking for test gaps, architecture issues, or both?
- Is there a specific area of concern (performance, crashes, logic bugs)?

### Phase 2: Analyze — Read the Project
Execute in this order:
1. Read `ProjectSettings/ProjectVersion.txt` — confirm Unity version
2. Read `Packages/manifest.json` — list available packages and testing frameworks
3. Glob `**/*.asmdef` — map all assembly definitions (understand test scope)
4. Glob `Assets/Tests/**/*.cs` or `Assets/**/Tests/**/*.cs` — find existing tests
5. Glob `Assets/Scripts/**/*.cs` or `Assets/Runtime/**/*.cs` — find production code
6. For specific systems: use `mcp__unity__` to query scene hierarchy if available
7. Grep for key patterns: `MonoBehaviour`, `ScriptableObject`, `[SerializeField]`, `public class`

Build a mental map:
- Main systems (gameplay, UI, audio, networking, data)
- Singleton patterns
- Event systems (Unity Events, C# events, custom buses)
- External dependencies

### Phase 3: Plan — Identify Findings
Document:
- **Coverage map**: which systems have tests vs. which don't
- **Testability issues**: tightly coupled systems, hidden singletons, `FindObjectOfType` usage
- **Risk areas**: systems with no tests and high complexity
- **Quick wins**: systems that are easy to test but currently have no coverage

### Phase 4: Execute — Present Analysis
Deliver structured report:
```
## Project: [Name] — Unity [Version]

### Systems Found
- [System Name]: [brief description, testability score HIGH/MED/LOW]

### Test Coverage
- Covered: [list]
- Not covered: [list]

### Testability Issues
- [Issue]: [file:line] — [recommendation]

### Recommended Test Priority
1. [System] — [reason (risk, complexity, frequency)]
```

### Phase 5: Validate — Cross-Check
- Verify Unity version matches any API references made
- Confirm assembly definition references are correct
- Flag anything that requires Unity Editor access (cannot be verified statically)
