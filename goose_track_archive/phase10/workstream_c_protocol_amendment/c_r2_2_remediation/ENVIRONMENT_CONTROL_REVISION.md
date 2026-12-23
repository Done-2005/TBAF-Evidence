# C-R2.2 Environment Control Revision

- **Remediation**: `C-R2.2`
- **Revises**: `../c_r2_1_remediation/ENVIRONMENT_CONTROL_REVISION.md` (C-R2.1), specifically §3 and §4
- **Closes findings in substance**: `F-09` (breach-window coverage), `F-10` (operational sustain rule)
- **Addresses review revisions**: `R-04`, `R-07`
- **Applies to**: a future, separately authorized `run_002` only
- **Does not apply to**: `run_001`, which remains a valid descriptive run
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No execution or environment change is authorized by this document**

This revision completes the during-run CPU violation classification so every breach sequence receives exactly one label, and operationalises "sustained for >= 5 s" so the background-activity predicate is recomputable. It inherits the C-R2.1 frequency/power-state gate (`ENV-05R`) unchanged.

---

## 0. Change log against C-R2.1

| C-R2.1 item | C-R2.2 change | Finding / review revision |
|---|---|---|
| §3.2 violation table defines 0, exactly 1, 2 consecutive and >3 total, leaving exactly 2 non-consecutive and exactly 3 total unlabelled | §3.2 is a total classification: every total count and every arrangement maps to exactly one label, including exactly 2 non-consecutive and exactly 3 total. | `F-09`, `R-04` |
| §4.2 says "sustained for >= 5 s" without an operational definition | §4.2 defines sustain as five consecutive scheduled 1 Hz samples above threshold, with a missing-tick rule, no interpolation and a reset rule. | `F-10`, `R-07` |

Everything else in C-R2.1 is inherited unchanged, including `ENV-05R`, `ENV-12`, the 120 s observation window, the 5%/8%/10% idle limits and the `BACKGROUND_ACTIVITY_AUDIT` schema.

---

## 1. Scope and inheritance

The C-R2.1 pre-launch gate `ENV-01` through `ENV-12`, the 120 s observation window and the 5%/8%/10% idle limits are inherited unchanged. This revision:

- replaces the C-R2.1 §3.2 violation table with a total, deterministic classification (`§3.2`);
- adds an operational sustain definition to §4.2;
- preserves `AC-04e-R` and `ENV-09R`, with the clarified text below.

`run_001` is not reclassified. It remains a valid descriptive run under its recorded environment.

---

## 2. Frequency and power-state gate (inherited)

`ENV-05R` passes only under one of two paths:

**(A) Verified genuine fixed-frequency plan.** The host runs a plan whose minimum and maximum processor state are both pinned to 100% and whose boost mode is disabled, verified from `powercfg` output and the active plan GUID.

**(B) High Performance / balanced plan with measured stability**, requiring over the preflight window and the measured run:

| Quantity | Requirement |
|---|---|
| Effective-clock CV (preflight) | <= 2% |
| Effective-clock CV (during run) | <= 2% |
| Effective-clock `max - min` | <= 5% of the median |
| Turbo/boost state | recorded (enabled/disabled, observed active fraction) |
| Thermal-throttle events in measured windows | 0 |
| Power-throttle events in measured windows | 0 |

The record must contain the raw frequency samples, the computed stability statistics and a binary gate result. "High Performance" written in the record without telemetry is not evidence and is treated as `FAIL`. If effective clock cannot be sampled, the field is `NOT_AVAILABLE`, path (B) fails, and path (A) is the only route to `PASS`.

This section is unchanged from C-R2.1 and is restated for context only.

---

## 3. During-run CPU ceiling

This section closes `F-09` / `R-04`. The C-R2 during-run ceiling (<= 10% mean) was looser than the pre-launch gate (<= 5.0% mean). C-R2.1 aligned the ceiling but left two breach sequences without a defined label. C-R2.2 defines a total classification.

### 3.1 One eligibility standard

For every 60 s during-run window, excluding the benchmark worker processes, system CPU normalized over all logical CPUs must satisfy:

| Statistic | Ceiling |
|---|---|
| Mean | <= 5.0% |
| p95 | <= 8.0% |
| Max | <= 10.0% |

These are identical to the pre-launch `ENV-02`/`ENV-03`/`ENV-04` limits. The 1 s system-CPU series is retained so every window statistic is recomputable.

### 3.2 Total violation classification

Define a **breach** as any 60 s window in which mean > 5.0% **or** p95 > 8.0% **or** max > 10.0%. Define `N` as the total number of breaching windows in the run and `C` as the length of the longest run of consecutive breaching windows. Both are computed from the retained series before any eligibility label is assigned.

