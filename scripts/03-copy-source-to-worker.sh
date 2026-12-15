#!/usr/bin/env bash
# Copy the source shards the worker compresses (23-42) plus metadata to the worker, same path.
set -e
. "$(dirname "$0")/common.sh"
ssh "$WORKER_HOST" "mkdir -p $SRC"
cd "$SRC"
files=$(ls | grep -vE "^model-000(0[0-9]|1[0-9]|2[0-2]|4[3-8])-of")
rsync -aL --info=progress2 $files "$WORKER_HOST:$SRC/"
echo "=== COPY_OK $(date +%T)"
