# Workstream D Entry — Evidence Reconciliation Report

**Task ID:** `D_ENTRY_EVIDENCE_RECONCILIATION_001`
**Date:** 2026-12-12
**Status:** RECONCILIATION COMPLETE — NOT AN EXECUTION AUTHORIZATION
**Execution authorized:** NO
**`ODR-D-010`:** `NOT_GRANTED`
**Owner approvals granted:** NONE

---

## 1. What this report does

It reconciles the material technical findings from the two independent Workstream D reviews (`LOCAL_QWEN_REVIEW.md`, `CLOUD_REVIEW.md`) against repository evidence, and produces a corrected technical basis for owner decisions. It treats the reviews as **inputs to be adjudicated**, not votes.

It does **not**: approve any decision, authorize any run, modify any historical evidence, or claim D entry. Every historical artifact named here is preserved unchanged.

**Inputs (controlling):**
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_entry_decision_package/` (all 9 files + manifest)
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_entry_assessment/`
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_independent_review/` (preserved reviews)
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/planning/` (gate lock, risk register, protocol, authorization boundaries, execution plan)
- Phase 9 controlling campaign/model/seed/statistical/interchange artifacts
- Phase 9 Stage C/D execution artifacts and reports
- Phase 10 runtime/telemetry records

**Method:** no majority voting. Each claim is checked against the cited repository location. Where the repository is silent, the item is marked **MISSING EVIDENCE** rather than decided. Where only the owner can decide, it is marked **OWNER DECISION REQUIRED**.

---

## 2. Six-area assessment (index)

| # | Area | Document | Verdict |
|---|---|---|---|
| 1 | Endpoint / estimand | `ENDPOINT_ESTIMAND_REVISED_PROPOSAL.md` | Assessed; Option A rejected; R1 conditional / R2 / R3 proposed |
| 2 | N and seeds | `N_AND_SEED_RECONCILIATION.md` | Assessed; N=5 `[42–46]` authoritative; N=3 ad hoc seeds rejected |
| 3 | Model identity / config | `MODEL_CONFIGURATION_EVIDENCE_INVENTORY.md` | Assessed; partial config + executed artifacts exist; unresolved fields listed |
| 4 | Goose engine feasibility | `GOOSE_ENGINE_FEASIBILITY_ASSESSMENT.md` | Assessed; pilot feasible; campaign not yet |
| 5 | Interchange authority | `INTERCHANGE_AUTHORITY_RECONCILIATION.md` | Assessed; artifacts exist/hashes match; authority absent; wheels-only is a design change |
| 6 | Blocker inventory | `D_BLOCKER_INVENTORY.json` | Assessed; 17 D-relevant open items; 8 omitted by the package added back |

All six areas are assessed and traceable. See §8 for verdict.

---

## 3. Area findings

### Area 1 — Endpoint and estimand

**VERIFIED FACTS**
- Per-token metrics are `NOT_COMPARABLE` across these tokenizers (`CAMPAIGN_CONFIG_V1.json:106-110`; `model_benchmark_config.json:26-29`).
- Same corpus yields 3,301 NRTF vs 9,646 RTF tokens (2.92×) (`INTERCHANGE_MANIFEST.json:31,43`; `STAGE_D_RESULTS.json:25,131`).
- The unresolved candidate is "final test loss / mean difference across 5 seeds" (`STATISTICAL_ANALYSIS_PLAN_V2.json:6-11`), marked `UNRESOLVED_BLOCKING` (`REAL_MODEL_VALIDATION_GATE_LOCK.json:14`).

**TECHNICAL CONCLUSION**
- Package Option A (per-token CE/perplexity) is invalid cross-tokenizer and must be rejected.
- BPB/BPC is a *conditional* remedy, not automatic: it requires a proven token→source alignment. NRTF supports it (normalized roundtrip 1.0); RTF does not (roundtrip 0.0, token-string decode) (`INTERCHANGE_MANIFEST.json:46`; `STAGE_D_LIMITATIONS.md:5`).
- If alignment cannot be proven, the cross-tokenizer loss endpoint is `UNAVAILABLE` and D must use a task endpoint (R2) or be a feasibility study (R3).

**PROPOSED DECISION:** ODR-D-003 selects R1 (conditional on alignment audit), R2, or R3, with the §6 analysis rules attached.

**MISSING EVIDENCE:** approved endpoint record; alignment audit; power/precision analysis; paired-vs-unpaired decision; practical-significance threshold.

**OWNER DECISION:** ODR-D-003.

---

### Area 2 — N and seeds

