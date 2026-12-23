# Revised Endpoint and Estimand Proposal (D-REQ-005 / CAM-ENDPOINT)

**Date:** 2026-12-12
**Status:** PROPOSAL FOR OWNER APPROVAL — NOT APPROVED
**Supersedes for owner review:** `evidence/phase10/workstream_d_entry_decision_package/ENDPOINT_AND_ESTIMAND_PROPOSAL.md` (adjudication only; that file is preserved unchanged)
**Execution authorization:** NONE. This document does not authorize any run.

---

## 1. Adjudication of the two reviews

| Claim | Source | Adjudication |
|---|---|---|
| Per-token cross-entropy / perplexity is invalid as a *cross-tokenizer* primary endpoint | Cloud review F1 | **UPHELD — VERIFIED** |
| Endpoint should be source-normalized BPB/BPC, else forgo the cross-tokenizer loss claim | Cloud review §D-REQ-005.4 | **UPHELD IN DIRECTION, CONDITIONALLY FEASIBLE** (see §4) |
| Treat endpoint as provisional; do not execute | Qwen review | **UPHELD on the outcome** (no execution); insufficient as a technical remedy |

The Qwen review reaches the correct governance outcome (do not execute) but gives no usable technical remedy. The cloud review identifies the correct defect and a defensible direction. Neither review checked whether BPC is actually computable for these two token streams; this reconciliation does.

---

## 2. Verified facts (repository evidence)

**VERIFIED FACT — comparability policy.** Raw token-level accuracy is `NOT_COMPARABLE` across these tokenizers; normalized BPB/BPC is permitted only if mathematically valid, otherwise `UNAVAILABLE`:
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/cycle3/campaign_design/CAMPAIGN_CONFIG_V1.json:106-110`
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/configs/model_benchmark_config.json:26-29`

**VERIFIED FACT — token-count asymmetry.** Same corpus, same 360 documents:
- NRTF: 3,301 tokens, 3.996 bytes/token (`.../stage_d/interchange/INTERCHANGE_MANIFEST.json:31`; `.../stage_d/reports/STAGE_D_RESULTS.json:25-37`)
- RTF: 9,646 tokens, 1.368 bytes/token (`.../INTERCHANGE_MANIFEST.json:43`; `.../STAGE_D_RESULTS.json:131-145`)
- Ratio 2.92× for the same 13,191 source bytes (`STAGE_D_RESULTS.json:25,131`).

**VERIFIED FACT — the token streams are not equivalent representations.** NRTF `roundtrip_exact_normalized_rate = 1.0`; RTF `roundtrip_exact_original_rate = 0.0`, and the RTF manifest note states "roundtrip to original raw text not equivalent to NRTF" (`.../stage_d/interchange/nrtf_encoded.json` top-level fields; `.../rtf_encoded.json` top-level fields; `INTERCHANGE_MANIFEST.json:46`; `.../stage_d/reports/STAGE_D_LIMITATIONS.md:5`).

**VERIFIED FACT — existing candidate endpoint.** The unresolved candidate is "final test loss on frozen test split per run" with "mean difference (NRTF−RTF) across 5 seeds" (`.../cycle4/campaign_design/STATISTICAL_ANALYSIS_PLAN_V2.json:6-11`), and it is explicitly `UNRESOLVED_BLOCKING` (`.../planning/pre_execution_locks/REAL_MODEL_VALIDATION_GATE_LOCK.json:14`).

**VERIFIED FACT — required analysis rules already exist but were not carried into the package proposal:** per-seed tables, CI method, paired-vs-unpaired decision, missing/invalid handling, outlier rule, multiplicity, practical significance, early stopping (`STATISTICAL_ANALYSIS_PLAN_V2.json:42-74`).

---

## 3. Why the package's Option A cannot be approved

`ENDPOINT_AND_ESTIMAND_PROPOSAL.md:11-14` sets primary endpoint = per-token cross-entropy loss, with `perplexity = exp(loss)` derived, and estimand = paired within-seed Δ of that per-token metric.

This is invalid because:
1. The metric's denominator is *tokens*, and the two tokenizers produce 2.92× different token counts on identical source (`INTERCHANGE_MANIFEST.json:31,43`). A per-token loss difference therefore mostly measures token granularity.
2. The value is not on a common measurement scale; the policy itself marks raw token metrics `NOT_COMPARABLE` (`CAMPAIGN_CONFIG_V1.json:107`).
3. "Perplexity" inherits the same denominator and is not comparable either.
4. "Final/best-by-rule eval loss" leaves the selection rule undefined (`:12`), so the endpoint is not actually fixed.
5. "Identical model/config/data/runtime/seed policy except tokenizer" (`:13`) is not achievable in the strong sense, because the tokenizer changes token stream, sequence lengths, label distribution and sequence construction (`STAGE_D_RESULTS.json:27,133`; `REAL_MODEL_VALIDATION_PROTOCOL.md:31-32`).

---

## 4. Is a source-normalized loss endpoint feasible here?

