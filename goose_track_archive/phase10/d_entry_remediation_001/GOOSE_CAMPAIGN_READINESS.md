# Goose Campaign Readiness

**Task:** `D_ENTRY_REMEDIATION_AND_TRAINING_READINESS_001`
**Date:** 2026-12-12
**Authorization:** NONE. `ODR-D-010 = NOT_GRANTED`. No training executed.

This document assesses readiness for the full preregistered N=5 Goose campaign (seeds 42–46 per tokenizer) **separately** from bounded-pilot readiness. It does not authorize training.

---

## 1. Engine and toolchain

| Item | State | Evidence |
|---|---|---|
| Goose executable | Present | `.../goose-v2026.5-windows-x64/goose.exe` |
| Engine SHA-256 | `7461BE2D7417BFAC6C6FE7ABB05A14BE5EDACA3322E4D8C2DC8B57424F13DC01` | recomputed |
| Engine version | `goose v2026.5 (runtime e5a0f153665a)` | `compiler_identity_and_env.json` |
| C compiler (for `goose build`) | Absent ("cannot find a C compiler") | env record |
| `goose run` behavior | Uses built-in TinyCC; threads not supported | docs |
| `goose check` | Works (parse/typecheck only) | used in this task |
| Engine identity **approved** | **NO** | no approval record (`ODR-D-009`) |

The engine is identifiable and hashable. Approval and empirical determinism confirmation are outstanding.

## 2. Program / harness

| Item | State | Evidence |
|---|---|---|
| Runnable program NRTF | Present, hashed `3e82f126…` | `logs/train_nrtf/train.goose` |
| Runnable program RTF | Present, hashed `d2760c5d…` | `logs/train_rtf/train.goose` |
| Seed interface | Hardcoded 42; no argv | `:5126`, `:11471` |
| Seed-parameterized patch | Provided + `goose check` exit 0 | `patched/*.seedparam.goose` |
| Patch accepted | **NO** (review + runtime-equivalence pending) | `CORRECTION_AND_REGRESSION_RESULTS.md` C-5 |
| Generator (corpus→program) | **Not preserved** | `ROOT_CAUSE_ANALYSIS.md` RCA-7 (`ODR-D-004`) |
| Harness I/O boundary | Functional but informal (stdout) | `RF-011` (`ODR-D-006`) |
| Checkpoint resumability | **None** (params only) | `RF-005` |
| Determinism empirical proof | **None** | requires authorized run |

## 3. Data and alignment

| Item | State | Evidence |
|---|---|---|
| Corpus | Frozen, `869cb633…`, 360 docs (251/54/55) | verified |
| NRTF interchange | `c5b197e4…` matches manifest + config | `results/interchange_verification.json` |
| RTF interchange | `2a6d30a7…` matches manifest + config | same |
| Token→source alignment | **Exact 360/360 both**, charges 13191/13191 | `results/alignment_audit_result.json` |
| BPC constructible | **YES** | same |
| Endpoint approved | **NO** | `ODR-D-003` |
| RTF interchange authority | **NO** (`CAM-RTF-AUTH`) | `ODR-D-007/008` |
| RTF↔historical semantic equivalence | **NOT_VERIFIED** (`IR-C2-011`) | `ODR-D-008` |
| Split leakage | 0 / 0 / 0 | `INTERCHANGE_MANIFEST.json` |

## 4. Model

| Item | State | Evidence |
|---|---|---|
| Config identity | Verified `93f1f710…` | `MODEL_CONFIGURATION_VERIFICATION.md` |
| Parameter count | 4,245 verified | same |
| Checkpoints | Hashes match; `n=4245` | same |
| Architecture frozen | Yes (1 block, d_model 16, etc.) | same |

## 5. Budget / exposure

| Item | NRTF | RTF |
|---|---|---|
| Train sequences | 251 | 251 |
| Sequence passes @ 300 steps | 1.1952 | 1.1952 |
| Supervised-token exposure | 2,412 | 7,656 |
| Ratio | 1× | **3.1741×** |

Fixed steps do not equalize token exposure (`RF-003`). This is a comparability limitation; whether to equalize is `ODR-D-005`.

## 6. Campaign blockers (all still open)

Per `CYCLE4_DEFECT_REGISTER_UPDATE.json` (preserved) and `RISK_AND_BLOCKER_REGISTER.md`:

| ID | Status | Blocks campaign |
|---|---|---|
| IR-C2-011 | NOT_VERIFIED | YES |
| IR-C2-013 | BLOCKING | YES |
| IR-C2-014 | BLOCKING | YES |
| IR-C2-015 | PARTIALLY_REMEDIATED | YES |
| IR-C3-004 | PARTIALLY_REMEDIATED | YES |
| IR-C3-005 | PARTIALLY_REMEDIATED | YES |
| IR-C3-008 | BLOCKING | YES |
| IR-C3-009 | PROPOSED_REQUIRES_APPROVAL | YES |
| BDC-006 | BLOCKING | YES |

None of these are closed by this remediation. See `UNRESOLVED_BLOCKERS.md`.

## 7. Readiness determination

### Bounded pilot (e.g., 1 seed × 2 tokenizers, feasibility only)

**NOT READY — technically feasible, not authorized.**

Blocking-for-pilot gaps (minimal set):
1. `ODR-D-010` authorization absent.
2. Endpoint decision (`ODR-D-003`) — at minimum approve BPC or descriptive feasibility.
3. Seed-parameterized patch review + seed-42 runtime-equivalence confirmation.
4. Stop criteria / max wall-clock (config gap).
5. Harness I/O control formalization (`ODR-D-006`).
6. Engine identity approval (`ODR-D-009`).

The pilot is *technically* reachable: the model is identified, data is aligned, BPC is constructible, and the seed interface typechecks. It needs an explicit, bounded authorization plus the six items above.

### Full N=5 campaign (seeds 42–46 × 2 tokenizers)

**NOT READY.**

Blocking-for-campaign gaps (superset):
1. All pilot items above.
2. Seed patch accepted and validated across 42–46 (only typechecked today).
3. Token-exposure comparability resolved or preregistered (`ODR-D-005`).
4. Goose-level determinism empirically confirmed by a run.
5. Checkpoint/resume strategy decided (`ODR-D-006`).
6. RTF interchange authority + semantic-equivalence record (`ODR-D-007/008`, `IR-C2-011`).
7. Generator/reproduction contract decided (`ODR-D-004`, `IR-C2-013`).
8. Statistical plan fields finalized (`ODR-D-001/002`, `IR-C3-005`).
9. All 9 blockers above closed.
10. Explicit campaign authorization.

## 8. Conclusion

Neither readiness tier is satisfied. The gap between them is real and should not be collapsed: the bounded pilot is a small, well-defined authorization package; the full campaign additionally requires design comparability, determinism proof, authority records, and closure of nine blockers. No training is authorized by this document.
