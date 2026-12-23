# Instrumentation & Quiet-Window Gap Analysis (Read-Only)

## Scope / boundaries
- Read-only inspection and readiness design only. No measurements, no live monitoring, no benchmark/pilot/RUN_002/training/inference, no package installs/env changes, no source/config changes, no Git/publication, no authorization changes.
- R39-IR-002 is CLOSED (bounded) and not reopened.
- Preserved: `PILOT_AUTHORIZATION = NOT_GRANTED`, `RUN_002_AUTHORIZATION = NONE`, Workstream D/E `NOT_STARTED`.

## Authoritative evidence reused (verified manifests)
- `workstream_c_read_only_prelaunch_inventory/INSPECTION_MANIFEST.sha256` (SHA-256 `5e505d7a6570128e146699df7d716c60b2c3314210c12a8e07f8b3a5544514c8`, 5 entries, bad=0) — includes `HARNESS_CAPTURE_POINT_INVENTORY.json`.
- `workstream_c_preflight_evidence_preparation/PREFLIGHT_PREPARATION_MANIFEST.sha256` (SHA-256 `bafa555217b3d0c41e33a017dffa5f934bfb75c6ab36fcbe847fb996203bce6a`, 15 entries, bad=0) — includes calibration/quiet-window protocol drafts and record schemas.
- `workstream_c_runtime_corpus_evidence_closure/EVIDENCE_CLOSURE_MANIFEST.sha256` (SHA-256 `ce2c86dd2b3f439d6c717e1f1828826804593ddd8201494d20424adda1abe3b5`, 6 entries, bad=0).
- Controlling lock: `C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK` (`C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json`, SHA-256 `9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5`).

## 1) Current instrumentation architecture (source-inspected)

### Source files / interfaces
| Component | Path | Functions/interfaces | Role |
|---|---|---|---|
| Drift/breach evaluator | `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_drift.py` | `sustained_above_threshold(samples, *, threshold, required_consecutive=5, max_tick_delta_s=0.1)`, `classify_breach_sequence(window_breached)`, `evaluate_probe_drift(probe_indices, probe_values, *, threshold_pct=10.0)`, `DriftError` | Evaluates *supplied* samples/probes only. No sensor capture. |
| Runner (default deny) | `.../run_002_impl/run002_runner.py` | `main()` CLI (`--config`, `--input`, `--dry-run-validate`, `--execute`); refuses `--execute` (exit 3); synthetic analysis only with `--dry-run-validate` | No execution path; no monitoring path. |
| Config/validation | `.../run_002_impl/run002_config.py` | `load_config`, `validate_config`, `unresolved_fields`; required fields incl. `probe_interval_n`, `r_max`, `wall_time_cap_s` (pending markers), drift settings | Static validation only; no runtime sampling config for CPU/GPU/memory/IO. |
| Analysis/stats/report | `.../run_002_impl/run002_analysis.py`, `run002_stats.py`, `run002_report.py` | analysis/report builders | No instrumentation capture/calibration. |

### Observed behavior (from code)
- **Timing/clock source:** no capture implementation. `sustained_above_threshold` expects sample fields `scheduled_t_s` and `actual_t_s` (numeric, finite) and compares `abs(actual_t_s - scheduled_t_s) <= max_tick_delta_s`. It sorts by `scheduled_t_s`. No clock API selected (`time.monotonic`/`perf_counter` not used).
- **Clock resolution:** not implemented/measured. (OS Python exposes `time.get_clock_info` but no harness code uses it.)
- **CPU measurement source:** none. Evaluator expects `normalized_cpu_pct` per sample (numeric finite); no collector.
- **Memory measurement source:** none.
- **GPU utilization/memory source:** none.
- **I/O measurement source:** none.
- **Sampling/timestamp synchronization:** evaluator assumes caller provides `scheduled_t_s`/`actual_t_s` per sample and a `missing` bool; no scheduler/sampler loop exists.
- **Missing-data behavior:** if sample `missing` is true or tick delta exceeds `max_tick_delta_s`, the consecutive-breach run resets (`run=0`); missing also fails the tick check. Missing does not itself emit a structured missing-sample record.
- **Logging/evidence persistence:** none for monitoring/calibration. Runner prints JSON to stdout for validation/synthetic analysis only.
- **Error/invalidation behavior:** `DriftError`/`ValueError` on malformed/non-finite/non-bool/missing fields. `evaluate_probe_drift` requires >=2 probes and finite values; returns deterministic fitted-percent-change result and explicitly sets `p_value=None`, `p_value_method="PENDING_VALIDATED_METHOD_REQUIRED"`, `inferential_p_value_usable_for_execution=False`.
- **Code defaults (NOT approved prelaunch bindings):** `sustained_above_threshold` defaults `required_consecutive=5`, `max_tick_delta_s=0.1`; `evaluate_probe_drift` default `threshold_pct=10.0`; config drift `threshold_pct=10.0`, `alpha=0.05`, `consecutive_breach_windows_required=2` are present in config validation but no live sampler/threshold approval evidence.

## 2) Gaps blocking calibration / quiet-window evidence

### BLK-INSTRUMENTATION-CAL (technical)
- No timer calibration routine, artifact writer, or comparison harness.
- No reference-clock method implemented (wall-clock monotonic vs external reference).
- No resolution/repeatability/uncertainty computation output.
- No calibration record schema instance producer (schema exists as template only).
- No acceptance criteria/thresholds defined by controlling protocol for timer/resource instrumentation (must be protocol-owner-approved).

### BLK-QUIET-WINDOW (technical)
- No live sampler for CPU/memory/GPU/IO/background process observations.
- No monitoring loop binding scheduled vs actual sample times.
- No raw monitoring log writer/manifest/hash chain.
- No missing-sample/timing-gap evidence artifact producer.
- No exclusion/invalidation engine for pre-window/during-window/background-process policy.
- No quiet-window report generator producing a reviewable record.
- `run002_drift.py` can only *evaluate* already-captured samples; it cannot capture them.

### Environment/packaging constraints (read-only observation)
- Installed Python packages (21 total, captured in runtime evidence) include pytest/pluggy/pygments etc.; **no psutil / pynvml / GPUtil / wmi** observed.
- OS interfaces exist on Windows (PowerShell/Get-CimInstance/typeperf/perf counters, `nvidia-smi` may exist but unverified) — use only if implementation is later authorized; not invoked here.
- No dependency lockfile / immutable env image (runtime blocker remains separate).

## 3) Risk notes
- **Substitution risk:** zero-valued metrics could be mistaken for "measured zero" unless unavailable/missing is explicit.
- **Clock-domain risk:** mixing wall-clock and monotonic clocks would invalidate tick-delta logic.
- **Sampling-jitter risk:** without actual scheduled/actual timestamps, sustained-breach evidence is not auditable.
- **GPU optionality risk:** system has NVIDIA + Intel GPUs; "GPU unavailable" must be distinguished from "0% utilization".
- **Default-binding risk:** existing code defaults must not be treated as approved prelaunch thresholds.
- **Policy risk:** no background-process exclusion policy/threshold is protocol-approved.

## Readiness conclusion
Technical implementation gaps remain. Existing architecture provides evaluation primitives only (`run002_drift.py`) and default-deny runner; it does **not** provide calibration capture or quiet-window monitoring capture. Minimum implementation is required before any calibration/quiet-window evidence capture can be executed (and execution remains unauthorized).
