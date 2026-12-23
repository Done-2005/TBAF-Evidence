# Owner Decision Brief

**Task:** `D_REMEDIATION_INDEPENDENT_VERIFICATION_001`
**Date:** 2026-12-13
**Status:** RECOMMENDATION ONLY — **no owner decision is granted or approved here**
**Execution authorization:** NONE. `ODR-D-010` remains `NOT_GRANTED`.

---

## 1. Bottom line

The five remediation corrections are **substantively valid**. I independently reproduced every material number: lossless 360/360 alignment for both tokenizers, a constructible BPC that inverts the per-token ranking, a 3.1741× supervised-token exposure gap at equal sequence passes, a 4,245-parameter model with matching hashes, hash-correct interchange artifacts, and a minimal seed patch that typechecks with warning parity. I also confirmed two things the remediation did not: the checkpoints are demonstrably post-training, and the campaign's **primary** source-budget rule is actually satisfied at 300 steps.

What remains is not a technical failure. It is **governance and a few unrecorded fields**: no owner decisions, no execution authorization, unproven runtime equivalence of the seed patch, unproven Goose determinism, and unresolved RTF authority/semantic-equivalence.

**Recommendation (if the owner wishes to proceed): `ODR-D-010 = A1 — BOUNDED PILOT ONLY`, conditional on items 1–7 in §4.**

**Do not grant `A2` (full campaign).** The blockers and determinism gap do not support it.

## 2. What is now established (independent)

| Claim | Result |
|---|---|
| C-1 alignment | NRTF 360/360 exact, RTF 360/360 exact; spans tile 13,191 chars each; no unclassified RTF vocab |
| C-1 BPC | NRTF 0.369695, RTF 0.628654 bits/char; per-token ranking inverts |
| C-2 budget | 1.1952 sequence passes both; exposure 2,412 vs 7,656 = **3.1741×**; no padding; source budget matched |
| C-3 model | **4,245** params; config `93f1f710…`; checkpoints `3abbcadb…`/`352c24e6…`; post-training proven; **not resumable** |
| C-4 interchange | `c5b197e4…`/`2a6d30a7…` match both manifest (`ddb09b27…`) and campaign config; **authority unresolved** |
| C-5 seed patch | 7-line diff, reverses to original; default 42; `a[1]` correct; `goose check` exit 0; **runtime equivalence untested** |
| Engine | `goose.exe` `7461BE2D…`, 8,796,672 bytes, `goose v2026.5 (runtime e5a0f153665a)`; **determinism unproven** |

Full detail: `INDEPENDENT_VERIFICATION_REPORT.md`, `FINDINGS_REGISTER.json`.

## 3. Why not A2

1. **Campaign blockers are all still open:** `IR-C2-011` (semantic equivalence `NOT_VERIFIED`), `IR-C2-013`, `IR-C2-015`, `IR-C3-004`, `IR-C3-005`, `IR-C3-008`, `IR-C3-009`, `BDC-006`.
2. **Determinism is undocumented and unmeasured.** A full 5-seed campaign whose results cannot be reproduced is not a campaign.
3. **Checkpoints are not resumable.** No optimizer velocity or step counter; a mid-campaign crash loses the run.
4. **RTF authority is unresolved.** The campaign config currently cites a file classified `HISTORICAL_UNPROVENANCED_QUARANTINED`.
5. **No owner decision is recorded.** `ODR-D-001..009` are all `PENDING`.

A bounded pilot can answer the determinism/resume/runtime questions cheaply. A full campaign cannot proceed safely until they are answered.

## 4. Conditions precedent to A1 (bounded pilot only)

| # | Condition | Decision |
|---|---|---|
| 1 | Adopt BPC as the cross-tokenizer unit, or explicitly forgo cross-tokenizer loss claims; if BPC, accept the alignment audit as preregistered | `ODR-D-003` |
| 2 | Declare which RTF interchange is authoritative (historical quarantined vs Cycle 2 revalidated `0c166bd2…`); do not silently load the quarantined file | `ODR-D-007` |
| 3 | Scope out semantic equivalence for the pilot, or require the read-only audit | `ODR-D-008` |
| 4 | Approve the engine identity object (path + SHA-256 + version) | `ODR-D-009` |
| 5 | Define stop criteria (max wall-clock) and the harness stdout contract, including tolerance for `SEED_USED=` | `ODR-D-006` |
| 6 | Require and accept a seed-42 runtime equivalence test (default ≡ `-- 42`; `-- 43` differs and is repeatable) | seed patch acceptance |
| 7 | Record `ODR-D-001/002/004/005` as needed for the pilot scope | `ODR-D-001..005` |

Only after 1–7 are recorded may `ODR-D-010` be considered as a **separate** decision.

## 5. Exact scope of A1 (what it would authorize)

A1 would authorize **only**:

- a **single bounded pilot**: the seed-parameterized training program, 300 steps, 1 sequence/step, on one pipeline or the minimum pair needed to test determinism and the harness;
- **repeat runs for determinism** (identical inputs compared byte-for-byte);
- a **runtime equivalence test** for the seed patch (default vs `-- 42` vs `-- 43`);
- capture of outputs under a recorded I/O contract.

A1 would **not** authorize:

- the full N=5 × 2-pipeline campaign;
- any benchmark, calibration, or performance claim;
- any change to datasets, tokenizers, model, frozen specs, historical evidence, or the ODR register;
- any publication or merge.

## 6. Risks of proceeding without the conditions

| If skipped | Consequence |
|---|---|
| Determinism test | Pilot results may not be reproducible; each run becomes anecdotal |
| Seed runtime equivalence | Multi-seed design may silently run seed 42 five times, or crash on argument parsing |
| Harness I/O contract | `SEED_USED=` or checkpoint lines may be misparsed, corrupting results |
| RTF authority decision | Pilot may load a quarantined artifact |
| Stop criteria | A hung or runaway run has no termination rule |
| Endpoint decision | Post-hoc metric selection risks an unreportable result |

## 7. Owner action

1. Read `PILOT_READINESS_REASSESSMENT.md` (conditions A/B/C/D are separate).
2. Record decisions 1–7 in `OWNER_DECISION_REGISTER.md` — **this brief does not record them**.
3. If and only if 1–7 are recorded, decide `ODR-D-010` separately:
   - **`A1 — BOUNDED PILOT ONLY`** (recommended, conditioned as above), or
   - `NOT_GRANTED` (keep the gate closed).

No decision is marked approved. No execution is authorized. This brief is analysis for the owner, not an authorization instrument.

---

**Prepared by:** independent verification task `D_REMEDIATION_INDEPENDENT_VERIFICATION_001`
**Verdict of this task:** `VERIFICATION_PARTIAL`
**Remediation verdict preserved:** `REMEDIATION_PARTIAL`
