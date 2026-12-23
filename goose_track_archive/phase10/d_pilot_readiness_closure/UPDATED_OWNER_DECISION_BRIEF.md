# Updated Owner Decision Brief

**Task:** `D_PILOT_READINESS_CLOSURE_001`
**Date:** 2026-12-13
**Nature:** analysis and recommendation only. **No decision is recorded here, none is approved, and no execution is authorized.** `ODR-D-010` remains `NOT_GRANTED`.
**Register of record:** `phase10/workstream_d_entry_decision_package/OWNER_DECISION_REGISTER.md` (unchanged). This brief *references* ODR IDs; it does not replace or amend the register.

---

## 1. Bottom line

Four things changed since the last brief, and all four are positive for technical readiness:

1. **The model-identity verifier was wrong and is now fixed (additively).** It read config keys that do not exist and silently used constants. A corrected v2 reads the real schema (`training`) plus the checkpoint vocabulary, has 20 passing positive/negative tests, and still reproduces **4,245** parameters. The original tool was left untouched.
2. **The RTF equivalence audit that `IR-C2-011` says is missing now exists.** Historical `2a6d30a7…` and Cycle 2 `0c166bd2…` are **token-identical for 360/360 documents** (9,646 tokens, 0 mismatches). This is evidence, not a register change.
3. **The RTF config defect is now explicit.** `CAMPAIGN_CONFIG_V1.json` still points at the **quarantined** file; the Cycle 4 amendment that proposes Cycle 2 authority was never applied to the path/hash. A non-applied correction is proposed.
4. **The seed-42 initialization is validated to zero delta** against the recorded Stage D init loss, by an independent scalar reimplementation. Pre-registered expectations now exist for seeds 42–46.

**But nothing was executed, and no decision was recorded.** The technical case for a bounded pilot is strong; the authorization case is unchanged: **not ready**. The verdict is **`PILOT_READINESS_PARTIAL`**.

**A2 (full campaign) remains unavailable.** Do not grant it.

## 2. Technical findings (evidence, not decisions)

| # | Finding | Evidence |
|---|---|---|
| T-1 | Model is **4,245** parameters under the real config schema; v2 reproduces it from `training` + checkpoint vocab, not defaults | `MODEL_IDENTITY_VERIFIER_CORRECTION.md`; `results/model_identity_before_after.json` |
| T-2 | v1 verifier defect is real and material to verification integrity: mutated `training.d_model=999` is invisible to v1 (reports 16, fails only on hash guard) and rejected by v2 (`rc 2`) | same |
| T-3 | Historical vs Cycle 2 RTF token streams identical **360/360**, 9,646 tokens, 0 mismatches; datasets and embedded arrays equal both | `results/rtf_semantic_equivalence_audit.json`; `results/data_lineage.json` |
| T-4 | Base campaign config cites the quarantined RTF path/hash; amendment proposes Cycle 2 but does not rewrite it | `RTF_ARTIFACT_PROVENANCE_RESOLUTION.md` §5 |
| T-5 | Cycle 2 RTF is provenance-verified (wheel `e1ffdb9b…`, manifest `5760623f…`); authority is still `PROPOSED_REQUIRES_APPROVAL` | `rtf_revalidation_manifest.json`; `RTF_INTERCHANGE_AUTHORITY_DECISION.json` |
| T-6 | Seed-42 init loss/acc reproduced exactly (`abs_delta 0.0`) for both pipelines by independent scalar forward | `results/seed_init_forward_check.json` |
| T-7 | Static init fingerprints and predicted init loss/acc pre-registered for seeds 42–46; only loss/acc are runtime-observable | `results/seed_expectations.json` |
| T-8 | stdout grammar fully specified: 4,263 lines original / 4,264 patched; step-line train eval is first 64 sequences, not full train | `TRAINING_HARNESS_IO_CONTRACT.md` |
| T-9 | `exp`/`log` are extern libm; `sqrt` is correctly rounded; FP contraction disabled; float text backend-stable | `GOOSE_DETERMINISM_POLICY.md` §3 |
| T-10 | Historical Stage D invocation mode (`run` vs built) was not preserved | `F-ENG-01` |
| T-11 | Checkpoints are params-only; no velocity, step, or RNG state → **not resumable** | `TRAINING_HARNESS_IO_CONTRACT.md` §9 |
| T-12 | Data lineage is complete and lossless: corpus → split manifest → interchange → dataset → embedded arrays, all splits, both pipelines | `results/data_lineage.json` (`ALL_LINEAGE_OK True`) |

