# Dataset Selection Register

Generated: 2026-12-17T10:11:03

| Dataset | Role | Source | License | Decision |
|---|---|---|---|---|
| GSM8K main | Math primary | openai/grade-school-math (local raw snapshot already in Phase 5 manifests) / HF mirror if needed | MIT | Selected |
| CodeSearchNet Python | Programming primary | HuggingFace code_search_net python | Per-sample repo licenses vary; allowlist filter for retained subset | Selected (deterministic subset) |
| MBPP sanitized | Diagnostic only | google-research/mbpp sanitized-mbpp.json (local snapshot in Phase 5) | CC-BY-4.0 | Diagnostic only |

Tokenizer fit uses train split only. Test/validation isolated.
