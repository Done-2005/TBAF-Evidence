# Quiet-Window Capture Design (Design Only — NOT PERFORMED)

## Scope
Design for pre-window/during-window background-load evidence capture compatible with `run002_drift.py`. No monitoring started. No measurements. No thresholds invented.

## Existing logic vs missing capture
- Existing: `run002_drift.sustained_above_threshold(samples, threshold, required_consecutive=5, max_tick_delta_s=0.1)` evaluates supplied samples; `classify_breach_sequence` classifies N/C patterns; `run002_config` validates drift config fields (`threshold_pct`, `consecutive_breach_windows_required`, alpha drift metadata) but these are not live capture bindings.
- Missing: live sampler, scheduler, raw log writer, background process policy enforcement, quiet-window evidence artifact generator.

## Required capture (when authorized)

### Pre-window baseline capture
- Capture a baseline window before candidate quiet window (duration/interval = UNDEFINED_REQUIRES_PROTOCOL_OWNER_APPROVAL).
- Record same metrics as during-window: CPU/utilization, system memory, process memory, GPU util/memory (if supported), disk/IO, process snapshot summary.
- Store as `phase=PRE_WINDOW_BASELINE` samples with raw JSONL + summary.

### During-window capture
- Capture scheduled samples over the declared quiet window (duration/interval/start/end = UNDEFINED_REQUIRES_PROTOCOL_OWNER_APPROVAL).
- Each sample carries scheduled/actual monotonic timestamps, tick delta, missing flag, metric statuses/values.
- Store as `phase=QUIET_WINDOW` samples.

### Background-process observations
- Periodic process snapshot (count/top CPU/memory/process names/PIDs) at configured interval.
- Policy-based exclusions/allowed processes: UNDEFINED_REQUIRES_PROTOCOL_OWNER_APPROVAL.
- Record foreground workload identity (should be "none/monitor-only" for quiet window).

### Sampling continuity
- Fixed monotonic schedule; record scheduled and actual times for every sample index.
- Compute expected sample count from window duration/interval; report actual/ok/missing/error counts.
- Flag gaps: any missing index, tick_delta_s > max_tick_delta_s binding (binding UNDEFINED until approved), or collector error.

### Missing samples / timing gaps
- Missing sample: retained with `missing=true`, reason, null metric values where unavailable.
- Timing gap: retained; `tick_delta_s` recorded; evaluator resets sustained run (existing code behavior).
- Missing-sample handling rule/threshold (max allowed missing/gaps): UNDEFINED_REQUIRES_PROTOCOL_OWNER_APPROVAL.

### Exclusion / invalidation logic
- Invalidate window when: raw evidence missing/incomplete hash mismatch; runtime freeze ref missing; clock-domain mismatch; required metrics unavailable without approved fallback; missing-sample/timing-gap policy exceeded (policy UNDEFINED); background-process policy violation (policy UNDEFINED); env/config change during capture.
- Do not auto-pass on partial evidence.

## Raw evidence retention and hashes
- `monitoring_samples.jsonl` (raw, append-only during run; finalized then hashed).
- `quiet_window_capture_record.json` (schema v1 instance, when performed).
- `process_snapshots.jsonl` (optional but recommended).
- `collector_environment.json` (clock info, OS/Python, command availability, runtime freeze ref).
- SHA-256 raw-byte manifest over all artifacts; self-excluding manifest pattern.

## Thresholds / defaults
- No CPU/GPU/memory/IO thresholds are invented.
- Existing code defaults (`max_tick_delta_s=0.1`, `required_consecutive=5`, drift `threshold_pct=10.0`, `consecutive_breach_windows_required=2`) are implementation defaults/legacy config values — **NOT approved prelaunch quiet-window bindings**.
- Any pass/fail threshold, interval, window duration, missing-sample limit, or background-process policy requires protocol-owner approval.

## Result states
- `NOT_CAPTURED` / `BLOCKED` / `FAIL` / `PASS` only with approved criteria and complete evidence.
- Default when no approved criteria/evidence: BLOCKED.
