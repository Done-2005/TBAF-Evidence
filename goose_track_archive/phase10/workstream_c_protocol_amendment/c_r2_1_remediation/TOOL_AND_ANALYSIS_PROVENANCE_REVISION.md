# C-R2.1 Tool and Analysis Provenance Revision

- **Remediation**: `C-R2.1`
- **Revises**: `../TOOL_PROVENANCE_LOCK_SPEC.md` (C-R2), specifically §4 (two-sided gate) and §5 (plan-lock additions)
- **Closes finding**: `F-12`
- **Preserves**: the prospective closure of `C-R1-PF-01`; `run_001` is not reclassified
- **Applies to**: a future, separately authorized `run_002` only
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No tool edit, lock regeneration, download or execution is authorized by this document**

This revision closes the analysis-script window left open by the C-R2 two-sided gate. The analysis script determines acceptance and the winner outcome, so its provenance must be at least as strong as the measurement tools. The two-sided gate currently stops before analysis; this revision adds a third gate and a post-analysis verification.

---

## 1. Scope and inheritance

The C-R2 tool inventory, re-freeze procedure, pre-launch gate and post-run gate are inherited unchanged. This revision:

- adds a **pre-analysis hash gate** between the post-run gate and analysis;
- adds an `ANALYSIS_MANIFEST.sha256` and an `analysis_executed/` preserved copy;
- adds a **post-analysis verification** after `STATISTICAL_SUMMARY.json` is produced;
- adds `analysis_manifest_sha256` to the amended plan lock;
- adds the interpreter, wheels and shims to the exact tool inventory.

---

## 2. Existing two gates (inherited)

| Gate | Timing | Stop condition |
|---|---|---|
| `pre_launch` | immediately before launch | any hash mismatch → hard `STOP`; do not launch |
| `post_run` | immediately after the run | any hash mismatch → `INVALID_PROVENANCE`; retain raw; no claim |

Both gates recompute every tool hash, compare to `TOOL_MANIFEST.sha256` and the plan-lock aggregate, and compare the corpus and environment record hashes. Both log to `COMMAND_LOG.json`.

---

## 3. Three-gate model

This section closes `F-12`. The full chain is now:

```
pre_launch gate  →  run  →  post_run gate  →  pre_analysis gate  →  analysis  →  post_analysis verification
```

### 3.1 Pre-analysis gate

Immediately after the post-run gate and **before** any analysis code runs:

1. recompute the SHA-256 of every analysis file (analysis script, decision script, plotting/reporting helpers, statistical library shim);
2. compare to `ANALYSIS_MANIFEST.sha256`;
3. compare the manifest hash to the plan-lock `analysis_manifest_sha256`;
4. verify the interpreter and every analysis wheel against `TOOL_MANIFEST.sha256`.

If any comparison fails: **hard STOP**. Do not run the analysis. Record `INVALID_ANALYSIS_PROVENANCE`, the mismatched file and the expected/actual hashes.

### 3.2 Post-analysis verification

After `STATISTICAL_SUMMARY.json` and the winner decision are produced:

1. re-hash the exact executed analysis source and compare to `analysis_executed/` and to `ANALYSIS_MANIFEST.sha256`;
2. confirm the summary was produced by the preserved source (the source hash is embedded in the summary);
3. if any hash differs, **withdraw the result**: mark the analysis `INVALID_ANALYSIS_PROVENANCE`, retain raw, and do not issue a performance claim or winner.

### 3.3 No edit-after-lock rule

A post-lock edit to any analysis file invalidates the analysis and requires a full re-freeze from `TOOL_PROVENANCE_LOCK_SPEC.md §3`, plus both pre-launch and pre-analysis gates. There is no "small analysis edit" exception.

### 3.4 Gate log entries

`COMMAND_LOG.json` must contain three entries:

| Gate | Timestamp | Fields |
|---|---|---|
| `pre_launch` | before launch | tools_checked, matched, mismatched, plan_lock_sha256, tool_manifest_sha256, result |
| `post_run` | after run | same, plus corpus/environment hash state |
| `pre_analysis` | after post-run, before analysis | analysis_files_checked, matched, mismatched, analysis_manifest_sha256, plan_lock_sha256, result |

A fourth `post_analysis` verification entry records the executed-source hash and the summary hash.

---

## 4. Analysis manifest

`ANALYSIS_MANIFEST.sha256` lists every analysis file:

| Field | Description |
|---|---|
| `role` | analysis / decision / reporting / shim |
| `path` | repository-relative path |
| `size_bytes` | exact size |
| `mtime` | last modification time |
| `sha256` | raw-byte SHA-256 |
| `copy_path` | preserved executed copy under `analysis_executed/` |
| `declared` | hash recorded in the plan lock |
| `actual` | hash recomputed at the gate |
| `match` | boolean |

`analysis_executed/` contains a byte-identical copy of every analysis file that actually ran, preserved with the raw evidence.

---

## 5. Tool inventory additions

The exact tool inventory now includes:

- the Python interpreter (path, version, SHA-256);
- every installed wheel used by measurement or analysis (`pip freeze` plus per-wheel SHA-256);
- every patch or shim applied to either package;
- the environment preflight recorder and corpus manifest builder;
- the statistical analysis and decision script;
- the manifest generator.

An untracked interpreter or wheel is a provenance defect even if the top-level scripts match.

---

## 6. Failure handling

| Failure | Handling |
|---|---|
| Analysis hash mismatch before analysis | `STOP`; do not analyze; record `INVALID_ANALYSIS_PROVENANCE` |
| Analysis source edited after the plan lock | Full re-freeze; both gates rerun; the prior analysis is void |
| Analysis hash mismatch after analysis | Withdraw the result; `INVALID_ANALYSIS_PROVENANCE`; no claim |
| Summary not reproducible from preserved source + raw data | Withdraw the result; no claim |
| Interpreter/wheel mismatch | `STOP`; re-freeze the tool manifest |

---

## 7. Plan-lock additions

The amended plan lock adds:

```json
{
  "analysis_manifest_sha256": "...",
  "analysis_files": {},
  "analysis_executed_dir": "analysis_executed/",
  "interpreter": {"path": "...", "version": "...", "sha256": "..."},
  "wheels": {},
  "gates": ["pre_launch", "post_run", "pre_analysis", "post_analysis"]
}
```

`analysis_manifest_sha256` must be non-null and verified before launch.

---

## 8. Acceptance criteria

| ID | Status | Text |
|---|---|---|
| `AC-10g` | **ADOPTED** | "A pre-analysis gate runs after the post-run gate and before analysis, recomputes every analysis-file hash, compares to `ANALYSIS_MANIFEST.sha256` and the plan-lock `analysis_manifest_sha256`, and hard-STOPs on any mismatch." |
| `AC-10h` | **ADOPTED** | "The exact executed analysis source is preserved in `analysis_executed/` and re-verified after `STATISTICAL_SUMMARY.json`; a mismatch withdraws the result." |
| `AC-10i` | **ADOPTED** | "`TOOL_MANIFEST.sha256` includes the interpreter, every wheel used by measurement or analysis, and every patch or shim." |
| `AC-10j` | **ADOPTED** | "`COMMAND_LOG.json` records the pre-launch, post-run, pre-analysis and post-analysis gate entries with recomputable results." |

`AC-10a` through `AC-10f` are preserved unchanged.

---

## 9. Boundary

This is a specification revision. It does not edit a tool, regenerate a lock, download, install, execute, perform a Git operation or publish. `C-R1-PF-01` is closed prospectively only; `run_001` remains byte-identical and `WORKSTREAM_C_INCONCLUSIVE`.
