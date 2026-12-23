# TBAF-Evidence

**Central research evidence archive for the RTF, NRTF, TBAF, and separately tracked NRTF Goose Compiler research.**

| Repository | Primary Purpose | Live GitHub Repository | Verified Base Commit (before Option 1 documentation update) |
|---|---|---|---|
| **A: RTF-NRTF-Tokenizer** | **Download and use the approved tokenizer** | [Done-2005/RTF-NRTF-Tokenizer](https://github.com/Done-2005/RTF-NRTF-Tokenizer) | `3ac8b213c170e3e5c92d7411bfc7636ada9b9438` |
| **B: TBAF-Evidence** *(this repo; planned future name: `TBAF-Evidence-Archive`)* | **Inspect the research evidence** | [Done-2005/TBAF-Evidence](https://github.com/Done-2005/TBAF-Evidence) | `8cb875a18b4b2be325b410cd87239dcf97e5395f` |
| **C: TBAF-Benchmarking** *(planned future name: `TBAF-Benchmarking-Tools`)* | **Develop and run the benchmarking tools** | [Done-2005/TBAF-Benchmarking](https://github.com/Done-2005/TBAF-Benchmarking) | `4fe41c8ecfbb13104f733215a960519795d399a1` |

> **Quick Start:** New researchers start with **[`RESEARCHER_GUIDE.md`](RESEARCHER_GUIDE.md)** (6-step Publication Evidence Map), **[`REPRODUCIBILITY_LIMITATIONS.md`](REPRODUCIBILITY_LIMITATIONS.md)**, or **[`EVIDENCE_INDEX.md`](EVIDENCE_INDEX.md)** (full 8-section index).

## Reproduce the Research

This repository stores **frozen historical evidence** — results that can be checked arithmetically/by SHA-256 are separated from raw artifacts that cannot be replayed (`REPRODUCIBILITY_LIMITATIONS.md`). To run eligible read-only manifest checks, Phase 10 CSV/boundary checks, and Repo A tokenizer unit tests via one CLI, use **Repository C (`Done-2005/TBAF-Benchmarking`)**:
- **Guide & Matrix:** [`REPRODUCTION_GUIDE.md`](https://github.com/Done-2005/TBAF-Benchmarking/blob/main/REPRODUCTION_GUIDE.md) · [`REPRODUCIBILITY_MATRIX.md`](https://github.com/Done-2005/TBAF-Benchmarking/blob/main/REPRODUCIBILITY_MATRIX.md)
- **Read-only evidence check:** `python reproduce.py --verify-evidence` (or `python reproduce.py --phase phase10`)

---

## Research Summary & Status at a Glance

This archive preserves frozen historical evidence from completed RTF/NRTF/TBAF benchmark, remediation, validation, and independent audit campaigns — including **incomplete, failed, negative, superseded, and partial results**, clearly labeled rather than hidden.

### What Is Validated vs Partial / Unresolved

| Finding / Claim | Status | Primary Evidence |
|---|---|---|
| Byte-exact reconstruction on tested splits for exact versions (engineering `RTF 0.3.0 / 0.4.0`, non-canonical `NRTF 0.2.0* / 0.3.0*`: `1,755/1,755` docs; `13/13` adversarial cases) | **Reported / `PARTIAL`** *(RTF demonstrated reported byte-exact reconstruction across the documented test corpus. Retained aggregate results and `72/72` boundary checks were independently verified within scope; direct per-document reconstruction could not be independently replayed from available evidence.)* | [`campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/FINAL_DECISION.md`](campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/FINAL_DECISION.md) |
| Structural-tag inflation in `RTF` overall top-1 accuracy (~50% structural positions) | **Validated methodological finding** | [`campaigns/PHASE10_COMPREHENSIVE_COMPARISON/`](campaigns/PHASE10_COMPREHENSIVE_COMPARISON/) |
| Negative BPB result for `RTF` vs `BPE_2K` across measured cells (scored-token BPB protocol; unmatched conditions) | **Validated negative result** | [`campaigns/PHASE10_COMPREHENSIVE_COMPARISON/`](campaigns/PHASE10_COMPREHENSIVE_COMPARISON/) |
| Within-`P8` engineering progression `RTF 0.3.0 -> 0.4.0` and `NRTF 0.2.0* -> 0.3.0*` (single host, pure Python) | **Validated within P8 harness** | [`phase8_reports_local/`](phase8_reports_local/) |
| **Tokenizer superiority (`RTF` or `NRTF` > `BPE`)** | **NOT ESTABLISHED / NOT READY** *(unmatched params/epochs/harness; incomplete LM coverage)* | [`audits_from_tokenizer_repo/`](audits_from_tokenizer_repo/) |
| **Canonical `NRTF` identity, rights & production status** | **UNRESOLVED / BLOCKED** (`G14 PARTIAL`, `P8-CLM-08 NOT_VALIDATED`) | [`campaigns/TBAF_PHASE8_FINAL_CLOSURE_001/`](campaigns/TBAF_PHASE8_FINAL_CLOSURE_001/) |
| **Phase 10 Independent Evidence Verification** | **`INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`** | [`campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/`](campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/) |

### Two Independent Research Tracks *(Do Not Conflate)*

| Track | Phase 9 Status | Phase 10 Status | Phase 11 Status | Location |
|---|---|---|---|---|
| **TBAF Benchmark & Validation Track** | **Unauthorized / Not Executed** (`0` files) | **Complete & Published** (comparison, independent verification, errata) | **Does not exist** (`0` files) | `campaigns/`, `phase5/`, `phase6_confirmatory_results/`, `phase7_reports_local/`, `phase8_reports_local/`, `figures/`, `models/` |
| **NRTF Goose Compiler Research Track** | `600` archived files *(+ `13` scripts in Repo C)* | `2,234` tracked files (`2,233` archived research files incl. `d_entry_remediation_001` + `1` provenance note) *(+ `151` scripts in Repo C)* | **Does not exist** (`0` files) | [`goose_track_archive/`](goose_track_archive/) *(separate)* |

> **Completed TBAF Experiments:** Phases 4E–4I, Phase 5 (`TBAF_PHASE5_EXECUTION_001`), Phase 5B (`TBAF_PHASE5B_EXECUTION_001`), Phase 6 Confirmatory (`TBAF_PHASE6_CONFIRMATORY_VALIDATION_001`), Phase 6 Scientific Remediation (`TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001`), Phase 7 (`TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001`), Phase 8 Final Closure (`TBAF_PHASE8_FINAL_CLOSURE_001`), Phase 8 Supplementary Audit, Phase 10 Comprehensive Comparison, and Phase 10 Independent Evidence Verification.
> **Not Authorized / Not Performed:** TBAF Phase 9; Phase 11; MBPP LM runs; Phase 8 GSM8K LM runs; Phase 8 joint BYTE/BPE baselines.
> **Approved Canonical Tokenizer Baseline:** **`RTF 0.2.1`** (`Done-2005/RTF-NRTF-Tokenizer`, `rtf_published/relational-token-framework/`). Later benchmark results largely evaluate **engineering versions (`RTF 0.3.0 / 0.4.0 / 0.4.1`)** and **non-canonical internal prototypes (`NRTF 0.1.0*–0.3.1*`)** — always identify the exact version behind every cited result.

---

## 8-Section Research Evidence Index *(Summary — see [`EVIDENCE_INDEX.md`](EVIDENCE_INDEX.md))*

1. **Main Research Findings & Final Decisions:** [`campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/FINAL_DECISION.md`](campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/FINAL_DECISION.md) · [`audits_from_tokenizer_repo/`](audits_from_tokenizer_repo/) · [`phase8_reports_local/`](phase8_reports_local/)
2. **Benchmark & Comparative Results:** [`campaigns/PHASE10_COMPREHENSIVE_COMPARISON/`](campaigns/PHASE10_COMPREHENSIVE_COMPARISON/) · [`phase6_confirmatory_results/`](phase6_confirmatory_results/) · [`RTF_NRTF_RUST_BPE_BENCHMARK_001/`](RTF_NRTF_RUST_BPE_BENCHMARK_001/) · [`RTF_NRTF_PYTHON_BPE_BENCHMARK_001/`](RTF_NRTF_PYTHON_BPE_BENCHMARK_001/) · [`RTF_NRTF_RUST_ACCEL_001_RESULTS/`](RTF_NRTF_RUST_ACCEL_001_RESULTS/)
3. **Reproducibility & Validation Evidence:** [`campaigns/TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001/`](campaigns/TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001/) · [`campaigns/TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/`](campaigns/TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/) · [`campaigns/TBAF_PHASE8_FINAL_CLOSURE_001/`](campaigns/TBAF_PHASE8_FINAL_CLOSURE_001/) · [`experiment_run_transcripts/`](experiment_run_transcripts/)
4. **Figures, Charts & Publication Material:** [`figures/`](figures/) · [`tbaf_historical_benchmarks/`](tbaf_historical_benchmarks/) · `campaigns/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/figures/`
5. **Manifests, Checksums & Integrity Records:** [`MIGRATION_PROVENANCE_REGISTER.csv`](MIGRATION_PROVENANCE_REGISTER.csv) · [`PUBLICATION_SAFETY_REDACTION_NOTE.md`](PUBLICATION_SAFETY_REDACTION_NOTE.md) · `campaigns/TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/PHASE7_MANIFEST.sha256` · `models/MODELS_MANIFEST.sha256`
6. **Defect Registers, Remediation & Independent Reviews:** [`RTF_NRTF_PYTHON_BENCHMARK_DIAGNOSTICS_001/`](RTF_NRTF_PYTHON_BENCHMARK_DIAGNOSTICS_001/) · [`RTF_NRTF_PERFORMANCE_DIAGNOSTIC_001/`](RTF_NRTF_PERFORMANCE_DIAGNOSTIC_001/) · [`campaigns/TBAF_FINAL_TECHNICAL_AUDIT_001/`](campaigns/TBAF_FINAL_TECHNICAL_AUDIT_001/) · [`campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/`](campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/)
7. **Historical Research Archives:** [`campaigns/TBAF_PHASE5_EXECUTION_001/`](campaigns/TBAF_PHASE5_EXECUTION_001/) · [`campaigns/TBAF_PHASE5B_EXECUTION_001/`](campaigns/TBAF_PHASE5B_EXECUTION_001/) · [`campaigns/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/`](campaigns/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/) · [`phase5/`](phase5/) · [`goose_track_archive/`](goose_track_archive/) *(separate track)*
8. **Model Checkpoints & Large Artifacts:** [`models/MODELS_INVENTORY_AND_LIMITATIONS.md`](models/MODELS_INVENTORY_AND_LIMITATIONS.md) — `18` Phase 7/8 checkpoints uploaded (`836.33 MiB`); `119` Phase 5/5B/6/6R checkpoints remain local (`6,244.41 MiB`; many exceed GitHub's `100 MiB` limit).

---

## Original Contents Overview (Preserved)

- `campaigns/` — Historical Phase 4E–10 campaigns, technical audits, newly added verbatim Phase 5 (`251`), Phase 5B (`79`), Phase 6 Confirmatory (`184`), and Phase 7 (`15`) evidence files, and `nrtf_cleanroom_prototype_phase6_8/` (`167` embedded prototype evidence/report/manifest files copied from Repository A@`12ea0c62…`).
- `figures/` — Historical publication figure sets and redesign records.
- `models/` — Phase 7/8 checkpoint weights (`18` `.pt`), metadata, manifest, and limitations.
- `phase5/` — Phase 5 planning and decision-resolution records.
- `phase6_confirmatory_results/`, `phase7_reports_local/`, `phase8_reports_local/` — Local report & result archives.
- `experiment_run_transcripts/` — Historical `run_s37..s42` / `transcript_s37..s43` logs.
- `RTF_NRTF_RUST_BPE_BENCHMARK_001/` — Frozen Rust `RTF 0.4.1 / NRTF 0.3.1* / BPE_2K` benchmark (`16` files, copied from Repo A@`12ea0c62…`, source commit `0e890075…`).
- `RTF_NRTF_PYTHON_BPE_BENCHMARK_001/` — Frozen Python `RTF 0.4.1 / NRTF 0.3.1* / BPE_2K` benchmark (`19` files, copied from Repo A@`12ea0c62…`).
- `RTF_NRTF_PYTHON_BENCHMARK_DIAGNOSTICS_001/` — Isolated forensic diagnostics for the RTF CPython `+19` byte-vs-char length mismatch and `BPE_2K` literal special-token / UTF-8 API limitations (`9` files, copied from Repo A@`12ea0c62…`).
- `RTF_NRTF_PERFORMANCE_DIAGNOSTIC_001/` — Performance diagnostic package (`6` files).
- `RTF_NRTF_RUST_ACCEL_001_RESULTS/` — Standalone Rust run outputs (`RTF strict=false` decode, `10` files).
- `audits_from_tokenizer_repo/` — Phase 10 audit summary (`4`) and final technical audit (`5`) copies from Repo A@`12ea0c62…`.
- `tbaf_historical_benchmarks/` — Intact frozen copies of `phase6_remediation_benchmark/`, `phase7_tokenizer_validation/`, `phase8_final_benchmark/`, `phase8_comparative_charts/`, `phase8_paper_style_comparative_charts/`, `phase10_comprehensive_comparison/`, `publication_figures_redesign/`, and `tbaf_framework_outputs/{reports,charts}/` (`20` files) copied from Repo C@`0c1a8605…`.
- `goose_track_archive/` — Separate NRTF Goose Compiler Track archive (`phase9/`: `600` files; `phase10/`: `2,234` tracked files — `2,233` archived research files including ordinary-file archive of `d_entry_remediation_001` + `1` provenance note [`D_ENTRY_REMEDIATION_001_PROVENANCE.md`](goose_track_archive/phase10/D_ENTRY_REMEDIATION_001_PROVENANCE.md)).
- `MIGRATION_PROVENANCE_REGISTER.csv` — Complete source repo/path, commit SHA, destination path, size, and SHA-256 provenance register (`3,416` existing rows preserved + `530` newly appended rows = `3,946` total rows; `28` relevant `d_entry_remediation_001` provenance rows were already present, accounting for all `558` verified source records for commits `B1`–`B3`, with `0` duplicate destination paths introduced).

## Integrity & Provenance Notes

- Original historical reports, results, and manifests are preserved **unmodified** (zero rewriting or regeneration).
- Migration commits are **additive copy-first commits**; original file-level Git histories remain in the source commits listed in `MIGRATION_PROVENANCE_REGISTER.csv`.
- Pre-existing publication-safety redaction (`C:\Users\<user>\...` → `<workspace>`) explains the expected differences in `NRTF_PHASE6/7_*.sha256` and certain Phase 6 Remediation / Phase 8 files (see [`PUBLICATION_SAFETY_REDACTION_NOTE.md`](PUBLICATION_SAFETY_REDACTION_NOTE.md)); all 6 `tbaf_historical_benchmarks/` `MANIFEST.sha256` files have `0` real content mismatches (`0` missing; LF-only diffs reflect Windows `core.autocrlf=true` checkout).
- **What does NOT belong here:** Active tokenizer source development (Repo A) or evolving benchmark tooling (Repo C).
