# Model and Training Configuration — Evidence Inventory (D-REQ-006 / ODR-D-004, ODR-D-009)

**Date:** 2026-12-12
**Status:** INVENTORY FOR OWNER DECISION — CONFIG NOT FIXED, NOT APPROVED
**Execution authorization:** NONE.

This inventory separates **verified values** from **unresolved fields** and from genuinely **missing artifacts**. It corrects the package statement that "no model identity or training config record exists."

---

## 1. Adjudication of the two reviews

| Claim | Source | Adjudication |
|---|---|---|
| "No model identity or training config record exists" is false | Cloud review F4 | **UPHELD — VERIFIED** |
| A partial Phase 9 config exists and should be amended, not invented | Cloud review D-REQ-006.4 | **UPHELD — VERIFIED, and stronger than the cloud review knew** |
| Governance status "model/config not fixed" | Qwen review | **UPHELD on status**, but it missed that a concrete Stage D model was trained and checkpointed |
| Engine feasibility is part of the model/config gate | Cloud review F9 | **UPHELD**, with correction (see `GOOSE_ENGINE_FEASIBILITY_ASSESSMENT.md`) |

**Important correction to both reviews:** the cloud review found the *config* but not the *executed artifacts*. The repository contains actual Stage D checkpoints, datasets and results with hashes (see §3). So D-REQ-006 is `PARTIAL`, not a blank slate.

---

## 2. Verified configuration (repository citations)

