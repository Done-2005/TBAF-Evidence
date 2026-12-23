# Endpoint and Estimand Decision — ODR-D-003

**Task:** `PHASE10_OWNER_DECISION_RESOLUTION_001`
**Date:** 2026-12-13
**Decision status:** `PENDING` — **not approved, not recorded.**
**Execution authorization:** none. `ODR-D-010 = NOT_GRANTED`.
**Register of record:** `phase10/workstream_d_entry_decision_package/OWNER_DECISION_REGISTER.md`.
**Preserves unchanged:** `phase10/workstream_d_entry_decision_package/ENDPOINT_AND_ESTIMAND_PROPOSAL.md` and `phase10/workstream_d_entry_reconciliation/ENDPOINT_ESTIMAND_REVISED_PROPOSAL.md`.

---

## 1. Current status

`ODR-D-003` (`D-REQ-004/005`, `CAM-ENDPOINT`) is `PENDING`. `CAM-ENDPOINT` is `UNRESOLVED_BLOCKING`. No approved endpoint record exists. The register still recommends the original per-token cross-entropy/perplexity option.

## 2. Controlling evidence

| Fact | Value | Source |
|---|---|---|
| Raw token metrics cross-tokenizer | `NOT_COMPARABLE` | `model_benchmark_config.json` (`comparability`); `CAMPAIGN_CONFIG_V1.json` |
| Same corpus, same 360 docs | NRTF 3,301 tokens; RTF 9,646 tokens (2.92×) | `INTERCHANGE_MANIFEST.json`; `STAGE_D_RESULTS.json` |
| Source characters | 13,191, tiled losslessly 360/360 for both tokenizers | `results/rtf_semantic_equivalence_audit.json`; `A1_READINESS_MATRIX.json` A1-1 |
| Test split | 55 documents, 2,103 characters (both pipelines) | `TRAINING_HARNESS_IO_CONTRACT.md` §7 |
| Test target tokens | NRTF 469; RTF 1,459 | same |
| BPC | NRTF `0.36969515916733664`; RTF `0.6286543348368893` | same; reconciliation |
| Historical vs Cycle 2 RTF token streams | identical 360/360, 9,646 tokens, 0 mismatches | `results/rtf_semantic_equivalence_audit.json` |
| Required analysis rules | per-seed table, CI/descriptive, paired-vs-unpaired, invalid-run, outlier, multiplicity, practical significance, early stopping | `STATISTICAL_ANALYSIS_PLAN_V2.json` |

## 3. Superseded recommendation

The register and original package recommend **per-token cross-entropy loss with perplexity = exp(loss)** as the primary endpoint. This is **rejected** as a cross-tokenizer endpoint:

1. The denominator is tokens, and the two tokenizers produce 2.92× different token counts on identical source.
2. The controlling comparability policy marks raw token metrics `NOT_COMPARABLE`.
3. Perplexity inherits the same denominator and is equally non-comparable.
4. “Final/best-by-rule” leaves the selection rule undefined, so the endpoint is not actually fixed.
5. “Identical except tokenizer” is not achievable in the strong sense: token streams, sequence lengths, label distribution, and sequence construction all change.

The historical text is preserved; this document does not rewrite it.

## 4. Technical recommendation

**Adopt R1 — bits per canonical source character (BPC)** as the only cross-tokenizer loss unit, and adopt the completed 360/360 alignment audit as the preregistered precondition.

- **Primary unit:** bits per canonical source character over the fixed held-out source split.
- **Denominator:** total canonical source characters in the held-out split (2,103), **not** token count.
- **Numerator:** test target tokens (NRTF 469; RTF 1,459), charged against the common character denominator.
- **Estimand:** for each seed `s`, `Δ_s = BPC_nrtf,s − BPC_rtf,s`; report all per-seed values and descriptive mean/median/min/max.
- **Inference posture:** descriptive at N=5; **no confirmatory superiority claim.**
- **Secondary (within-tokenizer only):** per-token CE, perplexity, token accuracy — never compared across tokenizers.

If the owner does not want a cross-tokenizer loss claim, adopt **R3** (descriptive feasibility; BPC reported as a diagnostic only). **R2** (task endpoint) is available but requires a fixed, hash-manifested task that does not yet exist.

## 5. Alternatives and consequences

| Option | What it means | Consequence | Recommended |
|---|---|---|---|
| **R1 BPC** | Source-normalized loss, alignment audit preregistered | Valid common unit; descriptive only; depends on adopting the audit | **Yes, if a loss claim is wanted** |
| **R2 task endpoint** | Fixed task on held-out source documents | Comparable by source, but needs a new task definition and scoring lock | No (not defined) |
| **R3 descriptive-only** | No cross-tokenizer effect claim; BPC diagnostic | Smallest defensible; no effect claim | Yes, as the fallback |
| **Defer** | Leave `CAM-ENDPOINT` unresolved | A1 stays blocked; not deciding is itself a choice | No |

**Critical consequence:** choosing R1 *without* adopting the alignment audit would recreate the original defect under a new name. The audit exists and covers 360/360 documents; adoption is the owner’s act.

## 6. Analysis rules the record must attach

1. Per-seed raw table for both pipelines; no pooled-only reporting.
2. Descriptive mean/median/min/max; state whether a CI is reported (and that no confirmatory test is claimed at N=5).
3. Paired within-seed vs unpaired: choose and justify (currently unsettled in the statistical plan).
4. Invalid-run rule: invalid runs retained, excluded from effect claims.
5. Outlier rule and multiplicity rule pre-stated.
6. Practical-significance threshold pre-stated.
7. Interpretation boundary: single machine, synthetic corpus, small N ⇒ descriptive, not a general NL performance claim.

## 7. Exact owner approval required

Record in the register:

- the single selected primary endpoint (**R1**, **R2**, or **R3**);
- if R1: adoption of the 360/360 alignment audit as preregistered and the BPC formula/denominator;
- the seven analysis rules in §6;
- the explicit statement that no confirmatory cross-tokenizer superiority claim is made at N=5.

This document approves nothing and authorizes nothing.
