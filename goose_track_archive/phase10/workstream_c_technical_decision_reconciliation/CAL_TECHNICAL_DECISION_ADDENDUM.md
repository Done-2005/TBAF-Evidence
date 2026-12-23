# CAL Technical Decision Addendum (Reconciliation)

Record UTC: 2026-12-11T01:39:54.444745Z
Scope: documentary reconciliation of CAL-001..CAL-008 proposals using supplied technical-review decisions. **No calibration executed. No approvals granted.**

## Authority / boundary
- This addendum is a **versioned technical reconciliation record** only. It does **NOT** mark the original protocol-owner register as approved.
- Original register remains unchanged: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_protocol_owner_decisions/PROTOCOL_OWNER_DECISION_REGISTER.json` (manifest `76bd97436efbb22b1039a4f4720da85e08a96ed9220d9fd5e4670e0a57a88cf4`, status `PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION`).
- Formal approval still requires an explicit authorized project/protocol-owner (human) decision record. Assistant/delegated technical acceptance is not human/legal signature and not execution authorization.
- Preserved boundaries: `PILOT_AUTHORIZATION=NOT_GRANTED`, `RUN_002_AUTHORIZATION=NONE`, Workstream D/E `NOT_STARTED`.

## Baseline evidence (verified, read-only)
- Owner review package manifest: `9ae63488e1852a94e0bccd7133f3629791c01204f4b6d1a1110ed7499d351c55`
- Calibration decision package manifest: `e2fc7465db7eb4ddc69766e99aa9e93c590aad479ab47c727b6fe4ddef9805be`
- Precalibration blocker closure manifest: `f9af398401bf1fbf915b6fa649ae4946db52bf5198151751db37dd3eac43b9f2`
- Post-smoke readiness manifest: `be8549e3adb702510069230ae4fe32994a00d4025141c201a246c2f60b5d6d3e`
- PDH path correction manifest: `d147d9a2b924dc5c215f057e10ede3ebe50ee8663eeb09cb1795377d915ba503`
- Runtime/corpus closure manifest: `ce2c86dd2b3f439d6c717e1f1828826804593ddd8201494d20424adda1abe3b5`
- Controlling lock SHA-256: `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5` (unchanged)
- `run002_drift.py` SHA-256: `abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70` (unchanged)

## Reconciled technical dispositions (conditional; pending formal approval)

| ID | Original proposal (preserved) | Reconciled technical disposition | Formal approval status |
|---|---|---|---|
| CAL-001 | 3 runs x 120 samples (360) @1.0s; min 2x60 marked REDUCED_CONFIDENCE | **Standard requirement:** 3 independent runs x 120 monotonic 1s samples (360 total), separate raw JSONL+manifest per run. **2x60 is REDUCED_CONFIDENCE only and NEVER a standard PASS** (may be recorded only if explicitly authorized as reduced-confidence evidence; does not satisfy standard PASS). | PENDING formal project/protocol-owner approval |
| CAL-002 | 1.0s interval, 120s/run, ~6-8 min total | **Adopt as proposed:** sampling interval 1.0s monotonic; per-run duration 120s; total ~6-8 min incl. 3 runs + brief pauses. | PENDING formal approval |
| CAL-003 | resolution <=0.001s; consistency within 0.5% or 250ms over 60s (whichever larger) | **Adopt as proposed:** report monotonic/perf_counter resolution; require <=0.001s. Consistency: monotonic-vs-perf_counter elapsed delta over 60s agrees within 0.5% or 250ms (whichever larger); else BLOCKED. | PENDING formal approval |
| CAL-004 | per-sample tick_delta_s + full distribution stats + raw retained | **Adopt as proposed:** tick_delta_s = actual_t_s - scheduled_t_s (monotonic). Report n, missing, min, max, mean, median, p95, p99, max_abs, stddev; plus inter-sample interval stats. Retain raw per-sample values. | PENDING formal approval |
| CAL-005 | overhead = actual_end_t_s-actual_start_t_s; pass p95<=200ms max<=500ms @1s | **Adopt as proposed:** measure overhead actual_end_t_s-actual_start_t_s. Report min/max/mean/p95/max. Proposed pass: p95 <=200ms, max <=500ms at 1s interval (BLOCKED if exceeded). | PENDING formal approval |
| CAL-006 | 0 missing clock timestamps; <=1 timing-gap sample/run only if max_abs <=2x approved max_tick_delta_s and cause recorded | **Reconciled rule:** Missing clock timestamp = FAIL/BLOCKED (0 allowed). Timing gap = abs(tick_delta_s) > 0.100s (calibration-scope max_tick_delta_s). Allow at most 1 timing-gap sample per run only if abs tick_delta_s <= 0.250s and cause is recorded; else FAIL/BLOCKED. (Resolves 2x ambiguity by fixing absolute cap at 0.250s.) | PENDING formal approval |
| CAL-007 | pass if a-g including p95<=0.100s max<=0.250s, >=3 runs x >=120 samples, runtime freeze ref present/env unchanged | **Reconciled PASS (calibration-scope):** PASS only if (a) clock resolution <=1ms monotonic+perf_counter; (b) consistency within CAL-003; (c) missing clock timestamps=0; (d) p95 abs tick_delta_s <=0.100s and max abs tick_delta_s <=0.250s; (e) p95 overhead <=200ms max <=500ms; (f) >=3 runs completed with >=120 samples each (2x60 is REDUCED_CONFIDENCE, never standard PASS); (g) runtime freeze ref present and env unchanged. Any FAIL => BLOCKED/FAIL. | PENDING formal approval |
| CAL-008 | invalidate on missing artifact/hash mismatch, env change, wrong machine, clock-domain mismatch, missing timestamps, criteria fail, stale (>30 days or any env change) | **Adopt as proposed:** invalidate when required raw artifact missing/hash mismatch; runtime freeze ref missing or env changed (package/driver/OS/Python/power-plan/hardware/collector impl change); wrong machine; clock-domain mismatch; missing timestamps; criteria fail; stale (>30 days or any env change, whichever first). | PENDING formal approval |

## Explicit dependency resolution (CAL-006 / CAL-007 / max_tick_delta_s)

- **Calibration-scope binding (conditional):** `max_tick_delta_s = 0.100s` is the calibration-scope tick-delta bound used by CAL-006/CAL-007 **only if formally approved**. This does **not** amend the C-R3.9 controlling lock and does **not** silently promote the existing `run002_drift.py` code default into an approved controlling-protocol threshold.
- **CAL-006 dependency:** "approved max_tick_delta_s" means this calibration-scope bound after formal approval. Until approved, CAL-006 numeric evaluation is **BLOCKED/UNAPPROVED** (no live calibration). The reconciled text removes the "2x approved max_tick_delta_s" ambiguity by also setting absolute max cap = 0.250s.
- **CAL-007 dependency:** uses the same calibration-scope 0.100s p95 / 0.250s max bounds and requires CAL-003/CAL-005 satisfaction and 3x120 standard runs.
- **CAL-001/CAL-007 conflict resolved:** 3x120 = standard PASS requirement. 2x60 = REDUCED_CONFIDENCE only, never standard PASS, and only if explicitly authorized/recorded as reduced-confidence.

## Invalidation / consistency notes (document consistency)
- CAL-001/CAL-007 reduced-confidence conflict: **resolved in this addendum** (2x60 never PASS).
- CAL-006/CAL-007 timing-gap threshold conflict (2x ambiguity): **resolved** (timing gap >0.100s; allowed only 1 sample/run if <=0.250s and cause recorded).
- max_tick_delta_s approval dependency: **explicitly conditional** (calibration-scope binding pending formal approval; no controlling-lock amendment).
- STOP-006 STOP/DEFER wording: **flagged for owner text cleanup** (see blocker status). Recommended interpretation: STOP live calibration; DEFER only the legal/admin clearance decision record. No execution.
- Missing approved specification hash: **unresolved** (spec remains draft/unapproved; no approved-spec hash exists). 
- Delegated approval scope limitation: **preserved** (narrow technical C-R3.9 addendum acceptance only; not human/legal signature; not CAL approval; not execution authorization).
- Corpus manifest transcription note ambiguity: **flagged** (see blocker status) - actual files/sidecar reported as matching in closure record; historical note text is confusing/stale and must not be silently rewritten.

## What this addendum does NOT do
- Does not approve CAL-001..CAL-008.
- Does not authorize calibration, QW, OD-05, benchmark, RUN_002, pilot, training, inference, or Workstream D/E.
- Does not modify controlling lock, `run002_drift.py`, or historical evidence.
