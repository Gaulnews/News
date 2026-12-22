#!/bin/bash
# Script de setup do ambiente (copia do que esta gravado no campo de setup).
set -e
mkdir -p ~/.config/caveman ~/.local/bin /home/user/tools/omniroute /home/user/tools/omniroute-data /home/user/tools/freellmapi-data
echo '{ "defaultMode": "lite" }' > ~/.config/caveman/config.json
# --- instalar (sem subir nada no build) ---
OR=/home/user/tools/omniroute
if [ ! -x "$OR/node_modules/.bin/omniroute" ]; then
  (cd "$OR" && npm init -y >/dev/null && npm i omniroute@3.8.55 --no-audit --no-fund)
fi
FL=/home/user/tools/freellmapi-src/repo
if [ ! -f "$FL/server/dist/index.js" ]; then
  mkdir -p /home/user/tools/freellmapi-src
  git clone --depth 1 -q https://github.com/tashfeenahmed/freellmapi.git "$FL"
  (cd "$FL" && npm ci --no-audit --no-fund && npm run build:server)
fi
command -v opencode >/dev/null || npm i -g opencode-ai@latest
if ! command -v rtk >/dev/null; then
  rm -rf /tmp/rtk-src && git clone --depth 1 -q https://github.com/rtk-ai/rtk.git /tmp/rtk-src
  (cd /tmp/rtk-src && cargo build --release -q && cp target/release/rtk ~/.local/bin/rtk)
fi
# --- start-services.sh: ver token-saver-tools/start-services.sh (gerado pelo script no ambiente) ---
# --- hooks: RTK + SessionStart ---
~/.local/bin/rtk init -g --auto-patch || true
node -e '
const f=process.env.HOME+"/.claude/settings.json",fs=require("fs");
let s={};try{s=JSON.parse(fs.readFileSync(f))}catch(e){}
s.hooks=s.hooks||{};
s.hooks.SessionStart=[{hooks:[{type:"command",command:"/home/user/tools/start-services.sh"}]}];
fs.writeFileSync(f,JSON.stringify(s,null,2));'
grep -q 'DO_NOT_TRACK=1' ~/.bashrc || echo 'export DO_NOT_TRACK=1 HEADROOM_TELEMETRY=off HEADROOM_BEACON=off CLAUDE_MEM_TELEMETRY=off' >> ~/.bashrc
