# Pilot Readiness Reassessment

**Task:** `D_REMEDIATION_INDEPENDENT_VERIFICATION_001`
**Date:** 2026-12-13
**Principle:** the four conditions below are assessed **separately**. They are not interchangeable, and satisfying one does not imply another.

---

## A. Technical feasibility of a bounded pilot

**Status: FEASIBLE, conditional on an empirical determinism test.**

| Requirement | Evidence | Verdict |
|---|---|---|
| Training program exists and runs | Stage D executed `logs/train_{nrtf,rtf}/train.goose`; outputs preserved | ✅ |
| Engine identified and capable | `goose.exe` SHA-256 `7461BE2D…`, `goose v2026.5`; single-threaded program so `goose run` works | ✅ |
| Model identity fixed | 4,245 params, config `93f1f710…`, checkpoints `3abbcadb…`/`352c24e6…` | ✅ |
| Data/tokenizers fixed | corpus `869cb633…`; interchange `c5b197e4…`/`2a6d30a7…`; 360/360 alignment | ✅ |
| Multi-seed plumbing | seed patch typechecks (`goose check` exit 0, warning parity) | ✅ (structural) |
| Common comparison unit | BPC constructible (0.3697 vs 0.6287) | ✅ (unit only) |
| Bitwise determinism | undocumented, unmeasured | ⚠️ **unproven** |
| Mid-run recovery | checkpoints store params only, no velocity/step | ⚠️ not resumable; restart-from-seed is acceptable for a bounded pilot |
| Parallel speedup | no C compiler → no `goose build`; threads unsupported under `goose run` | ➖ out of scope for pilot |

**Assessment.** A bounded pilot is **technically feasible**: a small, single-machine, single-threaded, deterministic-by-construction-in-principle run of 300 steps × 1 sequence/step is well within the engine's demonstrated capability. The only technical uncertainty that could block execution is whether identical runs are bitwise identical; that is testable in minutes under authorization. Checkpoint non-resumability is a limitation, not a blocker, for a bounded pilot (restart-from-seed).

**A = FEASIBLE (conditional).**

---

## B. Whether the pilot configuration is sufficiently defined

**Status: PARTIALLY DEFINED — a small, enumerable set of fields must be pinned before execution.**

| Field | State | Gap |
|---|---|---|
| Seeds | `[42,43,44,45,46]` preregistered | ✅ |
| Steps | 300 | ✅ |
| Optimizer | SGD momentum, lr 0.03, momentum 0.9, clip 1.0 | ✅ |
| Architecture | vocab 37, seq 48, d_model 16, heads 2, d_ff 32 | ✅ |
| Initialization | `tf_init_params(cfg, seed)` with LCG | ✅ (now resolvable) |
| Data order | `si = step % 251`, no shuffle | ✅ |
| Evaluation cadence | source evaluates at steps 0/49/…/299 + final train/val/test | ✅ (as-written) |
| **Endpoint** | BPC constructible, **not approved** | ❌ `ODR-D-003` |
| **RTF artifact authority** | historical file quarantined; Cycle 2 proposed | ❌ `ODR-D-007` |
| **Semantic equivalence scope** | `NOT_VERIFIED` | ❌ `ODR-D-008` |
| **Engine identity approval** | hash known, not approved | ❌ `ODR-D-009` |
| **Stop criteria / max wall-clock** | steps fixed; wall-clock/timeout not defined | ❌ |
| **Harness I/O contract** | stdout-mediated, parser not preserved | ❌ `ODR-D-006` |
| **Checkpoint policy** | final-only in source; mid-run undefined | ❌ |

**Assessment.** The *scientific* configuration is largely defined (the Stage D config plus the seed list). The *operational* configuration is not: endpoint, RTF authority/equivalence, engine approval, stop/wall-clock, and the harness I/O contract are all unrecorded. These are small and definable, but they are prerequisites, not details.

**B = NOT YET SUFFICIENTLY DEFINED; gaps are enumerable and small.**

---

## C. Whether all required owner decisions are recorded

**Status: NOT RECORDED (0 of 9 substantive decisions).**

From `phase10/workstream_d_entry_decision_package/OWNER_DECISION_REGISTER.md`:

| Decision | Topic | State |
|---|---|---|
| ODR-D-001 | Accept Workstream A/B evidence | PENDING |
| ODR-D-002 | C evidence waiver for D scope | PENDING |
| ODR-D-003 | Primary endpoint/estimand | PENDING |
| ODR-D-004 | Model identity + complete training config | PENDING |
| ODR-D-005 | N and seed list | PENDING |
| ODR-D-006 | Runtime target + determinism policy | PENDING |
| ODR-D-007 | RTF artifact scope/authority | PENDING |
| ODR-D-008 | Semantic-equivalence disposition | PENDING |
| ODR-D-009 | `CAM-GOOSE-IDENT` disposition | PENDING |
| ODR-D-010 | Execution authorization | **NOT_GRANTED** |

No decision was granted by the remediation, by the independent reviews, or by this verification. The register has not been modified.

**C = NOT SATISFIED.**

---

## D. Whether execution authorization exists

**Status: NO.**

`ODR-D-010` is `NOT_GRANTED` (`OWNER_DECISION_REGISTER.md:19`). This task is explicitly **not** an authorization to execute training, inference, pilot, benchmark, or calibration. No run occurred. `UNRESOLVED_BLOCKERS.md:37` records "No execution authorization" as a pilot-blocking gap.

**D = NOT SATISFIED.**

---

## Consolidated view

| Condition | Status | Owner action |
|---|---|---|
| **A** Technical feasibility | **FEASIBLE (conditional on determinism test)** | none beyond authorizing the test |
| **B** Configuration defined | **PARTIAL** | pin endpoint, RTF authority, stop criteria, harness contract |
| **C** Owner decisions recorded | **NOT SATISFIED** | record ODR-D-001..009 |
| **D** Execution authorization | **NOT SATISFIED** | `ODR-D-010` remains `NOT_GRANTED` |

## Recommendation (not an approval)

Provided the owner records the following, a **bounded pilot only** is defensible:

1. **ODR-D-003:** adopt BPC (`R1`) or explicitly forgo cross-tokenizer loss claims (descriptive `R3`); if `R1`, accept the alignment audit as preregistered.
2. **ODR-D-007:** choose which RTF interchange is authoritative (historical quarantined vs Cycle 2 revalidated); do not silently use the quarantined file.
3. **ODR-D-008:** scope out semantic equivalence for a bounded pilot **or** require the read-only audit.
4. **ODR-D-009:** approve the engine identity object (path + SHA-256 + version).
5. **ODR-D-006:** define stop criteria (max wall-clock) and the harness stdout contract, including tolerance for the added `SEED_USED=` line.
6. **Seed patch:** require and accept a runtime equivalence test (default ≡ `-- 42`; `-- 43` differs and is repeatable).
7. **ODR-D-010:** only then grant `A1 — BOUNDED PILOT ONLY`.

**Explicitly not recommended: `A2` (full campaign).** The campaign blockers are open (`IR-C2-011/013/014/015`, `IR-C3-004/005/008/009`, `BDC-006`), determinism is unproven, checkpoints are not resumable, and the RTF authority/equivalence questions are unresolved. Recommending A2 would contradict the evidence.

**No approval is granted by this document.** It is a reassessment and a recommendation for the owner's separate decision.
