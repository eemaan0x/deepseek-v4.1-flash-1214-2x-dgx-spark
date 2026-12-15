#!/usr/bin/env bash
# Start the TP=2 server with sfxnz's run.sh. API: http://127.0.0.1:8000/v1,
# model name deepseek-ai/DeepSeek-V4.1-Flash. Stop with $RECIPE/stop.sh.
. "$(dirname "$0")/common.sh"
cd "$RECIPE"
HF_CACHE="$HF_ROOT" SNAPSHOT_SHA="$PACK_NAME" SKIP_DOWNLOAD=1 \
HEAD_IP="$HEAD_IP" WORKER_HOST="$WORKER_HOST" \
IFACE="${IFACE:-enp1s0f1np1}" HCA="${HCA:-rocep1s0f1}" \
  ./run.sh
