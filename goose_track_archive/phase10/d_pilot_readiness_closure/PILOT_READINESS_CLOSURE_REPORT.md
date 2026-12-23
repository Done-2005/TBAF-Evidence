# Pilot Readiness Closure Report

**Task:** `D_PILOT_READINESS_CLOSURE_001`
**Date:** 2026-12-13
**Scope:** close the bounded-pilot readiness assessment for Workstream D, correct the model-identity verifier defect, resolve RTF artifact provenance as far as evidence permits, and prepare — without executing — the seed-equivalence, determinism, and harness contracts.
**Final verdict:** **`PILOT_READINESS_PARTIAL`**
**Authorization:** none. `ODR-D-010 = NOT_GRANTED`. No training, inference, pilot, benchmark, or calibration was executed.

---

## 1. Executive summary

The bounded pilot is **technically feasible and evidence-rich, but not authorized**. Every fixed artifact needed for a 300-step pilot is now independently checked:

- the model is **4,245 parameters** under the real config schema, reproduced by a corrected, fail-closed verifier;
- the token streams are **token-identical 360/360** between the quarantined historical RTF interchange and the provenance-verified Cycle 2 interchange (9,646 tokens, 0 mismatches);
- data lineage is complete end-to-end (corpus → split manifest → interchange → dataset → embedded arrays) for both pipelines and all three splits;
- the seed-42 initialization is validated to **zero delta** against the recorded Stage D init loss and accuracy for both pipelines;
- the stdout grammar, checkpoint semantics, determinism bounds, and seed-equivalence procedure are now specified.

What is **not** done is equally clear:

- the seed-42 **runtime** equivalence test has not been run (authorization);
- same-machine **byte determinism** has not been measured (authorization);
- the campaign config still points at the **quarantined** RTF file;
- **0 of 9** owner decisions are recorded; the seed patch is not accepted; the harness is not built; no stop criterion is approved.

The gap is therefore **authorization and empirical measurement**, not missing analysis or missing artifacts. The verdict is `PILOT_READINESS_PARTIAL`, not `COMPLETE`, and not `BLOCKED`.

## 2. What this task did (and did not do)

### Did

- Re-derived the material claims independently rather than trusting remediation prose.
- Corrected the model-identity verifier **additively** (new v2 + 20 tests + before/after proof), leaving the original remediation artifact untouched.
- Audited RTF historical-vs-Cycle-2 token streams read-only (360 documents).
- Audited end-to-end data lineage and embedded-array equality.
- Audited stdout↔checkpoint↔results consistency on both preserved Stage D runs.
- Pre-registered seed expectations for seeds 42–46 and validated the seed-42 initialization against recorded output.
- Wrote the provenance resolution, seed plan, determinism policy, harness contract, readiness matrix, blockers register, and this report.
- Ran `goose check` only (parse/typecheck; runs nothing).

### Did not

- Run `goose run`, training, inference, a pilot, a benchmark, or calibration.
- Modify any dataset, tokenizer, model, architecture, frozen spec, checkpoint, historical evidence, or the ODR register.
- Apply the RTF config correction, accept the seed patch, or close `IR-C2-011` / `IR-C3-009`.
- Merge, publish, or alter Git state (the workspace has no root Git repository).

One disclosure: a **Python scalar reimplementation** of the forward pass was used as a verification computation to check the pre-registered seed-42 initialization against the preserved `init_train_loss` / `init_train_acc`. It is not a Goose execution, produces no model artifact, and supports no capability claim. It is disclosed here rather than presented as a training run.

## 3. Required outputs (10)

| # | Output | Purpose |
|---|---|---|
| 1 | `PILOT_READINESS_CLOSURE_REPORT.md` | this report |
| 2 | `MODEL_IDENTITY_VERIFIER_CORRECTION.md` | v1 defect, real schema, v2 fix, 20 tests, before/after |
| 3 | `RTF_ARTIFACT_PROVENANCE_RESOLUTION.md` | quarantine reason, verified artifact, 360/360 audit, config defect, non-applied correction |
| 4 | `SEED_RUNTIME_EQUIVALENCE_PLAN.md` | test matrix, pre-registered expectations, acceptance criteria, held |
| 5 | `GOOSE_DETERMINISM_POLICY.md` | what is deterministic, what is not, checkpoint/recovery limits, D0–D5 policy |
| 6 | `TRAINING_HARNESS_IO_CONTRACT.md` | input identity, stdout grammar, parser rules, eval cadence, failure/recovery |
| 7 | `UPDATED_OWNER_DECISION_BRIEF.md` | technical findings vs recommendations vs approvals vs authorization; A2 unavailable |
| 8 | `A1_READINESS_MATRIX.json` | seven conditions with status, gap, approval, execution flag |
| 9 | `UNRESOLVED_BLOCKERS.md` | authorization, empirical, campaign, and new findings |
| 10 | `MANIFEST.sha256` | hashes of every output and evidence artifact |

Supporting tools and results are listed in §9.

## 4. Evidence summary

### 4.1 Model identity (v1 defect corrected)

