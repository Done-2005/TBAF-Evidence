# CHECKPOINT_ARCHIVAL_NOTE

Model checkpoint binaries (`final_checkpoint.pt`, 12 files, ~765 MB total) from `TBAF_PHASE4H_CAMPAIGN_EXECUTION_001/runs/*/final_checkpoint.pt` were intentionally NOT uploaded to this GitHub evidence repository due to size.

What IS uploaded (sufficient for audit of recorded outcomes):
- Per-run `run_result.json` (includes `final_checkpoint_sha256`, `final_model_state_hash`, metrics, config/vocab hashes).
- `RUN_RESULTS.json`, `AGGREGATED_DESCRIPTIVE_RESULTS.json`, `RESOURCE_ACCOUNTING.json`, `RUN_LEDGER.json`, `RUN_INVENTORY.json`.
- Per-run `run.log`.
- `CHECKPOINT_INVENTORY.json` (in campaign package if present) / run_result fields record checkpoint hashes.
- Independent audit reconciliation (`TBAF_POST_CAMPAIGN_INDEPENDENT_EVIDENCE_AUDIT_001`) verified checkpoint hash presence and loadable metadata.

Local/archival location (original workspace): `RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001/TBAF_PHASE4H_CAMPAIGN_EXECUTION_001/runs/<run_id>/final_checkpoint.pt`.

To verify any archived checkpoint: compute SHA-256 and compare to `final_checkpoint_sha256` in the corresponding `run_result.json`.

Caveat (F-001): checkpoint state_dict contains trainable parameters plus persistent `causal_mask` buffer [256,256] (+65,536 elements); recorded `n_params` is trainable-parameter count.
