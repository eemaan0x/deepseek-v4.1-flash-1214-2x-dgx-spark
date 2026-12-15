#!/usr/bin/env bash
# Give both Sparks the full pack, then rebuild the index on each. Run on the head.
set -e
. "$(dirname "$0")/common.sh"
# The worker's source copy is no longer needed and frees ~138 GB for the pack.
ssh "$WORKER_HOST" "rm -f $SRC/model-000*-of-00048.safetensors"
# worker's compressed shards 23-42 -> head
rsync -a --info=progress2 "$WORKER_HOST:$DST/model-000[234]?-of-00048.safetensors" "$DST/"
# head's shards 1-22, 43-48 (incl. Engram) and metadata -> worker
cd "$DST"
files=$(ls | grep -vE "^model-000(2[3-9]|3[0-9]|4[0-2])-of|^model.safetensors.index.json$")
rsync -aL --info=progress2 $files "$WORKER_HOST:$DST/"
python3 -I "$RECIPE/tools/rebuild_index.py" --dst "$DST"
ssh "$WORKER_HOST" "python3 -I $RECIPE/tools/rebuild_index.py --dst $DST"
echo "=== ASSEMBLE_OK $(date +%T)"
