# CAMPAIGN_PROTOCOL_V1
Generated: 2026-12-04T08:17:27.989574+05:30
Status: DESIGN_ONLY_NOT_AUTHORIZED
Authorization: **NOT_AUTHORIZED** - no training, no benchmark execution, no campaign launch.

## 1. Purpose
Define an executable-in-principle, reviewable protocol for a future five-seed Goose comparative campaign between NRTF clean-room and RTF frozen canonical tokenizers. This document grants **no execution permission**.

## 2. Preconditions (all required before any execution authorization)
- Independent review of Cycle 3 deliverables passes or passes with explicitly accepted limitations.
- IR-C2-001 manifest integrity remediation accepted.
- Protected-hash pre-gate passes for AWW original, RTF 0.2.2-rc1 wheel/sdist, NRTF clean-room wheel; RTF 0.2.1 recorded.
- Frozen wheels/environments verified fail-closed with provenance (module file, dist metadata, direct_url/wheel SHA, site-packages containment).
- Copy-3 spec/F2 receipt status explicitly recorded (unavailable/unverified currently).
- Goose executable identity/hash and exact approved model config resolved and recorded.
- Dataset/split/interchange hashes verified unchanged.
- Campaign config SHA-256 frozen and recorded.
- Explicit human authorization recorded in evidence.

## 3. Run matrix
- Tokenizers: `nrtf_cleanroom` (nrtf-aww-cleanroom-prototype==0.1.0, wheel ce475cd3...), `rtf_frozen_canonical` (relational_token_framework==0.2.2rc1, wheel e1ffdb9...).
- Fixed seeds: [42,43,44,45,46]. 5 independent runs per tokenizer = 10 runs.
- No random seed generation during execution. No rerun counted as independent unless pre-registered as replacement under failure policy.

## 4. Per-run identity (required)
Each run record must include: unique experiment_id, tokenizer identity, package name/version, wheel SHA-256, module file/dist metadata, seed, corpus/split/interchange identities and hashes, config path/SHA-256, Goose exe path/version/SHA-256, Python version, env path, cwd, command line, start/end timestamps, exit status, checkpoint identity/SHA-256, fresh-process reload status, telemetry/result paths.

## 5. Model/training (from approved config; unresolved marked)
- Family: Stage C-family small transformer, Goose .goose spec. d_model 16, n_heads 2, d_ff 32, seq 48, block 1, dtype f64.
- Optimizer: SGD+momentum lr 0.03 momentum 0.9 grad_clip 1.0. Batch: 1 sequence/step deterministic cycling. Steps: 300.
- **UNRESOLVED before execution**: initialization, LR schedule confirmation, gradient accumulation confirmation, checkpoint frequency, evaluation cadence/procedure, hardware target, max parallel runs, deterministic kernel controls, Goose exe identity.

## 6. Goose ownership boundary
Goose performs forward/loss/backward/optimizer/train/eval/infer. Python orchestrates only: provenance checks, config/manifest writing, process launch, stdout/stderr capture, hash recording. No Python-side training math.

## 7. Comparability and budgets
- Primary: matched-source budget (same source bytes/chars/docs/splits). 
- Secondary: matched-token budget (reported separately; token semantics differ). 
- Raw token-level accuracy is **NOT cross-tokenizer comparable**. Normalized bpb/bpc only if mathematically valid; otherwise UNAVAILABLE.
- Report vocab size and parameter count per tokenizer pipeline.

## 8. Dataset/leakage
Use frozen `stage_d_synth_research_corpus_v1` (SHA 869cb633...), splits 251/54/55, split hashes as recorded. No external NL/domain-shift data. No test/val leakage through tokenizer fitting. Any new data requires approval and new protocol version.

## 9. Telemetry and evidence
Per run: training/eval loss, lr, throughput, tokens processed, source bytes/chars processed, GPU/CPU/memory with measurement boundaries, checkpoint creation/integrity, fresh-process reload inference, errors/warnings, runtime, exit code. Unavailable telemetry must be recorded as NOT_AVAILABLE, not fabricated.

## 10. Failure/stop
Follow `FAILURE_STOP_EXCLUSION_POLICY_V1.md`. No silent run drop. Any protected-hash mismatch or provenance failure is immediate BLOCKED stop.

## 11. Statistics
Follow `STATISTICAL_ANALYSIS_PLAN_V1.md`. Five seeds is small-n; report per-seed, aggregates, dispersion, and appropriate uncertainty. Do not overclaim significance.

## 12. Post-run
Produce run manifests, hashes, protected-hash post-check, and independent-review package. No publication/release. Final campaign claim requires separate review.
