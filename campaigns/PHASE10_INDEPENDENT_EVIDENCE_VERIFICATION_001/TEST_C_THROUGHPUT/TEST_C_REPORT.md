# Test C — Throughput Recalculation and Harness Comparability Report

**Verdict: `PASS_WITH_LIMITATIONS`**

Test C inspected all stored throughput evidence from the Phase 6 reference tokenizer benchmark, Phase 6 remediation CPU scaling, Phase 7 CPU validation, Phase 8 controlled benchmark, and the Phase 10 master throughput columns. The 192 P6 remediation encode/decode MB/s rows are exactly reproduced from recorded batch bytes and recorded mean milliseconds, and the 26 populated Phase 10 master throughput rows match their source records exactly. The P8 and P7 aggregate rate tables cannot be independently recalculated because raw repetition rates and elapsed times are not retained; P6 scaling repetition-level statistics likewise cannot be recomputed from raw repetitions. No new benchmark was executed. Cross-harness throughput rankings are not supported.

## 1. Scope, method and source conventions

All sources were read-only; no tokenizer/model code was imported or executed and no benchmark was run. The recalculable P6 scaling rate uses the source script's decimal MB formula, while the P8 controlled benchmark uses binary MiB, despite both using `*_mb_s` field names. `THROUGHPUT_RECALCULATION.csv` has 264 rows: 192 P6 remediation + 42 P8 + 30 P7. `HARNESS_COMPARABILITY.csv` has 10 rows (4 self-harness + 6 cross-harness pairs).

| Harness | Source file / script | Workload and repetitions | Stored throughput fields | Actual unit convention | Records in `THROUGHPUT_RECALCULATION.csv` |
|---|---|---|---|---|---:|
| P6 reference tokenizer benchmark | `TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/results/tokenizer_benchmark_results.json`; `scripts/benchmark_tokenizers.py` | validation and test splits; single timing pass; decode timing over `sample100` (up to 100 docs) | `encode_docs_per_sec`, `decode_docs_per_sec_sample100` | docs/sec (not MB/s) | 0 (inspected; different unit/not master source) |
| P6 remediation CPU scaling | `TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001/results/remediated_cpu_scaling.json`; `scripts/benchmark_cpu_remediated.py` | GSM8K + CPython only (no MBPP); batch sizes 1, 5, 10, 25, 50, 100, 250, 500 docs; 6 arms; 2 warmups + 10 repeats | mean/SD/median/IQR ms; `encode_mb_s`, `decode_mb_s`, `encode_tok_s`, speedups | **decimal MB/s** `(batch_utf8_bytes / 1e6) / (mean_ms / 1000)` | 192 (96 rows × encode/decode) |
| P7 CPU validation | `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/results/phase7_cpu_before_after.json`; `scripts/validate_phase7_cpu.py` | all 3 datasets test split; 5 validation variants; warmup + 5 timed repeats | `encode_mb_s`, `decode_mb_s` (full precision) | **decimal MB/s** `(test_bytes / 1e6) / (mean_ms / 1000)` | 30 (15 rows × encode/decode) |
| P8 controlled benchmark | `TBAF_PHASE8_FINAL_CLOSURE_001/results/phase8_benchmark_full.json`; `scripts/benchmark_phase8.py` | all 3 datasets whole test split; 7 arms; 1 warmup (25 docs/first 25 encoded) + repeat=5 | `enc_mean/sd/median_mb_s`, `dec_mean/sd/median_mb_s` (2 dp), `enc/dec_p95_s` (4 dp seconds) | **binary MiB/s** `bytes / (1024*1024) / dt` (field names say `mb_s`) | 42 (21 cells × encode/decode) |

### Unit and protocol disclosures

