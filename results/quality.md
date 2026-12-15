# Quality eval

Measured with sfxnz's `tests/quality_eval.py --full` against the running server (2× DGX Spark,
`MAX_NUM_SEQS=2`, context 1,048,576), 2026-12-15.
Overall gate: **PASS** (27.5 min). Raw output: [quality-full.json](quality-full.json).

| Component | Result |
| --- | --- |
| Teacher-forced NLL, 40 fixed public-domain passages (19,828 tokens) | **0.1684** nats/token (perplexity 1.18); repeat run 0.1689 |
| Decode vs prefill, 8 prompts (957 tokens) | median abs Δlogprob 0.0028, mean 0.0594, p99 0.634 |
| Tool calls: valid JSON | **22 / 22** |
| Tool calls: exact arguments | **22 / 22** |
| Tool calls: correctly makes no call | **8 / 8** |
| Needle in a haystack, 8k / 32k / 128k tokens × 3 depths | **9 / 9** found |
| Greedy self-consistency, 12 prompts × 128 tokens, two runs | 5 / 12 byte-identical |
| Two concurrent requests | both correct |
| Vision (64×64 red PNG) | answers "Red" |
| GSM8K, 100-question fixed subset, thinking off | **97 / 100** |
| GSM8K, 40-question fixed subset, thinking on | **39 / 40** |
| MMLU, 228-question fixed subset (4 per subject × 57) | **212 / 228** (93.0%) |

GSM8K and MMLU here are small fixed subsets meant to catch compression damage, not official benchmark scores.
