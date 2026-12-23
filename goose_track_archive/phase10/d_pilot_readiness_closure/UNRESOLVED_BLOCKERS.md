# Unresolved Blockers

**Task:** `D_PILOT_READINESS_CLOSURE_001`
**Date:** 2026-12-13
**Status:** current as of this task. Nothing below was closed by this task.
**Authorization:** `ODR-D-010 = NOT_GRANTED`. No execution occurred.

Blockers are grouped by **what they block**. A campaign blocker is not automatically a bounded-pilot blocker, and a governance gap is not automatically a technical gap. `IR-C2-011` and `IR-C3-009` statuses were deliberately not changed.

---

## A. Authorization blockers (block even a bounded pilot)

| ID | Blocker | Current status | Evidence | What would clear it |
|---|---|---|---|---|
| `ODR-D-010` | Execution authorization | `NOT_GRANTED` | `OWNER_DECISION_REGISTER.md:19` | Owner grants A1 **after** the seven conditions are recorded; separate decision |
| `ODR-D-001` | Accept Workstream A/B evidence for D entry | `PENDING` | register | Owner records accept/reject |
| `ODR-D-002` | C evidence waiver for D scope | `PENDING` | register | Owner records waiver/review/reject |
| `ODR-D-003` | Primary endpoint / BPC decision | `PENDING` | register; `A1_READINESS_MATRIX.json` A1-1 | Owner adopts BPC or forgoes cross-tokenizer loss claims |
| `ODR-D-004` | Model identity + complete training config | `PENDING` | register; model identity reproduced at 4,245 params | Owner records the (now independently verified) identity |
| `ODR-D-005` | N and seed list | `PENDING` | register; campaign design/seed registry preregister N=5 `[42–46]`, register text still recommends N=3 `[42,1337,20261212]` | Owner records N=5 `[42–46]` or N=3 prefix `[42–44]`; reject `1337`/`20261212` |
| `ODR-D-006` | Runtime target + determinism policy + harness contract | `PENDING` | `GOOSE_DETERMINISM_POLICY.md`, `TRAINING_HARNESS_IO_CONTRACT.md` (proposals) | Owner adopts contract, stop criterion, determinism policy |
| `ODR-D-007` | RTF artifact authority | `PENDING` | `RTF_ARTIFACT_PROVENANCE_RESOLUTION.md` | Owner selects historical vs Cycle 2 |
| `ODR-D-008` | Semantic-equivalence disposition | `PENDING` | 360/360 token-identical audit now exists | Owner dispositions `IR-C2-011` |
| `ODR-D-009` | Engine identity (`CAM-GOOSE-IDENT`) | `PENDING` | engine SHA/version/size recorded; register text says "model identity (same as ODR-D-004)" | Owner confirms the object definition and approves the engine identity |
| seed patch | Acceptance of the parameterized programs | **not accepted** | `SEED_RUNTIME_EQUIVALENCE_PLAN.md` | Runtime equivalence test passes and owner accepts |

**Count: 0 of 9 substantive decisions recorded; `ODR-D-010` not granted.**

## B. Empirical gates (block execution until measured, even with authorization)

| ID | Blocker | Current status | Why it blocks | What would clear it |
|---|---|---|---|---|
| `DET-01` | Same-machine byte determinism unmeasured | `UNMEASURED` | A pilot whose repeats differ cannot support any reproducibility statement | Two identical runs, byte-identical normalised stdout (cells C1/C2/C4/C9) |
| `DET-02` | `goose run` vs `goose build` equivalence unmeasured | `UNMEASURED` | Different codegen paths; historical invocation mode not preserved | Pre-registered cross-mode comparison, or a policy that forbids cross-mode claims |
| `SEED-01` | Seed runtime equivalence unmeasured | `UNMEASURED` | A structural patch is not a runtime proof; multi-seed design may silently run seed 42 five times | Execute `SEED_RUNTIME_EQUIVALENCE_PLAN.md` cells C1–C11 |
| `SEED-02` | Malformed seed argument silently falls back to 42 | `KNOWN_RISK` | A typo can masquerade as a seed | Recommended (not applied): abort on non-parsing argument; re-verify |
| `HARNESS-01` | Original stdout parser not preserved | `RECONSTRUCTED_PROPOSAL` | Mis-parsing could corrupt results silently | Build a harness that passes the five contract acceptance tests (`TRAINING_HARNESS_IO_CONTRACT.md` §12) |
| `STOP-01` | No approved wall-clock stop criterion | `UNDEFINED` | A hung run has no termination rule | Owner approves a maximum wall-clock / timeout policy under `ODR-D-006` |

These are **not** technical impossibility. They are unmeasured properties, and each is cheap to measure (the whole seed matrix is ~2 minutes of compute in the recorded environment).

## C. Campaign blockers (block A2, not a bounded A1 pilot)

Preserved verbatim from the Cycle 4 register; none of these is closed here.

