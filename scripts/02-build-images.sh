#!/usr/bin/env bash
# Build sfxnz's serve and quant images. Run on both Sparks.
set -e
. "$(dirname "$0")/common.sh"
cd "$RECIPE"
docker pull vllm/vllm-openai:deepseekv41-flash-0909@sha256:d84a123255b822fc22508635218000187221794f59c0694c33b0650d1e377d58
docker build -f docker/Dockerfile -t dsv41-flash-exl3-sm121:canonical-e14 docker
# Dockerfile.quant151 is FROM canonical-e12; e14 contains everything it needs.
docker image inspect dsv41-flash-exl3-sm121:canonical-e12 >/dev/null 2>&1 \
  || docker tag dsv41-flash-exl3-sm121:canonical-e14 dsv41-flash-exl3-sm121:canonical-e12
docker build -f docker/Dockerfile.quant151 -t dsv41-quant151 docker
echo "=== IMAGES_OK $(date +%T)"
