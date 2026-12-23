# Independent Review Report — Persistent Collector Remediation

- Review ID: `WORKSTREAM_C_PERSISTENT_COLLECTOR_REMEDIATION_INDEPENDENT_REVIEW_001`
- Date: 2026-12-10
- Type: read-only independent technical review (no implementation/test/manifest/lock/historical evidence modification)
- Reviewed package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_persistent_collector_remediation/` (manifest SHA-256 `63d4bc3e1b1821e709349aca639f6c3bf0337317ef2908d19844951276b6ff92`)

## 1. Evidence integrity
- Remediation manifest verified: **11 entries, bad_count=0**. Manifest SHA-256 confirmed `63d4bc3e1b1821e709349aca639f6c3bf0337317ef2908d19844951276b6ff92`.
- Prior references verified unchanged: prior review manifest `c9a7ef5688778a548aec404f8fabb4f43fe32bf60161d3cf8b85ba288adff112`, optimization manifest `66fad07b05358eb7da2b268a8a8fe8a0fe5f70915f442fcae1be54b12476d267`, controlling lock `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5`.
- Implementation/report files agree on bounded synthetic scope. No live-run claim found. Reports do contain closure claims stronger than live evidence (e.g. "CLOSED_FOR_SYNTHETIC_SCOPE") — treated as synthetic-only claims.

## 2. F-001 session
- `PersistentJsonlSubprocessSession` is a real implemented class (not doc-only): UUID IDs, JSONL framing, buffered stdout queue, stderr capture, malformed/EOF/child-exit/invalid-response handling, bounded read timeout, bounded stop with kill/terminate fallback, restart attempt/window/backoff. Synthetic tests pass.
- Gaps: no real Windows process validation; late/abandoned timed-out responses are only indirectly safe by new request IDs; reader threads are daemon and depend on stream behavior; backoff uses `time.sleep` (reduced in fake mode).

## 3. F-002 backend wiring
- `run002_persistent_windows_backend.py` wires disk/process/gpu requests through session and documents counter identities/units/initialization. Process command_line stripped by wrapper.
- Gap: placeholder command/no real responder script/endpoints; no real Windows validation. This is wiring/adapter shape, not completed live integration.

## 4. F-003 non-blocking scheduler
- Disk/GPU coordinator path is cache-only (`latest()`), freshness-gated; stale/missing becomes UNAVAILABLE (no stale-as-fresh). Blocking-event test proves scheduler control path continued (<2.0s for 3 samples) while background read blocked.
- Defect/gap: process snapshot due path is still synchronous (`process_worker.collect_snapshot()` on scheduler path). `AsyncProcessSnapshotCache` exists but is not wired into coordinator.
- AsyncLatestResultWorker lacks restart/terminal policy for repeated failures (loops).

## 5. F-004 timeouts/restarts
- PersistentWorker enforces read/stop timeout wrappers, restart limit/window/backoff, terminal failure state. `max_collector_duration_s` is enforced as freshness/age bound (narrower than name).
- Limitation: Python cannot force-kill blocked callable threads; wrapper prevents control-path hang but not guaranteed thread/resource cleanup. Real subprocess cleanup unproven.

## 6. F-005 overhead
- CPU/memory durations measured with injected `perf_now`; measured/source metadata present. No hardcoded 0 for measured callable path. Worker last_duration_ms/age exposed.
- Gaps: startup/IPC/serialization/shutdown/restart not fully itemized as real-process totals; cache lookup duration recorded as 0.0ms source=cache lookup; CAL-005/CAL-007 not live-measured.

## 7. Regression/protocol
- Reproduced: **122 passed, 0 failed, 0 errors** (23.28s) for reported selected suites (includes 9 remediation tests).
- `run002_drift.py` unchanged (SHA-256 `abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70` observed). Protocol-preservation checks in code/tests/report remain consistent with approved bindings (`max_tick_delta_s=0.100`, 1s/30s cadence, default-deny, OD-05 unset, A7/CV-A/HOLM removed unchanged, no missing->zero).

## Overall verdict
`INDEPENDENT_REVIEW_ACCEPTED_WITH_CONDITIONS`

## F-001..F-005 classifications
- F-001: `PARTIALLY_CLOSED` (real class/synthetic bounds proven; real Windows process lifecycle not proven)
- F-002: `PARTIALLY_CLOSED` (adapter wiring present; no real backend responder/live integration)
- F-003: `PARTIALLY_CLOSED` (disk/gpu cache path non-blocking in synthetic test; process-snapshot due path still synchronous)
- F-004: `PARTIALLY_CLOSED` (wrapper timeouts/restart bounds enforced; real thread/process cleanup not guaranteed)
- F-005: `PARTIALLY_CLOSED` (call durations measured; full lifecycle/CAL overhead not measured)

## Conditions before future live smoke-test decision
1. Make due process snapshot path non-blocking/bounded (use AsyncProcessSnapshotCache or equivalent bounded timeout).
2. Implement/validate real persistent backend responder for disk/process/gpu JSONL ops on Windows (authorized, bounded).
3. Prove real subprocess orphan/timeout cleanup on Windows.
4. Measure startup/IPC/serialization/shutdown/restart and CAL-005/CAL-007 under explicitly authorized bounded live smoke/calibration.
5. Add AsyncLatestResultWorker failure restart/terminal policy; clarify `max_collector_duration_s` as age-bound or rename/split semantics.

No live execution occurred.