Source of record: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/configs/model_benchmark_config.json` (SHA-256 `93f1f710dba5774fca4e9f8aca932c6b7c8c84c6e90b801f25d86042b3d620ac`, as pinned at `CAMPAIGN_CONFIG_V1.json:58`; recomputed and matched).

| Field | Value | Evidence |
|---|---|---|
| Family | Stage C-family small decoder-only Transformer (`.goose` spec) | `CAMPAIGN_CONFIG_V1.json:59` |
| `d_model` | 16 | `model_benchmark_config.json:12-25`; `CAMPAIGN_CONFIG_V1.json:60` |
| `n_heads` | 2 | same |
| `d_ff` | 32 | same |
| `seq` (context) | 48 | same |
| `block` | 1 | same |
| `dtype` | f64 | same |
| Optimizer | `sgd_momentum` | same |
| `lr` | 0.03 | same |
| `momentum` | 0.9 | same |
| `grad_clip` | 1.0 | same |
| Batch | 1 sequence/step, deterministic cycling | same |
| Steps | 300 | same |
| Seeds | 42–46 (5 runs) | `model_benchmark_config.json:4-11`; `SEED_REGISTRY_V1.json:7-33` |
| Vocab size | 37 (both pipelines) | `INTERCHANGE_MANIFEST.json:24,40` |
| Pipelines | `nrtf-aww-cleanroom-prototype==0.1.0`, `relational_token_framework==0.2.2rc1` | `STAGE_D_CONFIG.json:25-28` |

---

## 3. Verified executed artifacts (new evidence not weighed by either review)

**VERIFIED FACT — Stage D produced concrete checkpoints and results.**

| Artifact | Value | Evidence |
|---|---|---|
| NRTF checkpoint | `.../stage_d/checkpoints/nrtf_ckpt.json`, SHA-256 `3abbcadbe406716ba475fb950fdf8937e486bd8cbe86a19f0f91af20e6499513` | file + `nrtf_ckpt.sha256`; recomputed match |
| RTF checkpoint | `.../stage_d/checkpoints/rtf_ckpt.json`, SHA-256 `352c24e6179214ad632f7256cef7232389fea2444cc096b89f2cdb8fc5486fa9` | file + `rtf_ckpt.sha256`; recomputed match |
| Checkpoint params `n` | 4,245 | both checkpoint JSON `n` fields |
| Checkpoint shape | seq 48, d_model 16, n_heads 2, d_ff 32 | checkpoint JSON |
| Single-run training result | NRTF test loss 1.149 / RTF test loss 0.628 | `.../stage_d/reports/STAGE_D_RESULTS.json:52,160` |
| Fresh-process reload | rc=0 both pipelines | `STAGE_D_RESULTS.json:106-118,214-226` |
| Corpus | 360 docs, SHA-256 `869cb633...` | `INTERCHANGE_MANIFEST.json:6`; recomputed match |
| Splits | train 251 / val 54 / test 55, hashes recorded | `INTERCHANGE_MANIFEST.json:8-12` |

**Caveat (do not over-read):** this is a **single-run, synthetic-corpus, `PHASE9_STAGE_D_PARTIAL`** result (`STAGE_D_FINAL_VERDICT.json:2-4`). It proves the pipeline can run; it does not prove cross-tokenizer comparability and does not constitute the D result.

---

## 4. Unresolved configuration fields (must be fixed before D execution)

All from `CAMPAIGN_CONFIG_V1.json:72-84` and `CAMPAIGN_CONFIG_AMENDMENT_V1.json:15-99`:

| Field | Status | Citation |
|---|---|---|
| `model_initialization` (scheme + seed derivation) | `REQUIRES_ADDITIONAL_EVIDENCE` | `CAMPAIGN_CONFIG_V1.json:72`; amendment `:23-26` |
| `initialization_seed_policy` | `PROPOSED_REQUIRES_APPROVAL` | amendment `:29-32` |
| `learning_rate_schedule` | `PROPOSED_REQUIRES_APPROVAL` (constant lr assumed) | `CAMPAIGN_CONFIG_V1.json:73`; amendment `:35-38` |
| `checkpoint_frequency` | `PROPOSED_REQUIRES_APPROVAL` (100/200/300 + best-val) | `CAMPAIGN_CONFIG_V1.json:76`; amendment `:41-44` |
| `evaluation_cadence_procedure` | `REQUIRES_ADDITIONAL_EVIDENCE` | `CAMPAIGN_CONFIG_V1.json:77`; amendment `:47-50` |
| `goose_executable_identity_version_sha256` | `REQUIRES_ADDITIONAL_EVIDENCE` | amendment `:17-20`; `CAM-GOOSE-IDENT` `RISK_AND_BLOCKER_REGISTER.md:22` |
| `hardware_runtime_environment` | `REQUIRES_ADDITIONAL_EVIDENCE` | `CAMPAIGN_CONFIG_V1.json:104`; amendment `:59-62` |
| `determinism_settings` | `REQUIRES_ADDITIONAL_EVIDENCE` | `CAMPAIGN_CONFIG_V1.json:78-84`; amendment `:71-74` |
| `max_parallel_runs` | `PROPOSED_REQUIRES_APPROVAL` (max 1) | `CAMPAIGN_CONFIG_V1.json:103`; amendment `:65-68` |
| `max_reruns` | `PROPOSED_REQUIRES_APPROVAL` (1 infra rerun) | amendment `:89-92` |
| `invalid_run_threshold_handling` | `PROPOSED_REQUIRES_APPROVAL` (>20% ⇒ blocked) | amendment `:95-98` |
| `near_duplicate_data_policy` | `PROPOSED_REQUIRES_APPROVAL` | amendment `:83-86` |

**Truly missing (not merely unresolved) — no field anywhere in the inspected evidence:**
- **Stop criteria / max wall-clock / early-stopping trigger.** `REAL_MODEL_VALIDATION_PROTOCOL.md:71` requires "stop criteria" in the authorization, but no value exists. The amendment's checkpoint/eval fields do not define a stop rule.
- **Engine artifact identity hash (the `.goose` executable/model object), distinct from the checkpoint hash.** `CAMPAIGN_CONFIG_AMENDMENT_V1.json:19` records that no Goose executable path/version/SHA-256 was found. The Stage D run used a locally assembled source bundle (`.../stage_d/source_snapshots/stage_c_src/...`); those source files exist but are not pinned by an approved identity record.

---

## 5. Distinction the package conflated: three different "identities"

1. **Tokenizer identity** — resolved: RTF `e1ffdb9...`, NRTF `ce475cd3...` (`WORKSTREAM_A_SUMMARY.json:6-23`).
2. **Checkpoint identity** — resolved for the single Stage D run: `3abbcadb...` / `352c24e6...` (§3).
3. **Engine/model-spec identity** — **not resolved**: no approved Goose executable/model `.goose` artifact hash (`CAMPAIGN_CONFIG_AMENDMENT_V1.json:19`; `CAM-GOOSE-IDENT` `RISK_AND_BLOCKER_REGISTER.md:22`).

`ODR-D-009` asks to "provide model identity (same as ODR-D-004)"; that equivalence is only valid for item 3, and item 3 is the one still missing. Checkpoint hashes do **not** substitute for engine identity.

---

## 6. Proposed decision (owner)

**PROPOSED DECISION (ODR-D-004 / ODR-D-009):**
1. Amend the existing Phase 9 config rather than invent a new one.
2. Fix the unresolved fields in §4 with concrete, cited values.
3. Record the engine/model-spec artifact identity and SHA-256 separately from the checkpoint hash (or explicitly define the identity object and how it is hashed).
4. Add explicit stop criteria / max wall-clock.
5. Attach the engine-feasibility determination from `GOOSE_ENGINE_FEASIBILITY_ASSESSMENT.md`.
6. Any Goose build/compile needed to produce the pinned artifact is a separate authorized action (`EXECUTION_AUTHORIZATION_BOUNDARIES.md:19`).

**This document approves nothing and authorizes nothing.**
