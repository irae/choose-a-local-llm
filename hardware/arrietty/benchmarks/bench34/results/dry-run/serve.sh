#!/usr/bin/env bash
# usage: serve.sh NAME [llama-server args...]  -> starts server on 8890, waits for health, logs to dry/NAME.log
set -u
D=$(cd "$(dirname "$0")" && pwd)
NAME=$1; shift
pkill -f 'llama-server.*--port 8890' ; sleep 3
BIN=$(mise which llama-server)
M=$(cat "$D/model-path")
nohup "$BIN" -m "$M" --host 127.0.0.1 --port 8890 --alias inkling --jinja --no-mmproj -np 1 -fa on "$@" > "$D/$NAME.log" 2>&1 &
echo $! > "$D/server.pid"
for i in $(seq 1 120); do
  sleep 2
  if ! kill -0 "$(cat "$D/server.pid")" 2>/dev/null; then echo "DIED"; tail -20 "$D/$NAME.log"; exit 1; fi
  curl -sf localhost:8890/health >/dev/null && break
done
nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader
grep -E 'offloaded|CUDA0 model buffer|CPU_Mapped model buffer|KV buffer|compute buffer|fit|n_ctx' "$D/$NAME.log" | head -30