**VERIFIED FACTS**
- Preregistered design is N=5, seeds 42–46, 10 run slots (`SEED_REGISTRY_V1.json:7-33,34-95`; `CAMPAIGN_CONFIG_V1.json:9-16`; `model_benchmark_config.json:4-11`; `STATISTICAL_ANALYSIS_PLAN_V2.json:9`).
- The amendment preserves those seeds/run slots (`CAMPAIGN_CONFIG_AMENDMENT_V1.json:7-14`).
- The 5-seed campaign is separately blocked while campaign blockers remain unresolved (`REAL_MODEL_VALIDATION_PROTOCOL.md:35`; `RISK_AND_BLOCKER_REGISTER.md:46`).
- The package's N=3 `[42,1337,20261212]` appears only in the package (`D_ENTRY_DECISION_BRIEF.md:38`; `OWNER_DECISION_REGISTER.md:14`; `D_REQUIREMENT_DECISIONS.json:218`); two seeds have no registry entry.

**TECHNICAL CONCLUSION**
- N=5 `[42–46]` is authoritative. N=3 with new seeds is a protocol deviation, not a defensible effect-estimation design.
- Runtime is not the binding constraint (300-step run = 4.2–15.7 s; `STAGE_D_RESULTS.json:105,213`). Validity and blockers are.

**PROPOSED DECISION:** S1 (N=5 `[42–46]`) or S2 (N=3 pilot with `[42,43,44]`, explicitly labelled, no effect claim). Reject ad hoc seeds.

**MISSING EVIDENCE:** D-authorization fixing N/seed; power/variance estimate; amendment record for any reduction.

**OWNER DECISION:** ODR-D-005.

---

### Area 3 — Model identity and configuration

**VERIFIED FACTS**
- A partial Phase 9 config exists and is pinned by SHA-256 `93f1f710...` (`model_benchmark_config.json`; `CAMPAIGN_CONFIG_V1.json:58`).
- Verified values: d_model 16, n_heads 2, d_ff 32, seq 48, 1 block, f64, SGD-momentum lr 0.03, momentum 0.9, grad_clip 1.0, 300 steps, batch 1 seq/step, vocab 37 (`model_benchmark_config.json:12-25`; `CAMPAIGN_CONFIG_V1.json:55-85`).
- Executed artifacts exist: NRTF checkpoint `3abbcadb...`, RTF checkpoint `352c24e6...`, each n=4,245 params; corpus `869cb633...` (`stage_d/checkpoints/*.sha256`; `STAGE_D_RESULTS.json`).
- Unresolved fields: initialization, LR schedule, eval cadence, checkpoint frequency, stop criteria, engine identity, hardware, determinism (`CAMPAIGN_CONFIG_AMENDMENT_V1.json:15-99`).

**TECHNICAL CONCLUSION**
- The package claim "no model/training config record exists" is false. Status is `PARTIAL — amend, do not invent`.
- Three identities must be distinguished: tokenizer identity (resolved), checkpoint identity (resolved for the single run), engine/model-spec identity (**missing**).

**PROPOSED DECISION:** amend the existing config; fix unresolved fields; pin engine identity separately; add stop criteria; attach engine-feasibility determination.

**MISSING EVIDENCE:** engine identity hash; initialization scheme; schedule; eval/checkpoint cadence; stop criteria/max wall-clock; hardware lock.

**OWNER DECISION:** ODR-D-004, ODR-D-009.

---

### Area 4 — Goose engine feasibility

**VERIFIED FACTS**
- Goose executed an actual Transformer forward/backward/SGD training loop; Python did not train (`GOOSE_STAGE_C_TRAINING_REPORT.md:3`; architecture `GOOSE_STAGE_C_ARCHITECTURE_REPORT.md:6-14`).
- Stage D trained both tokenizer pipelines and reloaded checkpoints in fresh processes (`STAGE_D_RESULTS.json:45-226`).
- No GPU/CUDA/BLAS evidence, no JIT threads, no C compiler (`GOOSE_CAPABILITY_AND_TRAINING_FEASIBILITY_REPORT.md:73-86,139-140`).
- Checkpoint/data persistence crosses a Goose→stdout→Python harness boundary (`GOOSE_STAGE_C_CHECKPOINT_REPORT.md:4,10`; `STAGE_D_LIMITATIONS.md:3`).

**TECHNICAL CONCLUSION**
- The cloud review's F9 basis is outdated: a tiny Transformer *has* run. The accurate status is "demonstrated once at tiny scale; not established for a controlled multi-seed campaign."
- A bounded tiny-CPU feasibility pilot is technically possible.
- A controlled campaign additionally requires pinned engine identity, Goose-level determinism, and a controlled I/O boundary.

