#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

if command -v codex >/dev/null 2>&1; then
  :
else
  npm install -g @openai/codex
fi

if [ ! -d "$HOME/.claude/plugins/marketplaces/thedotmack" ]; then
  npx --yes claude-mem@latest install --provider claude --ide claude-code
fi

npx --yes claude-mem@latest start
