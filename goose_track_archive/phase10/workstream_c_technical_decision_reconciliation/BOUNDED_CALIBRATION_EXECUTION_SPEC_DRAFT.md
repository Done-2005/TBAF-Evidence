# BOUNDED CALIBRATION EXECUTION SPEC DRAFT

Record UTC: 2026-12-11T01:43:02.072631Z
Status: **DRAFT — NOT APPROVED — NOT EXECUTION AUTHORIZATION**
Scope: bounded live calibration specification only. No calibration/QW/OD-05/benchmark/RUN_002/pilot/training/inference performed.

## 0. Authority and controlling references (verified, read-only)
- Controlling benchmark lock (unchanged): `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json` SHA-256 `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5`
- `run002_drift.py` (unchanged): `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_drift.py` SHA-256 `abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70`
- CAL technical decision addendum: `.../workstream_c_technical_decision_reconciliation/CAL_TECHNICAL_DECISION_ADDENDUM.md` SHA-256 `1a52816b59ea57be05ede22091a4ff3410f514bc5841df17e22d56e71eb9f489`
- CAL decision reconciliation: `.../CAL_DECISION_RECONCILIATION.json` SHA-256 `6f224579b0e89cfe899fcd1eb695e46addfde7885d3f082d7900089034f0a4d7`
- Runtime reproducibility evidence: `.../RUNTIME_REPRODUCIBILITY_EVIDENCE.md` SHA-256 `bcd4864156bc1a65be911c6e29e353b891ddc5fc61a91c8f2ecd0585a21cc7b9`
- Runtime inventory: `.../RUNTIME_REPRODUCIBILITY_INVENTORY.json` SHA-256 `1ff5a0bc6181000f8dc209b825902da147d26059d29598a20522e7d788e2edda`
- Runtime freeze recommendation: `.../RUNTIME_FREEZE_RECOMMENDATION.md` SHA-256 `4c174e6aae978dfdae31f460abf502cec4d73931be545e849b2cc6a312eb799c`
- Original CAL stop conditions (unchanged): `.../workstream_c_calibration_decision_package/CALIBRATION_STOP_CONDITIONS.json` SHA-256 `5b06c3d3f38ce38fb0b10424a084a6e4805105be303bb010e8702f3464dea27c`
- Original resource budget proposal (unchanged): `.../workstream_c_precalibration_blocker_closure/CALIBRATION_RESOURCE_BUDGET_PROPOSAL.md` SHA-256 `1360f440f2d60a6f39f1654c484c449458d94f1452f8c8ba3b41196db7bc36ce`
- Original protocol-owner decision register (unchanged): `.../workstream_c_protocol_owner_decisions/PROTOCOL_OWNER_DECISION_REGISTER.json` manifest `76bd97436efbb22b1039a4f4720da85e08a96ed9220d9fd5e4670e0a57a88cf4` (PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION)

**No threshold in this spec is silently inherited from code defaults.** `run002_drift.py` default `max_tick_delta_s=0.1` is a code default, NOT an approved controlling-protocol threshold. The 0.100s value is used here only as a **calibration-scope binding conditional on formal approval** (see §8/§15).

## 1. Purpose and scope
Purpose: define the minimal bounded procedure to collect raw timing/overhead evidence for the existing Windows monitoring path so approved CAL decisions can be evaluated. 
In scope: monotonic clock sanity, scheduler tick jitter/delta, collector overhead, missing-sample/timing-gap handling, evidence/manifest production, abort/cleanup.
Out of scope (HARD STOP if encountered): quiet-window capture, OD-05 measurement, continuous/periodic monitoring, benchmark, RUN_002, pilot, training, inference, Workstream D/E, code/protocol/lock changes.

## 2. Target machine and runtime identity (captured; not frozen/approved)
- Target: MSI Thin 15 B13UDX (MSI), Windows 11 Home Single Language 10.0.26300 Build 26300 64-bit.
- CPU: 13th Gen Intel Core i5-13420H (8C/12T). RAM: 16,869,146,624 B. BIOS: E16R8IMS.70A.
- GPU: NVIDIA GeForce RTX 3050 6GB Laptop GPU (nvidia-smi driver 621.14, CUDA UMD 13.5; WMI driver 32.0.16.2114); Intel UHD 32.0.101.6078.
- Python: CPython 3.12.10, pip 25.0.1, pytest 9.2.0.
- Power plan: Balanced (381b4222-f694-41f0-9685-ff5bb260df2e). Battery/AC WMI at capture: BIF0_9, BatteryStatus 2, EstChargeRemaining 94%.