| Item | Value |
|---|---|
| Real config schema | architecture under `training`; no `model` key; no top-level `vocab_size` |
| Parameter total | **4,245** (both v1 and v2; v2 from real data) |
| Config SHA-256 | `93f1f710dba5774fca4e9f8aca932c6b7c8c84c6e90b801f25d86042b3d620ac` |
| Checkpoints | `3abbcadb…` (NRTF), `352c24e6…` (RTF) |
| v1 defect | read `cfg.get("model", {})` and `cfg.get("vocab_size", 37)` → silent defaults |
| v2 behavior on mutated `training.d_model=999` | `rc 2`, error `d_model=999 is not divisible by n_heads=2` |
| v1 behavior on the same mutation | reports `d_model=16`, total `4245`, `rc 1` only from the hash guard |
| Tests | **20 passed**, `Ran 20 tests ... OK` |
| v1 / v2 hashes | `4ce38e00…` / `43ac049c…` |

The numbers were always right; the check was circular. Correct numbers from a circular check are not verification. The correction makes the check fail closed without changing the architecture or any artifact.

### 4.2 RTF provenance and equivalence

| Item | Value |
|---|---|
| Historical | `2a6d30a7…`, 205,213 bytes, `HISTORICAL_UNPROVENANCED_QUARANTINED` |
| Cycle 2 | `0c166bd2…`, 318,986 bytes, `C2_PROVENANCE_VERIFIED_REVALIDATION` |
| Wheel | `e1ffdb9b…` (`relational_token_framework==0.2.2rc1`) |
| Provenance manifest | `5760623f…`, `provenance.ok = true` |
| Token-id equality | **360 / 360** documents, 9,646 / 9,646 tokens, **0 mismatches** |
| Decoded equality | 360 / 360 |
| Authority | `PROPOSED_REQUIRES_APPROVAL` (not approved) |
| Campaign config | still cites historical `2a6d30a7…` (defect F-PRC-01) |

The missing `IR-C2-011` audit now exists as evidence. The register status was **not** changed; that is an owner act. The config points at the wrong file, and the correction is proposed, not applied.

### 4.3 Data lineage

`results/data_lineage.json` → `ALL_LINEAGE_OK True`; `results/embedded_dataset_consistency.json` → `ALL_MATCH True`.

| Pipeline | Split | Docs | Tokens | text hash | dataset = interchange | embedded = dataset |
|---|---|---|---|---|---|---|
| NRTF | train / val / test | 251 / 54 / 55 | 2,259 / 518 / 524 | ✅ | ✅ | ✅ |
| RTF | train / val / test | 251 / 54 / 55 | 6,638 / 1,494 / 1,514 | ✅ | ✅ | ✅ |

RTF datasets and embedded arrays equal **both** historical and Cycle 2 ids in every split.

### 4.4 Seed initialization (static prediction; only loss/acc are runtime-observable)

| Seed | Predicted init-vector SHA-256 (prefix) — static, not printed | NRTF init loss | RTF init loss |
|---|---|---|---|
| 42 | `4c896061…` | `3.6973522498968374` | `3.7465631004498` |
| 43 | `faf68773…` | `3.6816928419073367` | `3.6389835846891043` |
| 44 | `43afa5b5…` | `3.674059306863076` | `3.7319144000955604` |
| 45 | `19fc3869…` | `3.5577161339228436` | `3.6478082625287853` |
| 46 | `c21943fd…` | `3.652500638971339` | `3.615675521158388` |

Seed-42 computed vs recorded: `abs_delta_loss = 0.0` for both pipelines (`INIT_VECTOR_VALIDATED`). The cross-seed stream-shift relation (`p.0` at seed 43 = `p.592` at seed 42, etc.) holds, confirming the `fill_seeded(seed+n)` model. **The init-vector hashes are a static predictor identity only** — the program prints parameters at the end of training, not at initialization — so runtime seed checks use the init loss/acc line plus final-parameter distinctness.

### 4.5 Harness consistency

Both preserved Stage D stdout files: 4,263 lines, 4,245 `p.` lines, 6 header lines, `CKPT_END` at line 4,263. Header, parameter vector, init line, final lines, and 6-step history all match the results JSON and checkpoint. `ALL_CONSISTENT True` for both pipelines.

## 5. Seven A1 conditions

| # | Condition | ODR | Status | Remaining gap |
|---|---|---|---|---|
| 1 | BPC / endpoint | `ODR-D-003` | `PARTIAL` | owner has not adopted BPC or forgone cross-tokenizer loss claims |
| 2 | RTF authority | `ODR-D-007` | `PARTIAL` | owner selection; config correction not applied |
| 3 | Equivalence scope | `ODR-D-008` | `PARTIAL` | disposition + register amendment |
| 4 | Engine identity | `ODR-D-009` | `PARTIAL` | approval; historical invocation mode unrecorded |
| 5 | Stop criteria + harness contract | `ODR-D-006` | `PARTIAL` | adoption; harness not built; stop undefined |
| 6 | Seed-42 runtime equivalence | seed acceptance | `NOT_SATISFIED` | runtime test not executed |
| 7 | ODR-D-001/002/004/005 records | those IDs | `NOT_SATISFIED` | register all `PENDING` |