**Classification algorithm (normative and total):**

```
if N == 0:                     label = ELIGIBLE
elif N == 1:                   label = AFFECTED_CELLS_DESCRIPTIVE_ONLY
elif N >= 3:                   label = INVALID_BACKGROUND_LOAD
elif N == 2 and C == 2:        label = INVALID_BACKGROUND_LOAD
elif N == 2 and C == 1:        label = RERUN_REQUIRED
else:                          label = INVALID_BACKGROUND_LOAD   # unreachable guard
```

**Expanded table (normative):**

| Breach sequence | Label | Eligible for performance claim? |
|---|---|---|
| 0 breaching windows | `ELIGIBLE` | Yes, subject to all other gates |
| Exactly 1 breaching window | `AFFECTED_CELLS_DESCRIPTIVE_ONLY` | Only the affected cell(s) are descriptive; unaffected cells keep their own labels |
| Exactly 2 **consecutive** breaching windows | `INVALID_BACKGROUND_LOAD` | No |
| Exactly 2 **non-consecutive** breaching windows | `RERUN_REQUIRED` | No; the run is not decision-grade, but a fresh authorized run may be planned |
| Exactly 3 breaching windows, **any arrangement** (including 1+1+1, 2+1, 1+2) | `INVALID_BACKGROUND_LOAD` | No |
| More than 3 breaching windows total | `INVALID_BACKGROUND_LOAD` | No |

The table is exhaustive over `N` and over the arrangement of a sequence. The "exactly 3 total" row is explicit and is not an inference from the "more than 3" row. The two-consecutive rule and the three-total rule both produce `INVALID_BACKGROUND_LOAD`, so no sequence receives two conflicting labels.

Labels are defined as:

- `ELIGIBLE`: the window standard was met for the whole run.
- `AFFECTED_CELLS_DESCRIPTIVE_ONLY`: exactly one window breached; only cells measured in that window are descriptive-only.
- `RERUN_REQUIRED`: exactly two non-consecutive windows breached; the run cannot support a performance claim and must be replaced by a fresh authorized run.
- `INVALID_BACKGROUND_LOAD`: two consecutive breaches or at least three total breaches; the run cannot support any performance claim.

The classification does not interrupt a run in progress. It classifies the completed run from the retained series.

### 3.3 Acceptance criterion

| ID | Status | Text |
|---|---|---|
| `AC-04e` | **WITHDRAWN** | "Per-minute system CPU during the run stays <= 10% mean excluding the benchmark processes." |
| `AC-04e-R` | **ADOPTED** | "Every 60 s during-run window excluding benchmark workers has mean <= 5.0%, p95 <= 8.0% and max <= 10.0%; the total classification in §3.2 assigns exactly one of `ELIGIBLE`, `AFFECTED_CELLS_DESCRIPTIVE_ONLY`, `RERUN_REQUIRED` or `INVALID_BACKGROUND_LOAD` to every breach sequence." |

---

## 4. Background activity detection

This section closes `F-10` / `R-07`. C-R2.1 defined three signals and numeric thresholds but left "sustained for >= 5 s" undefined. C-R2.2 defines it as a fixed scheduled-sample run.

### 4.1 Detection method (inherited)

The audit uses three independent signals over every measured window:

1. **Process-name inventory.** A preregistered allowlist of expected benchmark and system processes, and an explicit inventory of excluded processes (agent harness, AV, sync clients, browsers, updaters).
2. **1 Hz per-process CPU sampling.** Per-process CPU is sampled once per second on a scheduled tick and normalized over all logical CPUs.
3. **Harness-path mtime monitoring.** The mtimes of every harness/agent path and every benchmark-tool path are recorded before and after each measured window.

### 4.2 Operational sustain rule

A process is **sustained** above a threshold for >= 5 s only if there are at least five **consecutive scheduled** 1 Hz samples `t0, t0+1, t0+2, t0+3, t0+4` from the same process, and each of the five samples is strictly above the threshold.

Rules that make this recomputable:

- The nominal sample interval is `1.0 s`. A sample whose actual timestamp is more than `0.1 s` from its scheduled tick is **missing**.
- A missing sample **breaks** the consecutive run. It is not interpolated, carried forward or skipped.
- Four samples above threshold followed by a gap, a missing tick, or a sample at or below threshold do **not** constitute sustain.
- After a break, a new run of five consecutive above-threshold samples is required.
- The run may start at any scheduled tick; the five samples must be consecutive in scheduled-tick order.