**PROPOSED DECISION:** treat Goose as feasible for a pilot, not a campaign; rewrite determinism policy for Goose (not PyTorch); any run separately authorized.

**MISSING EVIDENCE:** engine identity; Goose RNG interface; isolated memory telemetry; GPU path (if claimed).

**OWNER DECISION:** ODR-D-006, ODR-D-009.

---

### Area 5 — Interchange authority

**VERIFIED FACTS**
- `nrtf_encoded.json` SHA-256 `c5b197e4...` and `rtf_encoded.json` SHA-256 `2a6d30a7...` exist on disk and match the recorded values (`CAMPAIGN_CONFIG_V1.json:23-24,32-33`; `INTERCHANGE_MANIFEST.json:31,43`; recomputed 2026-12-12).
- `CAM-RTF-AUTH` is `PROPOSED_REQUIRES_APPROVAL`; `IR-C2-011` is `NOT_VERIFIED` (`RISK_AND_BLOCKER_REGISTER.md:12,21`).
- No authority/equivalence record exists.

**TECHNICAL CONCLUSION**
- The package claim "no interchange artifact set identified" is false. Artifacts exist; authority does not.
- "Wheels-only" is a design change that supersedes the Phase 9 inputs; it must be recorded as such with disclosed comparability loss.
- BPB/BPC and historical comparability both depend on whether the recorded vs regenerated stream is used.

**PROPOSED DECISION:** I1 (authorize recorded artifacts) or I2 (regenerate from pinned wheels and formally supersede); either way, record the adapter version/hash and IR-C2-011 disposition.

**MISSING EVIDENCE:** authority record; equivalence verification; supersession/scope-out record.

**OWNER DECISION:** ODR-D-007, ODR-D-008.

---

### Area 6 — Blocker inventory

**VERIFIED FACTS**
- The register lists 14 carried-forward blockers (`RISK_AND_BLOCKER_REGISTER.md:10-24`).
- The package dispositioned only 6, omitting `BDC-006`, `IR-C2-013`, `IR-C2-014`, `IR-C2-015`, `IR-C3-004`, `IR-C3-005`, `IR-C3-008`, `IR-C3-009`.
- Corrected statuses: `IR-C2-015`, `IR-C3-004`, `IR-C3-005` = `PARTIALLY_REMEDIATED`; `IR-C3-008` = `BLOCKING`; only these three are partially remediated, not blocking.
- The amendment has 14 fields = 8 `PROPOSED_REQUIRES_APPROVAL` + 5 `REQUIRES_ADDITIONAL_EVIDENCE` + 1 `UNRESOLVED_BLOCKING` (`CAMPAIGN_CONFIG_AMENDMENT_V1.json:101-106`).

**TECHNICAL CONCLUSION**
- D-REQ-004 cannot be satisfied by the package's six-item list. All D-relevant blockers must be dispositioned.
- C-only tracks (calibration, quiet-window, OD-05, RUN_002, pilot, publication) are correctly excluded by `WORKSTREAM_C_EXIT_ASSESSMENT.md:45`; the campaign blockers are not.

**PROPOSED DECISION:** use `D_BLOCKER_INVENTORY.json` as the complete disposition list.

**MISSING EVIDENCE:** specific defect text for `IR-C2-013`, `IR-C2-014`, `IR-C3-008` (register only says "blocking").

**OWNER DECISION:** ODR-D-001..009 (blocker disposition).

---

## 4. Reconciliation of material findings

