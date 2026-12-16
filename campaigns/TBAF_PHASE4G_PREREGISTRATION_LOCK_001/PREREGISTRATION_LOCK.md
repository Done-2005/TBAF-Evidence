# PREREGISTRATION_LOCK (H)

- Lock ID: `TBAF-PREREG-LOCK-001`
- Phase: `TBAF_PHASE4G_PREREGISTRATION_LOCK_001`
- Date (UTC): 2026-12-15
- Status: **LOCKED (project preregistration record, manifest-verified)**
- Authorized by: DONE MS Maso (owner, explicit in-session authorization)

## Scope
This lock fixes the TBAF M3 descriptive 4-arm / 3-seed model-behavior study design, identities, analysis boundaries, and controls **for preregistration purposes**. It does **NOT** authorize campaign execution.

## Locked design
- Type: descriptive-only (no winner/superiority/source-text compression/likelihood-equivalence claims).
- Primary arms (4): `rtf_published`, `aww_candidate`, `bpe_reference`, `char_reference`.
- Deferred conditional ablation (not primary): `rtf_candidate` (non-independent RTF pair; 4-arm study must not be represented as 5-arm).
- Seeds (3): `20261213`, `20261214`, `20261215`.
- Primary runs: 12.

## Locked configuration
- Corrected M3 config SHA-256: `1c1c2308b10a5b9bd837d9b69488ab1c45a02fffb4c7a6fafd867a4c232a3ce8`
- Source: `RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001/TBAF_PHASE4_FINAL_READINESS_001/RESOLVED_MODEL_CONFIGURATION.json`
- Pilot char vocab 62 excluded; sealed `char_reference` vocab size 61 required.

## Canonical sealed identities (locked reference)
Canonical source: `RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001/TBAF/evidence/tokenizer_identity/tokenizer_identity.json` (sha256 `3c57b0fcd8f7f6ecdb47948d8893f5d0afe5df61792e465f85e9a3e7481724f7`, overall_identity_sha256 `3325dae0ab235a9ec32f67b213aaec513498c404885df1cc15d192f186c64f1e`).

Execution-critical sealed fields (locked): per-arm `artifact_sha256`, `vocab_sha256`, `vocab_size`, and canonical per-arm `identity_sha256` from tokenizer_identity.json. See `PREREGISTRATION_LOCK.json`.

## Dataset / window gate (locked)
- train sha256: `b56169677a09ecf2e8c31b88b2df40f1c889e545945da712aaffb3d850a26d16`
- validation sha256: `a39996815f6706d406cc0f029313a50e375dcfadd31a992b03f216e5d36022c0`
- test sha256: `fd39642b93f31c6f919e754828c760733008cc51d81cbabc50494768d0e316e7`
- windows_36 sha256: `f95d9dd97a9034de4488d68a449cd097c01a06f1f160067d88843c5b3ca98ad6`
- Authoritative window gate: `TBAF_PHASE3C_ISOLATED_ENVIRONMENTS_001/WINDOW_GATE_RESULTS.json` = PASS (36 words, 0 overflow, all 5 arms). Phase 3B root PARTIAL is non-authoritative.

## Determinism gate (evidence; narrow scope)
- `TBAF-PHASE4C-DETERMINISM-REPEAT-GATE-001`: PASS (char_reference, seed 20261213, 2 fresh-process runs, 100 steps, checkpoints 50/100). Evidence: `TBAF_PHASE4E_DETERMINISM_EXECUTION_001/`.
- Does NOT prove campaign-wide determinism. Does NOT authorize campaign.

## Budget / stop rule (locked)
- Cumulative GPU ceiling: 4.0 GPU-hours (includes all GPU activity; no reset).
- Stop/return threshold: 3.8 GPU-hours cumulative.
- Used before lock: 0.014373966613861502 GPU-h. Remaining: 3.9856260333861385 GPU-h.

## Statistical / reporting boundaries (locked)
- Descriptive only. Post-hoc only as preregistered. No winner/superiority/source-text compression/likelihood-equivalence claims.
- Report per-seed and aggregate descriptively; disclose limitations and unresolved scope boundaries.

## Exclusions / failure handling (locked)
- No silent retries. Any mismatch/NaN/Inf/overflow/budget breach => stop, preserve evidence, report.
- No dataset/tokenizer/model/arch/env changes. No frozen-evidence modification.
- `rtf_candidate` excluded from primary panel.

## D-IDENT disposition (resolved by clarification)
- D-IDENT-001/002: resolved by clarification (no frozen evidence change). Canonical identity source is tokenizer_identity.json; mismatched per-arm identity_sha256 values in RESOLVED_MODEL_CONFIGURATION.json are non-canonical transcription/derivation inconsistencies. Artifact/vocab hashes match across sources and were the execution-critical sealed checks. See `D_IDENT_DISPOSITION.json`.

## Explicit non-authorization
- Decision I (12-run training campaign): **NOT AUTHORIZED**.
- No GPU training/inference/benchmarking. No new runs/reruns. No dependency/env changes. No Git/GitHub/publication.

## Integrity
See `MANIFEST.sha256` for this lock package. Verification required before any claim of lock.
