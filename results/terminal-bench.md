# Terminal-Bench results (in progress)

Setup: Harbor 0.28.0, `terminus-2` agent, `-n 1` (one task at a time), `max_tokens` 16384,
`max_input_tokens` 262144, timeout multiplier 1.0. Model served by this repo's pack on 2× DGX Spark.

For reference, the earlier 1017 build (TensorFold EXL3 2.9 bpw) scored **46.1%** on Terminal-Bench 2.0
with the same agent and settings but 4 tasks at a time.

## Terminal-Bench 2.0 (started 2026-12-15 08:53 CET)

Status at 2026-12-15 10:04: **5 / 8 passed** (89 tasks total).

| Task | Result | Error |
| --- | --- | --- |
| adaptive-rejection-sampler | fail | AgentTimeoutError |
| bn-fit-modify | pass | |
| break-filter-js-from-html | pass | |
| build-cython-ext | pass | |
| build-pmars | pass | |
| build-pov-ray | pass | |
| caffe-cifar-10 | fail | AgentTimeoutError |
| cancel-async-tasks | fail | |

## Terminal-Bench 3.0

Not started yet (runs after 2.0).
