#!/bin/bash
OR=/home/user/tools/omniroute
FL=/home/user/tools/freellmapi-src/repo/server
D=/home/user/tools/freellmapi-data
if ! curl -fsS -m 2 localhost:20128/api/monitoring/health >/dev/null 2>&1; then
  (cd "$OR" && DATA_DIR=/home/user/tools/omniroute-data PORT=20128 setsid nohup node_modules/.bin/omniroute >/tmp/omniroute.log 2>&1 &)
fi
[ -f $D/.enckey ] || { head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > $D/.enckey; chmod 600 $D/.enckey; }
if ! curl -s -m 2 -o /dev/null localhost:3101/v1/models 2>/dev/null; then
  (cd "$FL" && PORT=3101 HOST=127.0.0.1 CATALOG_SYNC_DISABLED=1 ENCRYPTION_KEY=$(cat $D/.enckey) FREEAPI_DB_PATH=$D/db.sqlite setsid nohup node dist/index.js >/tmp/freellmapi.log 2>&1 &)
fi
for i in $(seq 40); do curl -fsS -m 2 localhost:20128/api/monitoring/health >/dev/null 2>&1 && break; sleep 1; done
curl -fsS -m 2 localhost:20128/api/monitoring/health >/dev/null 2>&1 && echo "OmniRoute OK" || echo "OmniRoute FALHOU"
