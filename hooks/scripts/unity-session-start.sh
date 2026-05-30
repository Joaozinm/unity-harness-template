#!/usr/bin/env bash
# Runs at session start — detects Unity project context and surfaces key info
set -euo pipefail

OUTPUT=""

# Detect if we're in a Unity project
if [ -f "ProjectSettings/ProjectVersion.txt" ]; then
  UNITY_VERSION=$(cat ProjectSettings/ProjectVersion.txt | grep "m_EditorVersion:" | awk '{print $2}')
  OUTPUT+="Unity project detected: $UNITY_VERSION\n"
else
  # Try to find Unity project in subdirectories
  UNITY_PROJECT=$(find . -name "ProjectVersion.txt" -path "*/ProjectSettings/*" 2>/dev/null | head -1)
  if [ -n "$UNITY_PROJECT" ]; then
    UNITY_VERSION=$(cat "$UNITY_PROJECT" | grep "m_EditorVersion:" | awk '{print $2}')
    OUTPUT+="Unity project found at: $(dirname $(dirname $UNITY_PROJECT)) — Version: $UNITY_VERSION\n"
  fi
fi

# Find test assemblies
TEST_ASMDEFS=$(find . -name "*.asmdef" 2>/dev/null | xargs grep -l "TestRunner" 2>/dev/null | head -5)
if [ -n "$TEST_ASMDEFS" ]; then
  OUTPUT+="Test assemblies:\n"
  echo "$TEST_ASMDEFS" | while IFS= read -r f; do
    NAME=$(cat "$f" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('name','?'))" 2>/dev/null || basename "$f" .asmdef)
    OUTPUT+="  - $NAME ($f)\n"
  done
fi

# Count existing tests
TEST_COUNT=$(find . -name "*.cs" -path "*/Tests/*" 2>/dev/null | wc -l | tr -d ' ')
if [ "$TEST_COUNT" -gt 0 ]; then
  OUTPUT+="Existing test files: $TEST_COUNT\n"
fi

# Git context
if git rev-parse --git-dir > /dev/null 2>&1; then
  BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
  CHANGED=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  OUTPUT+="Branch: $BRANCH"
  if [ "$CHANGED" -gt 0 ]; then
    OUTPUT+=" ($CHANGED uncommitted changes)"
  fi
  OUTPUT+="\n"
fi

if [ -n "$OUTPUT" ]; then
  printf "$OUTPUT"
fi
