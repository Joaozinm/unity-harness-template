#!/usr/bin/env bash
# PreToolUse guard for Write/Edit — protects critical Unity project files
set -euo pipefail
trap 'echo "{\"hookSpecificOutput\":{\"permissionDecision\":\"deny\",\"reason\":\"write-guard error — blocked for safety\"}}"; exit 0' ERR

FILE_PATH="${CLAUDE_TOOL_INPUT_FILE_PATH:-}"

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Block writes to Unity project metadata files
PROTECTED_PATTERNS=(
  "ProjectSettings/ProjectVersion.txt"
  "ProjectSettings/ProjectSettings.asset"
  "ProjectSettings/EditorBuildSettings.asset"
  "*.meta"
)

for pattern in "${PROTECTED_PATTERNS[@]}"; do
  if [[ "$FILE_PATH" == *"$pattern"* ]]; then
    echo "{\"hookSpecificOutput\":{\"permissionDecision\":\"deny\",\"reason\":\"Protected Unity file: $FILE_PATH — edit manually in the Unity Editor\"}}"
    exit 0
  fi
done

# Warn if writing to .meta files (Unity manages these)
if [[ "$FILE_PATH" == *.meta ]]; then
  echo "{\"hookSpecificOutput\":{\"permissionDecision\":\"deny\",\"reason\":\".meta files are managed by Unity Editor — do not edit manually\"}}"
  exit 0
fi

# Block potential secret patterns in content
CONTENT="${CLAUDE_TOOL_INPUT_CONTENT:-}"
if echo "$CONTENT" | grep -qiE "(password|secret|api_key|private_key)\s*=\s*['\"][^'\"]{8,}['\"]"; then
  echo "{\"hookSpecificOutput\":{\"permissionDecision\":\"deny\",\"reason\":\"Potential secret detected in file content — verify before writing\"}}"
  exit 0
fi

exit 0
