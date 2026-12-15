#!/usr/bin/env bash
# Download the official 1214 checkpoint (~476 GB) on the head. Resumable; retries on HF 429s.
. "$(dirname "$0")/common.sh"
export HF_XET_HIGH_PERFORMANCE=1
for i in $(seq 1 60); do
  echo "=== attempt $i $(date +%T)"
  hf download deepseek-ai/DeepSeek-V4.1-Flash-1214 --revision "$REV" --cache-dir "$HF_ROOT/hub" >/dev/null \
    && { echo "=== DL_OK $(date +%T)"; exit 0; }
  sleep 60
done
echo "=== DL_GAVE_UP"; exit 1
