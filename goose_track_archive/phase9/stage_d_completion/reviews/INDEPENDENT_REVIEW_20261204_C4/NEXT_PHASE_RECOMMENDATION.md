# NEXT_PHASE_RECOMMENDATION

- **Generated**: 2026-12-04T09:31:31.675218+05:30
- **Review**: INDEPENDENT_REVIEW_CYCLE4_20261204
- **Status**: RECOMMENDATION ONLY ? NOT AUTHORIZED

## Recommended next phase
**Phase 10 ? RTF/NRTF Tokenizer Engineering Validation and Benchmarking** (proposed, requires explicit human authorization before execution).

## Rationale
Cycle 4 closed most evidence-integrity remediation, but C4 V2 is not a complete final snapshot (omits 3 final C4 control artifacts) and campaign design remains blocked. The project needs actual tokenizer/package validation evidence before any Goose campaign claims.

## Workstream A ? Package and provenance verification (first)
- Identify exact RTF/NRTF package versions, wheel/sdist hashes, installed module paths, distribution metadata.
- Verify validation environment uses intended packaged artifacts; preserve frozen baselines.
- Do not silently substitute local source for packaged artifacts.

## Workstream B ? Functional correctness
- Build broader deterministic suite: empty/ASCII/unicode/multilingual, whitespace/line endings, punctuation/symbols, long inputs, repeated patterns, malformed inputs, boundaries, encode/decode round-trip, explicit error handling, regressions.
- Distinguish tokenizer correctness, package integrity, API behavior, model compatibility.

## Workstream C ? Stronger tokenizer benchmarking
- Pre-register reproducible benchmark design. Fixed/documented corpus hashes; representative categories; warm/cold separated; adequate reps + variance; latency/throughput; memory methodology; CPU where measurable; scaling; identical env; raw+derived stats; confidence intervals where justified.
- Compare RTF/NRTF fairly; no winner with incompatible budgets/misleading raw token counts.

## Workstream D ? Real-model tokenizer validation (only after A-C evidence and explicit authorization)
- Exact published/package artifact, fixed documented dataset/hashes, controlled small validation model only after authorization.
- Diagnose failures by tokenizer/data/model/training config; fix/rebuild/reverify only when authorized; iterate.
- Keep tokenizer correctness separate from model performance.

## Workstream E ? Goose training readiness (separate, blocked)
Keep 5-seed Goose campaign **NOT_AUTHORIZED** until: primary endpoint/estimand approved; campaign config finalized; statistical plan approved; RTF interchange authority settled; semantic equivalence audited or explicitly scoped; blocking defects addressed; independent review satisfactory; explicit human authorization provided.

## Not authorized by this recommendation
No training, benchmarking, installation, rebuilding, publication, release, or campaign execution.
