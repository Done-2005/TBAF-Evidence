# Correction and Regression Results

**Task:** `D_ENTRY_REMEDIATION_AND_TRAINING_READINESS_001`
**Date:** 2026-12-12
**Authorization status:** NONE. No training executed. Every correction below is either a read-only analysis tool or an additive, non-executed program patch validated by `goose check` (parse/typecheck only).

This record follows the required fix protocol for each in-scope correction:
**failure → reproduce → root cause → minimal correction in branch → regression test → verify → before/after → hashes → independent-review request.**

---

## C-1 — Source-alignment audit (enables BPC)

| Field | Value |
|---|---|
| **Failure** | Reconciliation recorded RTF token→source alignment as not established; no common comparison unit. |
| **Reproduce** | `roundtrip_exact_original_rate=0.0` in `rtf_encoded.json`; `STAGE_D_METHODOLOGY.md` declares bpb/bpc invalid. See `ISSUE_REPRODUCTION_RECORDS.md` IR-01. |
| **Root cause** | Raw decode returns token strings, not source; no schema-aware attribution attempted (`ROOT_CAUSE_ANALYSIS.md` RCA-1). |
| **Minimal correction** | Add `tools/alignment_audit.py` (new file, additive). Rules: drop structural tokens; emit `V:`-value tokens; punctuation values attach with no space; structural `:` is not punctuation. |
| **Regression test** | `tests/test_remediation.py::TestAlignmentAudit::test_bpc_constructible_and_exact`. |
| **Verification** | Tool exit `0`; test `ok`. NRTF 360/360, RTF 360/360; charges 13191 == 13191. |
| **Before** | RTF alignment "not established"; BPC not reported. |
| **After** | Alignment exact for both; `bpc_constructible=true`. |
| **Hashes** | `results/alignment_audit_result.json`; inputs corpus `869cb633…`, nrtf `c5b197e4…`, rtf `2a6d30a7…`. |
| **Review** | Independent review requested: confirm reconstruction rule matches RTF schema (not a curve-fit); confirm endpoint use is preregistered before any campaign. |

**Scope note.** This correction changes no frozen artifact. It creates a *candidate endpoint* only; it does not approve BPC. Endpoint approval is `ODR-D-003`.

---

## C-2 — Exposure / budget analysis

| Field | Value |
|---|---|
| **Failure** | Design describes the 300-step budget as matched, with no quantification of token exposure; per-token loss treated as comparable. |
| **Reproduce** | Stage D single-run per-token loss RTF `0.628` < NRTF `1.149`; `sequence_passes` equal but token counts differ (IR-02). |
| **Root cause** | True-length training; per-token denominator is tokenizer-dependent (`ROOT_CAUSE_ANALYSIS.md` RCA-2, RCA-3). |
| **Minimal correction** | Add `tools/budget_analysis.py` (new file, additive): computes exact sequence passes, supervised-token exposure, and a BPC demonstration. |
| **Regression test** | `tests/test_remediation.py::TestBudgetAnalysis::test_exposure_and_bpc_inversion` (asserts ratio `3.174129353233831`, 49 sequences seen twice, and the BPC/per-token ordering inversion). |
| **Verification** | Exit `0`; test `ok`. |
| **Before** | "Fixed 300 steps" assumed token-matched; per-token loss used descriptively without caveat. |
| **After** | Exposure quantified: NRTF 2412 vs RTF 7656 supervised tokens (3.1741×); BPC inverts the per-token ordering. |
| **Hashes** | `results/budget_analysis_result.json`; inputs nrtf_train `bddd9812…`, rtf_train `aa6778cb…`. |
| **Review** | Independent review requested: confirm exposure formula (`Σ visits × (len−1)`) matches the Goose loop; confirm BPC arithmetic. |

**Scope note.** This does not alter the preregistered schedule or N=5 seeds. Any token-equal schedule is a separate amendment (`ODR-D-005`).

---

## C-3 — Model / checkpoint identity verification

| Field | Value |
|---|---|
| **Failure** | Model identity and checkpoint integrity were asserted across documents but not independently recomputed in one place. |
| **Reproduce** | Non-resumable checkpoints; seed hardcode; config prefix `93f1f710…` (IR-03). |
| **Root cause** | Evidence scattered; no single verification artifact (`ROOT_CAUSE_ANALYSIS.md` RCA-5). |
| **Minimal correction** | Add `tools/model_identity_verification.py` (new file, additive). |
| **Regression test** | `tests/test_remediation.py::TestModelIdentity::test_param_count_and_checkpoint_integrity`. |
| **Verification** | Exit `0`; test `ok`. Layout total `4245`; both checkpoints `n=4245`, hashes match sidecars; `resumable=false`; `hardcoded_init_seed_42=true`. |
| **Hashes** | `results/model_identity_result.json`; config `93f1f710…`; ckpt NRTF `3abbcadb…`, RTF `352c24e6…`. |
| **Review** | Independent review requested: confirm layout sums match `tf_init_params` offsets. |