**Technical-readiness conclusion: `PILOT_TECHNICALLY_FEASIBLE_WITH_TWO_UNMEASURED_GATES`.** Everything is fixed and small except two empirical properties: same-machine byte determinism, and runtime seed equivalence. Both are cheap (seconds per run) and both are blocked by authorization, not by capability.

## 3. Recommended decisions (owner may accept, modify, or reject)

These map to existing ODR IDs. **None is recorded by this brief.**

**Stale register text:** several register rows predate the remediation/reconciliation and still carry superseded recommendations — `ODR-D-003` recommends token-level CE/perplexity (rejected as invalid cross-tokenizer), `ODR-D-005` recommends N=3 `[42,1337,20261212]` (not in any preregistration), `ODR-D-007` recommends wheels-only (the campaign design needs an interchange), and `ODR-D-008` recommends scope-out (the audit now exists). Recording a decision should update the row with the current recommendation, not copy the stale option.

| Recommendation | ODR | Rationale |
|---|---|---|
| Adopt BPC (0.369695 vs 0.628654, same 2,103 test chars) as the only cross-tokenizer unit, and adopt the 360/360 alignment audit as preregistered; otherwise forgo cross-tokenizer loss claims | `ODR-D-003` | The per-token ranking inverts under BPC; choosing not to decide is itself a material choice |
| Select the **Cycle 2** interchange `0c166bd2…` as authoritative, retain the historical file as quarantined record, and apply the versioned config correction | `ODR-D-007` | Provenance-verified; token-identical to historical, so no data change; base config currently points at the quarantined file |
| Record `IR-C2-011` as **evidence provided, owner-accepted** (token-stream identical 360/360) or keep it explicitly scoped out; do not silently drop it | `ODR-D-008` | The missing audit now exists; only the disposition is open |
| Approve the engine identity object (`goose.exe` `7461be2d…`, 8,796,672 bytes, `goose v2026.5`, runtime `e5a0f153665a`) and require the invocation mode to be recorded per run; confirm that ODR-D-009 covers the engine (the register text says "model identity (same as ODR-D-004)", while the risk register defines `CAM-GOOSE-IDENT` as the Goose executable) | `ODR-D-009` | Hash known; mode of the historical run unknown; ODR-D-009's object needs disambiguation |
| Adopt the harness I/O contract and determinism policy, including `SEED_USED=` handling and D0 byte-identity as the only reproducibility claim; set a maximum wall-clock | `ODR-D-006` | The parser was never preserved; the patch adds a line |
| Require the seed-42 runtime equivalence test (default ≡ `-- 42`; `-- 43` differs and repeats; 44–46 checked) before accepting the patch | seed patch acceptance | Structure is confirmed; runtime is unmeasured |
| Record N=5 seeds `[42,43,44,45,46]` for the pilot scope (or the N=3 prefix `[42,43,44]` as an explicitly pilot-only alternative); reject the register's stale `1337`/`20261212` recommendation | `ODR-D-005` | N=5 is preregistered in the campaign design/seed registry; the register text still recommends N=3 `[42,1337,20261212]`, which the reconciliation found to be an ad hoc deviation |
| Record the now-verified model identity + complete training config | `ODR-D-004` | 4,245 params, `93f1f710…`, real schema |
| Accept A/B evidence and waive/review C evidence for D scope | `ODR-D-001`, `ODR-D-002` | D-entry prerequisites; unchanged |

## 4. Required approvals (separate from the recommendations)

Recording a recommendation is not the same as approving it, and approving a condition is not the same as authorizing execution.

| Approval | Scope | State |
|---|---|---|
| `ODR-D-001` … `ODR-D-009` | Seven A1 conditions + A/B acceptance + model/N/seed records | **0 of 9 recorded** |
| Seed patch acceptance | Runtime equivalence evidence + owner acceptance | **Not accepted** |
| Applied config correction | New versioned campaign config pointing at Cycle 2 | **Not applied** (proposal only) |
| Harness adoption | Contract + built harness passing 5 acceptance tests | **Not built** |
| Stop criterion | Maximum wall-clock / timeout | **Not defined** |

