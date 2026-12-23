# C-R2 Environment Acceptance Specification

- **Amendment**: `C-R2`
- **Implements**: AMD-04 (environment eligibility), with AMD-03 (warm-state) and AMD-08 (cold label)
- **Applies to**: a future, separately authorized `run_002`
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No execution or environment change is authorized by this document**

This specification defines the hard pre-launch environment gate, the during-run monitoring and the post-run audit. A run that fails the gate is not decision-grade for absolute throughput and must be labelled `DESCRIPTIVE_ONLY`.

---

## 1. Why the gate exists

`run_001` recorded:

- idle baseline mean **23.004%** (min 16.234%, max 35.609%, p95 28.829%) over 60 s on 12 logical CPUs;
- about **2.76 logical CPUs** busy at the mean;
- power plan **Balanced** (GUID `381b4222-f694-41f0-9685-ff5bb260df2e`);
- agent tooling overlap of **88.95 s** of 800.8 s (11.1% of command elapsed time);
- large-input RTF instability that continued after the observed activity window.

The 23% background load and the Balanced plan are material confounders for single-threaded tokenizer timing and for between-process variance. The gate makes eligibility objective and preregistered instead of operator judgement.

---

## 2. Hard pre-launch gate

All conditions must hold. A single failure blocks launch.

| ID | Condition | Threshold | Evidence |
|---|---|---|---|
| ENV-01 | Idle observation duration | ≥ 120 s, 1 s sampling | `IDLE_OBSERVATION_RUN002.json` |
| ENV-02 | Idle mean system CPU | ≤ 5.0% normalized over all logical CPUs | `ENVIRONMENT_ACCEPTANCE_RECORD.json` |
| ENV-03 | Idle p95 system CPU | ≤ 8.0% | same |
| ENV-04 | Idle max system CPU | ≤ 10.0% | same |
| ENV-05 | Power plan | High Performance (or fixed-frequency custom plan) | power GUID + `powercfg` output |
| ENV-06 | AC power | plugged in, no battery | system record |
| ENV-07 | Sleep/hibernate | disabled for the run | power config |
| ENV-08 | Process list | snapshot captured; top-CPU processes identified | `PROCESS_SNAPSHOT.txt` |
| ENV-09 | Heavy background work | no build, AV scan, sync, browser, update, second benchmark, or agent harness | process snapshot + operator attestation |
| ENV-10 | Network isolation | worker-level socket block active; no downloads | guard distribution = 100% of workers |
| ENV-11 | Timer resolution | `perf_counter_ns` available; recorded resolution ≤ 1 ms | environment record |

### 2.1 Normalization

“System CPU” is total busy time across all logical CPUs divided by `logical_cpu_count × elapsed`. A 12-logical-CPU host at 5% mean is about 0.6 logical CPUs busy. This is intentionally strict: it leaves the measured single-thread worker clear headroom.

### 2.2 Agent-harness exclusion

The benchmark host should not run the agent harness during the measured window. If the harness must share the host:

- require a verified quiet window before and during the run;
- record the harness process CPU and file mtimes;
- audit for harness activity in the measured window;
- if activity is detected, mark the run `DESCRIPTIVE_ONLY` unless the activity is provably negligible and preregistered as such.

### 2.3 Host substitution

If the current host cannot meet the gate, a dedicated host of the **same CPU class** and the **same frequency policy** may be used. Record the CPU model, core/thread count, RAM, OS build and power plan. Cross-host absolute comparison is prohibited unless the host class and frequency policy match; otherwise compare only within-run, cross-tokenizer.

---

## 3. During-run monitoring

- Sample system CPU every 60 s and retain the series.
- Record `process_list_snapshot` at start, midpoint and end.
- Record CPU frequency / effective clock if available.
- Record thermal or throttling indicators if available.
- Record any interruption, sleep, update or AV event.
- The benchmark worker must keep the network guard active for every worker.

### 3.1 During-run ceiling

