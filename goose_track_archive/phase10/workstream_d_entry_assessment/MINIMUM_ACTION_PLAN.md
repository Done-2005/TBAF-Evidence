# Workstream D Minimum Action Plan

**Date:** 2026-12-12
**Basis:** Workstream C exit assessment (`EXIT_ASSESSMENT_COMPLETE`) + D gate lock + D protocol + A/B/C evidence inspection.

## What is already satisfied (do not repeat)

- Workstream A: VERIFIED for both tokenizers (package provenance/import/clean-venv evidence; manifest verified).
- Workstream B: functional/regression evidence exists (VERIFIED; known non-defect observations documented).
- Workstream C: evidence exists and C exit/blocker assessment completed (INCONCLUSIVE/descriptive; R39-IR-002 closed bounded with disclosed residual limitations). No calibration/RUN_002/pilot execution.

## Smallest remaining actions (ordered, D-scope only)

1. **Owner records D-entry review/waiver (single small decision record).** 
   - Accept Workstream B evidence for D entry (reference B summary hash).
   - Either accept Workstream C evidence as sufficient-for-D despite INCONCLUSIVE descriptive status, or record explicit D-scope waiver. 
   - This does NOT authorize calibration/RUN_002/pilot.

2. **Owner fixes D configuration/authority package (one consolidated record, no execution).**
   - Primary endpoint + estimand (fixed, approved).
   - Model identity (exact name/version/artifact/hash) + complete training config (hyperparams/optimizer/schedule/batch/precision/steps-epochs/eval cadence/checkpoint policy).
   - Fixed N and seed list.
   - Hardware/runtime/determinism policy (machine/GPU/driver/CUDA/runtime, freeze/accepted gaps, determinism controls, max 1 concurrent run).
   - Exact RTF interchange artifact set (paths+hashes) + explicit authority/approval, OR explicit scope-out.
   - Semantic-equivalence (historical vs regenerated interchange) resolved OR explicitly scoped out with risk acceptance.
   - Disposition of D-relevant blockers from risk register (CAM-ENDPOINT, CAM-RTF-AUTH, CAM-GOOSE-IDENT, CAM-HW, CAM-DET, IR-C2-011).

3. **Owner issues separate explicit human Workstream D execution authorization.**
   - Names approved config, endpoint, seeds, hardware, runtime, tokenizer artifacts, data manifests, stop criteria, reviewer.
   - Only after steps 1-2 complete.

## Explicitly NOT required for D entry (separate tracks)

- Bounded calibration execution (own gate/auth).
- Quiet-window capture / OD-05 numeric derivation (RUN_002/pilot preflight track).
- RUN_002 authorization/execution.
- Pilot authorization/execution.
- Workstream E / publication / GitHub publish.
- Legal corpus publication clearance (relevant to release/publication; not listed as D gate item).

## Blocked / cannot be completed by inspection alone

- Any owner decision/approval/authorization.
- Any training/inference run.
- Any measurement requiring live execution.
- Any RTF interchange semantic-equivalence verification that requires generating/running artifacts (only scoping decision can be made by owner without execution; verification would require authorized technical work).

## Smallest single next action

**Owner produces one explicit D-entry disposition record** that (a) records review/acceptance of A/B evidence and review-or-waiver of C evidence for D scope, and (b) either fixes/approves the D-gate configuration+authority fields or records the specific missing D-gate fields as the next owner inputs. This is the minimum action that converts "evidence exists" into "D-entry prerequisites dispositioned" without executing anything.