## 5. Execution authorization (must remain separate)

`ODR-D-010` is **`NOT_GRANTED`**. It may be considered only **after** the A1 conditions are recorded, and only as a separate decision.

If granted, A1 would authorize **only**:
- one bounded pilot: 300 steps, 1 sequence/step, the minimum pipeline(s) needed to test determinism and the harness;
- repeat runs for byte-identity;
- the seed runtime equivalence matrix;
- capture under the adopted I/O contract.

A1 would **not** authorize the full N=5 × 2-pipeline campaign, any benchmark/calibration/performance claim, any change to datasets/tokenizers/model/frozen specs/historical evidence/ODR register, or any publication/merge.

**A2 is not available.** The campaign blockers are all still open: `IR-C2-011`, `IR-C2-013`, `IR-C2-014`, `IR-C2-015`, `IR-C3-004`, `IR-C3-005`, `IR-C3-008`, `IR-C3-009`, `BDC-006`. Determinism is unmeasured, checkpoints are non-resumable, RTF authority/equivalence are unapproved, and no owner decision is recorded. Recommending A2 would contradict the evidence.

## 6. Seven A1 conditions — decision-layer status

| # | Condition | ODR | Technical evidence | Decision state |
|---|---|---|---|---|
| 1 | BPC / endpoint | `ODR-D-003` | Complete (alignment 360/360, BPC constructible) | `PENDING` |
| 2 | RTF authority | `ODR-D-007` | Complete (provenance + token identity + config defect) | `PENDING` |
| 3 | Equivalence scope | `ODR-D-008` | Complete (audit done) | `PENDING` |
| 4 | Engine identity | `ODR-D-009` | Complete (hash/version/size); mode unrecorded | `PENDING` |
| 5 | Stop criteria + harness contract | `ODR-D-006` | Proposal complete; harness not built; stop undefined | `PENDING` |
| 6 | Seed-42 runtime equivalence | seed acceptance | Static validation exact; runtime **unmeasured** | `NOT_SATISFIED` |
| 7 | ODR-D-001/002/004/005 records | those IDs | Model identity verified; N/seeds preregistered | `PENDING` |

## 7. Two separate conclusions

| Dimension | Conclusion |
|---|---|
| **Technical readiness** | `PILOT_TECHNICALLY_FEASIBLE_WITH_TWO_UNMEASURED_GATES` — program, engine, model, data, and seed structure are fixed and independently checked; only byte-determinism and runtime seed equivalence remain, and both are cheap to measure under authorization. |
| **Authorization readiness** | `NOT_READY` — 0 of 9 decisions recorded; `ODR-D-010` `NOT_GRANTED`; seed patch not accepted; harness not built; stop criterion undefined; config correction not applied. |

Technical feasibility must not be read as permission. The two are deliberately reported separately.

## 8. Disclosures

- No training, inference, pilot, benchmark, or calibration was executed. `goose check` (typecheck) and read-only analysis were used.
- A Python scalar reimplementation of the forward pass was used as a **verification computation** to check the pre-registered initialization against recorded output. It is not a Goose run, produces no model artifact, and supports no capability claim.
- The external independent reviewer was unavailable (provider free-usage limit). No review was fabricated; this is internal analysis.
- The original remediation verifier remains defective and is intentionally preserved; the correction is additive.
- The historical Stage D results are single-run. No variance estimate exists for them.

## 9. Owner action

1. Read `PILOT_READINESS_CLOSURE_REPORT.md` and `UNRESOLVED_BLOCKERS.md`.
2. Record decisions 1–9 in `OWNER_DECISION_REGISTER.md` — **this brief does not record them**.
3. Decide the config correction (apply or reject) and the seed patch (accept or reject).
4. Only then consider `ODR-D-010` separately: `A1 — BOUNDED PILOT ONLY` or `NOT_GRANTED`.
5. Do not grant A2.

No decision is marked approved. No execution is authorized. This brief is analysis for the owner, not an authorization instrument.

---

**Prepared by:** `D_PILOT_READINESS_CLOSURE_001`
**Verdict of this task:** `PILOT_READINESS_PARTIAL`
**Prior verdicts preserved:** remediation `REMEDIATION_PARTIAL`; independent verification `VERIFICATION_PARTIAL`.