| # | Finding | Origin | Adjudication | Basis |
|---|---|---|---|---|
| 1 | Per-token CE/perplexity invalid cross-tokenizer | Cloud F1 | **UPHELD** | `CAMPAIGN_CONFIG_V1.json:107`; `model_benchmark_config.json:27`; 3,301 vs 9,646 tokens |
| 2 | Fixed 300-step budget does not hold source exposure constant | Cloud F2 | **UPHELD in substance; arithmetic corrected** | Fixed steps × 1 seq/step × 251 train sequences ⇒ equal *sequence*-epochs (≈1.195), but unequal *token* exposure because mean seq length is 9.17 vs 26.79 (`STAGE_D_RESULTS.json:27,133`). The 14,400 figure is the padded 48-context upper bound, not consumed tokens. |
| 3 | D-REQ-004 blocker inventory incomplete | Cloud F3 | **UPHELD** | `RISK_AND_BLOCKER_REGISTER.md:11-19`; 8 omitted IDs |
| 4 | "No model/config exists" false | Cloud F4 | **UPHELD and extended** | Config + executed checkpoints/results exist (`stage_d/checkpoints/*`; `STAGE_D_RESULTS.json`) |
| 5 | "No interchange artifacts exist" false | Cloud F5 | **UPHELD** | Hashes match on disk |
| 6 | D-REQ-009 internal contradiction | Cloud F6 | **UPHELD** | `D_REQUIREMENT_DECISIONS.json:200` vs `D_GATE_REQUIREMENT_MATRIX.json:144` |
| 7 | Determinism policy mismatched to Goose | Cloud F7 | **UPHELD** | `RUNTIME_AND_DETERMINISM_DECISION.md:25-27`; `CAMPAIGN_CONFIG_V1.json:99-102` |
| 8 | N=3 conflicts with preregistered N=5 | Cloud F8 | **UPHELD** | Seed registry/config/amendment |
| 9 | Goose engine feasibility omitted / Transformer only partially verified | Cloud F9 | **PARTIALLY CORRECT** | Omission upheld; "only linear regression" is outdated — Stage D trained a Transformer (`GOOSE_STAGE_C_TRAINING_REPORT.md:3`) |
| 10 | B summary "68/70 each" imprecise | Cloud F10 | **UPHELD** | NRTF 68 pass/1 failed/1 N/A (`WORKSTREAM_B_SUMMARY.json:35-38`) |
| 11 | C waiver rationale too broad | Cloud F11 | **UPHELD** | `RISK_AND_BLOCKER_REGISTER.md:33-36` |
| 12 | "Can be satisfied with existing evidence" is a category error | Cloud F12 | **UPHELD** | Review/waiver are new governance acts |
| 13 | Endpoint record incomplete vs statistical plan | Cloud F13 | **UPHELD** | `STATISTICAL_ANALYSIS_PLAN_V2.json:42-74` |
| 14 | C waiver should be denied outright | Qwen SR-Q1 | **NOT RETAINED as a repository requirement** | Gate permits review *or* waiver (`REAL_MODEL_VALIDATION_GATE_LOCK.json:20`); owner choice |
| 15 | Proposals contradict the lock | Qwen | **NOT RETAINED** | Package is explicitly non-authorizing (`D_ENTRY_DECISION_BRIEF.md:4,12,39`) |
| 16 | Package hash manifest intact | Cloud F14 | **UPHELD (positive control)** | Recomputed; this reconciliation did not modify the package |

---

## 5. Corrections to the package (for the revised brief)

1. Replace "no model/training config exists" with "partial Phase 9 config + executed single-run artifacts exist; D config not fixed."
2. Replace "no interchange artifact set identified" with "exact artifacts exist with matching hashes; authority is absent."
3. Expand D-REQ-004 from 6 to 14 carried-forward blockers plus 3 D risks.
4. Reject Option A endpoint; adopt R1/R2/R3.
5. Replace N=3 ad hoc seeds; adopt S1 or S2.
6. Correct B counts to NRTF 68/1/1.
7. Rewrite determinism policy for Goose.
8. Add engine-feasibility and engine-identity fields to D-REQ-006.

---

## 6. Corrections to the two reviews

- **Cloud review:** two errata are correct (E1: 14 amendment fields, not 13; E2: only `IR-C3-008` is `BLOCKING` among that group). Its F2 arithmetic should be replaced with the measured sequence-length/token-exposure statement. Its F9 basis should be updated to acknowledge the actual Stage D Transformer run.
- **Qwen review:** its substantive table is captured, but its "Line 44"/"Line 12"/"Line 20-24" citations are not self-locating; they resolve to `RISK_AND_BLOCKER_REGISTER.md`. Its "wheels map to CAM-HW" claim is a category error. Its "waiver denied" position is a policy preference, not a repository requirement. The capture is truncated after the table and is not a complete review.

---

## 7. Remaining owner decisions

All of `ODR-D-001..009` remain `PENDING`. `ODR-D-010` remains `NOT_GRANTED`. The corrected recommendations are in `REVISED_OWNER_DECISION_BRIEF.md`.

---

## 8. Verdict

```
D_ENTRY_RECONCILIATION_COMPLETE
```

Rationale: all six required areas were assessed; every conclusion cites an exact evidence path and line/field reference; verified facts, technical conclusions, proposed decisions, missing evidence, and owner decisions are separated; both reviews and all historical artifacts are preserved byte-for-byte; and no execution or approval was granted.

This verdict means **reconciliation is complete**, not that D entry is satisfied. D entry remains **closed** pending owner decisions.

---

## 9. Integrity

The 8 documents of this reconciliation are listed in `MANIFEST.sha256` (the manifest is the ninth output and canonically cannot hash itself). Historical inputs were read only and were not modified. The decision-package manifest and both reviews remain intact.
