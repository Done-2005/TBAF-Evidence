# Phase 5B Preregistration Amendment — NRTF Scope (v1)

**Amendment ID:** PHASE5B-AMD-001-NRTF-SCOPE  
**Date:** 2026-12-17  
**Status:** DRAFT AMENDMENT — OWNER CONFIRMATION REQUIRED. NO EXECUTION AUTHORIZED.  
**Amends:** `PHASE5B_PREREGISTRATION_DRAFT.md` (DRAFT, not frozen/signed off) and `PHASE5B_RESEARCH_DESIGN.md`  
**Does not amend:** Phase 5 historical artifacts; frozen RTF Copy-3 specs; RTF 0.2.1 identity.

## 1. Change control (no silent alteration)

- **Reason:** Owner scope correction: research programme must include BOTH RTF and NRTF (previous exclusion withdrawn).
- **Previous setting:** Phase 5B draft covered A0 BPE, A1 Flat RTF, A2 Factored RTF (experimental model-side) only; NRTF not included as arm.
- **New setting:** NRTF added as a **separately identified, gated research track**. NRTF is **not** added to comparative performance claims by default. Comparative/performance claims require passing the NRTF Validation Gate (Section 3).
- **Owner authorization:** Scope correction received 2026-12-17 in-session; **additional experimental settings still require owner confirmation** before execution.
- **Timestamp:** 2026-12-17.
- **Impact on existing results:** None. Phase 5 unchanged. Phase 5B has no executed runs. Existing Phase 5B draft remains as baseline; this is a versioned amendment.

## 2. Separation requirements (binding)

- Keep RTF and NRTF architectures, implementations, datasets, results, and evidence separately identifiable.
- Do **not** treat NRTF as an accepted canonical product.
- Do **not** assume AWW and NRTF are interchangeable.
- Do **not** transfer RTF acceptance evidence to NRTF.
- Do **not** transfer NRTF results to RTF.
- Preserve frozen RTF Copy-3 architecture and RTF 0.2.1 published identity.

## 3. NRTF Validation Gate (required before comparative performance claims)

NRTF may enter comparative performance claims only after all items below are evidenced:

| Gate | Requirement | Evidence required | Default status (from existing evidence) |
|---|---|---|---|
| NRTF-G1 | Canonical architecture and specification | Owner-accepted spec/versioned contract | **UNRESOLVED / NOT ACCEPTED** (see `RTF_NRTF_SCIENTIFIC_RESEARCH/09_FINAL_REPORTS/NRTF_RESEARCH_EVIDENCE_REPORT.md`: "Final canonical/accepted NRTF architecture identity: UNRESOLVED / NOT ACCEPTED") |
| NRTF-G2 | Stable tokenizer identity and version | Immutable package/version/SHA-256; clean install identity | **PARTIAL**. Clean-room prototype exists (`nrtf-aww-cleanroom-prototype` 0.1.0, import `nrtf_aww_cleanroom`) as internal prototype; original AWW 0.1.0 has identity/install/provenance issues. Not canonical. |
| NRTF-G3 | Reproducible installation and packaging | Clean-env build/install/import/tests + hashes | **PARTIAL/UNRESOLVED** for canonical acceptance; prototype has local tests/build claims but not owner-accepted distribution/reproducibility closure. |
| NRTF-G4 | License and ownership clearance | Written clearance / license record for selected artifact | **UNRESOLVED** (prototype rights/distribution review pending; original AWW provenance unresolved). |
| NRTF-G5 | Tokenization correctness | Contract tests, deterministic encode/decode, edge cases, fresh-process save/load | **PARTIAL** for clean-room prototype (Phase 6/7 internal evidence); not canonical acceptance. |
| NRTF-G6 | OOV and reconstruction behavior | Declared OOV policy; measured OOV; reconstruction contract tested; historical 25.12% treated as HISTORICAL_UNVALIDATED unless reproduced | **PARTIAL** (prototype contract known; historical claim unvalidated). |
| NRTF-G7 | External-corpus validation | Deterministic measurements on approved external corpora with manifests | **UNRESOLVED** (no external-corpus validation for historical claim). |
| NRTF-G8 | Reproducible benchmark implementation | Versioned benchmark script/config, deterministic rerun, hashes | **UNRESOLVED** for Phase 5B NRTF arm. |

**Gate rule:** If any of G1–G8 is not satisfied, NRTF may undergo **separately labelled feasibility research** only, and **must not** be presented as an accepted tokenizer or used to support unsupported comparative claims.

## 4. Experimental design amendment (gated)

### 4.1 New experimental arms (proposed)

