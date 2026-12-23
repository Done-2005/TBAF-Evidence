# C-R2.1 Environment Control Revision

- **Remediation**: `C-R2.1`
- **Revises**: `../ENVIRONMENT_ACCEPTANCE_SPEC.md` (C-R2), specifically §2 ENV-05, §2 ENV-09, §3.1 and the AC-04 criteria
- **Closes findings**: `F-08`, `F-09`, `F-10`
- **Applies to**: a future, separately authorized `run_002` only
- **Does not apply to**: `run_001`, which remains a valid descriptive run
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No execution or environment change is authorized by this document**

This revision hardens the C-R2 environment gate. A run that fails the revised gate is not decision-grade for absolute throughput and is labelled `DESCRIPTIVE_ONLY` or `INVALID_BACKGROUND_LOAD` as specified. Every gate result is recomputable from retained raw samples.

---

## 1. Scope and inheritance

The C-R2 pre-launch gate `ENV-01` through `ENV-11`, the 120 s observation window and the 5%/8%/10% idle limits are inherited unchanged. This revision:

- replaces the `ENV-05` power-plan condition with a measured frequency/power-state gate (`ENV-05R`);
- replaces the `ENV-09` qualitative "heavy background work" condition with a measurable background-activity audit (`ENV-09R`);
- aligns the during-run CPU ceiling with the pre-launch ceiling and adds `ENV-12`;
- replaces `AC-04e` with `AC-04e-R`.

`run_001` is not reclassified. It remains a valid descriptive run under its recorded environment.

---

## 2. Frequency and power-state gate

This section closes `F-08`. High Performance is a power policy, not a fixed frequency; it does not pin the clock, disable turbo/boost or prevent thermal throttling. A High Performance plan alone must never produce a `PASS`.

### 2.1 `ENV-05R` pass predicate

`ENV-05R` is `PASS` only if **either**:

**(A) Verified genuine fixed-frequency plan.** The host runs a plan whose minimum and maximum processor state are both pinned to 100% and whose boost mode is disabled, verified from `powercfg` output and the active plan GUID; **or**

**(B) High Performance / balanced plan with measured stability**, in which case all of the following must hold over the preflight window **and** the measured run:

| Quantity | Requirement |
|---|---|
| Effective-clock CV (preflight) | ≤ 2% |
| Effective-clock CV (during run) | ≤ 2% |
| Effective-clock `max - min` | ≤ 5% of the median |
| Turbo/boost state | recorded (enabled/disabled, observed active fraction) |
| Thermal-throttle events in measured windows | 0 |
| Power-throttle events in measured windows | 0 |

The record must contain the raw frequency samples, the computed stability statistics and a binary gate result. "High Performance" written in the record without telemetry is not evidence and is treated as `FAIL`.

### 2.2 Required telemetry fields

`ENVIRONMENT_ACCEPTANCE_RECORD.json` gains a `frequency_telemetry` object:

```json
{
  "frequency_telemetry": {
    "source": "CallNtPowerInformation / ProcessorInformation or documented equivalent",
    "sample_interval_s": 1,
    "samples_mhz": [],
    "preflight": {"cv_pct": 0.0, "max_minus_min_pct_of_median": 0.0, "median_mhz": 0.0},
    "during_run": {"cv_pct": 0.0, "max_minus_min_pct_of_median": 0.0, "median_mhz": 0.0},
    "turbo_boost": {"enabled": true, "observed_active_fraction": 0.0},
    "thermal_throttle_events": 0,
    "power_throttle_events": 0,
    "stability_gate": "PASS"
  }
}
```

If effective clock cannot be sampled on the host, the field is `NOT_AVAILABLE`, `ENV-05R` is `FAIL` under path (B), and path (A) is the only route to `PASS`.

### 2.3 Failure consequence

`ENV-05R` `FAIL` blocks launch if detected in preflight. If detected after launch, the run is `DESCRIPTIVE_ONLY` for absolute throughput; no absolute performance claim is permitted.

---

## 3. During-run CPU ceiling

This section closes `F-09`. The C-R2 during-run ceiling (≤ 10% mean) was looser than the pre-launch gate (≤ 5.0% mean). A host that passed at 4% but runs the measured window at 9% has roughly doubled its background load.

### 3.1 One eligibility standard

For every 60 s during-run window, excluding the benchmark worker processes, system CPU normalized over all logical CPUs must satisfy:

| Statistic | Ceiling |
|---|---|
| Mean | ≤ 5.0% |
| p95 | ≤ 8.0% |
| Max | ≤ 10.0% |

These are identical to the pre-launch `ENV-02`/`ENV-03`/`ENV-04` limits. The 1 s system-CPU series is retained so every window statistic is recomputable.

### 3.2 Violation and response table

| Condition | Response |
|---|---|
| 0 breaching windows | No action; windows eligible |
| Exactly 1 breaching window | Mark the affected cell(s) `DESCRIPTIVE_ONLY`; retain raw; record the window index and statistic |
| 2 consecutive breaching windows | Mark the run `INVALID_BACKGROUND_LOAD`; no performance claim |
| More than 3 breaching windows total | Mark the run `INVALID_BACKGROUND_LOAD`; no performance claim |

