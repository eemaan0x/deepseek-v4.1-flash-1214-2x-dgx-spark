# DeepSeek V4.1 Flash 1214 on 2× DGX Spark

Serve [`deepseek-ai/DeepSeek-V4.1-Flash-1214`](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214) (released 2026-12-14) on two NVIDIA DGX Spark (GB10, 121 GB unified memory each), by compressing its routed experts yourself with [sfxnz's EXL3 + vLLM recipe](https://github.com/sfxnz/DeepSeek-V4.1-Flash-EXL3-vLLM-2x-DGX-Spark).

This repo is a thin set of scripts and notes. **All the hard work is sfxnz's recipe**: the compression tool, the patched vLLM images, the EXL3 MoE kernels and `run.sh`. See [Credits](#credits).

## Quick start: use the ready-made pack

The compressed pack is on Hugging Face: [`im21/DeepSeek-V4.1-Flash-1214-EXL3-2.0bpw`](https://huggingface.co/im21/DeepSeek-V4.1-Flash-1214-EXL3-2.0bpw) (334 GB). No compression needed:

```bash
# 1. on both Sparks: sfxnz's recipe and serve image (~30 min)
git clone https://github.com/sfxnz/DeepSeek-V4.1-Flash-EXL3-vLLM-2x-DGX-Spark ~/sfxnz-dsv41
cd ~/sfxnz-dsv41 && docker build -f docker/Dockerfile -t dsv41-flash-exl3-sm121:canonical-e14 docker

# 2. on the head: downloads the pack on both nodes (334 GB), then serves
cd ~/sfxnz-dsv41
export MODEL=im21/DeepSeek-V4.1-Flash-1214-EXL3-2.0bpw
export SNAPSHOT_SHA=main
export HEAD_IP=192.168.100.1          # head's IP on the Spark-to-Spark link
export WORKER_HOST=you@192.168.100.2  # ssh target of the second Spark
./run.sh

# 3. test
python3 smoke_chat.py     # expects 323
python3 smoke_vision.py   # expects "red"
```

Needs passwordless ssh from the head to the worker. If your link uses other names, also set `IFACE` (default `enp1s0f1np1`) and `HCA` (default `rocep1s0f1`). API: `http://127.0.0.1:8000/v1`, model name `deepseek-ai/DeepSeek-V4.1-Flash`. Stop with `./stop.sh`.

To build the pack yourself instead, follow [Steps](#steps).

## Why

On the day 1214 came out, no build of it fit two Sparks:

- Existing 2× Spark builds were the September launch checkpoint (sfxnz) or 1017 (TensorFold/EXL3 2.9 bpw).
- 1214 builds published that day were FP8/NVFP4/GGUF (too big) or targeted 4 Sparks.

sfxnz's recipe ships the tool that made their pack (`tools/quantize_experts_exl3.py`), so the same format can be rebuilt from the official 1214 weights.

## What the pack is

| Part | Format |
| --- | --- |
| Routed experts (46,080 matrices, the bulk of the model) | EXL3 2.0 bpw, MCG codebook, Hadamard rotation, tail-biting Viterbi encode, no calibration data |
| Attention, shared experts, Engram tables (shards 47/48), vision, MTP draft, lm_head | Unchanged from DeepSeek's checkpoint |

Result: 48 shards, 334 GB per node (Engram ~190 GB of it, read from disk at run time).

Compared with sfxnz's current serve pin (`2.0bpw-mcg-viterbi-lmhead-mxfp8`), this pack has **no closed-form scale refit** (their `tools/requant_full.py` needs their reference pack) and a **stock lm_head** (the MXFP8 lm_head lever turns itself off). Expect quality close to their Viterbi pack without refit.

## Requirements

- Two DGX Sparks on a direct RoCE link (the scripts assume `enp1s0f1np1` / `rocep1s0f1`, as in sfxnz's recipe).
- Disk: head ~620 GB free at peak (official checkpoint 476 GB + compressed experts; non-expert shards are hardlinked), worker ~340 GB.
- sfxnz's recipe cloned on both nodes (tested at commit `3de9146`).
- A Hugging Face CLI (`hf`) on the head.

## Steps

All scripts read settings from environment variables; defaults are at the top of each script.

| # | Script | Where | Time (ours) |
| --- | --- | --- | --- |
| 1 | `scripts/01-download.sh` | head | ~2–3 h (HF was rate-limiting on release day) |
| 2 | `scripts/02-build-images.sh` | both | ~30 min |
| 3 | `scripts/03-copy-source-to-worker.sh` | head | ~10 min |
| 4 | `scripts/04-quantize.sh` (`NODE_ROLE=head` / `worker`) | both, at the same time | ~12 h |
| 5 | `scripts/05-assemble.sh` | head | ~10 min |
| 6 | `scripts/06-serve.sh` | head | ~6 min to ready |

Optional: `scripts/spark-guard.sh` on each node during step 4 pauses the quant container if the GPU or a thermal zone runs hot, or memory/disk run low, and resumes it after.

Compression splits the 40 expert shards: head does 3–22, worker 23–42. Each node encodes ~23,040 expert tensors at ~0.54 tensors/s with the GPU at ~96%. Our GPUs stayed at 64–80 °C overnight.

### Notes

- `docker/Dockerfile.quant151` builds `FROM dsv41-flash-exl3-sm121:canonical-e12`. If you only built `canonical-e14`, tag it as `canonical-e12` first (`02-build-images.sh` does this).
- `run.sh` refuses to start while any other container uses the GPU or InfiniBand, including a `buildx_buildkit_*` builder.
- `MAX_NUM_SEQS=2`: do not send a third concurrent stream.

## Results

Smoke tests (`smoke_chat.py`, `smoke_vision.py`) pass. Decode ~49 tok/s at concurrency 1 (`bench_decode.py --phase prose`).

Quality (sfxnz's `tests/quality_eval.py --full`, PASS): NLL 0.168, tool calls 22/22 exact, needle 9/9 up to 128k, GSM8K subset 97/100, MMLU subset 212/228. Details: [results/quality.md](results/quality.md).

## Credits

- **DeepSeek**: DeepSeek V4.1 Flash 1214 model weights. https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214
- **sfxnz (Sufyan Sun)**: the 2× DGX Spark EXL3 + vLLM recipe this repo depends on: compression tool, serve images, kernels, `run.sh`, smoke tests. https://github.com/sfxnz/DeepSeek-V4.1-Flash-EXL3-vLLM-2x-DGX-Spark
- **turboderp**: ExLlamaV3 and the EXL3 format and trellis encoder. https://github.com/turboderp-org/exllamav3
- **vLLM project**: the inference engine. https://github.com/vllm-project/vllm
- **Terminal-Bench / Harbor**: benchmark and harness.

## Hugging Face model card

`hf/MODEL_CARD.md` is the card for the Hugging Face repo, uploaded there as `README.md`.

## License

The scripts in this repo are MIT. The model weights and the upstream recipe keep their own licenses.
