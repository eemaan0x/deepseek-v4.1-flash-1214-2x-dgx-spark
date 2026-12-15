#!/usr/bin/env bash
# Terminal-Bench 2.0 then 3.0 with Harbor's terminus-2 agent, one task at a time.
# API_BASE: an OpenAI-compatible endpoint serving the model (e.g. a LiteLLM gateway in front of
# the Spark server) whose model name is deepseek-v4.1-flash. .env holds OPENAI_API_KEY for it.
API_BASE="${API_BASE:?set API_BASE, e.g. http://gateway:8080/v1}"
common=(-a terminus-2 -m openai/deepseek-v4.1-flash
  --ak api_base=$API_BASE --ak 'llm_call_kwargs={"max_tokens": 16384}'
  --ak 'model_info={"max_input_tokens": 262144, "max_output_tokens": 16384, "input_cost_per_token": 0, "output_cost_per_token": 0}'
  --env-file .env -n 1)
harbor run -d terminal-bench@2.0 "${common[@]}" -o ./tb20/terminus2/deepseek-1214
harbor run -d terminal-bench/terminal-bench@3.0.0 "${common[@]}" -o ./tb30/terminus2/deepseek-1214