### 2.1 Runtime/hardware limitations (must be disclosed; do not claim freeze approved)
- Bare-metal, **non-immutable** environment (no image/container/VM digest).
- No authoritative RUN_002 dependency lock approved (read-only pip list/freeze hashes captured only).
- No immutable image digest.
- No standalone CUDA toolkit captured (torch-bundled CUDA build + driver UMD only).
- No wheel-origin hashes (dist-info RECORD hashes only).
- Limited thermal/performance telemetry (WMI thermal zone unavailable; vendor performance mode/charger wattage/throttle not fully captured).
- **Runtime freeze is NOT approved.** Calibration (if later authorized) requires an explicit runtime-freeze or formally accepted-risk decision.

## 3. Calibration run structure (standard vs reduced-confidence)
### Standard (required for standard PASS)
- **3 independent runs × 120 samples per run** (360 total) at 1.0s monotonic interval.
- Per-run duration: 120s.
- Separate raw JSONL and separate manifest per run.
- Brief pauses between runs allowed (<=120s) within total wall-clock cap; no monitoring outside run windows.

### Reduced-confidence (never standard PASS)
- 2 runs × 60 samples **only if explicitly permitted and recorded** by authorized owner in the authorization record.
- Must be labeled `REDUCED_CONFIDENCE` in run metadata and final report.
- **MUST NEVER be classified as standard PASS.** Even if all measured values pass thresholds, outcome is at most `REDUCED_CONFIDENCE_PASS` (non-standard) and is not a standard calibration PASS.

## 4. Sampling schedule and monotonic clock requirements
- Monotonic clock domain: `time.monotonic()` (or equivalent monotonic source) for schedule/actual timestamps. `time.perf_counter()` may be recorded for consistency check.
- Schedule: fixed 1.0s interval, 120 ticks per standard run.
- Record scheduled_t_s and actual_t_s per sample (monotonic domain). No wall-clock timestamps used for tick-delta math.
- No external NTP/clock reference required; consistency is internal monotonic-vs-perf_counter per CAL-003.

## 5. Clock resolution and consistency checks (CAL-003)
- Report monotonic and perf_counter resolution.
- **Required:** resolution <= 0.001s for both.
- Consistency check over 60s: monotonic-vs-perf_counter elapsed delta agrees within **0.5% or 250ms (whichever larger)**; else BLOCKED/FAIL.
- Clock-domain mismatch/missing timestamps => INVALID/FAIL per stop conditions.

## 6. Raw sample schema (minimum required fields)
Each raw JSONL line (one per sample) MUST include:
- `run_id` (string), `run_index` (1-based), `sample_index` (1-based)
- `scheduled_t_s` (float, monotonic), `actual_t_s` (float, monotonic)
- `actual_start_t_s`, `actual_end_t_s` (float, monotonic; overhead window)
- `tick_delta_s` = `actual_t_s - scheduled_t_s`
- `interval_s` (actual_t_s - previous actual_t_s; null for first sample)
- `collector_status` (enum: `OK` | `UNAVAILABLE` | `ERROR` | `TIMEOUT`)
- `collector_name` (string), `collector_elapsed_ms` (float)
- `value` (object/null) — real measured fields only
- `error` (string/null), `error_type` (string/null)
- `notes` (string/null)
- `clock_domain` = `monotonic` (and optional `perf_counter_t_s`)

Per-run metadata record (first line or sidecar JSON) MUST include: target identity, Python version, runtime inventory ref/hash, spec ref/hash, decision/addendum ref/hash, start/end UTC, interval_s, planned_samples, run_mode (`STANDARD` or `REDUCED_CONFIDENCE`), operator, authorization ref.

**No fabricated zeros:** unavailable telemetry must be `UNAVAILABLE`/`ERROR`/`TIMEOUT` with null/omitted value; never numeric zero substituted.

## 7. Tick-delta and interval calculations
- `tick_delta_s = actual_t_s - scheduled_t_s` (seconds, monotonic).
- `abs_tick_delta_s = abs(tick_delta_s)`.
- `interval_s = actual_t_s[n] - actual_t_s[n-1]` for n>1.
- Overhead per sample: `overhead_s = actual_end_t_s - actual_start_t_s`; `overhead_ms = overhead_s * 1000`.
- All calculations use raw recorded monotonic values; no rounding before storage.

