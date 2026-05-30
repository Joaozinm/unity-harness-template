# unity-qa-blueprint

A Claude Code configuration for QA Engineers working with Unity mobile game projects.

## What This Is

A specialized Claude Code setup for:
- Analyzing Unity projects for test coverage gaps and quality issues
- Writing Unity Test Framework Play Mode tests (NUnit)
- Debugging failing or flaky tests systematically
- Applying mobile QA best practices

**Not a Unity project template** — this configures how Claude Code behaves in your sessions.

## Setup

```bash
# Copy to your Claude config directory
cp CLAUDE.md ~/.claude/CLAUDE.md
cp -r rules/ ~/.claude/rules/
cp -r skills/ ~/.claude/skills/
cp -r agents/ ~/.claude/agents/
cp -r hooks/ ~/.claude/hooks/
cp -r commands/ ~/.claude/commands/
cp -r memory/ ~/.claude/memory/

# Configure permissions — adapt to your environment
# Use settings.template.json as reference for ~/.claude/settings.json
```

### Make hooks executable
```bash
chmod +x ~/.claude/hooks/scripts/*.sh
```

### Requirements
- `jq` — JSON parsing in hooks (`brew install jq` or `apt install jq`)
- `python3` — used in session-start for JSON parsing
- Unity MCP — optional, enables scene/component introspection

## Structure

```
CLAUDE.md                        # Global kernel — anti-hallucination, C#/Unity standards
settings.template.json           # Permission allow/deny lists + hook configuration
rules/
├── csharp.md                    # Auto-loads for *.cs files
└── unity-tests.md               # Auto-loads for test files
skills/
├── unity-project-analyzer/      # Map project structure and test gaps
├── unity-test-writer/           # Write Play Mode and Edit Mode tests
├── unity-bug-triage/            # Debug failing/flaky tests
└── play-mode-patterns/          # Reference for Unity testing patterns
agents/
├── unity-qa-analyst.md          # Coverage analysis and risk assessment
└── unity-test-architect.md      # Test architecture and testability design
hooks/scripts/
├── unity-session-start.sh       # Detect Unity version and test structure
├── unity-write-guard.sh         # Protect ProjectSettings and .meta files
├── bash-guard.sh                # Block dangerous shell commands
└── permission-git.sh            # Warn on destructive git operations
commands/
├── analyze.md                   # /analyze [file] — testability report
├── write-test.md                # /write-test [file] — generate tests
└── review-tests.md              # /review-tests [file] — audit test quality
```

## Slash Commands

| Command | Purpose |
|---------|---------|
| `/analyze [file]` | Analyze a script for testability and coverage gaps |
| `/write-test [file]` | Generate Play Mode tests for a system |
| `/review-tests [file]` | Audit existing tests for anti-patterns and flakiness |

## Key Behaviors

**Anti-Hallucination**: Always verifies Unity API via Context7 before answering. Declares confidence level (HIGH/MEDIUM/LOW/UNKNOWN) on every technical claim.

**Play Mode conventions**: `[UnityTest]` + `IEnumerator`, `yield return null` for frame waits, never `Thread.Sleep`, full `[SetUp]`/`[TearDown]` lifecycle.

**Mobile awareness**: Flags GC allocations in hot paths, verifies `Destroy` calls, warns on frame-budget issues.

**Protected files**: Hooks prevent accidental writes to `ProjectSettings/` and `.meta` files.

## Customization

- Add skills for Unity-specific features your project uses (e.g., `addressables`, `netcode`, `timeline`)
- Extend `unity-write-guard.sh` to protect additional files specific to your project
- Add an `agents/` entry for your game's domain (e.g., `game-systems-specialist.md`)
