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

Needs two DGX Sparks and sfxnz's recipe and image. On the head:

```bash
MODEL=<this-repo-id> SNAPSHOT_SHA=main HEAD_IP=<head-link-ip> WORKER_HOST=<user>@<worker-link-ip> ./run.sh
```

Scripts, notes and benchmark results: https://github.com/imane0x/deepseek-v4.1-flash-1214-2x-dgx-spark

## Credits

- **DeepSeek**: model weights (MIT).
- **sfxnz (Sufyan Sun)**: compression tool, serve images, kernels, `run.sh`.
- **turboderp**: ExLlamaV3 / EXL3.
- **vLLM project**.
