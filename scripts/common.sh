# Shared settings. Override any of them in the environment.
REV="${REV:-8108c1f477ea07125394e8be834696f6f9b13cfe}"          # deepseek-ai/DeepSeek-V4.1-Flash-1214
HF_ROOT="${HF_ROOT:-$HOME/hf-ds41}"                              # HF cache root; models go in $HF_ROOT/hub
RECIPE="${RECIPE:-$HOME/sfxnz-dsv41}"                            # clone of sfxnz/DeepSeek-V4.1-Flash-EXL3-vLLM-2x-DGX-Spark
PACK_NAME="${PACK_NAME:-1214-2.0bpw-mcg}"
WORKER_HOST="${WORKER_HOST:-user@worker-link-ip}"                 # ssh target of the second Spark over the direct link
HEAD_IP="${HEAD_IP:-head-link-ip}"                                # head's IP on the direct link
SRC="$HF_ROOT/hub/models--deepseek-ai--DeepSeek-V4.1-Flash-1214/snapshots/$REV"
DST="$HF_ROOT/hub/models--sfxnz--DeepSeek-V4.1-Flash-EXL3/snapshots/$PACK_NAME"