## 8. Summary statistics (required per run and consolidated)
For tick_delta_s / abs_tick_delta_s and interval_s and overhead_ms report: `n`, `missing_clock_timestamps`, `missing_samples`, `min`, `max`, `mean`, `median`, `p95`, `p99`, `max_abs` (tick delta), `stddev`. Retain raw per-sample values.
Also report: planned_samples, collected_samples, timing_gap_count (samples where abs_tick_delta_s > 0.100s), max_gap_abs_s, gap_causes.

## 9. Sampling overhead measurement (CAL-005)
- Measure per-sample overhead as `actual_end_t_s - actual_start_t_s` (ms reported).
- Proposed pass (calibration-scope, conditional on approval): **p95 <= 200ms, max <= 500ms** at 1s interval.
- Exceeding bound => FAIL/BLOCKED.

## 10. Missing-sample and timing-gap handling (CAL-006, reconciled)
- Missing clock timestamp (scheduled or actual unavailable): **0 allowed**. Any missing clock timestamp => FAIL/BLOCKED.
- Missing collector sample/failure: counted and reported; impacts pass/fail per criteria.
- Timing gap: `abs(tick_delta_s) > 0.100s` (calibration-scope max_tick_delta_s, conditional on approval).
- Allowed: **at most 1 timing-gap sample per run only if abs(tick_delta_s) <= 0.250s and cause is recorded**; else FAIL/BLOCKED.
- No silent drop/retry hiding gaps.

## 11. Pass/fail criteria (CAL-007, reconciled; calibration-scope, conditional on formal approval)
Standard PASS requires ALL of:
- (a) clock resolution <=1ms for monotonic + perf_counter;
- (b) consistency within CAL-003 (§5);
- (c) missing clock timestamps = 0;
- (d) p95 abs tick_delta_s <= **0.100s** and max abs tick_delta_s <= **0.250s**;
- (e) p95 overhead <= 200ms and max overhead <= 500ms;
- (f) >=3 runs completed with >=120 samples each (standard mode). **2x60 is REDUCED_CONFIDENCE only, never standard PASS**;
- (g) runtime freeze ref present and env unchanged.

Outcomes (explicit): `PASS` (standard only), `REDUCED_CONFIDENCE_PASS` (non-standard, only if explicitly authorized), `FAIL`, `INVALID`, `ABORTED`, `BLOCKED_PRESTART`. A failed/incomplete/aborted run MUST NOT be reported as PASS.

## 12. Runtime/environment invalidation (CAL-008)
Invalidate calibration evidence when: required raw artifact missing/hash mismatch; runtime freeze ref missing or env changed (package/driver/OS/Python/power-plan/hardware/collector impl change); wrong machine; clock-domain mismatch; missing timestamps; criteria fail; stale (>30 days or any env change, whichever first).

## 13. Resource limits (proposed; not approved)
- Max total wall-clock: <=15 minutes hard cap. Max single-run wall-clock incl startup/cleanup: <=10 minutes.
- Inter-run pause: <=120s.
- Per-collector call timeout: 5s hard timeout.
- Do not start if sustained CPU >85% or available RAM <2 GB (safety guards). Abort on OOM/error/overrun.
- Output disk space: >=100 MB free.
- Bounded restarts only; no restart storm.
- Safety limits are abort guards, not pass criteria.

## 14. STOP conditions (STOP-001..STOP-013) and prestart defer rule
STOP conditions (from original `CALIBRATION_STOP_CONDITIONS.json`, SHA-256 `5b06c3d3f38ce38fb0b10424a084a6e4805105be303bb010e8702f3464dea27c`) apply verbatim. Summary:
- STOP-001 integrity mismatch (lock/drift/package refs). STOP-002 CAL decisions not approved. STOP-003 spec not approved. STOP-004 no explicit live-calibration authorization. STOP-005 runtime freeze/identity not reviewed/approved (or approved exception not recorded). STOP-006 corpus legal/use/redistribution clearance or freeze ownership unresolved. STOP-007 env/collector differs from verified refs without approved change record. STOP-008 clock resolution/consistency fail. STOP-009 missing timestamps/tick-gap/overhead exceed bounds. STOP-010 fabricated zero / ambiguous status semantics. STOP-011 runtime/queue growth/overlap/restart storm/cleanup failure/resource safety exceeded. STOP-012 evidence cannot be written atomically/hashed/manifested. STOP-013 scope expands beyond bounded calibration.

