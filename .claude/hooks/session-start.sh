#!/bin/bash
set -uo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

CODEX_VERSION="0.152.1"
CLAUDE_MEM_VERSION="13.23.1"
CLAUDE_MEM_PLUGIN_DIR="$HOME/.claude/plugins/marketplaces/thedotmack"

if command -v codex >/dev/null 2>&1; then
  :
else
  npm install -g "@openai/codex@${CODEX_VERSION}" \
    || echo "session-start: warning: Codex CLI install failed" >&2
fi

if [ ! -d "$CLAUDE_MEM_PLUGIN_DIR" ]; then
  npx --yes "claude-mem@${CLAUDE_MEM_VERSION}" install --provider claude --ide claude-code \
    || echo "session-start: warning: claude-mem install failed" >&2
elif ! npx --yes "claude-mem@${CLAUDE_MEM_VERSION}" doctor >/dev/null 2>&1; then
  npx --yes "claude-mem@${CLAUDE_MEM_VERSION}" repair \
    || echo "session-start: warning: claude-mem repair failed" >&2
fi

npx --yes "claude-mem@${CLAUDE_MEM_VERSION}" start \
  || echo "session-start: warning: claude-mem worker start failed" >&2

exit 0
