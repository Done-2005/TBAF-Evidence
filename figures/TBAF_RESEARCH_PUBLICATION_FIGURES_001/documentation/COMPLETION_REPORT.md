# TBAF_RESEARCH_PUBLICATION_FIGURES_001 — Completion Report

- Date (UTC): 2026-12-15
- Verdict: **FIGURES_COMPLETE_WITH_DISCLOSED_GAPS**
- Mode: Figure preparation from existing verified evidence only. No new experiments, no training/inference/benchmarks/GPU runs, no dependency installs, no Git/publication.

## Output path
`RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001/TBAF_RESEARCH_PUBLICATION_FIGURES_001/`

## What was used (manifests verified before use)
- `TBAF_PHASE4H_CAMPAIGN_EXECUTION_001` (52/52 BAD=0) — 12-run campaign evidence (RUN_RESULTS/aggregates/resources/logs/run_result.json).
- `TBAF_PHASE4G_PREREGISTRATION_LOCK_001` (5/5 BAD=0) — preregistration lock.
- `TBAF_PHASE4I_FIT_PROTOCOL_ALIGNMENT_001` (7/7 BAD=0) — aligned runner/preflight.
- `TBAF_POST_CAMPAIGN_INDEPENDENT_EVIDENCE_AUDIT_001` (12/12 BAD=0) — independent audit; metric reconciliation 0 per-run / 0 aggregate mismatches.
- `TBAF_RESEARCH_PAPER_FIGURE_COMPLETION_001` (41/41 BAD=0) — existing 11 intrinsic research figures/tables/provenance (copied as-is, not regenerated).
- `TBAF` implementation baseline manifest (105/105 BAD=0, verified).

## Figure counts
- Total SVG figures: **20**
  - Group A intrinsic tokenizer (preserved existing): **11** (`fig01`–`fig11`)
  - Group B model behaviour (new, from campaign evidence): **9** (`B1`–`B9`)
  - Group C resource/performance (dedicated): **0** (resource metrics included as B6–B8 and intrinsic A6–A10)

## Group A (intrinsic) — preserved, not regenerated
A1 fig01 capability matrix, A2 fig02 fertility, A3 fig03 vocabulary composition, A4 fig04 UNK/OOV, A5 fig05 preservation, A6 fig06 encode latency, A7 fig07 decode latency, A8 fig08 encode throughput, A9 fig09 length scaling, A10 fig10 memory (measurement-scope explicit in source), A11 fig11 robustness. Source: existing completion package, copied unchanged.

## Group B (model behaviour) — generated from audited campaign records
- B1 Training loss progression — **SPARSE RECORDED SAMPLES** (28 `step_records` points/run available; full per-step trace not available; no reconstruction).
- B2 Final training loss (per-seed + mean±pop std, n=3).
- B3 Validation bits/token (per-seed + mean±pop std, n=3).
- B4 Test bits/token (per-seed + mean±pop std, n=3).
- B5 Seed variability (population std for loss/val bpt/test bpt).
- B6 Training GPU-hours per run.
- B7 Wall-clock minutes per run.
- B8 Peak GPU memory allocation (PyTorch CUDA peak allocated).
- B9 Training loss vs test bits/token scatter (descriptive only).

## Tables
- Intrinsic (preserved): table01–table09 (.csv/.md).
- Model behaviour: T10 per-run results, T11 descriptive aggregates.
- Resource: T12 resource accounting.

## Verification
- Package manifest: **58 entries, BAD=0** (`verification/FIGURE_MANIFEST.sha256` and top-level `MANIFEST.sha256`).
- Figure data validation: **24/24 checks passed** (`all_mean_match=true`, `all_pop_std_match=true`) — recomputed from raw `RUN_RESULTS.json` / aggregates.
- Independent audit reconciliation (source): 0 per-run mismatches, 0 aggregate mismatches.
- Source hashes recorded: `verification/SOURCE_HASH_VERIFICATION.json`.
- No data silently discarded; n=3 present for all arms/metrics; no synthetic trajectory points.

## Mandatory scientific caveats (applied)
- **F-001:** `n_params` = trainable parameters; checkpoint state_dict also contains 256x256 causal_mask buffer (+65,536 elements). Labeled/disclosed.
- **F-004:** bits/token is per tokenizer token stream (different vocabularies/tokenizations), NOT source-text-normalized; not compression/likelihood/superiority.
- **F-005:** determinism evidence narrow only (char_reference, seed 20261213, two independent processes, 100 steps). No general determinism claim.
- n=3 seeds/arm, single-domain corpus, descriptive only, no significance/superiority/winner/universal-quality claims.

## Disclosed gaps (owner attention)
1. **B1 full per-step loss trace unavailable** — only 28 sparse recorded `step_records` points per run exist in preserved evidence; figure is labeled sparse and not reconstructed.
2. **Per-run GPU temp/utilization/memory time series unavailable** — only pre/post GPU snapshots and peak CUDA allocation/wall-clock/GPU-hours are recorded.
3. **Token-length distribution / vocab-utilization / bytes-per-token normalization** — only where existing intrinsic evidence supports; no new measurements added. Source-text-normalized cross-tokenizer compression metric intentionally not produced (would risk F-004 violation without new preregistered method).
4. **No statistical inference** — n=3 descriptive only.
5. **Resource figure folder** has no separate SVGs (resource covered by B6–B8 + A10) — documented.

## Restrictions respected
No training/inference/benchmarks/new tokenizer experiments/GPU execution/dependency installs. No changes to tokenizer packages, datasets, checkpoints, preregistration, or frozen campaign evidence. No Git commits/pushes/GitHub publication. Existing intrinsic figures preserved; no earlier package overwritten.

## Final verdict
**FIGURES_COMPLETE_WITH_DISCLOSED_GAPS**