| ID | Status | Meaning |
|---|---|---|
| `IR-C2-011` | `NOT_VERIFIED` | Historical vs regenerated interchange semantic equivalence. **New:** a 360/360 token-id audit now exists (`results/rtf_semantic_equivalence_audit.json`); register status unchanged. |
| `IR-C2-013` | `BLOCKING` | Full 5-seed campaign not executed; smoke is insufficient |
| `IR-C2-014` | `BLOCKING` | Hardened Suite 2 / performance tooling not in place |
| `IR-C2-015` | `PARTIALLY_REMEDIATED` | Independent acceptance of amended design outstanding |
| `IR-C3-004` | `PARTIALLY_REMEDIATED` | Blocking config fields unresolved (init, eval cadence, endpoint, hardware, parallelism, determinism, RTF authority, lr, checkpoint) |
| `IR-C3-005` | `PARTIALLY_REMEDIATED` | Statistical analysis plan not approved |
| `IR-C3-008` | `BLOCKING` | No authorized campaign execution |
| `IR-C3-009` | `PROPOSED_REQUIRES_APPROVAL` | RTF authority proposed, not approved |
| `BDC-006` | `BLOCKING` | Campaign not executed/authorized |

**A2 remains unavailable.** None of the campaign blockers is cleared by this task, and several cannot be cleared by evidence alone — they require the campaign to run, which requires authorization.

## D. New findings from this task (additive)

| ID | Finding | Severity | Disposition |
|---|---|---|---|
| `F-PRC-01` | `CAMPAIGN_CONFIG_V1.json` still points at the **quarantined** RTF file `2a6d30a7…`; the Cycle 4 amendment proposes Cycle 2 authority but was never applied to `interchange_path` / `interchange_sha256` | High (config-level) | Non-applied correction proposed in `RTF_ARTIFACT_PROVENANCE_RESOLUTION.md` §6 |
| `F-PRC-02` | Historical and Cycle 2 RTF interchanges are token-identical 360/360 (9,646 tokens, 0 mismatches) | Positive | Evidence for `ODR-D-008`; status change is owner's |
| `F-VER-01` | Original model-identity verifier read non-existent config keys and silently used defaults (`16/2/32/48/37`); numbers happened to be right | Medium (verification integrity) | Additive v2 + 20 tests + before/after proof (`MODEL_IDENTITY_VERIFIER_CORRECTION.md`); original left unchanged |
| `F-INIT-01` | Seed-42 initialization validated to `abs_delta = 0.0` against recorded `init_train_loss` / `init_train_acc` for both pipelines by independent scalar reimplementation | Positive | Strengthens the seed plan; no Goose execution |
| `F-ENG-01` | Historical Stage D invocation mode (`goose run` vs built executable) was not preserved | Medium | Must be recorded for any future run; unclaimable for historical numbers |
| `F-REV-01` | External independent reviewer unavailable (provider free-usage limit) | Disclosure | No fabricated review; internal independence only |
| `F-DET-01` | `exp`/`log` are extern libm; `sqrt` is runtime correctly-rounded; FP contraction is disabled | Informational | Basis of the determinism policy's cross-machine caution |

## E. Limitations that are not blockers

| Limitation | Effect | Why it does not block A1 |
|---|---|---|
| Checkpoints are parameters-only, no velocity/step | Cannot resume mid-run | A 300-step run is seconds long; restart-from-seed is the recovery unit |
| No GPU path in the program | No GPU claim possible | The pilot is CPU-only by construction |
| 6 pre-existing stderr warnings | Noise in stderr | Warning parity confirmed; hash captured |
| Converter from stdout to checkpoint JSON not preserved | Format reconstructed | Contract §9 defines the format; acceptance test compares against published checkpoint hashes |
| Synthetic corpus only | No external-domain claim | Preregistered scope; not an execution blocker |
| Historical Stage D run is single-run | No historical variance estimate | The pilot is explicitly the thing that measures variance/determinism |

## F. Consolidated count

| Class | Open |
|---|---|
| Authorization (ODR + seed acceptance) | **11** (9 ODR + seed acceptance + `ODR-D-010`) |
| Empirical gates | **6** |
| Campaign blockers | **9** |
| New findings requiring action | **4** (F-PRC-01, F-ENG-01, SEED-02, HARNESS-01) |
| Disclosures | **2** (F-REV-01, historical single-run) |

## G. What would change the verdict

The verdict `PILOT_READINESS_PARTIAL` would move to `PILOT_READINESS_COMPLETE` only if **all** of the following happened under authorization:

1. ODR-D-001…009 recorded with approving/sufficient decisions.
2. `ODR-D-010` granted for A1 only.
3. Seed runtime equivalence passes A1–A6 and determinism passes A7.
4. Harness built and passes its five acceptance tests.
5. Stop criterion approved and wired into the harness.
6. Correction proposal F-PRC-01 applied as a new versioned config.

Until then, no execution is permitted and `A2` is unavailable.

**Status:** `UNRESOLVED`; authorization `NOT_GRANTED`; verdict `PILOT_READINESS_PARTIAL`.