---

## C-4 — Interchange artifact verification

| Field | Value |
|---|---|
| **Failure** | Whether recorded interchange files match both the manifest and the controlling campaign config was not consolidated. |
| **Reproduce** | IR-04. |
| **Root cause** | Hashes spread across manifest + config; authority record absent (`ROOT_CAUSE_ANALYSIS.md` RCA-8 context). |
| **Minimal correction** | Add `tools/verify_interchange.py` (new file, additive). |
| **Regression test** | Covered indirectly by IR-01 input-hash assertions; tool exits `0` only when all hashes match. (A direct unit test is optional and noted as a follow-up if the owner wants it.) |
| **Verification** | Exit `0`; `all_hashes_match=true`; `corpus_hash_matches_manifest=true`; `approval_record_present=false`. |
| **Hashes** | `results/interchange_verification.json`; manifest `ddb09b27…`. |
| **Review** | Independent review requested: confirm the campaign-config path used (`cycle3/campaign_design/CAMPAIGN_CONFIG_V1.json`) is the controlling one. |

**Scope note.** Hash match ≠ authority. `CAM-RTF-AUTH` and `IR-C2-011` remain open (`ODR-D-007/008`).

---

## C-5 — Seed parameterization patch (the only correction touching a run artifact)

| Field | Value |
|---|---|
| **Failure** | Both training programs hardcode seed 42; no argv interface; N=5 seeds 42–46 cannot run. |
| **Reproduce** | `tf_init_params(cfg, 42)` at `train_nrtf/train.goose:5126`, `train_rtf/train.goose:11471`; `uses_os_args=false` (IR-03, IR-05). |
| **Root cause** | Hardcoded seed; generator unpreserved (`ROOT_CAUSE_ANALYSIS.md` RCA-4, RCA-7). |
| **Minimal correction** | `tools/make_seedparam_patch.py` emits `patched/train_{nrtf,rtf}.seedparam.goose`: inserts `import os;`, reads optional integer from `args()[1]` via `parse_int`, defaults to 42. No change to architecture, optimizer, data, or preregistration. |
| **Regression test** | Static: originals unchanged (hashes match source records); patch anchors present. Runtime check: `goose check` exit 0 for both. |
| **Verification** | `results/goose_check_seedparam.log` → `EXIT_CODE=0` for both; only pre-existing warnings. |
| **Before** | Seed fixed at 42; multi-seed blocked. |
| **After** | Seed parameterizable via `-- <seed>`; default 42 preserved. Typechecks on the real engine. |
| **Hashes** | Original NRTF `3e82f126…` / RTF `d2760c5d…` (unchanged). Patched NRTF `02ac9aac…` / RTF `2cebd64d…`. |
| **Review** | Independent review requested (mandatory): confirm the diff is exactly the seed interface; confirm default-42 output would match the recorded checkpoint before relying on seeds 43–46; approve as the canonical run artifact. |

**Critical caveat.** `goose check` does **not** execute. Runtime equivalence of the patched program at seed 42 against the recorded checkpoint is **unverified** and requires an authorized run. The patch is proposed, not accepted.

---

## Regression suite result

```
cd NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/d_entry_remediation_001
py -3 -m unittest -v tests.test_remediation
```
Result: `Ran 3 tests ... OK` (exit 0). Tests re-run the actual tools against the frozen Stage D artifacts in temp dirs; they do not mutate evidence and do not train.

| Test | What it asserts |
|---|---|
| `test_bpc_constructible_and_exact` | 360/360 exact for both; charges equal source chars; `bpc_constructible=true`. |
| `test_exposure_and_bpc_inversion` | Equal passes; 49 twice; ratio `3.174129353233831`; per-token ordering (rtf) inverts to BPC ordering (nrtf). |
| `test_param_count_and_checkpoint_integrity` | Layout `4245`; config hash; checkpoint hashes; `n=4245`; non-resumable; seed hardcode. |

---

## What was NOT corrected (and why)

| Item | Why not corrected | Owner decision |
|---|---|---|
| Token-equal campaign budget | Design change; must be preregistered before campaign | ODR-D-005 |
| BPC endpoint adoption | Endpoint/estimand approval is owner act | ODR-D-003 |
| RTF interchange authority / equivalence | Governance, not engineering | ODR-D-007/008 |
| Engine identity approval | Owner approval act (evidence now pinnable) | ODR-D-009 |
| Resumable checkpoints | Design change to emitter | ODR-D-006 |
| Generator preservation | Owner choice of reproduction contract | ODR-D-004 |
| Determinism empirical proof | Requires authorized run | ODR-D-010 |
| 8 campaign blockers | Require authorized campaign / approvals | ODR-D-001..010 |

No correction above is claimed to remediate a campaign blocker; campaign blockers remain open (see `UNRESOLVED_BLOCKERS.md`).
