# CAMPAIGN_CONFIG_AMENDMENT_V1
Generated: 2026-12-04T08:29:42.644089+05:30
Status: DESIGN_ONLY_NOT_AUTHORIZED
Authorization: NOT_AUTHORIZED

## Base
- Preserves seeds [42,43,44,45,46] and 10 run slots from C3 config.
- No value below is treated as approved unless explicitly labeled VERIFIED_FROM_EXISTING_EVIDENCE and accepted by human authorization.

## Field decisions
| Field | Status | Decision | Evidence |
|---|---|---|---|
| goose_executable_identity_version_sha256 | REQUIRES_ADDITIONAL_EVIDENCE | UNRESOLVED - no Goose executable path/version/SHA-256 found in workspace evidence. Must be recorded before any run. | workspace search found no goose exe/manifest; configs do not pin executable. |
| model_initialization | REQUIRES_ADDITIONAL_EVIDENCE | UNRESOLVED - Stage C-family config records architecture/optimizer but not explicit init scheme/seed derivation. Must reference authoritative Goose/Stage C init. | configs/model_benchmark_config.json has no initialization field; C3 config marked UNRESOLVED. |
| initialization_seed_policy | PROPOSED_REQUIRES_APPROVAL | PROPOSED: use fixed run seed [42-46] as sole RNG seed passed to Goose; derive no secondary seeds unless explicitly recorded. Requires approval and Goose init confirmation. | SEED_REGISTRY_V1.json; no conflicting authoritative policy found. |
| learning_rate_schedule | PROPOSED_REQUIRES_APPROVAL | PROPOSED: constant lr=0.03 as in existing model_benchmark_config.json (no schedule field). Treat as constant schedule pending explicit approval. | configs/model_benchmark_config.json training.lr=0.03, no schedule key. |
| checkpoint_frequency | PROPOSED_REQUIRES_APPROVAL | PROPOSED: checkpoint at final step 300 and every 100 steps (100,200,300) plus best-val if val eval exists; exact cadence requires approval with eval cadence. | No authoritative checkpoint cadence found; smoke saved ckpt. |
| evaluation_cadence_procedure | REQUIRES_ADDITIONAL_EVIDENCE | UNRESOLVED - eval split usage/cadence/metric computation not fully specified in authoritative config. Must define train/val/test eval points and primary metric extraction. | model_benchmark_config.json lacks eval cadence; smoke report shows init/train/val/test fields but not campaign cadence. |
| primary_endpoint_estimand | UNRESOLVED_BLOCKING | UNRESOLVED - primary endpoint must be fixed before execution. Candidate: final test loss on frozen test split per run (descriptive small-n comparison), but not approved. | STATISTICAL_ANALYSIS_PLAN_V1 marked primary UNRESOLVED. |
| hardware_runtime_environment | REQUIRES_ADDITIONAL_EVIDENCE | UNRESOLVED - exact approved CPU/GPU/RAM/OS/driver/Goose runtime environment not recorded as campaign target. | env_probe.json exists for prior probes but not approved campaign hardware lock. |
| max_parallel_runs | PROPOSED_REQUIRES_APPROVAL | PROPOSED: max 1 concurrent run to avoid resource interference/non-determinism; requires approval. | No authoritative parallelism policy found. |
| determinism_settings | REQUIRES_ADDITIONAL_EVIDENCE | UNRESOLVED - f64/Goose determinism controls, kernel/thread/env settings must be explicitly recorded and verified; known nondeterminism must be documented. | C3 config listed randomness controls but details UNRESOLVED. |
| rtf_interchange_authority | PROPOSED_REQUIRES_APPROVAL | PROPOSED: use Cycle 2 provenance-verified RTF revalidation/interchange artifacts for RTF authority; preserve historical stage_d RTF interchange as quarantined unverified. Semantic equivalence to historical NOT_VERIFIED. | cycle2 rtf_revalidation_manifest.json provenance OK; historical D1/D2 quarantined in RTF_HISTORICAL_EVIDENCE_REVALIDATION.md. |
| near_duplicate_data_policy | PROPOSED_REQUIRES_APPROVAL | PROPOSED: for frozen synthetic corpus, enforce exact doc-id/hash overlap = 0 across splits (already recorded) and run static near-duplicate text/hash check before campaign; any nonzero requires review. No new data. | dataset_provenance.json shows leakage 0/0/0; near-duplicate policy unresolved in C3. |
| max_reruns | PROPOSED_REQUIRES_APPROVAL | PROPOSED: max 1 rerun per failed run cell for infra failure only; rerun not independent seed; original retained; requires approval. | C3 failure policy proposed 1 rerun, unapproved. |
| invalid_run_threshold_handling | PROPOSED_REQUIRES_APPROVAL | PROPOSED: any run with provenance mismatch, wrong split/config/hash, missing required telemetry/checkpoint, or nonzero critical exit is invalid; >20% invalid in any tokenizer cell => campaign BLOCKED; threshold requires approval. | C3 failure policy proposed >20% threshold, unapproved. |

## Summary
- VERIFIED_FROM_EXISTING_EVIDENCE: 0
- PROPOSED_REQUIRES_APPROVAL: 8
- REQUIRES_ADDITIONAL_EVIDENCE: 5
- UNRESOLVED_BLOCKING: 1

