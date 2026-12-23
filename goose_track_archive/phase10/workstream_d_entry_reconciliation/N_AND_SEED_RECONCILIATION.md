# N and Seed Reconciliation (D-REQ-010 / ODR-D-005)

**Date:** 2026-12-12
**Status:** RECONCILIATION FOR OWNER DECISION — NO DECISION GRANTED
**Execution authorization:** NONE.

---

## 1. Adjudication of the two reviews

| Claim | Source | Adjudication |
|---|---|---|
| N=3 `[42, 1337, 20261212]` is a protocol deviation from a preregistered N=5 `[42–46]` | Cloud review F8 | **UPHELD — VERIFIED** |
| N=3 is "smallest defensible" | Package `D_REQUIREMENT_DECISIONS.json:218` | **REJECTED — unsupported**; no power analysis, and the seeds are ad hoc |
| Use proposed seeds as test inputs only; do not lock | Qwen review | **PARTIALLY UPHELD** (do not lock), but this is not a design |

The cloud finding is correct and repository-supported. The Qwen review agrees that the seeds should not be locked as final, but offers no replacement design.

---

## 2. Verified facts

**VERIFIED FACT — preregistered design is N=5, seeds 42–46, 10 runs.**
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/cycle3/campaign_design/SEED_REGISTRY_V1.json:7-33` fixes seeds 42,43,44,45,46 and `:34-95` enumerates 10 run slots (2 tokenizers × 5).
- `.../stage_d_completion/cycle3/campaign_design/CAMPAIGN_CONFIG_V1.json:9-16` repeats `seeds` 42–46 and `independent_runs_per_tokenizer: 5`.
- `.../stage_d_completion/configs/model_benchmark_config.json:4-11` fixes 5 runs and seed set 42–46.
- `.../stage_d_completion/cycle4/campaign_design/STATISTICAL_ANALYSIS_PLAN_V2.json:9` defines the estimand across 5 seeds.
- The campaign amendment explicitly preserves the preregistration: `"seeds_preserved": [42,43,44,45,46]`, `"run_slots_preserved": 10` (`.../cycle4/campaign_design/CAMPAIGN_CONFIG_AMENDMENT_V1.json:7-14`).

**VERIFIED FACT — the gate leaves N/seed choice to a separate authorization but does not erase the preregistration.**
- `REAL_MODEL_VALIDATION_GATE_LOCK.json:10-11` marks `sample_count_N` and `seed_list` deferred to the separate D authorization.
- `REAL_MODEL_VALIDATION_PROTOCOL.md:35` permits "2 tokenizers × N seeds (N preregistered; 5-seed campaign remains separately blocked unless all campaign blockers resolved)".

**VERIFIED FACT — the 5-seed campaign is itself blocked.** `RISK_AND_BLOCKER_REGISTER.md:46` prohibits a Goose five-seed campaign while any campaign-blocking defect remains unresolved; `BDC-006`, `IR-C2-013`, `IR-C2-014`, `IR-C3-008` are `BLOCKING` (`:11,13,14,18`).

**VERIFIED FACT — the package's N=3 seeds are not in any preregistration.** `[42, 1337, 20261212]` appears only in the package (`D_ENTRY_DECISION_BRIEF.md:38`; `OWNER_DECISION_REGISTER.md:14`; `D_REQUIREMENT_DECISIONS.json:218`). Two of the three values (`1337`, `20261212`) have no registry entry, and `20261212` is the package date, not a preregistered seed.

---

## 3. Technical conclusion

1. **N=5 `[42–46]` is the authoritative preregistered design.** N=3 is a new proposal, not a reconciliation of existing evidence.
2. **A reduction from 5 to 3 without an amendment record is a protocol deviation.** It is especially problematic because the reduction follows an inconclusive Workstream C (`WORKSTREAM_C_SUMMARY.json:5-10`), which can be perceived as shrinking the design to fit the result.
3. **N=3 cannot support an effect claim.** It is an engineering shakeout size, not an effect-estimation size; no variance estimate or power calculation exists anywhere in the cited plans.

---

## 4. Resource context (relevant to the choice)

The Stage D single-run precedent shows the tiny CPU model is cheap:
- NRTF: 300 steps in 4.22 s (`.../stage_d/reports/STAGE_D_RESULTS.json:105`).
- RTF: 300 steps in 15.68 s (`STAGE_D_RESULTS.json:213`).
- Reload inference: 0.54 s / 0.72 s (`STAGE_D_RESULTS.json:108,216`).

So the binding constraint on N is **not** the tiny-model compute time; it is (a) the unresolved campaign blockers, (b) the missing determinism/engine controls, and (c) the synthetic-corpus validity limit. This weakens the package's implicit "N=3 because compute" rationale.

---

## 5. Proposed options (owner must select)

### Option S1 — Keep preregistered N=5 `[42–46]` (recommended if D is to make any effect claim)
- 10 run slots, all preregistered.
- Blocks until the campaign blockers `BDC-006`, `IR-C2-013`, `IR-C2-014`, `IR-C3-008` are dispositioned (`RISK_AND_BLOCKER_REGISTER.md:11-18,46`).
- Requires a resolved endpoint (see `ENDPOINT_ESTIMAND_REVISED_PROPOSAL.md`).

### Option S2 — Formal N=3 feasibility pilot, preregistered seeds only
- Use `[42, 43, 44]` (a prefix of the preregistered set), **not** `1337`/`20261212`.
- Must be recorded as an explicit design amendment: "feasibility pilot; no tokenizer-effect claim; no historical comparability."
- Still requires the endpoint decision (R3 pipeline-feasibility is the natural pairing), runtime/determinism policy, and interchange authority.
- Do not describe N=3 as "smallest defensible" for effect estimation.

### Option S3 — Defer N/seed selection
- Leave `D-REQ-010` unresolved until the blockers are cleared.
- Correct, but keeps D entry closed.

**Recommendation:** S1 if the owner intends an effect claim; otherwise S2 with preregistered seeds and an explicit pilot label. Reject the package's ad hoc seed set.

---

## 6. Missing evidence

- No D-authorization record fixing N/seed (`REAL_MODEL_VALIDATION_GATE_LOCK.json:10-11`).
- No power/precision or variance estimate for any N.
- No amendment record for reducing N=5 to N=3.
- No rationale for seeds `1337` / `20261212`.

---

## 7. Proposed decision (owner)

**PROPOSED DECISION (ODR-D-005):** Adopt S1 (N=5, seeds 42–46) or S2 (N=3 pilot, seeds 42–44, explicitly labelled pilot with no effect claim). Reject the package's `[42, 1337, 20261212]`. Record the choice in the separate D authorization, as the gate requires.

**This document approves nothing and authorizes nothing.**
