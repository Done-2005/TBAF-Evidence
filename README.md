# TBAF-Evidence-Archive — Repository B (Historical Research & Benchmark Evidence)

**Role:** The complete frozen historical research, phase evidence, benchmark outputs, diagnostics, charts, and integrity manifests for RTF, NRTF, and TBAF.  
**Three-Repository Architecture:**
- **Repository A:** `Done-2005/RTF-NRTF-Tokenizer` — actual RTF & NRTF tokenizer implementations (Python & Rust).
- **Repository B (this repo):** `Done-2005/TBAF-Evidence-Archive` *(pending GitHub rename from `Done-2005/TBAF-Evidence`)* — complete frozen historical evidence archive.
- **Repository C:** `Done-2005/TBAF-Benchmarking-Tools` *(pending GitHub rename from `Done-2005/TBAF-Benchmarking`)* — executable benchmarking code, harnesses, scripts, and dependencies.

---

## Contents Overview
- `campaigns/` — Historical Phase 4E–10 campaigns, technical audits, and `nrtf_cleanroom_prototype_phase6_8/` (`167` embedded prototype evidence/report/manifest files copied from Repository A@`12ea0c62…`).
- `figures/` — Historical publication figure sets and redesign records.
- `models/` — Phase 7/8 checkpoint metadata and limitations.
- `phase5/` — Phase 5 planning and decision-resolution records.
- `RTF_NRTF_RUST_BPE_BENCHMARK_001/` — Frozen Rust `RTF 0.4.1 / NRTF 0.3.1* / BPE_2K` benchmark (`16` files, copied from Repo A@`12ea0c62…`, source commit `0e890075…`).
- `RTF_NRTF_PYTHON_BPE_BENCHMARK_001/` — Frozen Python `RTF 0.4.1 / NRTF 0.3.1* / BPE_2K` benchmark (`19` files, copied from Repo A@`12ea0c62…`).
- `RTF_NRTF_PYTHON_BENCHMARK_DIAGNOSTICS_001/` — Isolated forensic diagnostics for the RTF CPython `+19` byte-vs-char length mismatch and `BPE_2K` literal special-token / UTF-8 API limitations (`9` files, copied from Repo A@`12ea0c62…`).
- `RTF_NRTF_RUST_ACCEL_001_RESULTS/` — Standalone Rust run outputs (`RTF strict=false` decode, `10` files).
- `audits_from_tokenizer_repo/` — Phase 10 audit summary (`4`) and final technical audit (`5`) copies from Repo A@`12ea0c62…`.
- `tbaf_historical_benchmarks/` — Intact frozen copies of `phase6_remediation_benchmark/`, `phase7_tokenizer_validation/`, `phase8_final_benchmark/`, `phase8_comparative_charts/`, `phase8_paper_style_comparative_charts/`, `phase10_comprehensive_comparison/`, `publication_figures_redesign/`, and `tbaf_framework_outputs/{reports,charts}/` (`20` files) copied from Repo C@`0c1a8605…`.
- `MIGRATION_PROVENANCE_REGISTER.csv` — Complete 488-row source repo URL, original commit SHA, source path, destination path, and SHA-256 table.

## Integrity & Provenance Notes
- Original historical reports, results, and manifests are preserved **unmodified** (zero rewriting or regeneration).
- Migration commits are **additive copy-first commits**; original file-level Git histories remain in the source commits listed in `MIGRATION_PROVENANCE_REGISTER.csv`.
- Pre-existing publication-safety redaction (`C:\Users\<user>\...`) explains the expected differences in `NRTF_PHASE6/7_*.sha256`; all 6 `tbaf_historical_benchmarks/` `MANIFEST.sha256` files have `0` real content mismatches (`0` missing; LF-only diffs reflect Windows `core.autocrlf=true` checkout).
- **What does NOT belong here:** Active tokenizer source development (Repo A) or evolving benchmark tooling (Repo C).
