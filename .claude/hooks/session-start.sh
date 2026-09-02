#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

if command -v codex >/dev/null 2>&1; then
  exit 0
fi

npm install -g @openai/codex
