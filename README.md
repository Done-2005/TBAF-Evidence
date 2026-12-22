# TBAF-Evidence — Research Audits, Manifests & Checkpoints

**Repository role:** Immutable historical archive of research phase evidence, independent OpenCode reviews, claim-evidence traceability matrices, SHA-256 verification manifests, and GitHub-compatible trained checkpoints for the **TBAF / RTF / NRTF** research cycle.

> [!IMPORTANT]
> **Research Cycle & Canonical Governance**
> - **Phase 8 is the final planned phase.** No Phase 9 is initiated or authorized.
> - **Historical records are preserved untouched** (including failures, confounds, and incomplete Phase 5B records).
> - **NRTF remains non-canonical** (`NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`). Neither `NRTF` clean-room improvements nor `TBAF-Evidence` benchmarks grant external rights or canonical AWW/NRTF acceptance.
> - Source tokenizer implementations live in [`Done-2005/RTF-NRTF-Tokenizer`](https://github.com/Done-2005/RTF-NRTF-Tokenizer); benchmark scripts & comparative charts live in [`Done-2005/TBAF-Benchmarking`](https://github.com/Done-2005/TBAF-Benchmarking).

---

## Phase-by-Phase Directory & Status Guide

| Phase | Directory | Historical Status | What It Contains & Limits |
|---|---|---|---|
| **Phase 4E / 4G / 4H / 4I & Post-Campaign Audit** | `campaigns/TBAF_PHASE4*_/`, `TBAF_B4H01*_/`, `TBAF_POST_CAMPAIGN*_/`, `figures/` | Completed historical baseline | Determinism verification, preregistration lock, Phase 4H execution, vocabulary forensics, post-campaign independent audit |
| **Phase 5 & Phase 5B** | `phase5/` (`planning/`, `decision_resolution/`) | Planning archived; **Phase 5B INCOMPLETE** *(not uploaded as confirmatory evidence)* | Experimental planning registers, dataset selection, metric validity reviews; local Phase 5B stopped incomplete and is NOT used for superiority claims |
| **Phase 6 Scientific Remediation** | [`campaigns/TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001/`](campaigns/TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001/) | **Remediated** *(Original P6 verdict: `PARTIALLY_VALIDATED_REQUIRES_REMEDIATION`)* | Audited 50-run tables (`results/remediated_50run_eval.csv`), structural-tag accuracy separation (`RemFig1`), random subset fix (`RemFig2`), `RTF_FACTORED_V2` (`RemFig3`), matched exposure/params (`RemFig4`), idle CPU scaling (`RemFig5`–`6`), `PHASE6_REMEDIATION_REPORT.md` |
| **Phase 7 Improvement** | [`campaigns/TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/`](campaigns/TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/) | `IMPROVED_BUT_PARTIALLY_VALIDATED` | Independent Track A (`RTF 0.3.0`) & Track B (`NRTF 0.2.0*`) correctness fixes; excludes raw `phase7_lm_runs.json` / `PHASE7_SHARED_VALIDATION_RESULTS.json` publicly due to `DEF-P7-01` (see `PUBLICATION_EXCLUSION_AND_PROVENANCE_NOTE.md`) |
| **Phase 8 Final Closure** | [`campaigns/TBAF_PHASE8_FINAL_CLOSURE_001/`](campaigns/TBAF_PHASE8_FINAL_CLOSURE_001/) | **`PHASE8_COMPLETE_WITH_DOCUMENTED_LIMITATIONS`** | Final CPU speed, storage, byte-exact SHA-256 (`1,755/1,755` docs), bounded CPython Stdlib LM runs (`n=3`, 600 steps), `PHASE8_MASTER_REPORT.md`, `PHASE8_DEFECT_REGISTER.md`, OpenCode Step B/E reviews, `PHASE8_FINAL_DECISION.md` |
| **Phase 8 Supplementary Audit** | [`campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/`](campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/) | **`PHASE8_EVIDENCE_COMPLETE_WITH_LIMITATIONS`** | Complete comparative CSVs (`0.2.1/0.3.0/0.4.0` & `0.1.0*/0.2.0*/0.3.0*`), `PHASE8_CLAIM_EVIDENCE_TRACEABILITY.csv`, Strengths/Weaknesses & Regression registers, OpenCode independent review (`PASS_WITH_BOUNDED_LIMITATIONS`), verified `PHASE8_PUBLICATION_VERIFICATION.md`, remote integrity report, `PHASE8_SUPPLEMENTARY_MANIFEST.sha256` |
| **Final Technical Audit & Patch Remediation** | [`campaigns/TBAF_FINAL_TECHNICAL_AUDIT_001/`](campaigns/TBAF_FINAL_TECHNICAL_AUDIT_001/) | **`TECHNICAL_AUDIT_COMPLETE_WITH_OPEN_LIMITATIONS`** | Comprehensive defect audit (`TOKENIZER_DEFECT_REGISTER.csv`), isolated patch verification (`RTF 0.4.1`, non-canonical `NRTF 0.3.1*`), 10-chart validation report, OpenCode independent review, remote integrity report, `FINAL_DECISION.md`, `MANIFEST.sha256` |
| **Phase 10 Comprehensive Comparison** | [`campaigns/PHASE10_COMPREHENSIVE_COMPARISON/`](campaigns/PHASE10_COMPREHENSIVE_COMPARISON/) | **`RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`** | Master 28-row comparison & BPB tables, fairness audit, publication readiness, limitations/blockers register, 3-reviewer record, chart validation report, and `PHASE10_PUBLICATION_REVIEW_ERRATA.md` *(charts in `TBAF-Benchmarking/phase10_comprehensive_comparison/`)* |
| **Phase 10 Independent Evidence Verification** | [`campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/`](campaigns/PHASE10_INDEPENDENT_EVIDENCE_VERIFICATION_001/) | **`INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`** | Read-only Tests A/B/C recalculation & boundary audits (9/9 denominators, 28/28 densities, 50/50 BPB runs, 72/72 boundary checks, 192/192 P6 rate formulas, 20-row discrepancy register, 812-file hash guard), `FINAL_DECISION.md`, and `PHASE10_PUBLICATION_REVIEW_ERRATA.md` |
| **Trained Model Checkpoints** | [`models/`](models/) | **Phase 7 (`12`) + Phase 8 (`6`) uploaded**; Phase 6 excluded *(size limit)* | `phase7_lm_checkpoints/` (`488.48 MB`, max `70.25 MB`) and `phase8_cpython_stdlib/` (`347.85 MB`, max `87.57 MB`) with SHA-256 inventory; `6` of `24` Phase 6 `.pt` files (`104.40–135.05 MB`) exceed GitHub's `100 MiB` limit (`MODELS_INVENTORY_AND_LIMITATIONS.md`) |

---

## Key Decisions & Claim Traceability

- **How to trace any claim:** Start with [`campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/PHASE8_CLAIM_EVIDENCE_TRACEABILITY.csv`](campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/PHASE8_CLAIM_EVIDENCE_TRACEABILITY.csv) (`TRC-01`..`TRC-08`). Each supported claim links directly to its baseline, new measurement, config script, raw JSON/CSV, and chart source CSV; unsupported claims (`TRC-06` general BPE superiority, `TRC-07` canonical NRTF acceptance, `TRC-08` GSM8K/MBPP Phase 8 LM) are explicitly flagged `NOT_SUPPORTED_BY_AVAILABLE_EVIDENCE`.
- **Where final decisions live:**
  - Comparative analysis: `campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/PHASE8_COMPLETE_COMPARATIVE_ANALYSIS.md`
  - Final decision & G1–G17 gates: `campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/PHASE8_FINAL_DECISION.md`
  - OpenCode independent reviews: `campaigns/TBAF_PHASE8_FINAL_CLOSURE_001/PHASE8_OPENCODE_INDEPENDENT_REVIEW.md` and `campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/PHASE8_SUPPLEMENTARY_OPENCODE_REVIEW.md`

---

## Integrity Verification (SHA-256 Manifests)

Every published directory includes an LF-normalized `MANIFEST.sha256` (or `PHASE8_*_MANIFEST.sha256`). Verify locally from the relevant directory:

```powershell
# Example (Linux/Git Bash):
sha256sum -c PHASE8_SUPPLEMENTARY_MANIFEST.sha256
```

```powershell
# Example (PowerShell):
Get-Content .\PHASE8_SUPPLEMENTARY_MANIFEST.sha256 | ForEach-Object {
    $h, $p = $_ -split '  ', 2
    $got = (Get-FileHash $p -Algorithm SHA256).Hash.ToLower()
    if ($got -ne $h) { Write-Error "MISMATCH: $p" } else { "OK  $p" }
}
```

---

## Related Repositories

- **Cross-Repository Map:** [`REPOSITORY_NAVIGATION.md`](REPOSITORY_NAVIGATION.md)
- **Tokenizer Source Packages:** [`Done-2005/RTF-NRTF-Tokenizer`](https://github.com/Done-2005/RTF-NRTF-Tokenizer)
- **Benchmark Scripts & Charts:** [`Done-2005/TBAF-Benchmarking`](https://github.com/Done-2005/TBAF-Benchmarking)
