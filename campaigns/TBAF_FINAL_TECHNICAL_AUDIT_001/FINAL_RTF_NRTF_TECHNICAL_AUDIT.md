# Final RTF / NRTF Technical Audit, Defect Remediation & Chart Validation Report

**Audit Scope:** Full technical audit of `Done-2005/RTF-NRTF-Tokenizer`, `Done-2005/TBAF-Evidence`, `Done-2005/TBAF-Benchmarking`, local `RTF_Comparison_Charts_and_Research_Validation/` (`04_Paper_Style_Toyc_Format_Charts/`), independent stress-testing of RTF (`0.2.1`, `0.3.0`, `0.4.0`, patched `0.4.1`) and non-canonical NRTF (`0.1.0*`, `0.2.0*`, `0.3.0*`, patched `0.3.1*`), validation of all 10 `toyc`-style charts, independent OpenCode review, and GitHub publication verification.

**Final Verdict:** *(Recorded in `FINAL_DECISION.md` after OpenCode independent review and remote HTTPS SHA-256 verification.)*

---

## 1. Executive Summary of Audit Findings

1. **Both Track A (`RTF`) and Track B (`NRTF*`) Core Engineering Works Cleanly — With Real Edge-Case Defects Discovered & Remediated:**
   - Core byte-exact reconstruction (`1,755/1,755` docs + `13/13` adversarial probes) held across `RTF 0.4.0` and `NRTF 0.3.0*`.
   - However, deep adversarial probing discovered **4 genuine software defects in `RTF 0.4.0`** (`DEF-NEW-RTF-01..04`: `strict=True` crash when `byte_fallback=False` emits `UNK_ID`; raw `bytes`/`bytearray` accepted silently as token IDs in `decode_bytes(strict=False)`; `kind="char"` bypassing `strict=True` UNK/EOS checks; and `fit_texts()`/`encode_bytes()` ignoring `domains=["math"]` plus `char max_vocab < 3` validation inconsistency) and **3 genuine software defects in `NRTF 0.3.0*`** (`DEF-NEW-NRTF-01..03`: `fit()` crash for every `259 <= max_vocab_size <= 279` in `exact_byte_fallback` mode; raw `ValueError` on bad `<0x..>` hex + missing `validate()` in `load()` + `bytearray` container acceptance; and `legacy_ws_nfc` ignoring `on_unk="strict"`), plus **`DEF-NEW-NRTF-V2-01`** (`NRTF 0.2.0*` exceeding `max_vocab_size=259` at `vocab=265`).
   - All verified issues in the latest engineering tracks were fixed cleanly in isolated backward-compatible patch packages **`RTF v0.4.1`** (`rtf_engineering/rtf_v0_4_1/`) and **`NRTF v0.3.1*`** (`experimental/nrtf-aww-cleanroom-v0_3_1/`, retaining `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_1`), without altering canonical `RTF 0.2.1`, historical `NRTF 0.1.0*`, or sealed `0.3.0`/`0.4.0`/`0.2.0*`/`0.3.0*` manifests.
2. **All 10 Paper-Style Comparison Charts (`04_Paper_Style_Toyc_Format_Charts/`) Validated (`0` Errors):**
   - Every single point across **208 CSV rows** traced back cleanly to `remediated_cpu_scaling.json`, `remediated_statistical_summary.json`, `phase8_benchmark_full.json`, `phase7_lm_runs.json`, and `phase8_lm_bounded_runs.json` (`0` mismatches, `0` duplicates, visual overlaps corrected on `Fig01`, `Fig02`, `Fig08`, `Fig10`).
3. **Scientific Boundaries & Limitations Preserved Unchanged:**
   - Pure-Python bottlenecks verified by `cProfile` (`tokenize_atoms_v4` = 70.2% of `RTF 0.4.0` encode time), `RTF 0.4.0` `fit_peak_mb` memory doubling (`9.60 -> 20.19 MiB` Stdlib), unmatched LM param/epoch budgets (`3.29M–13.08M`), unmeasured Phase 8 GSM8K/MBPP LM cells, lack of general BPE superiority, and unresolved external canonical NRTF/AWW rights & identity gates (`NON_CANONICAL_INTERNAL_PROTOTYPE_*`).

---

## 2. Deliverable Cross-Index (`TBAF_FINAL_TECHNICAL_AUDIT_001/`)

1. [FINAL_RTF_NRTF_TECHNICAL_AUDIT.md](FINAL_RTF_NRTF_TECHNICAL_AUDIT.md) — Executive summary & structure
2. [TOKENIZER_DEFECT_REGISTER.csv](TOKENIZER_DEFECT_REGISTER.csv) — Historical + newly identified defects, performance trade-offs, and governance blockers
3. [TOKENIZER_DEFECT_REMEDIATION_REPORT.md](TOKENIZER_DEFECT_REMEDIATION_REPORT.md) — Patch architecture & verified fixes (`0.4.1` and `0.3.1*`)
4. [BYTE_RECONSTRUCTION_AND_INTEGRITY_REPORT.md](BYTE_RECONSTRUCTION_AND_INTEGRITY_REPORT.md) — SHA-256 round-trip & malformed stream probes
5. [PERFORMANCE_AND_RESOURCE_AUDIT.md](PERFORMANCE_AND_RESOURCE_AUDIT.md) — Throughput, `cProfile` hotspots, memory & patch regression checks
6. [PAPER_STYLE_CHART_VALIDATION_REPORT.md](PAPER_STYLE_CHART_VALIDATION_REPORT.md) — Audit of all 10 `toyc`-style comparison charts (`0` errors)
7. [SCIENTIFIC_CLAIM_REASSESSMENT.md](SCIENTIFIC_CLAIM_REASSESSMENT.md) — Reassessment of every major Phase 8 claim & confound
8. [REGRESSION_TEST_REPORT.md](REGRESSION_TEST_REPORT.md) — `pytest`, adversarial probes, and fresh-venv install & compatibility checks
9. `OPENCODE_INDEPENDENT_REVIEW.md` — Independent technical review by OpenCode
10. `GITHUB_PUBLICATION_AND_INTEGRITY_REPORT.md` — Post-push HTTPS SHA-256 verification across all 3 repos
11. `FINAL_DECISION.md` — Final acceptance gate assessment & verdict
12. `MANIFEST.sha256` — Complete SHA-256 digest manifest of the audit bundle
