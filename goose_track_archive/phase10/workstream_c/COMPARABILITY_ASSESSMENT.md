# Workstream C — Comparability Assessment

Run: `run_001`

RTF emits a typed canonical atom stream with EOS; NRTF emits whole-word ids with EOS. Output work and token semantics differ, so decode/e2e/tokens-per-second are not cross-tokenizer speed rankings.

## Directly comparable metrics

- `encode_chars_per_s`
- `encode_bytes_per_s`
- `encode_docs_per_s`
- `encode_latency_ms_per_doc`
- `cold_import_time`
- `cold_snapshot_load_time`

Same input text, same machine, same process discipline; encode-side throughput and cold import/load are the cleanest cross-tokenizer comparisons.

## Tokenizer-native only

- `decode throughput on own id stream`
- `end-to-end encode+decode latency`
- `tokens_per_second`

Decode work and token semantics differ; not a cross-tokenizer speed ranking.

`tokens/sec` label: tokenizer-native, non-comparable across differing token semantics

## Output-work evidence (why decode/e2e are not comparable)

| workload | tokenizer | token count (med) | decoded chars (med) |
|---|---|---|---|
| `nl_train_251` | NRTF 0.1.0 | 2,259 | 8,978 |
| `nl_train_251` | RTF 0.2.2rc1 | 6,638 | 18,628 |
| `nl_all_360` | NRTF 0.1.0 | 3,301 | 13,191 |
| `nl_all_360` | RTF 0.2.2rc1 | 9,646 | 27,096 |
| `longform_100x10k` | NRTF 0.1.0 | 222,823 | 1,026,113 |
| `longform_100x10k` | RTF 0.2.2rc1 | 513,170 | 1,318,560 |

## Winner

Declared: **False**

No numeric winner threshold was preregistered; token semantics and output work differ. Evidence is descriptive only.

