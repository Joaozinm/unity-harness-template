#!/usr/bin/env bash
# PreToolUse guard for Bash — blocks dangerous shell commands
set -euo pipefail
trap 'echo "{\"hookSpecificOutput\":{\"permissionDecision\":\"deny\",\"reason\":\"bash-guard error — blocked for safety\"}}"; exit 0' ERR

COMMAND="${CLAUDE_TOOL_INPUT_COMMAND:-}"

if [ -z "$COMMAND" ]; then
  exit 0
fi

# Block destructive file operations
if echo "$COMMAND" | grep -qE "rm\s+-rf|rm\s+-fr|rm\s+--recursive\s+-f"; then
  echo "{\"hookSpecificOutput\":{\"permissionDecision\":\"deny\",\"reason\":\"rm -rf blocked — use explicit file deletion instead\"}}"
  exit 0
fi

# Block privilege escalation
if echo "$COMMAND" | grep -qE "^\s*sudo\s+"; then
  echo "{\"hookSpecificOutput\":{\"permissionDecision\":\"deny\",\"reason\":\"sudo blocked — run privileged commands manually\"}}"
  exit 0
fi

# Block unsafe git operations
if echo "$COMMAND" | grep -qE "git\s+(reset\s+--hard|push\s+--force|push\s+-f\s|clean\s+-fd)"; then
  echo "{\"hookSpecificOutput\":{\"permissionDecision\":\"deny\",\"reason\":\"Destructive git operation blocked — confirm manually\"}}"
  exit 0
fi

# Block fork bombs and obfuscation patterns
if echo "$COMMAND" | grep -qE ":\(\)\{.*\}|base64\s+-d.*\|.*sh|eval\s+\$"; then
  echo "{\"hookSpecificOutput\":{\"permissionDecision\":\"deny\",\"reason\":\"Dangerous command pattern blocked\"}}"
  exit 0
fi

exit 0