A "breach" is any window in which mean > 5.0% **or** p95 > 8.0% **or** max > 10.0%. The response table is preregistered and cannot be chosen after seeing results.

### 3.3 Acceptance criterion

| ID | Status | Text |
|---|---|---|
| `AC-04e` | **WITHDRAWN** | "Per-minute system CPU during the run stays ≤ 10% mean excluding the benchmark processes." |
| `AC-04e-R` | **ADOPTED** | "Every 60 s during-run window excluding benchmark workers has mean ≤ 5.0%, p95 ≤ 8.0% and max ≤ 10.0%; the violation table in §3.2 assigns the eligibility label." |

---

## 4. Background activity detection

This section closes `F-10`. An "audit for harness activity" with no detection method or numeric threshold is not enforceable and cannot demonstrate that the `run_001` 88.95 s agent overlap is absent.

### 4.1 Detection method

The audit uses three independent signals over every measured window:

1. **Process-name inventory.** A preregistered allowlist of expected benchmark and system processes, and an explicit inventory of excluded processes (agent harness, AV, sync clients, browsers, updaters).
2. **1 Hz per-process CPU sampling.** Per-process CPU is sampled once per second and normalized over all logical CPUs.
3. **Harness-path mtime monitoring.** The mtimes of every harness/agent path and every benchmark-tool path are recorded before and after each measured window.

### 4.2 `ACTIVITY_DETECTED` predicate

`ACTIVITY_DETECTED` is `true` if **any** of the following holds:

| Signal | Threshold |
|---|---|
| Any excluded process | normalized CPU > 1.0% sustained for ≥ 5 s |
| Any unlisted process | normalized CPU > 2.0% sustained for ≥ 5 s |
| Any harness-path or tool-path file | written during a measured window (mtime advance) |

Otherwise `ACTIVITY_DETECTED` is `false`.

### 4.3 Audit record

Produce `BACKGROUND_ACTIVITY_AUDIT.json` containing:

```json
{
  "schema": "phase10.workstream_c_run_002.background_activity_audit.v1",
  "process_inventory": {"expected": [], "excluded": []},
  "sample_interval_s": 1,
  "series": [{"t_s": 0, "process": "...", "normalized_cpu_pct": 0.0}],
  "harness_path_mtimes": [{"path": "...", "mtime_before": "...", "mtime_after": "..."}],
  "thresholds": {"excluded_pct": 1.0, "unlisted_pct": 2.0, "sustain_s": 5},
  "activity_detected": false,
  "affected_windows": []
}
```

The record stores the timestamped series and a binary result. An independent reviewer must be able to recompute `activity_detected` from the series and thresholds alone.

### 4.4 Failure consequence

If `ACTIVITY_DETECTED` is `true` in a measured window, the affected cells are `DESCRIPTIVE_ONLY` unless the activity is provably negligible **and** preregistered as such. Activity that is not preregistered as negligible cannot be waived after the fact.

### 4.5 Acceptance criterion

| ID | Status | Text |
|---|---|---|
| `ENV-09` | **SUPERSEDED** | Qualitative "no heavy background work" condition. |
| `ENV-09R` | **ADOPTED** | "The `BACKGROUND_ACTIVITY_AUDIT` uses the §4.1 signals and §4.2 thresholds and yields a recomputable binary `ACTIVITY_DETECTED`; `false` is required for `ELIGIBLE`." |
| `ENV-12` | **ADOPTED** | "`ENV-05R` frequency telemetry is present, evaluated and retains raw samples." |

---

## 5. Revised ENV criteria summary

| ID | Condition | Status in C-R2.1 |
|---|---|---|
| `ENV-01` | 120 s idle observation, 1 s sampling | preserved |
| `ENV-02` | Idle mean ≤ 5.0% | preserved |
| `ENV-03` | Idle p95 ≤ 8.0% | preserved |
| `ENV-04` | Idle max ≤ 10.0% | preserved |
| `ENV-05` | Power plan nominal check | **superseded by `ENV-05R`** |
| `ENV-05R` | Measured frequency/power-state stability | **new gate** |
| `ENV-06` | AC power | preserved |
| `ENV-07` | Sleep/hibernate disabled | preserved |
| `ENV-08` | Process-list snapshot | preserved |
| `ENV-09` | Heavy background work qualitative | **superseded by `ENV-09R`** |
| `ENV-09R` | Background-activity audit with thresholds | **new gate** |
| `ENV-10` | Network isolation | preserved |
| `ENV-11` | Timer resolution | preserved |
| `ENV-12` | Frequency telemetry retained | **new** |

`AC-04a`, `AC-04b`, `AC-04c`, `AC-04d`, `AC-04f` and `AC-04g` are preserved unchanged. `AC-04e` is replaced by `AC-04e-R`.

---

## 6. Boundary

This is a specification revision. It does not authorize execution, a preflight sample, an environment change, a download, an install, a Git operation or publication. `run_001` remains a valid descriptive run and is not reclassified. Absolute throughput from a future eligible `run_002` host is not numerically comparable to `run_001`; only directional within-run comparison is supported.
