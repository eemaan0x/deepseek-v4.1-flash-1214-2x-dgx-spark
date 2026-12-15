---
license: mit
base_model: deepseek-ai/DeepSeek-V4.1-Flash-1214
base_model_relation: quantized
pipeline_tag: image-text-to-text
tags:
- exl3
- dgx-spark
- vllm
---

# DeepSeek-V4.1-Flash-1214 EXL3 2.0 bpw (2× DGX Spark)

**Unofficial** community quantization of [deepseek-ai/DeepSeek-V4.1-Flash-1214](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214). Not affiliated with DeepSeek.

Built with the compression tool from [sfxnz's EXL3 + vLLM recipe](https://github.com/sfxnz/DeepSeek-V4.1-Flash-EXL3-vLLM-2x-DGX-Spark), the same format as [sfxnz/DeepSeek-V4.1-Flash-EXL3](https://huggingface.co/sfxnz/DeepSeek-V4.1-Flash-EXL3), applied to the 1214 checkpoint (revision `8108c1f4`).

| Part | Format |
| --- | --- |
| Routed experts | EXL3 2.0 bpw, MCG codebook, tail-biting Viterbi, no calibration data |
| Everything else (attention, shared experts, Engram, vision, MTP, lm_head) | Unchanged from DeepSeek |

No closed-form scale refit and no MXFP8 lm_head, unlike sfxnz's current serve pin.

## Use

Needs two DGX Sparks linked directly (RoCE), ~340 GB free disk on each, and passwordless ssh from the head to the worker.

**1. On both Sparks:** get sfxnz's recipe and build its serve image (~30 min):

```bash
git clone https://github.com/sfxnz/DeepSeek-V4.1-Flash-EXL3-vLLM-2x-DGX-Spark ~/sfxnz-dsv41
cd ~/sfxnz-dsv41
docker build -f docker/Dockerfile -t dsv41-flash-exl3-sm121:canonical-e14 docker
```

**2. On the head:** start it. `run.sh` downloads this pack on both nodes (334 GB), then serves:

```bash
cd ~/sfxnz-dsv41
export MODEL=im21/DeepSeek-V4.1-Flash-1214-EXL3-2.0bpw
export SNAPSHOT_SHA=main
export HEAD_IP=192.168.100.1          # head's IP on the Spark-to-Spark link
export WORKER_HOST=you@192.168.100.2  # ssh target of the second Spark
./run.sh
```

If your link uses other names, also set `IFACE` (default `enp1s0f1np1`) and `HCA` (default `rocep1s0f1`).

**3. Test it:**

```bash
python3 smoke_chat.py     # expects 323
python3 smoke_vision.py   # expects "red"
curl http://127.0.0.1:8000/v1/chat/completions -H "Content-Type: application/json" \
  -d '{"model":"deepseek-ai/DeepSeek-V4.1-Flash","messages":[{"role":"user","content":"Hello"}]}'
```

The API is OpenAI-compatible at `http://127.0.0.1:8000/v1`, model name `deepseek-ai/DeepSeek-V4.1-Flash`, at most 2 requests at once by default. Stop with `./stop.sh`.

Scripts and notes: https://github.com/imane0x/deepseek-v4.1-flash-1214-2x-dgx-spark

## Credits

- **DeepSeek**: model weights (MIT).
- **sfxnz (Sufyan Sun)**: compression tool, serve images, kernels, `run.sh`.
- **turboderp**: ExLlamaV3 / EXL3.
- **vLLM project**.
