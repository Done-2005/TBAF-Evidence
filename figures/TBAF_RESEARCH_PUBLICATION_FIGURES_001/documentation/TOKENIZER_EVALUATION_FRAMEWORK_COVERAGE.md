# TOKENIZER_EVALUATION_FRAMEWORK_COVERAGE

## Scope
Methodological context only (not a claim of TokEval implementation). Compared against common TokEval-style intrinsic tokenizer evaluation categories and the completed TBAF evidence.

| Metric / Category | TBAF measures? | Existing evidence supports figure? | In current package? | Notes |
|---|---|---|---|---|
| Vocabulary size / composition | Yes | Yes | A3/Fig03, T06 | Existing intrinsic figure/table. |
| Fertility (tokens per word/unit) | Yes | Yes | A2/Fig02 | Existing intrinsic figure. |
| Token-length distribution | Partial (composition/length-related evidence in intrinsic package) | Partial | A3/Fig03 / intrinsic data | Use existing figure; do not claim full standalone distribution plot beyond evidence. |
| Vocabulary utilization / token frequency distribution | Partial | Partial/limited | A3/ intrinsic tables where supported | Only where measured; not fabricated. |
| UNK/OOV behavior | Yes | Yes | A4/Fig04 | Existing intrinsic figure. |
| Byte/character preservation / round-trip integrity | Partial (where measured) | Yes (limited) | A5/Fig05 | Scoped to measured behavior. |
| Encode latency | Yes | Yes | A6/Fig06, T03/T04 | Existing. |
| Decode latency | Yes | Yes | A7/Fig07, T03/T04 | Existing. |
| Throughput | Yes | Yes | A8/Fig08, T07 | Existing. |
| Memory usage (measurement-scope specific) | Yes (scoped) | Yes | A10/Fig10, T07 | Scope must remain explicit. |
| Robustness/noise | Yes (measured cases) | Yes | A11/Fig11, T09 | Existing. |
| Sequence-length scaling | Yes (where supported) | Yes | A9/Fig09, T08 | Existing. |
| Compression rate / bytes-per-token (source-text normalized) | Not as cross-tokenizer source-text compression claim | No | Not included | Would require careful normalization; campaign prohibits compression claim (F-004). |
| Cross-lingual / multilingual coverage | No | No | Outside scope | Single-domain corpus. |
| Downstream task benchmark suite (broad) | No (bounded model-behavior campaign only) | No | Outside scope | Campaign is descriptive, 4 arms, 3 seeds, single domain. |
| Training loss trajectory | Yes (sparse recorded) | Yes (sparse) | B1 | Sparse step_records only. |
| Validation/test bits-per-token (model behavior) | Yes (token-stream specific) | Yes | B3/B4/T10/T11 | F-004 caveat required. |
| Seed variability | Yes | Yes | B5 | n=3 descriptive. |
| Resource cost (GPU-hours/wall-clock/peak memory) | Yes | Yes | B6/B7/B8/T12 | Measured campaign values. |

## Gaps requiring future experiments (not added)
- Source-text-normalized compression/likelihood metrics across tokenizers.
- Multilingual/multi-domain corpora.
- Larger seed counts / significance testing.
- Full per-step dense training logs (if not already recorded).
- Broader downstream task suite.

No new experiments were run.
