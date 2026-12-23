# D-Entry Remediation and Training Readiness — Summary

**Task ID:** `D_ENTRY_REMEDIATION_AND_TRAINING_READINESS_001`
**Date:** 2026-12-12
**Status:** REMEDIATION_PARTIAL — readiness assessed, no training executed
**Execution authorization:** NONE. `ODR-D-010 = NOT_GRANTED`.
**Owner approvals granted:** NONE.

---

## 1. Starting state (preserved)

All prior work is treated as frozen input and was **not modified**:

- Workstream A (verified), B (verified), C (exit assessment, inconclusive).
- Workstream D entry assessment, independent review, and the D-entry reconciliation at
  `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_entry_reconciliation/`.
- Independent reviews at `.../phase10/workstream_d_independent_review/`.
- Decision package and the ODR-D-001..010 register at `.../phase10/workstream_d_entry_decision_package/`.

This remediation adds **new** evidence only. It changes no historical finding, approves
no owner decision, and starts from `ODR-D-010 = NOT_GRANTED`.

**Git note:** the workspace has **no canonical Git repository**. The only `.git` is the
unrelated `RTF_NRTF_OPTIMIZER_POC`. Therefore a **scoped** repository was initialized at
this evidence directory with branch `phase10/d-entry-remediation-evidence` (see
`GIT_ISOLATION_NOTE.md`). No protected historical commit, file, or unrelated repository
was touched. Nothing was merged or published.

---

## 2. What was actually investigated and done

This task was treated as engineering, not planning. Four reproducible tools were written
and run against the frozen artifacts, and a correction was validated with the real Goose
toolchain:

| Tool | Result | Evidence |
|---|---|---|
| `tools/alignment_audit.py` | Token→source alignment **exact for both tokenizers (360/360)**; charges sum to **13,191/13,191** source chars; **BPC constructible = true** | `results/alignment_audit_result.json` |
| `tools/budget_analysis.py` | Equal sequence passes (1.1952) but **unequal supervised-token exposure (RTF/NRTF = 3.1741×)**; BPC demonstration **inverts** the per-token ranking | `results/budget_analysis_result.json` |
| `tools/model_identity_verification.py` | Config SHA-256 `93f1f710…` matches; param layout sums to **4,245** and matches both checkpoints; checkpoint hashes match; checkpoints are **not resumable** | `results/model_identity_result.json` |
| `tools/verify_interchange.py` | Both interchange hashes match **manifest and campaign config**; corpus hash matches; authority/equivalence records **absent** | `results/interchange_verification.json` |

**Validated correction:** `tools/make_seedparam_patch.py` produces seed-parameterized
copies of the real training programs (default seed 42 preserved; first CLI arg overrides).
Both copies pass `goose check` (parse/typecheck, runs nothing), exit 0, only pre-existing
warnings. Log: `results/goose_check_seedparam.log`.

**Regression tests:** `tests/test_remediation.py` (3 tests) — all pass. See
`CORRECTION_AND_REGRESSION_RESULTS.md`.

---

## 3. Headline technical results

1. **BPC is constructible (new).** The reconciliation said the RTF token stream could not
   be source-aligned. It can: the RTF schema is reconstructible exactly (360/360 docs;
   13,191/13,191 characters). NRTF is exact too. A bits-per-source-character endpoint is
   therefore computable for both pipelines and is the defensible common unit.
2. **Per-token loss misleads in the existing data.** Stage D single-run per-token test loss:
   RTF 0.628 < NRTF 1.149 (RTF "better"). Source-normalized BPC: NRTF 0.370 < RTF 0.629
   bits/char (NRTF "better"). The ordering **reverses** because RTF emits 3.17× the
   supervised tokens. This confirms the rejection of the per-token endpoint with concrete
   numbers.
3. **Token exposure is not equal.** At the preregistered 300 steps × 1 sequence/step,
   each pipeline sees 1.1952 sequence passes, but supervised-token exposure is 2,412
   (NRTF) vs 7,656 (RTF) = **3.1741×**. A fixed step count is not a fixed token budget.