| Arm | Label | Status | Allowed use |
|---|---|---|---|
| A0 | BPE Baseline | existing draft | baseline metrics where valid |
| A1 | Flat RTF (RTF 0.2.1, frozen) | existing draft | RTF evidence only |
| A2 | Factored RTF (experimental model-side, RTF-derived) | existing draft | RTF-derived experimental only |
| **N0** | **NRTF Validation Gate Package** | **new, required first** | no performance claim; produces pass/fail evidence for G1-G8 |
| **N1** | **NRTF Feasibility Characterization (non-canonical)** | **new, gated** | tokenizer metrics/contract/OOV/reconstruction/runtime only; separately labeled |
| **N2** | **NRTF Prototype LM Feasibility (optional, non-canonical)** | **new, owner-confirmed** | only after G2/G3/G5/G6/G8 minimums met; labeled NON-CANONICAL FEASIBILITY; no superiority/comparative product claim |
| **N3** | **NRTF Comparative LM Arm** | **blocked** | only after G1-G8 all pass and owner signs off |

### 4.2 What can be validly added now (before full gate)

**Can be added now (separately labelled feasibility research, no comparative performance claims):**
- N0: validation-gate evidence package for a specific NRTF candidate (identity, spec/contract review, license/provenance check, clean-env install/build/test, hash manifest).
- N1: deterministic tokenizer characterization on approved datasets (vocab size, OOV, tokens/byte or tokens/char as defined, encode/decode time, memory, sequence lengths, reconstruction/round-trip behavior per contract, save/load determinism).

**Cannot be validly added as comparative performance claim now:**
- N2/N3 superiority or parity claims vs BPE/RTF.
- Any claim that NRTF is canonical/accepted.
- Any RTF-NRTF transfer of acceptance evidence.

**Conditionally addable (owner confirmation + minimum gates):** N2 prototype LM feasibility run, explicitly labeled non-canonical, using same dataset splits/init/logging integrity controls, but reported as feasibility only.

### 4.3 Required datasets

- Reuse approved Phase 5B datasets/splits only after owner sign-off and Stage 1 verification (GSM8K role as decided; approved programming corpus). Tokenizer fit on train only.
- NRTF characterization (N1) may additionally use a small deterministic diagnostic corpus for OOV/reconstruction stress, but external-corpus validation (G7) must use approved, manifest-hashed corpora with recorded provenance/license.
- MBPP diagnostic-only remains diagnostic-only (no superiority claim).

### 4.4 Parameter-matching / initialization / metric rules

- **Parameter matching:** if N2 is run, report trainable/non-embedding/embedding params; match within preregistered tolerance (+/-1%) where feasible; document vocabulary-driven deviations. Do not force misleading parity.
- **Initialization:** same explicit init protocol as Phase 5B (`INITIALIZATION_CONTROL_PROTOCOL.md`), with NRTF-architecture-specific tie/untied rules documented. Tying assertions required.
- **Metrics:** same validity rules. BPE BPB only for BPE. RTF BPB NOT COMPARABLE unless proof passes. NRTF BPB: **NOT COMPARABLE by default** unless NRTF provides a proven lossless original-byte likelihood mapping under its contract (separate proof required; do not reuse RTF decision). NRTF source-text reconstruction: only as contract permits (AWW clean-room prototype is whitespace-token atomic word decode per contract, not original-byte reconstruction guarantee beyond declared normalization/whitespace contract). All metrics labeled by arm and contract.
- **Comparability:** no cross-tokenizer superiority from tokenizer-stream BPT alone.

### 4.5 Statistical sample requirements

- N1 characterization: deterministic; n=1 sufficient per config with repeatability check (>=3 repeats for timing/memory stability).
- N2 feasibility LM runs (if approved): minimum n=5 smoke/feasibility only (non-confirmatory), or n=20 for any confirmatory claim (but confirmatory claims blocked until G1-G8 pass). Power analysis applies as in `STATISTICAL_POWER_ANALYSIS.md`.

### 4.6 Compute/storage implications (rough)

- N0/N1: low compute (CPU acceptable), <1 GB artifacts.
- N2 feasibility (if added, same 2 datasets × 5 seeds × 1 arm): ~0.8–1.6 GPU-hours and ~0.2–0.4 GB checkpoints (rough, extrapolated from Phase 5 per-run means), plus logs/manifests.
- N3 full comparative (only after gate pass, 2 datasets × 20 seeds): ~3.2–6.4 GPU-hours and ~0.8–1.6 GB checkpoints (rough). Adds to existing Phase 5B budget.

## 5. Run-matrix impact

- Existing Phase 5B draft matrix (A0–A2) is **not modified** by this amendment.
- NRTF adds a separate matrix block (`NRTF_PHASE5B_MATRIX`) only after owner confirmation. N0/N1 are non-LM gate/characterization tasks; N2/N3 are LM runs.
- No NRTF run may be mixed into A0–A2 completion counts.

## 6. Owner confirmation required before execution

Owner must confirm (append to owner decision register):
- Which NRTF candidate artifact is in scope (original AWW / clean-room prototype / other) and its exact version/hash.
- Whether to execute N0/N1 only, or also N2 feasibility.
- NRTF license/rights/distribution decision.
- NRTF BPB/reconstruction claim policy.
- Whether N3 is deferred until G1-G8 pass (recommended: defer).
- Compute/storage budget for NRTF block.

**No expanded NRTF campaign may execute before owner confirmation of these settings.**