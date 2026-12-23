# Goose Engine Decision — ODR-D-009 and ODR-D-006

**Task:** `PHASE10_OWNER_DECISION_RESOLUTION_001`
**Date:** 2026-12-13
**Decision status:** `ODR-D-009` `PENDING`; `ODR-D-006` `PENDING` — **not approved, not recorded.**
**Execution authorization:** none. `ODR-D-010 = NOT_GRANTED`.
**Register of record:** `phase10/workstream_d_entry_decision_package/OWNER_DECISION_REGISTER.md` (SHA-256 `a209605f…`).
**Preserves unchanged:** `GOOSE_DETERMINISM_POLICY.md`, `TRAINING_HARNESS_IO_CONTRACT.md`, `RUNTIME_FREEZE_RECORD.json`, the Goose v2026.5 install (binary + docs), and all historical evidence.

---

## 1. Goose engine identity — `ODR-D-009`

### 1.1 Current status

`ODR-D-009` (`CAM-GOOSE-IDENT`) is `PENDING`. The register text says "Provide model identity (same as ODR-D-004)", but the controlling risk register defines `CAM-GOOSE-IDENT` as the **Goose executable identity/version/SHA-256**. The object is **ambiguous**; this document flags it and does not silently choose.

### 1.2 Controlling evidence

| Fact | Value |
|---|---|
| Engine path | `phase9/continuation/compiler/install/goose-v2026.5-windows-x64/goose.exe` |
| SHA-256 | `7461be2d7417bfac6c6fe7abb05a14be5edaca3322e4d8c2dc8b57424f13dc01` |
| Size | 8,796,672 bytes |
| Version | `goose v2026.5` (runtime `e5a0f153665a`) |
| Run path | `goose run file.goose [-- program args...]` compiles to C and runs via embedded TinyCC, **no optimization** (`command_line.md:38,68-70,98-99`) |
| Build path | `goose build file.goose` compiles with a native compiler at `/O2`; `--debug` is `-O0 -g` (`command_line.md:39,157`) |
| Math bindings | `goose run` resolves C99 `<math.h>` externs (sqrt/exp/log); the training program starts no threads, so no build is required (`command_line.md:95-102`) |
| Historical invocation mode | **Unrecorded** — whether the Stage D run used `goose run` or a built executable was not preserved |

### 1.3 Superseded recommendation

The register conflates `CAM-GOOSE-IDENT` with model identity ("same as ODR-D-004"). Model identity and configuration belong to `ODR-D-004`; the engine is a distinct object. The historical text is preserved; the correction is additive and requires owner confirmation rather than silent reinterpretation.

### 1.4 Technical recommendation

Confirm that **`ODR-D-009` covers the Goose engine**, and approve the engine identity object:

- exact path: `.../goose-v2026.5-windows-x64/goose.exe`;
- SHA-256 `7461be2d…`;
- size 8,796,672 bytes;
- version `goose v2026.5` (runtime `e5a0f153665a`);
- **mandatory invocation mode recorded per run** (`run`, `build`, or `build --debug`), because `run` and `build` are different code-generation paths and must not be assumed numerically equal.

Determinism *evidence* is not established by approving identity; it is handled separately under `ODR-D-006`.

### 1.5 Alternatives and consequences

| Option | What it means | Consequence | Recommended |
|---|---|---|---|
| **Approve engine identity** | Pin the executable by path/hash/version/size | Runs become attributable to a known engine; determinism still requires measurement | **Yes** |
| **Reclassify as model identity** | Treat 009 as a duplicate of 004 | Leaves the engine unpinned; duplicates 004 | No |
| **Block** | Refuse to decide | A1 stays blocked; adds nothing technical, since the engine is already hash-pinned | No |

### 1.6 Exact owner approval required

Record in the register:

- confirmation that `ODR-D-009`'s object is the **Goose engine** (not a second model-identity entry);
- approval of the exact engine path, SHA-256, size, and version;
- the requirement that the invocation mode be recorded for every authorized run.

---

## 2. Runtime target, determinism, harness, checkpoint, and recovery — `ODR-D-006`

### 2.1 Current status

`ODR-D-006` (`D-REQ-007`, `CAM-HW`, `CAM-DET`) is `PENDING`. `CAM-HW` and `CAM-DET` are `REQUIRES_ADDITIONAL_EVIDENCE`. The runtime freeze record is captured, not approved/frozen. The harness contract and determinism policy are proposals, not adopted. No maximum wall-clock is approved and no harness has been validated against the five acceptance tests.