- P8 `enc_mean_mb_s`/`dec_mean_mb_s` are computed from `mb = tot_bytes / (1024 * 1024)` and `mb / dt` per repeat, then rounded to 2 decimal places (source lines 203–205, 227–234). They are MiB/s, not decimal MB/s. `enc_p95_s`/`dec_p95_s` are 95th-percentile elapsed times in seconds, not throughput.
- P6 remediation and P7 use decimal `1e6` bytes per MB (`benchmark_cpu_remediated.py` lines 157–158; `validate_phase7_cpu.py` lines 99–100).
- Phase 10 master columns `encode_mb_s`/`decode_mb_s` copy P6 decimal MB/s for M01, M02, M04, M05, M07 and P8 binary MiB/s for M08–M28. **The master column therefore mixes unit conventions across rows**; direct numeric comparison of M01–M07 with M08–M28 is not valid.
- P6 reference benchmark is a separate single-pass harness measuring docs/sec; it is not the source of M01–M07 (those come from P6 remediation batch-size 500) and is not the same protocol as P8.

## 2. P6 remediation scaling — 192/192 rate formulas verified exactly

- For all 96 rows × 2 operations, recalculated `(batch_utf8_bytes / 1e6) / (mean_ms / 1000)` equals the stored `encode_mb_s`/`decode_mb_s` with **maximum absolute difference = 0.0** (all within the predeclared full-precision tolerance).
- All 96/96 `encode_tok_s` values equal `tokens_emitted / (encode_mean_ms / 1000)` within tolerance, and all 96/96 encode and decode `speedup_vs_rtf` values equal `RTF_FLAT mean_ms / arm mean_ms` for the same dataset and batch size within tolerance. These are recorded in the `auxiliary_checks` column.
- The stored mean/SD/median/IQR milliseconds are themselves aggregates over 10 repetitions; raw per-repetition timing arrays are absent. Therefore the mean/SD/median/IQR cannot be recomputed from original repetitions, and MB/s is marked `VERIFIED_FROM_DERIVED_EVIDENCE` (stored bytes + stored aggregate mean ms) with row `verification_status = PARTIALLY_VERIFIED` and `repetition_stats_status = NOT_INDEPENDENTLY_REPRODUCIBLE`. No attempt was made to reconstruct repetition-level variance from the aggregated mean.
- Harness context: hardware telemetry is stored in the JSON (`hardware_start`/`hardware_end`: Windows-11-10.0.26300-SP0, Python 3.12.10, i5-13420H 8 cores/12 logical, RAM 15.71 GB, RTX 3050 6GB), background CPU 14.89% → 12.36%, and the remediation harness performs an idle-host check. No MBPP measurements exist in this harness.

## 3. P8 controlled benchmark — 42 rows, aggregate-only `NOT_INDEPENDENTLY_REPRODUCIBLE`

- The 21 dataset/arm cells × 2 operations have stored 2-dp mean/SD/median MiB/s and 4-dp p95 seconds only. No per-repeat rates, raw elapsed seconds, or mean elapsed ms are retained. Recalculation from stored bytes and time is therefore impossible; mean/SD cannot be recomputed from original repetitions (never from the aggregated mean).
- All 42 rows are `NOT_INDEPENDENTLY_REPRODUCIBLE` with `stored_unit = MiB/s_binary_1048576 (stored_field_name_mb_s)`.
- Host telemetry is logged (`host_start`/`host_end`: Windows-11-10.0.26300-SP0, Python 3.12.10, Intel64 Family 6 Model 186, 12 logical cores, 15.71 GB RAM, RTX 3050 6GB; background CPU 16.67% → 12.11%). The P8 script contains no idle-CPU threshold check, unlike the P6 remediation harness.
- Within P8's own controlled harness, lossless-design arms (`raw_byte_decode`) show NRTF 0.3.0* (`NRTF_0_3_0_proto`) as the highest mean encode and decode rate on every dataset: GSM8K 8.67 ± 0.25 / 16.41 ± 0.45 MiB/s; CPython 12.28 ± 0.81 / 22.28 ± 0.27 MiB/s; MBPP 9.22 ± 0.29 / 14.61 ± 0.22 MiB/s (mean ± SD). This is a within-P8, lossless-class observation only. NRTF remains non-canonical, lossy arms are not mixed in, and no cross-harness or universal throughput winner is claimed.