Summary: **0 evidenced, 5 partial, 2 not satisfied; 7/7 still block A1 at the decision layer.**

## 6. Technical readiness vs authorization readiness

| Dimension | Conclusion |
|---|---|
| **Technical** | `PILOT_TECHNICALLY_FEASIBLE_WITH_TWO_UNMEASURED_GATES` — the artifacts are fixed and checked; the only unknowns are byte determinism and runtime seed equivalence, both cheap to measure. |
| **Authorization** | `NOT_READY` — no decisions recorded, no execution authorization, seed patch unaccepted, harness unbuilt, stop criterion undefined, config correction unapplied. |

These are deliberately separate. Technical feasibility is not permission.

## 7. Findings

| ID | Finding | Severity |
|---|---|---|
| F-VER-01 | v1 verifier silently substituted defaults; corrected additively; original preserved | Medium |
| F-PRC-01 | Campaign config cites the quarantined RTF file; amendment not applied to path/hash | High |
| F-PRC-02 | Historical vs Cycle 2 RTF token-identical 360/360 | Positive |
| F-INIT-01 | Seed-42 init validated to 0.0 delta against recorded output | Positive |
| F-ENG-01 | Historical Stage D invocation mode not preserved | Medium |
| F-DET-01 | `exp`/`log` extern libm; `sqrt` correctly rounded; FP contraction off; float text backend-stable | Informational |
| F-REV-01 | External independent reviewer unavailable; disclosed, not fabricated | Disclosure |

## 8. Verdict and what would change it

**Verdict: `PILOT_READINESS_PARTIAL`.**

- Not `COMPLETE`: two empirical gates are unmeasured and every authorization condition is open.
- Not `BLOCKED`: the artifacts exist, the analysis is complete, the defects are small and enumerable, and the remaining tests cost seconds to minutes.

To reach `PILOT_READINESS_COMPLETE` under authorization:

1. Record `ODR-D-001…009`.
2. Grant `ODR-D-010` for A1 only.
3. Pass the seed runtime equivalence matrix (A1–A6) and byte determinism (A7).
4. Build a harness that passes the five contract acceptance tests.
5. Approve and wire a wall-clock stop criterion.
6. Apply the versioned RTF config correction.

**A2 remains unavailable** until the nine campaign blockers are closed; several require the campaign itself to run, which requires authorization.

## 9. Artifacts produced

### Documents
`PILOT_READINESS_CLOSURE_REPORT.md`, `MODEL_IDENTITY_VERIFIER_CORRECTION.md`, `RTF_ARTIFACT_PROVENANCE_RESOLUTION.md`, `SEED_RUNTIME_EQUIVALENCE_PLAN.md`, `GOOSE_DETERMINISM_POLICY.md`, `TRAINING_HARNESS_IO_CONTRACT.md`, `UPDATED_OWNER_DECISION_BRIEF.md`, `A1_READINESS_MATRIX.json`, `UNRESOLVED_BLOCKERS.md`, `MANIFEST.sha256`.

### Tools (read-only; each writes at most one JSON/log)
`model_identity_verification_v2.py`, `test_model_identity_verification_v2.py`, `model_identity_before_after.py`, `audit_rtf_equivalence.py`, `verify_data_lineage.py`, `verify_embedded_dataset.py`, `verify_harness_artifacts.py`, `predict_seed_init.py`, `predict_seed_runs.py`, `validate_seed_init_forward.py`.

### Results
`model_identity_v2_tests.log`, `model_identity_before_after.json`, `before_v1_*.json`, `after_v2_*.json`, `rtf_semantic_equivalence_audit.json/.log`, `data_lineage.json/.log`, `embedded_dataset_consistency.json/.log`, `harness_artifact_consistency.json/.log`, `seed_init_prediction.json/.log`, `seed_init_forward_check.json/.log`, `seed_expectations.json/.log`, `evidence_hashes.json`.

## 10. Residual limitations

- Runtime equivalence and byte determinism are **unmeasured**; all statements about them are conditional by construction, not observed.
- The historical Stage D numbers are single-run; no historical variance estimate exists.
- `exp`/`log` libm behaviour is not pinned as a separate artifact, so cross-machine bitwise identity cannot be claimed.
- The original stdout parser and checkpoint converter are not preserved; the contract and format are reconstructions.
- The external independent review could not be obtained (provider limit); this report is internal analysis.
- The quarantine of the historical RTF file remains correct until an owner decision says otherwise, even though the token streams are identical.

## 11. Boundary attestation

- No training, inference, pilot, benchmark, or calibration run.
- No dataset, tokenizer, model architecture, frozen spec, checkpoint, or historical evidence modified.
- No ODR decision recorded; `ODR-D-010 = NOT_GRANTED`; `IR-C2-011` not closed.
- No Git merge or publish; the workspace has no root Git repository.
- The original remediation verifier is unchanged; the correction is additive.
- The RTF config correction, seed patch acceptance, harness adoption, and determinism policy are **proposals**, not applied facts.

**End of report. Verdict: `PILOT_READINESS_PARTIAL`.**