4. **Model identity is verified.** 4,245 parameters, exactly matching the Goose source
   layout (`tok 592 + pos 768 + 1 block + head 629`), both checkpoint hashes, and the
   `93f1f710…` config.
5. **Seed and checkpoint gaps are real.** Both training programs hardcode seed 42 and have
   no `os.args()` plumbing; checkpoints contain only flat model parameters (no optimizer
   momentum, step, or RNG state), so a run cannot be resumed mid-training.
6. **Engine identity is resolvable.** `goose.exe` exists with SHA-256
   `7461BE2D7417BFAC6C6FE7ABB05A14BE5EDACA3322E4D8C2DC8B57424F13DC01`, version
   `goose v2026.5 (runtime e5a0f153665a)` — contradicting the amendment's
   "no Goose executable found."

---

## 4. Issues discovered / corrected / not corrected

**Discovered (material):**
- RTF alignment was previously believed impossible; it is possible (§3.1).
- BPC changes the ranking of the existing single run (§3.2).
- Seed is hardcoded; no preserved harness/generator (§3.5, RF-004/007).
- Checkpoints are not resumable (§3.5, RF-005).
- Engine identity was incorrectly recorded as absent (§3.6, RF-006).
- Fixed-step budget is not a fixed-token budget (§3.3, RF-003).

**Corrected (in this branch, additive):**
- Implemented and tested a source-alignment audit → BPC constructibility demonstrated.
- Implemented and tested the exact exposure/budget analysis.
- Verified model/parameter identity and checkpoint integrity.
- Produced and typechecked a seed-parameterization correction for the real programs.

**Not corrected (requires authorization or design change):**
- Campaign token-budget equalization (would change design; owner decision).
- Endpoint approval (owner decision, ODR-D-003).
- Interchange authority / semantic-equivalence approval (ODR-D-007/008).
- Engine-identity approval record (ODR-D-009).
- Goose-level determinism empirical confirmation (needs an authorized run).
- Stop criteria / max wall-clock (config gap).
- All 8 campaign blockers (require the authorized campaign/approvals).

---

## 5. Readiness (separate outcomes)

**Bounded pilot readiness: NOT READY.**
The model is identified and BPC is constructible, but authorization is absent
(`ODR-D-010 NOT_GRANTED`), the seed/engine identity is unapproved, stop criteria are
missing, and the harness boundary is not formalized. It is **technically feasible** but not
**authorized or fully configured**.

**Full N=5 campaign readiness: NOT READY.**
Seeds are preregistered but not parameterized; token exposure is unequal and unresolved;
Goose determinism is not empirically confirmed; checkpoints are not resumable; authority
records are missing; and 8 campaign blockers remain unresolved.

Details: `TRAINING_READINESS_MATRIX.json`, `GOOSE_CAMPAIGN_READINESS.md`,
`UNRESOLVED_BLOCKERS.md`.

---

## 6. Verdict

```
REMEDIATION_PARTIAL
```

Rationale: real technical progress was made and verified (BPC constructibility, exposure
quantification, model identity, seed-parameterization correction typechecked), but material
issues remain open and no training was authorized or executed. This is not `BLOCKED`: the
pilot is technically feasible and only needs an explicit, bounded authorization plus a small
number of approved fields.

---

## 7. Exact next action required

**Owner:** decide `ODR-D-003` (endpoint) and whether to authorize a bounded feasibility
pilot (`ODR-D-010`), after recording `ODR-D-004/006/007/009`. If a pilot is authorized, the
minimum package is:
1. Approve BPC (R1) or descriptive feasibility (R3).
2. Approve the seed-parameterized programs (`patched/*.seedparam.goose`) and engine identity.
3. Approve stop criteria and the harness I/O control.
4. Grant `ODR-D-010` for exactly that bounded pilot — not the N=5 campaign.

No training runs in this task. Awaiting explicit owner authorization.