## 4. P7 CPU validation — 30 rows, aggregate-only `NOT_INDEPENDENTLY_REPRODUCIBLE`

- P7 result JSON stores only full-precision `encode_mb_s` and `decode_mb_s` for 15 dataset/variant rows. It does not retain raw repetition times, mean elapsed ms, or per-variant processed-byte totals; source script uses prepared test-split bytes, warmup + 5 timed repeats, and decimal MB/s.
- All 30 rows are `NOT_INDEPENDENTLY_REPRODUCIBLE`; the prepared test-byte denominator is recorded in `bytes_processed`, but no stored elapsed mean exists to verify the rate independently.
- Hardware/environment telemetry for P7 is not in the result JSON (only in `PHASE7_REPRODUCIBILITY_REPORT.md`). P7 results are not used in the Phase 10 master throughput columns and are kept as a separate validation harness.

## 5. P6 reference benchmark — inspected separately; not merged

The P6 reference tokenizer benchmark contains 30 rows (15 validation + 15 test; 5 arms × 3 datasets) with single-pass `encode_docs_per_sec` and `decode_docs_per_sec_sample100` (decode timing over up to 100 docs). No raw elapsed times or repetitions are stored, and rates are in docs/sec rather than MB/s. It is therefore not recalculated or ranked against MB/s harnesses; its strong within-harness tokenizer throughput is recorded as a separate P6 reference observation only. `HARNESS_COMPARABILITY.csv` classifies its comparison against P6 remediation as `SAME_PHASE_HARNESS_ONLY` and against P7/P8 as `NOT_COMPARABLE`.

## 6. Phase 10 master throughput reconciliation

- 28 master rows were checked against source records: **26 populated rows match source values exactly** (M01, M02, M04, M05, M07 from P6 remediation batch 500; M08–M28 from P8 benchmark mean fields), and **2 rows (M03, M06) are blank** (`NOT MEASURED`: MBPP was not in P6 remediation scaling and is not a P8 RTF/NRTF benchmark arm). No mismatch was found.
- P6-derived rows: M01 GSM8K BYTE 52.2597/20.1423, M02 CPython BYTE 46.5008/21.6769, M04 GSM8K BPE 2.9925/14.0646, M05 CPython BPE 3.2415/15.5436, M07 GSM8K BPE_2K_CAP_7M 2.9925/14.0646. M07 reuses the BPE_2K tokenizer's batch-500 rate because E3 varied model capacity, not tokenizer; it is not a separate CAP_7M throughput measurement. These values are decimal MB/s.
- P8-derived rows M08–M28 copy the corresponding P8 2-dp `enc_mean_mb_s`/`dec_mean_mb_s` values; they are binary MiB/s. Example: M08 GSM8K RTF 0.2.1 orig 2.53/22.32; M09 GSM8K RTF 0.3.0 exact 1.73/4.26. Values match the P8 JSON exactly.
- Significance: the master table preserves source values but places decimal MB/s and binary MiB/s in the same columns without unit annotation per row; any Phase 10 cross-row throughput ranking must account for this unit mix and the underlying harness differences.

## 7. Harness comparability matrix

`HARNESS_COMPARABILITY.csv` classifies all pairs into the four predeclared categories and sets `cross_harness_winner_allowed = no` for every row:

