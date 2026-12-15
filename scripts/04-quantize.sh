#!/usr/bin/env bash
# Re-encode the routed experts to EXL3 2.0 bpw MCG with sfxnz's tool.
# Run on both Sparks at the same time: NODE_ROLE=head (shards 3-22, also hardlinks the
# non-expert shards and writes config) and NODE_ROLE=worker (shards 23-42). ~12 h each.
set -e
. "$(dirname "$0")/common.sh"
case "${NODE_ROLE:?set NODE_ROLE=head or worker}" in head) R="3 22";; worker) R="23 42";; *) exit 2;; esac
FILES=$(python3 -c "import sys;a,b=map(int,sys.argv[1:]);print(' '.join(f'model-{i:05d}-of-00048.safetensors' for i in range(a,b+1)))" $R)
IN=/hf/${SRC#$HF_ROOT/}; OUT=/hf/${DST#$HF_ROOT/}
RUN="docker run --rm --name dsv41-quant --gpus all --network none --user $(id -u):$(id -g) \
  -e HOME=/tmp -e PYTHONPATH=/usr/local/lib/python3.12/dist-packages -e PYTHONUNBUFFERED=1 \
  -v $HF_ROOT:/hf -v $RECIPE:/repo:ro --entrypoint python3 dsv41-quant151 \
  -S /repo/tools/quantize_experts_exl3.py --src $IN --dst $OUT --codebook mcg"
echo "=== start $(date +%T) shards $R"
[ "$NODE_ROLE" = head ] && $RUN --link-only
$RUN --allow-partial --batch 8 --only-files $FILES
echo "=== QUANT_OK $(date +%T)"