Excluding the benchmark worker processes, mean system CPU must stay ≤ 10%. A sustained breach is a gate failure. The run may finish, but the result is `DESCRIPTIVE_ONLY`.

### 3.2 Interruption handling

On any interruption: mark the affected cell `INVALID_INTERRUPTED` with timestamp and cause; retain raw; do not splice. A rerun of the affected cell is a new versioned run.

---

## 4. Post-run audit

Produce `ENVIRONMENT_AUDIT.json` containing:

- the pre-launch gate result for ENV-01…ENV-11;
- the during-run CPU series and ceiling result;
- the process snapshots;
- any harness/AV/sync activity;
- the final eligibility status: `ELIGIBLE`, `DESCRIPTIVE_ONLY` or `INVALID`.

The audit must be reproducible from recorded files and hashed into the run manifest.

---

## 5. Record schema

`ENVIRONMENT_ACCEPTANCE_RECORD.json` must include:

```json
{
  "schema": "phase10.workstream_c_run_002.environment_acceptance.v1",
  "host": {
    "platform": "...",
    "cpu_model": "...",
    "logical_cpus": 12,
    "physical_cores": 8,
    "ram_gib": 15.7,
    "os_build": "..."
  },
  "power": {
    "plan_name": "...",
    "plan_guid": "...",
    "ac_power": true,
    "sleep_disabled": true
  },
  "idle_observation": {
    "duration_seconds": 120,
    "sample_count": 120,
    "mean_cpu_pct": 0.0,
    "p95_cpu_pct": 0.0,
    "max_cpu_pct": 0.0,
    "logical_cpus": 12,
    "background_logical_cpu_equivalent_at_mean": 0.0,
    "samples": []
  },
  "process_snapshot": [],
  "excluded_processes": [],
  "timer": {"source": "perf_counter_ns", "resolution_ms": 0.0},
  "network_guard": {"expected": 256, "observed": 256},
  "gate": {
    "ENV-01": "PASS",
    "ENV-02": "PASS",
    "ENV-03": "PASS",
    "ENV-04": "PASS",
    "ENV-05": "PASS",
    "ENV-06": "PASS",
    "ENV-07": "PASS",
    "ENV-08": "PASS",
    "ENV-09": "PASS",
    "ENV-10": "PASS",
    "ENV-11": "PASS",
    "overall": "ELIGIBLE"
  }
}
```

All values are recorded, never fabricated. A missing measurement is `NOT_AVAILABLE`, not a guessed number.

---

## 6. Failure handling

| Situation | Handling |
|---|---|
| Pre-launch gate fails | Do not launch. Record `NOT_ELIGIBLE` and the failed IDs. |
| Gate fails after launch | Finish or stop safely; mark `DESCRIPTIVE_ONLY`; no absolute performance claim. |
| Host changes mid-run | Mark affected cells `INVALID`; do not splice. |
| Harness/AV activity detected | Mark `DESCRIPTIVE_ONLY` unless preregistered as negligible. |
| Power plan changes | Mark `INVALID` for the affected window. |
| Timer resolution degrades | Mark affected units `INVALID`. |

The failure handling must be preregistered; it cannot be chosen after seeing results.

---

## 7. Relationship to historical evidence

`run_001` is not retroactively declared ineligible. It remains a valid **descriptive** run under its recorded environment, with `WORKSTREAM_C_INCONCLUSIVE`. The gate applies only to a future `run_002`. Absolute throughput from an eligible `run_002` host is **not** numerically comparable to `run_001`; only directional, within-run comparison is supported.

---

## 8. Reviewer checklist

1. Confirm ENV-01…ENV-11 are preregistered and objective.
2. Confirm the 120 s window and 5%/8%/10% limits.
3. Confirm the power plan is fixed-frequency and AC.
4. Confirm the process snapshot and exclusions.
5. Confirm the during-run ceiling and harness audit.
6. Confirm failure handling is honest and preregistered.
7. Confirm `run_001` is not reclassified.