| Pair | Classification | Rationale |
|---|---|---|
| P6 reference vs P6 reference (within-harness) | `DIRECTLY_COMPARABLE` | Same harness/phase/protocol; docs/sec single pass |
| P6 remediation vs itself (within-harness) | `DIRECTLY_COMPARABLE` | Same harness/phase/dataset/batch; decimal MB/s |
| P7 CPU validation vs itself | `DIRECTLY_COMPARABLE` | Same validation harness/test split |
| P8 controlled vs itself | `DIRECTLY_COMPARABLE` | Same controlled harness/whole test split; MiB/s |
| P6 reference vs P6 remediation | `SAME_PHASE_HARNESS_ONLY` | Same phase but different harness, workload and units (docs/sec vs MB/s) |
| P6 reference vs P7 CPU validation | `NOT_COMPARABLE` | Different phase/harness/protocol/unit |
| P6 reference vs P8 controlled | `NOT_COMPARABLE` | Different phase/harness/protocol/unit |
| P6 remediation vs P7 CPU validation | `DESCRIPTIVE_ONLY` | Both decimal MB/s but different phase, workload, repetitions, dataset coverage, telemetry |
| P6 remediation vs P8 controlled | `DESCRIPTIVE_ONLY` | Different phase/harness/protocol and decimal MB/s vs binary MiB/s; no unqualified Phase 6/8 ranking |
| P7 CPU validation vs P8 controlled | `DESCRIPTIVE_ONLY` | Overlapping RTF/NRTF versions but different harness, precision/rounding, telemetry and units |

No universal or cross-harness throughput winner is declared. P8's internal lossless ranking cannot be transferred to P6/P7 harnesses; P6 remediation scaling covers only GSM8K/CPython; P7 validation lacks JSON host telemetry; P8 does not enforce an idle-CPU threshold.

## 8. Limitations

1. **No raw repetition/elapsed arrays** for P6 scaling, P7 CPU validation, or P8 benchmark. P6 rate formula is verified from stored bytes + stored mean ms only; repetition-level mean/SD/median/IQR cannot be recomputed from original repetitions. P8/P7 rates cannot be independently recalculated at all.
2. **Unit mixing in master table**: P6-derived rows are decimal MB/s; P8-derived rows are binary MiB/s, though columns are named `encode_mb_s`/`decode_mb_s`. Numeric cross-harness and even cross-row master comparisons require unit conversion and protocol caveats.
3. **P6 reference benchmark** has single-pass docs/sec rates (decode sample 100) with no raw elapsed/repetitions; it is not part of the MB/s throughput recalculation census and not the master throughput source.
4. **Host telemetry differences**: P6 remediation logs host telemetry and applies an idle check; P8 logs host telemetry but does not enforce an idle threshold; P7 result JSON lacks telemetry (report only).
5. **Dataset/arm coverage differs**: P6 remediation lacks MBPP; P7 covers a different variant set and P8 covers seven RTF/NRTF arms; no harness covers all arms/datasets under one protocol.
6. **P8 rounding**: stored means/SDs/medians are 2 dp; master values inherit that rounding.

## 9. Verdict

**`PASS_WITH_LIMITATIONS`.** All throughput values that are recalculable from retained byte/time records (192 P6 remediation MB/s rows) verify exactly; auxiliary P6 token-rate and speedup arithmetic also verifies; all 26 populated master throughput rows match their sources. The limitations are absence of raw repetitions/elapsed time for P8/P7 and for P6 variance recomputation, unit-convention mixing, and non-comparable harness protocols. No throughput discrepancy was found, and no cross-harness or universal throughput winner is claimed.

## 10. Artifacts

| File | Rows | Purpose |
|---|---:|---|
| `THROUGHPUT_RECALCULATION.csv` | 264 | 192 P6 scaling rate checks + 42 P8 aggregate-only rows + 30 P7 aggregate-only rows |
| `HARNESS_COMPARABILITY.csv` | 10 | Harness metadata and pairwise comparability classifications |
| `_test_c_summary.json` | — | Machine-readable roll-up (counts, max diff, master reconciliation, comparability counts) |
| `TEST_C_REPORT.md` | — | This report |