Normative pseudo-code:

```
def sustained(series, process, threshold):
    run = 0
    for tick in sorted_ticks(series):
        s = sample(series, process, tick)
        if s is None or abs(s.actual_t - tick) > 0.1:
            run = 0                 # missing sample breaks the run
            continue
        if s.normalized_cpu_pct > threshold:
            run += 1
            if run >= 5:
                return True
        else:
            run = 0
    return False
```

### 4.3 `ACTIVITY_DETECTED` predicate

`ACTIVITY_DETECTED` is `true` if **any** of the following holds:

| Signal | Threshold |
|---|---|
| Any excluded process | normalized CPU > 1.0% sustained under §4.2 |
| Any unlisted process | normalized CPU > 2.0% sustained under §4.2 |
| Any harness-path or tool-path file | written during a measured window (mtime advance) |

Otherwise `ACTIVITY_DETECTED` is `false`.

### 4.4 Audit record

Produce `BACKGROUND_ACTIVITY_AUDIT.json` containing:

```json
{
  "schema": "phase10.workstream_c_run_002.background_activity_audit.v1",
  "process_inventory": {"expected": [], "excluded": []},
  "sample_interval_s": 1.0,
  "tick_tolerance_s": 0.1,
  "series": [
    {"scheduled_t_s": 0, "actual_t_s": 0.02, "process": "...", "normalized_cpu_pct": 0.0, "missing": false}
  ],
  "harness_path_mtimes": [{"path": "...", "mtime_before": "...", "mtime_after": "..."}],
  "thresholds": {"excluded_pct": 1.0, "unlisted_pct": 2.0, "sustain_s": 5, "sustain_samples": 5},
  "activity_detected": false,
  "affected_windows": []
}
```

The record stores the timestamped series and a binary result. An independent reviewer must be able to recompute `activity_detected` from the series and thresholds alone, using §4.2.

### 4.5 Failure consequence

If `ACTIVITY_DETECTED` is `true` in a measured window, the affected cells are `DESCRIPTIVE_ONLY` unless the activity is provably negligible **and** preregistered as such. Activity that is not preregistered as negligible cannot be waived after the fact.

### 4.6 Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `ENV-09` | **SUPERSEDED** | Qualitative "no heavy background work" condition. |
| `ENV-09R` | **ADOPTED** | "The `BACKGROUND_ACTIVITY_AUDIT` uses the §4.1 signals and §4.2 sustain rule and §4.3 thresholds and yields a recomputable binary `ACTIVITY_DETECTED`; `false` is required for `ELIGIBLE`." |
| `ENV-12` | **ADOPTED** | "`ENV-05R` frequency telemetry is present, evaluated and retains raw samples." |
| `AC-04h-R` | **ADOPTED** | "Sustain is five consecutive scheduled 1 Hz samples above threshold; a sample more than 0.1 s from its tick is missing and breaks the run; missing samples are not interpolated; a new run needs five new consecutive samples." |

---

## 5. Revised ENV criteria summary

| ID | Condition | Status in C-R2.2 |
|---|---|---|
| `ENV-01` | 120 s idle observation, 1 s sampling | preserved |
| `ENV-02` | Idle mean <= 5.0% | preserved |
| `ENV-03` | Idle p95 <= 8.0% | preserved |
| `ENV-04` | Idle max <= 10.0% | preserved |
| `ENV-05` | Power plan nominal check | superseded by `ENV-05R` |
| `ENV-05R` | Measured frequency/power-state stability | preserved from C-R2.1 |
| `ENV-06` | AC power | preserved |
| `ENV-07` | Sleep/hibernate disabled | preserved |
| `ENV-08` | Process-list snapshot | preserved |
| `ENV-09` | Heavy background work qualitative | superseded by `ENV-09R` |
| `ENV-09R` | Background-activity audit with a sustain rule | clarified in C-R2.2 |
| `ENV-10` | Network isolation | preserved |
| `ENV-11` | Timer resolution | preserved |
| `ENV-12` | Frequency telemetry retained | preserved from C-R2.1 |

`AC-04a`, `AC-04b`, `AC-04c`, `AC-04d`, `AC-04f` and `AC-04g` are preserved unchanged. `AC-04e` is replaced by `AC-04e-R`, and `AC-04h-R` is added.

---

## 6. Boundary

This is a specification revision. It does not authorize execution, a preflight sample, an environment change, a download, an install, a Git operation or publication. `run_001` remains a valid descriptive run and is not reclassified. Absolute throughput from a future eligible `run_002` host is not numerically comparable to `run_001`; only directional within-run comparison is supported.
