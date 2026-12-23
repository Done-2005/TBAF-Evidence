# Phase 6 Reproducibility Checklist (`TBAF_PHASE6_CONFIRMATORY_VALIDATION_001`)

**Audit Date:** `2026-12-17`  
**Audit Method:** Independent read-only forensic check (`audit_phase6.py`) over frozen configs, 50 run outputs, checkpoints, split caches, figure CSVs, and staged `MANIFEST.sha256`.

| Item | Verification Check | Status | Observed Evidence | Notes / Caveats |
|---|---|---|---|---|
| 1 | Frozen Preregistration Integrity | **PASS** | `phase6_prereg_locked.json` SHA-256 matches `phase6_prereg_locked.sha256` (`334b1935...c75949`) | Locks arms, datasets, seeds, and BPB policy; omits formal inferential statistical test plan |
| 2 | 50-Run Matrix Reconciliation | **PASS** | `50 / 50` runs in `phase6_run_matrix.json` present with `status = COMPLETED`, `0` missing, `0` duplicates | Uniform `max_steps = 600` (`600` `losses.jsonl` rows each) |
| 3 | Checkpoint Cryptographic Integrity | **PASS** | `50 / 50` `checkpoint_best.pt` SHA-256 hashes match `result.json["checkpoint"]["sha256"]` | `0` hash mismatches |
| 4 | Deterministic Execution Flags | **PASS** | `det_err = null` across `50 / 50` runs (`PyTorch 2.13.0+cu130`, `CUBLAS_WORKSPACE_CONFIG=:4096:8`) | 5 deterministic seeds (`20261221`–`20261225`) per cell |
| 5 | Dataset Leakage & Hygiene Check | **PASS (with subset note)** | `cpython_stdlib` unique paths `545/68/64` have `0` overlap across `train/validation/test` | `train.jsonl` sorted alphabetically; `train_eval_subset` (`[:250]`) introduces negative `overfit_gap` artifact |
| 6 | Tokenizer GitHub Provenance | **PASS** | Local `RTF` and `NRTF_CLEANROOM` match `Done-2005/RTF-NRTF-Tokenizer` (`ca240a5f...`) 100% file-for-file | `NRTF_CLEANROOM` remains `NON_CANONICAL_PROTOTYPE`; older `rtf-tokenizer v0.2.1` wheel lacks `filenames=` kwarg |
| 7 | Model Backbone & Weight Tying | **PASS (with total-param caveat)** | `10 / 10` audited checkpoints show bitwise `tok_emb == lm_head` / `value_emb == value_head`; `backbone_transformer_params = 3,159,552` (`+ 65,536 pos_emb`) | Total params vary `12.0x` (`3.29M` `BYTE_260` to `39.59M` `NRTF_CLEANROOM` stdlib); `RTF_FACTORED` adds untied `type_head`/`role_head` |
| 8 | Numerical Aggregate Verification | **PASS** | Independent recalculation of all 10 cell means & SDs yielded `max_agg_recomp_diff = 0.0`; `paired_t` & `p_raw` match `1e-12` | `hedges_g` formula uses unpaired pooled seed SD instead of paired $d_z$, inflating effect sizes (`-57` to `-276`) |
| 9 | Figure-to-CSV-to-Script Parity | **PASS (with visual/CPU notes)** | All `9` figure CSVs exist (`12, 12, 8, 10, 10, 18, 96, 70, 6` rows) and match `results/*.json`; regenerable via `make_figures.py` | `Fig7` (`N=500` stdlib) captured background `B013` CPU interference; minor text overlap near dot in `Fig3` Byte-260 |
| 10 | Publication Bundle Manifest | **PASS** | `62 / 62` files in `publication_bundle/` match `MANIFEST.sha256` (`0` mismatches) | Safe only if paired with audit remediations before external submission |
