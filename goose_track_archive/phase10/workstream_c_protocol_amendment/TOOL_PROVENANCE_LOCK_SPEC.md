# C-R2 Tool Provenance Lock Specification

- **Amendment**: `C-R2`
- **Implements**: AMD-10 (tool-hash re-freeze and two-sided gate), AMD-09 (versioned rerun)
- **Applies to**: a future, separately authorized `run_002`
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No tool edit, lock regeneration, download or execution is authorized by this document**

This specification closes the C-R1 provenance finding `C-R1-PF-01` prospectively. It defines the tool inventory, the re-freeze procedure, the two-sided hash gate and the failure handling.

---

## 1. The finding being closed

`C-R1-PF-01` established:

| Item | Value |
|---|---|
| Plan-lock declared `run_benchmarks.py` | `3997b139685cdb00a04aeea049431ef1b3627c11f1a944fe7fe709338e8f9ba1` |
| Preserved executed `run_benchmarks.py` | `c98886fc022af9c0c1cbc98275be64f3bbe6b75ebcf57748fa34c229c29bfacd` |
| Plan-lock freeze time | 2026-12-05T05:33:29 |
| Executed file mtime | 2026-12-05T05:33:39 |

The orchestrator was edited after the lock was frozen. The preserved executed file matches the frozen Workstream C manifest, and all 256 raw worker artifacts carry its provenance, so `run_001` remains interpretable. The defect is that the lock did not exactly hash the executed orchestrator.

`run_001` is **not** reclassified. This specification prevents recurrence in `run_002`.

---

## 2. Tool inventory

Every tool that can affect measurement, aggregation, analysis or provenance must be listed:

- workload builder;
- benchmark worker;
- benchmark orchestrator;
- environment preflight / acceptance recorder;
- corpus manifest builder;
- statistical analysis and decision script;
- manifest generator;
- any patch or shim applied to the packages;
- the exact Python interpreter and virtual-environment freeze.

For each tool record:

| Field | Description |
|---|---|
| `role` | builder / worker / orchestrator / analysis / manifest / env |
| `path` | repository-relative path |
| `size_bytes` | exact size |
| `mtime` | last modification time |
| `sha256` | raw-byte SHA-256 |
| `copy_path` | preserved executed copy |
| `declared` | hash recorded in the plan lock |
| `actual` | hash recomputed at the gate |
| `match` | boolean |

---

## 3. Re-freeze procedure

1. Finish all tool edits.
2. Run the test suite and any dry-run that does not execute a measured benchmark.
3. Generate `TOOL_MANIFEST.sha256` over the tool inventory.
4. Compute the aggregate hash of `TOOL_MANIFEST.sha256`.
5. Write the new `BENCHMARK_PLAN_LOCK.json` with:
   - `tool_hashes` (per-file),
   - `tool_manifest_sha256` (aggregate),
   - `tool_inventory_generated` timestamp,
   - `corpus_manifest_sha256`,
   - `environment_record_sha256`.
6. Freeze the plan lock. **Do not edit any tool after this point.**
7. Copy every tool to a preserved `tools_executed/` directory with the same hashes.
8. Record the hashes in `COMMAND_LOG.json`.

If any edit is needed after step 6, restart the procedure from step 1 and re-freeze. There is no “small edit” exception.

---

## 4. Two-sided gate

### 4.1 Pre-launch gate

Immediately before launching the run:

- recompute every tool hash;
- compare to `TOOL_MANIFEST.sha256`;
- compare the manifest hash to the plan-lock `tool_manifest_sha256`;
- compare the corpus manifest and environment record hashes to the plan lock;
- verify the selected interpreter and package wheels.

If any comparison fails: **hard STOP**. Do not launch. Record the mismatch and the affected file.

### 4.2 Post-run gate

Immediately after the run:

- recompute every tool hash;
- compare to the plan lock;
- compare the preserved `tools_executed/` copies;
- verify the corpus and environment hashes are unchanged.

If any comparison fails: mark the run `INVALID_PROVENANCE`. Retain raw data; do not splice; do not issue a performance claim.

### 4.3 Gate log