**STOP-006 unambiguous interpretation (defer-before-start):** if corpus legal/use/redistribution clearance or freeze ownership is unresolved, **STOP live calibration before start**. The legal/admin clearance decision may be **deferred by owner**, but deferral means calibration remains **NOT AUTHORIZED / NOT STARTED**. No execution under deferral.

## 15. Abort and cleanup procedure
On any abort condition: stop scheduler/collectors safely; close PDH handles/queries; terminate child responder processes; confirm no orphan python/nvidia-smi processes; write partial raw artifacts with `ABORTED`/`INVALID` status + reason; generate manifest for all written artifacts; do not overwrite prior packages; do not proceed to QW/OD-05/benchmark after abort.

## 16. Evidence preservation and hashing
- Raw per-run JSONL + per-run metadata JSON + per-run manifest SHA-256.
- Final consolidated manifest covering all run artifacts and final report.
- Atomic write where possible; fsync/close before hash.
- Hash algorithm: SHA-256. Manifest format: `<sha256>  <filename>`.
- Preserve partial/aborted evidence; never delete/overwrite prior evidence packages.
- Final report references all manifests/hashes.

## 17. Final calibration report requirements
Final report must include: spec ref/hash, addendum/reconciliation refs/hashes, authorization ref, runtime inventory ref/hash, machine identity, per-run summaries, consolidated stats, pass/fail/invalid/aborted/reduced-confidence outcome, any deviations/stop conditions triggered, raw artifact list + SHA-256 manifest, explicit statement whether standard PASS was achieved. If any gate missing => report outcome `BLOCKED_PRESTART` (no execution).

## 18. Authorization gates (all required before execution; none granted)
Every gate requires: authorized decision-maker, date, scope, evidence reference, explicit disposition. **No gate is granted by this draft.**

| Gate | Status | Authorized decision-maker | Required evidence/reference | Notes |
|---|---|---|---|---|
| G1. CAL-001..CAL-008 decisions | PENDING_FORMAL_APPROVAL | Authorized protocol/project owner (human) | CAL_TECHNICAL_DECISION_ADDENDUM.md / CAL_DECISION_RECONCILIATION.json + original register | Individual dispositions required. |
| G2. Calibration specification approval | DRAFT_NOT_APPROVED | Authorized project owner | This spec (hash after finalization) | Approval of spec != execution authorization. |
| G3. Runtime freeze or formally accepted-risk decision | PENDING | Authorized project owner/human reviewer | RUNTIME_REPRODUCIBILITY_EVIDENCE.md / INVENTORY.json / FREEZE_RECOMMENDATION.md | Must disclose bare-metal non-immutable limitations. |
| G4. Corpus provenance/legal/use clearance and freeze ownership | PENDING (NOT_CLEARED) | Legal reviewer / project owner | CORPUS_PROVENANCE_AND_LEGAL_DECISION_SHEET / closure records | No legal clearance claimed. |
| G5. Resource budget approval | PENDING | Authorized project owner | CALIBRATION_RESOURCE_BUDGET_PROPOSAL.md | Proposed values only. |
| G6. Final prelaunch binding approval (or scope-limited calibration binding) | PENDING | Authorized project owner | FINAL_PRELAUNCH_BINDING_REGISTER.json / decision matrix | Must bind scope/machine/spec refs. |
| G7. Separate live-calibration authorization | MISSING_NOT_AUTHORIZED | Authorized project owner | Completed authorization template + all prior gates satisfied | **Separate from G1-G6.** Must name machine/scope/window/operator/stop authority/evidence destination. |

## 19. Consistency audit (this draft)
- No calibration threshold silently inherited from code default: **YES** (0.100s stated as calibration-scope conditional binding; drift default not promoted).
- C-R3.9 controlling lock unchanged: **YES** (`9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5`).
- `run002_drift.py` unchanged: **YES** (`abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70`).
- No QW/OD-05 requirement included in calibration scope: **YES** (explicitly out of scope; OD-05 UNSET).
- No calibration authorization implied by specification approval: **YES** (G2 != G7).
- STOP-006 unambiguous defer-before-start interpretation included: **YES** (§14).
- Reduced-confidence results cannot satisfy standard PASS: **YES** (§3, §11).

## 20. Explicit non-authorizations
`PILOT_AUTHORIZATION=NOT_GRANTED`. `RUN_002_AUTHORIZATION=NONE`. Workstream D/E `NOT_STARTED`.
This draft does not authorize calibration, QW, OD-05, monitoring, benchmark, RUN_002, pilot, training, inference, or any execution.
