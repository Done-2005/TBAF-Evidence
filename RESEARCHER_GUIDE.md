# Researcher Start Here — Publication Evidence Map (`TBAF-Evidence`)

Welcome to **`Done-2005/TBAF-Evidence`**. This archive contains `4,443` tracked files (`947.55 MiB`). Rather than browsing thousands of files manually, follow the 6-step route below from the research question to the verified findings, figures, underlying records, and reproducibility limits.

> **Status Labels Used Throughout:**
> `FINAL` (complete within stated bounds) · `PARTIAL` (retained evidence valid, raw replay artifacts incomplete) · `HISTORICAL` (preserved context) · `SUPERSEDED` (replaced by later phases) · `NOT_VERIFIED` (not established by retained evidence)

---

## Step 1 — Start with the Research Question

- **What was investigated:** Byte-exactness, token density, throughput, structural-tag accuracy behavior, and bounded language-modeling BPB of **RTF** (Relational Token Framework) and experimental **NRTF** prototypes compared against **BYTE_260** and **BPE_2K** references.
- **Canonical baseline tokenizer:** **`RTF 0.2.1`** in [`Done-2005/RTF-NRTF-Tokenizer`](https://github.com/Done-2005/RTF-NRTF-Tokenizer). Engineering lines (`RTF 0.3.0 / 0.4.0 / 0.4.1`) and NRTF prototypes (`0.1.0*–0.3.1*`) are **not** promoted.
- **What this study does NOT claim:** It does **not** establish that RTF or NRTF is generally superior to BPE, nor does it establish production/canonical status for NRTF.
- **Separate research track:** Goose Compiler Phase 9/10 ([`goose_track_archive/README.md`](goose_track_archive/README.md)) is **completely separate** from TBAF Phase 9 (**unauthorized / not executed**) and TBAF Phase 10. Phase 11 **does not exist**.

---

## Step 2 — Read the Final Research Decision (`FINAL` / `PARTIAL`)

| Document | Status | Why Read It First |
|---|---|---|
| [`campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/FINAL_DECISION.md`](campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/FINAL_DECISION.md) | `FINAL` | Independent verdict (`INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`), Test A/B/C verdicts, `812/812` protected files unchanged |
| [`campaigns/PHASE10_COMPREHENSIVE_COMPARISON/PHASE10_FINAL_DECISION.md`](campaigns/PHASE10_COMPREHENSIVE_COMPARISON/PHASE10_FINAL_DECISION.md) | `FINAL` | Governing Phase 10 research verdict and scope bounds |
| [`audits_from_tokenizer_repo/phase10_audit_summary/PHASE10_PUBLICATION_READINESS.md`](audits_from_tokenizer_repo/phase10_audit_summary/PHASE10_PUBLICATION_READINESS.md) | `FINAL` | Allowed claims, prohibited claims, and mandatory paper disclosures |
| [`REPRODUCIBILITY_LIMITATIONS.md`](REPRODUCIBILITY_LIMITATIONS.md) | `FINAL` | Explicit summary of directly verifiable vs arithmetic-only vs missing raw artifacts |

---

## Step 3 — Inspect the Main Results & Prominent Figures

### Master Comparison Tables
- **28-row master comparison (density, throughput, reconstruction, provenance):** [`campaigns/PHASE10_COMPREHENSIVE_COMPARISON/PHASE10_MASTER_COMPARISON.csv`](campaigns/PHASE10_COMPREHENSIVE_COMPARISON/PHASE10_MASTER_COMPARISON.csv) (`FINAL` — derived summary)
- **28-row BPB comparison (14 measured, 8 `NOT_MEASURED`, 6 lossy):** [`campaigns/PHASE10_COMPREHENSIVE_COMPARISON/PHASE10_BPB_COMPARISON.csv`](campaigns/PHASE10_COMPREHENSIVE_COMPARISON/PHASE10_BPB_COMPARISON.csv) (`FINAL` — derived summary; negative RTF vs BPE result)

### Key Publication Figures (`tbaf_historical_benchmarks/phase10_comprehensive_comparison/PNG_300DPI/`)
- **Density:** [`Fig01_Master_Tokens_Per_Byte.png`](tbaf_historical_benchmarks/phase10_comprehensive_comparison/PNG_300DPI/Fig01_Master_Tokens_Per_Byte.png) (`FINAL`)
- **Negative BPB Result (with unmatched-budget warning):** [`Fig02_Master_BPB_Comparison.png`](tbaf_historical_benchmarks/phase10_comprehensive_comparison/PNG_300DPI/Fig02_Master_BPB_Comparison.png) (`FINAL`)
- **P7 → P8 Engineering Gains:** [`Fig07_Phase7_To_Phase8_Improvements.png`](tbaf_historical_benchmarks/phase10_comprehensive_comparison/PNG_300DPI/Fig07_Phase7_To_Phase8_Improvements.png) (`PARTIAL` — aggregate P7/P8 timings)
- **Structural-Tag Inflation Finding:** [`Fig09_Structural_Tag_Inflation.png`](tbaf_historical_benchmarks/phase10_comprehensive_comparison/PNG_300DPI/Fig09_Structural_Tag_Inflation.png) (`FINAL`)
- **Overview Dashboard:** [`Fig10_Tokenizer_Tradeoff_Dashboard.png`](tbaf_historical_benchmarks/phase10_comprehensive_comparison/PNG_300DPI/Fig10_Tokenizer_Tradeoff_Dashboard.png) (`FINAL`)

### Controlled Cross-Implementation Benchmarks & Diagnostics
- **Rust `RTF 0.4.1 / NRTF 0.3.1* / BPE_2K`:** [`RTF_NRTF_RUST_BPE_BENCHMARK_001/BENCHMARK_REPORT.md`](RTF_NRTF_RUST_BPE_BENCHMARK_001/BENCHMARK_REPORT.md) · [`benchmark_summary.csv`](RTF_NRTF_RUST_BPE_BENCHMARK_001/benchmark_summary.csv) (`FINAL`, `14/14` manifest OK)
- **Python `RTF 0.4.1 / NRTF 0.3.1* / BPE_2K`:** [`RTF_NRTF_PYTHON_BPE_BENCHMARK_001/BENCHMARK_REPORT.md`](RTF_NRTF_PYTHON_BPE_BENCHMARK_001/BENCHMARK_REPORT.md) · [`benchmark_summary.csv`](RTF_NRTF_PYTHON_BPE_BENCHMARK_001/benchmark_summary.csv) (`FINAL`, `17/17` manifest OK)
- **Forensic Diagnostics (`+19` byte-vs-char mismatch, `BPE_2K` limits, performance):** [`RTF_NRTF_PYTHON_BENCHMARK_DIAGNOSTICS_001/DIAGNOSTIC_REPORT.md`](RTF_NRTF_PYTHON_BENCHMARK_DIAGNOSTICS_001/DIAGNOSTIC_REPORT.md) (`FINAL`, `7/7` OK) · [`RTF_NRTF_PERFORMANCE_DIAGNOSTIC_001/RTF_NRTF_DIAGNOSTIC_REPORT.md`](RTF_NRTF_PERFORMANCE_DIAGNOSTIC_001/RTF_NRTF_DIAGNOSTIC_REPORT.md) (`FINAL`)

---

## Step 4 — Inspect Supporting Evidence (Direct Observations vs Derived Summaries)

| Major Conclusion | Status | Evidence Type | Primary Underlying File(s) |
|---|---|---|---|
| Byte-exactness (`1,755/1,755` docs; `0%` OOV) | `PARTIAL` | Boundary checks direct (`72/72`); raw decoded streams absent | [`TEST_B_REPORT.md`](campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/TEST_B_EXACT_RECONSTRUCTION/TEST_B_REPORT.md) · [`HASH_COMPARISON_RESULTS.csv`](campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/TEST_B_EXACT_RECONSTRUCTION/HASH_COMPARISON_RESULTS.csv) |
| Adversarial robustness (`13/13` cases) | `FINAL` | Direct observation | [`campaigns/TBAF_FINAL_TECHNICAL_AUDIT_001/`](campaigns/TBAF_FINAL_TECHNICAL_AUDIT_001/) |
| Structural-tag inflation (~50% structural) | `FINAL` | Derived summary | [`PHASE10_METHODOLOGICAL_FAIRNESS_AUDIT.md`](campaigns/PHASE10_COMPREHENSIVE_COMPARISON/PHASE10_METHODOLOGICAL_FAIRNESS_AUDIT.md) |
| Negative BPB for RTF vs BPE_2K | `FINAL` | Derived from `50` run records (no logits) | [`BPB_PER_RUN_RECALCULATION.csv`](campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/TEST_A_REPRODUCIBILITY/BPB_PER_RUN_RECALCULATION.csv) |
| Phase 6 Remediation (`E1/E2/E3`) | `PARTIAL` | Direct JSON (`24` runs; checkpoints local) | [`remediation_gpu_runs_full.json`](campaigns/TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001/results/remediation_gpu_runs_full.json) |
| Phase 7 LM & shared validation (`12` `.pt` in Git) | `PARTIAL` | Direct JSON + weights (`DEF-P7-01` caveat) | [`PHASE7_SHARED_VALIDATION_RESULTS.json`](campaigns/TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/PHASE7_SHARED_VALIDATION_RESULTS.json) · [`models/phase7_lm_checkpoints/`](models/phase7_lm_checkpoints/) |
| Phase 8 Closure (`6` `.pt` in Git) | `FINAL` | Direct CSV + weights (aggregate timings) | [`PHASE8_BENCHMARK_RESULTS.csv`](campaigns/TBAF_PHASE8_FINAL_CLOSURE_001/PHASE8_BENCHMARK_RESULTS.csv) · [`models/phase8_cpython_stdlib/`](models/phase8_cpython_stdlib/) |
| Phase 6 Confirmatory (`50` run records) | `PARTIAL` | Direct CSV/JSON/figures (checkpoints local) | [`PHASE6_CLAIM_EVIDENCE_MATRIX.csv`](campaigns/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/PHASE6_CLAIM_EVIDENCE_MATRIX.csv) · [`phase6_confirmatory_results/`](phase6_confirmatory_results/) |
| General RTF/NRTF > BPE superiority | `NOT_VERIFIED` | Prohibited claim | [`PHASE10_LIMITATIONS_AND_BLOCKERS.md`](campaigns/PHASE10_COMPREHENSIVE_COMPARISON/PHASE10_LIMITATIONS_AND_BLOCKERS.md) |

---

## Step 5 — Understand Reproducibility & Checksums

- **Dedicated limitations page:** [`REPRODUCIBILITY_LIMITATIONS.md`](REPRODUCIBILITY_LIMITATIONS.md)
- **Model checkpoints (`18` uploaded / `119` local-only):** [`models/MODELS_INVENTORY_AND_LIMITATIONS.md`](models/MODELS_INVENTORY_AND_LIMITATIONS.md) · [`models/MODELS_MANIFEST.sha256`](models/MODELS_MANIFEST.sha256)
- **Complete provenance & SHA-256 register (`3,946` rows):** [`MIGRATION_PROVENANCE_REGISTER.csv`](MIGRATION_PROVENANCE_REGISTER.csv)
- **Path-redaction disclosure:** [`PUBLICATION_SAFETY_REDACTION_NOTE.md`](PUBLICATION_SAFETY_REDACTION_NOTE.md)

---

## Step 6 — Explore the Historical Archive & Full Index

- **Full 8-section catalog:** [`EVIDENCE_INDEX.md`](EVIDENCE_INDEX.md)
- **Superseded early phases (`SUPERSEDED` / `HISTORICAL`):** [`campaigns/TBAF_PHASE5_EXECUTION_001/`](campaigns/TBAF_PHASE5_EXECUTION_001/) · [`campaigns/TBAF_PHASE5B_EXECUTION_001/`](campaigns/TBAF_PHASE5B_EXECUTION_001/) · `campaigns/TBAF_PHASE4E–4I/`
- **Separate Goose Compiler Track (`HISTORICAL` — NOT TBAF):** [`goose_track_archive/README.md`](goose_track_archive/README.md)
- **Tokenizer source & benchmarking tools:** [`Done-2005/RTF-NRTF-Tokenizer`](https://github.com/Done-2005/RTF-NRTF-Tokenizer) · [`Done-2005/TBAF-Benchmarking`](https://github.com/Done-2005/TBAF-Benchmarking)