**TECHNICAL CONCLUSION — BPB/BPC is not automatically the fix.** Bits-per-source-byte (BPB) or bits-per-source-character (BPC) requires a *verified, invertible alignment* between each model's token positions and a common canonical source string, so that every predicted token can be charged to a known source span. For NRTF this is supported (normalized roundtrip = 1.0). For RTF it is **not established**: decode returns token strings and does not reconstruct original raw text (`INTERCHANGE_MANIFEST.json:46`; `STAGE_D_LIMITATIONS.md:5`). Therefore BPB/BPC on RTF would rest on an unproven token→source-byte mapping.

**Consequence:** a cross-tokenizer loss claim is admissible only if a pre-registered alignment audit proves that both token streams partition the same normalized source and that every token is charged a defined number of source characters/bytes. If that audit cannot be produced from the artifacts, the loss-based cross-tokenizer endpoint is `UNAVAILABLE`, not merely "normalized".

This is a sharper statement than the cloud review's "use BPB/BPC": BPB/BPC is a *conditional* remedy whose precondition (alignment) has not been demonstrated for RTF.

---

## 5. Proposed endpoint hierarchy (owner must select one primary)

### Option R1 — Source-normalized BPC, conditional on alignment audit (recommended if a loss claim is required)
- **Primary unit:** bits per canonical source character, computed over the fixed held-out source split, after the alignment audit passes for both pipelines.
- **Denominator:** total canonical source characters in the held-out split (fixed, hash-manifested), **not** token count.
- **Estimand:** for each seed `s`, `Δ_s = BPC_nrtf,s − BPC_rtf,s`; report all per-seed values and descriptive mean/median/min/max. No confirmatory superiority claim at N=5.
- **Precondition (blocking):** `TOKEN_SOURCE_ALIGNMENT_AUDIT` proves token→source-char mapping for RTF and NRTF; if it fails, fall back to R2/R3.
- **Reported alongside:** within-tokenizer per-token CE, perplexity, token accuracy (secondary only, never compared across tokenizers).

### Option R2 — Task-level endpoint on fixed source documents (recommended if R1 audit fails)
- **Primary unit:** a task defined on the fixed held-out *source* documents, e.g. next-token exact-match or sequence-completion accuracy scored on source spans common to both pipelines, or a document-level reconstruction/target-prediction score.
- **Estimand:** per-seed paired difference in the task score.
- **Advantage:** denominator is source documents, not tokens, so it is definitionally comparable.
- **Constraint:** the task and scoring rule must be fixed and hash-manifested before execution.

### Option R3 — Pipeline-feasibility study, no tokenizer-effect claim (smallest defensible)
- **Primary output:** per-tokenizer descriptive results only (loss curves, throughput, memory, reload success), reported separately.
- **Estimand:** none; no cross-tokenizer effect claim.
- **Use when:** owner will not fund the alignment audit and does not want a task endpoint.

**Recommendation:** R1 if the owner wants a quantitative cross-tokenizer loss comparison and will authorize the alignment audit; otherwise R3 for a pilot. R2 is a valid middle path.

---

## 6. Analysis rules to attach to whichever option is approved

These are already required by `STATISTICAL_ANALYSIS_PLAN_V2.json:42-74` and must be carried into the endpoint record:
1. Per-seed raw table for both pipelines; no pooled-only reporting.
2. Aggregation = descriptive mean/median/min/max; state CI method or explicitly "no CI" at N=5.
3. Paired within-seed vs unpaired is **not settled** (`STATISTICAL_ANALYSIS_PLAN_V2.json:47`, `PROPOSED_REQUIRES_APPROVAL`); choose and justify.
4. Invalid-run rule per `REAL_MODEL_VALIDATION_PROTOCOL.md:62-63`; invalid runs retained, excluded from effect claims.
5. Outlier rule and multiplicity rule must be pre-stated.
6. Practical-significance threshold must be pre-stated (a difference is not automatically meaningful).
7. Interpretation boundary: single machine, synthetic corpus, small N ⇒ descriptive, not a general NL performance claim (`STAGE_D_LIMITATIONS.md:4-6`; `RISK_AND_BLOCKER_REGISTER.md:43`).

---

## 7. Missing evidence before this endpoint can be approved

- No approved endpoint record exists (`REAL_MODEL_VALIDATION_GATE_LOCK.json:14`).
- No token→source alignment audit for RTF (new requirement introduced here; absent from both reviews and the package).
- No power/precision analysis for any N (`STATISTICAL_ANALYSIS_PLAN_V2.json:42-74` does not include one).
- No decision on paired vs unpaired aggregation (`:47`).
- No practical-significance threshold.

---

## 8. Proposed decision (owner)

**PROPOSED DECISION (ODR-D-003):** Reject package Option A. Select R1, R2, or R3 as the single primary endpoint. If R1 is selected, approval is conditional on a separately authorized `TOKEN_SOURCE_ALIGNMENT_AUDIT`; until that audit passes, the loss endpoint remains `UNAVAILABLE`. Attach all analysis rules in §6.

**This document approves nothing and authorizes nothing.**
