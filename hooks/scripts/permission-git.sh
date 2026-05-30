#!/usr/bin/env bash
# PermissionRequest hook — warns before destructive Git operations
set -euo pipefail

COMMAND="${CLAUDE_TOOL_INPUT_COMMAND:-}"

if echo "$COMMAND" | grep -qE "git\s+(reset\s+--hard|push\s+--force|push\s+-f|clean\s+-f|branch\s+-D)"; then
  echo "{\"hookSpecificOutput\":{\"permissionDecision\":\"deny\",\"reason\":\"Destructive git operation requires explicit user confirmation: $COMMAND\"}}"
  exit 0
fi

exit 0