Record in `COMMAND_LOG.json`:

```json
{
  "gate": "pre_launch",
  "timestamp": "...",
  "tools_checked": 9,
  "matched": 9,
  "mismatched": 0,
  "plan_lock_sha256": "...",
  "tool_manifest_sha256": "...",
  "result": "PASS"
}
```

and the equivalent `post_run` entry.

---

## 5. Plan-lock additions

The new plan lock must include at least:

```json
{
  "lock_id": "PHASE10_BENCHMARK_PLAN_LOCK_V2",
  "amendment_id": "C-R2",
  "protocol_version": "C-R2",
  "tool_hashes": {},
  "tool_manifest_sha256": "...",
  "tool_inventory_generated": "...",
  "corpus_manifest_sha256": "...",
  "environment_record_sha256": "...",
  "statistical_plan_sha256": "...",
  "measurement_unit": {
    "timed_unit_target_ms": 50,
    "K_per_cell": {},
    "warmup_units": 5
  },
  "block_budget": {
    "large_min_blocks": 8,
    "micro_meso_min_blocks": 5,
    "cold_min_reps": 10
  },
  "warm_modes": {
    "primary": "STEADY_STATE_WARM",
    "large_primary": "FRESH_PROCESS_WARM",
    "drift_threshold_pct": null
  },
  "uncertainty_target": {
    "ci95_halfwidth_fraction": 0.10,
    "block_cv_pct": 10.0,
    "mme_ratio": 0.10,
    "alpha": 0.05,
    "multiplicity": "holm_bonferroni"
  },
  "winner_policy": {
    "default": "NOT_DECLARED",
    "requires_replication": true
  }
}
```

`drift_threshold_pct` and other nulls must be filled and frozen before launch.

---

## 6. Run lineage

`run_002` must include `LINEAGE.json` linking:

- `amendment_id`: `C-R2`;
- `parent_run`: `run_001`;
- `parent_verdict`: `WORKSTREAM_C_INCONCLUSIVE`;
- `plan_lock_sha256`;
- `corpus_manifest_sha256`;
- `tool_manifest_sha256`;
- `environment_record_sha256`;
- `statistical_plan_sha256`;
- `raw_manifest_sha256`;
- `run_started`, `run_finished`;
- `operator`, `host`, `package_wheels`.

`run_001` must remain byte-identical. Verify `workstream_c/SHA256SUMS.txt` 830/830 before and after.

---

## 7. Failure handling matrix

| Failure | Handling |
|---|---|
| Tool hash mismatch before launch | STOP; do not launch; record |
| Tool hash mismatch after launch | `INVALID_PROVENANCE`; retain raw; no claim |
| Plan-lock aggregate mismatch | STOP or `INVALID` as above |
| Corpus hash mismatch | STOP; do not substitute |
| Environment record mismatch | STOP or `DESCRIPTIVE_ONLY` if already launched |
| Tool edited after freeze | Re-freeze and re-run the gates; do not patch |
| `run_001` hash changed | STOP; restore from preserved evidence |

---

## 8. Acceptance criteria

| ID | Criterion |
|---|---|
| AC-10a | `TOOL_MANIFEST` with path, size, mtime and SHA-256 exists for every execution/analysis tool. |
| AC-10b | The pre-launch verification passes for all tools and the plan-lock aggregate hash. |
| AC-10c | The post-run verification passes for all tools; a mismatch is `INVALID`. |
| AC-10d | Any mismatch is a hard STOP before launch or an `INVALID` finding after launch. |
| AC-10e | An exact copy of every executed tool is preserved with the raw evidence. |
| AC-10f | `BENCHMARK_PLAN_LOCK` embeds the tool-manifest aggregate hash. |

---

## 9. Reviewer checklist

1. Confirm the tool inventory is complete.
2. Confirm the re-freeze procedure and the no-edit-after-freeze rule.
3. Confirm both gates are logged and reproducible.
4. Confirm the plan-lock additions.
5. Confirm the lineage record.
6. Confirm `run_001` is unchanged.
7. Confirm `C-R1-PF-01` is closed prospectively, not by reinterpreting `run_001`.