### 2.2 Controlling evidence

| Fact | Value | Source |
|---|---|---|
| Determinism levels | D0–D5 defined; only **D0** (same binary/machine/invocation byte identity) is defensible for a pilot | `GOOSE_DETERMINISM_POLICY.md` (SHA-256 `602cd2d9…`) |
| `exp`/`log` | extern libm; portability hole; softmax/CE use them | `stdlib.md:1061-1066` |
| `sqrt` | runtime correctly-rounded; stable | `stdlib.md:1058-1060` |
| Float text | shortest round-trip, backend-stable | `implementation.md:5894-5905` |
| FP contraction | disabled unit-wide (FMA fusion off) | `implementation.md:6330-6337` |
| Sum order | not reassociated; clang keeps scalar | `implementation.md:4481-4491` |
| RNG | single explicit integer LCG; no other RNG; no dropout/shuffle; no clock | `train.goose:708-716`, `:5134` |
| Harness stdout | 1 init line; 6 step lines at 1/50/100/150/200/300; 3 final lines; 1 checkpoint block (6 headers + 4,245 params) | `TRAINING_HARNESS_IO_CONTRACT.md` (SHA-256 `416cbdc6…`) |
| SEED_USED | optional single line, present only in patched runs; stripped only for original comparison | same |
| Checkpoint content | params only; no velocity, step, or RNG; final only | same; `train.goose:5158-5166` |
| Recovery | whole-run rerun from step 0 with the same seed | `GOOSE_DETERMINISM_POLICY.md` §5 |
| Run duration | ~4.2 s NRTF / ~15.7 s RTF per 300-step run | `SEED_RUNTIME_EQUIVALENCE_PLAN.md` |
| Harness consistency | artifact/contract consistency verified | `harness_artifact_consistency.json` (SHA-256 `6b61c1cd…`) |

### 2.3 Superseded recommendation

The earlier runtime/determinism proposal was written for **PyTorch**, but Goose owns training in this program. That PyTorch policy is superseded for this program. The historical text is preserved; the correction is additive.

### 2.4 Technical recommendation

Adopt the **Goose-specific pilot policy**:

1. Single physical machine; CPU-only; single process; no GPU claim (no GPU path exists).
2. **D0 only**: same program + same `goose.exe` + same machine + same invocation → byte-identical stdout. No cross-machine (D2), cross-engine-version (D4), or GPU (D5) bitwise claim.
3. `goose run` vs `goose build` vs `build --debug` are distinct paths; record the invocation mode per run and do not compare across modes without measuring.
4. Adopt the harness stdout contract, including optional `SEED_USED=` and the five acceptance tests.
5. Checkpoints are **params-only and non-resumable**; the only honest recovery unit is a whole run (rerun from step 0 with the same seed).
6. Approve a **maximum wall-clock stop criterion** and the five harness acceptance tests.

### 2.5 Alternatives and consequences

| Option | What it means | Consequence | Recommended |
|---|---|---|---|
| **H1 — Pilot-grade** | D0 policy + harness contract + params-only/non-resumable + max wall-clock | Sufficient for a bounded pilot; honest limits | **Yes** |
| **H2 — Campaign-grade** | Extend the checkpoint emitter with momentum/step/RNG | A **program change and new hash**; not available now; new engineering | No |
| **Reject** | No adopted boundary | A1 stays blocked; no defensible run boundary | No |

### 2.6 Exact owner approval required

Record in the register:

- adoption of the Goose determinism policy (D0 only; no cross-machine/cross-version bitwise claim);
- adoption of the harness I/O contract and the optional `SEED_USED=` rule;
- the params-only/non-resumable checkpoint rule with whole-run recovery;
- a specific **maximum wall-clock** stop criterion;
- acceptance of the five harness acceptance tests.

`ODR-D-006` adoption is a **prerequisite** for the A1 authorization proposal, not an authorization itself.

---

## 3. Cross-reference

- `ODR-D-009` pins **what ran**; `ODR-D-006` defines **what reproducibility claim is allowed** and **how runs are parsed and recovered**. Neither is satisfied by `goose check`: typechecking is not runtime determinism evidence.
- Both remain `PARTIAL` in `A1_READINESS_MATRIX.json` (`A1-4`, `A1-5`).
- The empirical determinism measurement is proposed separately in `DETERMINISM_VERIFICATION_AUTHORIZATION_PROPOSAL.md` and is not executed here.

This document approves nothing and authorizes nothing.
