# Final Independent Review — Persistent Collector Remediation

- Review ID: `WORKSTREAM_C_FINAL_PERSISTENT_COLLECTOR_REMEDIATION_INDEPENDENT_REVIEW_001`
- Date: 2026-12-10
- Type: read-only independent technical review (synthetic/mock evidence + source inspection + existing test reproduction)
- Package: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_final_persistent_remediation/` (manifest `ba847a91a372c4e0f455cca2eeb7406c3d777101b97f1146dff70e36a67607f1`, 11 entries, bad_count=0)

## Evidence integrity
- Manifest/hash verified (`ba847a91a372c4e0f455cca2eeb7406c3d777101b97f1146dff70e36a67607f1`, 11 entries, bad_count=0). Deliverables present.
- Prior review manifest `7ce1ec9e2515afae61b1e121c7fb15ab92d4e19cbaae3afd54c19bab72b5dd09` and controlling lock `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5` verified unchanged.
- `run002_drift.py` unchanged (`abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70`). Report claims match inspected source/tests.

## D-001
Coordinator due-tick path requests async process snapshot and reads latest cache only; no synchronous `collect_snapshot()` call. `AsyncProcessSnapshotCache` enforces single in-flight job and overlap rejection. Blocking test proves scheduler continued (35 samples <2.0s), due at index 29, one collection started, overlap rejected, no completed result before release, result available after release. Stale/no-result/fresh distinguished by monotonic produced timestamp/age. **CLOSED_FOR_SYNTHETIC_SCOPE** (not real Windows cleanup proof).

## D-002
Responder validates JSONL envelope/id/op/args, preserves IDs, emits one response per request, separates stdout protocol/stderr diagnostics, handles malformed/unknown/invalid/oversize/EOF/shutdown, sanitizes process command lines, defaults to UNAVAILABLE handlers. Compatible with session/backend op names. **PARTIALLY_CLOSED**: protocol implementation is real, but no real Windows subprocess/collector handlers/live integration executed.

## Lifecycle/freshness/overhead
Session/worker timeouts, restart bounds, terminal states, and async failure policy are bounded in code/tests. `max_cached_result_age_s` is canonical age bound (sample-time monotonic age); deprecated `max_collector_duration_s` alias mapped only. CPU/memory durations measured by perf_now. Remaining limits: Python cannot force-kill stuck threads; real process orphan/pipe cleanup and real lifecycle overhead/CAL-005/CAL-007 unproven.

## Tests/protocol
Reproduced selected regression: **126 passed, 0 failed, 0 errors** (33.97s) using reported command. Protocol preservation verified: drift unchanged, `max_tick_delta_s=0.100`, 1s schedule, 30s snapshots, CAL p95<=50ms/max<=100ms thresholds preserved, OD-05 unset, default-deny, pilot/RUN_002 not granted.

## Verdict
`INDEPENDENT_REVIEW_ACCEPTED_WITH_CONDITIONS`.

A separately authorized bounded live-backend integration/smoke-test task may be considered (recommendation only, not authorization), subject to conditions in LIVE_READINESS_ASSESSMENT.json and external blockers.

No real process/responder/collector/live capture/calibration/quiet-window/benchmark/pilot/RUN_002/training/inference occurred.
