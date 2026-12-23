# Corpus Freeze-Control Procedure (Preparation Only)

Status: PROCEDURE DRAFT — NOT EXECUTED. No corpus frozen/cleared/downloaded/modified.
Controlling lock: C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK (NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9_consolidated_plan_lock/C_R3_9_CONTROLLING_BENCHMARK_PLAN_LOCK.json, SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5)
Inventory: NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_read_only_prelaunch_inventory/CORPUS_WORKLOAD_INVENTORY.json

## Inputs (existing, verified read-only)
- Source corpus: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d/datasets/corpus.json` (SHA-256 869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc, 39462 bytes).
- Corpus manifest: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c/CORPUS_MANIFEST.json` (inventory observed sidecar/manifest hash 2d292c1cc0968e42e4794c82da31264016c685257e090607b841f3d884771d6c; runtime inventory noted 0db0bef... discrepancy — re-verify before freeze).
- 18 workload files under `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c/workloads/` (all present, all hash-matched per inventory).

## Freeze steps (only after approval)
1. Re-verify raw-byte SHA-256 for source corpus, manifest, sidecar, and all 18 workload files. Any mismatch = STOP.
2. Confirm license/provenance decision record exists and is approved by authorized owner. If UNKNOWN/NOT_REVIEWED => do not freeze for execution.
3. Assign freeze identity: version ID, ISO-8601 freeze date/time, owner, intended use scope (pilot/RUN_002), immutable storage/location.
4. Create freeze manifest listing path, bytes, raw-byte SHA-256, role, and provenance/license decision ref for every file.
5. Generate self-excluding raw-byte SHA-256 manifest.
6. Immutability control: read-only; no edits/regeneration/downloads; any change requires new version ID + new manifest + new review.
7. Link controlling lock hash, runtime freeze record ref, and authorization record refs (when/if separately granted).

## Failure/invalidation
Any hash mismatch, missing file, post-freeze mutation, or missing license/provenance approval invalidates freeze.

## Default-deny
Missing required step/evidence => corpus/workload freeze NOT complete; pilot/RUN_002 authorization MUST NOT be granted.
