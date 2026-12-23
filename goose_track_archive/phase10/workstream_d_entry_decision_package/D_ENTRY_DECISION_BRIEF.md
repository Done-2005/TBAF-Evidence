# Workstream D Entry Decision Brief

**Date:** 2026-12-12
**Status:** PREPARED_FOR_OWNER_REVIEW — NOT AN EXECUTION AUTHORIZATION
**Inputs (controlling):**
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_exit_assessment_2026-12-11/` (`EXIT_ASSESSMENT_COMPLETE`)
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_entry_assessment/` (`D_ENTRY_ASSESSMENT_COMPLETE`)
- D gate: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/planning/pre_execution_locks/REAL_MODEL_VALIDATION_GATE_LOCK.json` (LOCKED_FOR_FUTURE_EXECUTION_AUTHORIZATION)

## What this package is

A single consolidated owner-review package for D-REQ-002..D-REQ-011. It proposes minimum defensible decisions where evidence allows, and marks decisions that require owner input. It does **not** grant owner approval and does **not** authorize Workstream D execution.

## Current gate state

| Req | Status | Owner decision needed |
|---|---|---|
| D-REQ-001 tokenizer provenance/functional | PASS (technical evidence exists) | Confirm acceptance of B contract-limited observations |
| D-REQ-002 B evidence reviewed | Evidence exists, review not recorded | Accept/reject B evidence for D entry |
| D-REQ-003 C evidence reviewed or waived | Evidence exists, no D-scope review/waiver | Review-accept for D scope OR explicit waiver |
| D-REQ-004 campaign/config blockers dispositioned | Not dispositioned | Disposition per D-relevant blocker |
| D-REQ-005 endpoint/estimand fixed+approved | Missing | Approve endpoint/estimand |
| D-REQ-006 model identity + full training config fixed | Missing | Provide/fix model identity/hash + full config |
| D-REQ-007 hardware/runtime/determinism policy recorded | Partial evidence, not fixed | Approve runtime target + gap acceptance + determinism policy |
| D-REQ-008 RTF interchange authority / exact artifact set | Missing | Scope to A-verified wheels only OR name interchange set + authority |
| D-REQ-009 historical vs regenerated interchange semantic equivalence | NOT_VERIFIED (IR-C2-011) | Scope out (if wheels-only) OR require verification |
| D-REQ-010 fixed N and seeds | Missing | Approve N + seed list |
| D-REQ-011 separate human D execution authorization | Missing | Separate authorization AFTER 002-010 resolved |

## Recommended minimum owner decisions (consolidated)

1. **Accept D-REQ-001/002 evidence** (A/B verified; B observations non-defect/documented).
2. **Waive/review-accept C for D-entry scope** (C is descriptive/inconclusive; D has own endpoint; do not import RUN_002/calibration gates).
3. **Scope D to A-verified tokenizer wheels only** (RTF `e1ffdb9...`, NRTF `ce475cd...`); explicitly scope out interchange-artifact authority and IR-C2-011 semantic equivalence for this D. This removes D-REQ-008/009 as execution blockers for a wheels-only D.
4. **Approve endpoint/estimand**: primary = eval cross-entropy loss + perplexity on fixed held-out split; estimand = paired within-seed difference (NRTF minus RTF), descriptive (small N). (See proposal.)
5. **Fix model identity + full training config** (owner input required; cannot be invented).
6. **Approve runtime/determinism policy**: this MSI machine (Win11 26300, i5-13420H, RTX 3050 6GB, Python 3.12.10, torch 2.13.0+cu130), max 1 concurrent run, fixed seeds, deterministic flags where feasible; accept recorded gaps.
7. **Approve N=3 seeds [42, 1337, 20261212]** (smallest defensible, descriptive) or choose N=5.
8. **After 1-7 recorded**: issue separate D execution authorization (not this document).

## What remains genuinely blocking even after this package

- Owner must provide/fix **model identity + complete training config** (D-REQ-006) — no existing evidence can supply this.
- Owner must grant explicit approvals/authorization (D-REQ-002/003/004/005/007/008/009/010/011).
- No training/inference may run before separate D execution authorization.

## Key evidence line references (exact)

- `planning/pre_execution_locks/REAL_MODEL_VALIDATION_GATE_LOCK.json`: `deferred_to_separate_d_execution_authorization.sample_count_N` = UNRESOLVED; `seed_list` UNRESOLVED; `model_identity` UNRESOLVED; `training_configuration` UNRESOLVED; `primary_endpoint_estimand` UNRESOLVED_BLOCKING; `rtf_interchange_authority` PROPOSED_REQUIRES_APPROVAL; `hard_gates_before_d_execution` lists 9 gates.
- `planning/RISK_AND_BLOCKER_REGISTER.md`: IR-C2-011 line 12 ("Semantic equivalence historical vs regenerated interchange not verified."); CAM-ENDPOINT line 20; CAM-RTF-AUTH line 21; CAM-GOOSE-IDENT line 22; CAM-HW line 23; CAM-DET line 24; gate note line 44 ("No training validation execution while CAM-* blockers and D prerequisites unresolved").
- `planning/REAL_MODEL_VALIDATION_PROTOCOL.md`: "Status: PLANNING ONLY. NOT AUTHORIZED FOR EXECUTION." / hard prerequisites / "Separate explicit human authorization..." / "This protocol does **not** authorize execution."
- `workstream_a/WORKSTREAM_A_SUMMARY.json`: `"verdict": "WORKSTREAM_A_VERIFIED"`, RTF wheel `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64`, NRTF wheel `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17`.
- `workstream_b/WORKSTREAM_B_SUMMARY.json`: `"verdict": "WORKSTREAM_B_VERIFIED"`, `"regression": {"baseline": "58/58", "observed": "58/58", "deltas": 0}` for both; unresolved_failures 0.
- `workstream_c/WORKSTREAM_C_SUMMARY.json`: `"verdict": "WORKSTREAM_C_INCONCLUSIVE"`, `"winner_declared": false`, `"inconclusive_cell_metric_count": 108`, `"invalid_commands": 0`.
- `workstream_c_exit_assessment_2026-12-11/WORKSTREAM_C_EXIT_ASSESSMENT.md`: `"Verdict: `EXIT_ASSESSMENT_COMPLETE`"`; boundaries preserved (calibration NOT_AUTHORIZED, PILOT NOT_GRANTED, RUN_002 NONE, D/E NOT_STARTED).
- `workstream_d_entry_assessment/D_GATE_REQUIREMENT_MATRIX.json`: D-REQ-001 PASS_TECHNICAL_EVIDENCE_EXISTS; D-REQ-002..011 missing/review-not-recorded/not-dispositioned.

## Boundaries

No training/inference. No benchmarks/calibration. No dataset/model/tokenizer/spec modification. No rebuilds/installations. No Git commit/publish. No historical evidence/manifests changed. Ollama not connected to RTF experiments.
