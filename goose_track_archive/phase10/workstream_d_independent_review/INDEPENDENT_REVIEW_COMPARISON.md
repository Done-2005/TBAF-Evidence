# Independent Review Comparison — Workstream D Entry Decision Package

**Date:** 2026-12-12
**Package reviewed:** `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_entry_decision_package/`
**Reviewers:** local Qwen (`qwen3.5:4b`, Ollama) and cloud `opencode/deepseek-v4.1-flash-free` (OpenCode API)
**Comparison verdict:** `INDEPENDENT_REVIEW_COMPLETE`
**Decision effect:** none — this comparison approves no owner decision and authorizes no Workstream D execution.

> **Method — no majority voting.** This comparison does not decide any question by counting reviewers. Each material claim is adjudicated against the repository. Where the two reviews differ, both positions are recorded and the repository evidence is cited. Where a claim cannot be settled from repository evidence, it is marked `UNRESOLVED — owner decision required`. A single reviewer's finding is retained if the repository supports it, regardless of whether the other reviewer missed or contradicted it. A finding is not downgraded merely because only one reviewer raised it.

---

## 1. Reviewer execution status

| Reviewer | Model / provider | Executed | Output preserved | Output verified | Independence |
|---|---|---:|---|---:|---|
| Local Qwen | `qwen3.5:4b` / Ollama (local) | Yes | `LOCAL_QWEN_REVIEW.md` (hash `c8b7f8b0…`, unchanged) | Yes — genuine preserved run; substantive table for all 9 requirements; capture tail corrupted/truncated (see §7) | Separate local model; input was a consolidated fact sheet, not the cloud review |
| Cloud reviewer | `opencode/deepseek-v4.1-flash-free` / OpenCode API | Yes | `CLOUD_REVIEW.md` (verbatim capture) | Yes — all 10 cited paths exist; line/field citations cross-checked; 2 minor errata (see §7) | Separate cloud model/provider, fresh session `ses_d97d70326ffevWevE64j7Rex0i`; forbidden to read the Qwen review |

**Capture order:** cloud output was captured before `LOCAL_QWEN_REVIEW.md` was read, so contamination is not possible in the cloud → Qwen direction. The Qwen review was produced earlier and could not have seen the cloud review.

---

## 2. Per-requirement comparison

Legend: **Agree** = same substantive conclusion; **Partial** = same direction, different depth/emphasis; **Disagree** = incompatible positions.

| Req | Qwen position (summary) | Cloud position (summary) | Relation |
|---|---|---|---|
| **D-REQ-002** (B reviewed) | Accept B only if it excludes C; "no missing evidence for B"; flags "conflicting D-gate lock status" | `PARTIAL`: B verified functionally, but no D-entry review record; package's "68/70 each" is imprecise (NRTF 68/70 with **1 failed**, 1 N/A); needs adapter contract | **Partial** — both treat B as functionally verified; cloud adds the missing review record and corrects the count |
| **D-REQ-003** (C review/waiver) | Waiver **DENIED**; requires explicit risk-mitigation evidence; "exec auth Yes to bypass lock" | `PARTIAL`: a **narrow waiver is defensible** within the gate if C limits are preserved and D inherits nothing; no execution needed | **Disagree** — direct conflict on whether a C waiver is acceptable |
| **D-REQ-005** (endpoint/estimand) | Provisional; "do not execute"; does not assess cross-tokenizer comparability | `MISSING`: Option A is **technically invalid** for cross-tokenizer comparison (P0); use source-normalized BPB/BPC or abandon loss comparison | **Partial** — both say do not approve/execute as-is; cloud identifies the metric-validity defect Qwen missed |
| **D-REQ-006** (model + config) | "UNSET"; defer until model resolved | `MISSING`: package's "no config exists" is **false**; a partial Phase 9 config exists and is amendable; engine-feasibility gap | **Partial** — both say not fixed; cloud corrects the factual premise |
| **D-REQ-007** (runtime/determinism) | Gap acceptance contradicts lock unless verified against IR-C2 | `PARTIAL`: runtime captured, not approved; **policy is written for PyTorch but Goose owns training** | **Partial** — both say not approved; different primary defect |
| **D-REQ-008** (interchange authority) | Wheels-only only if gate allows partial unlock, else deny | `PARTIAL`: exact interchange artifacts **do exist**; wheels-only is a real design change needing explicit supersession | **Partial** — both require an owner decision; cloud corrects "no artifacts exist" |
| **D-REQ-009** (semantic equivalence) | "CONTRADICTION": cannot scope out unresolved risk without validation; exec auth No | `MISSING`: cannot be satisfied by "existing evidence"; scope-out must name artifacts and drop historical-comparability claim | **Agree** — both reject a costless scope-out |
| **D-REQ-010** (N + seeds) | Use provided seeds as test inputs only; do not lock | `PARTIAL`: N=3 conflicts with the **preregistered N=5 [42–46]**; N=3 is a pilot size, not effect-estimation; record an amendment | **Partial** — both say do not lock; cloud supplies the N=5 conflict Qwen missed |
| **D-REQ-011** (separate authorization) | Maintain LOCKED; no execution | `MISSING` by design; keep `ODR-D-010 = NOT_GRANTED`; authorization is a separate instrument | **Agree** |

---

## 3. Agreements (confirmed independently by both reviewers)

- **A1 — Gate stays closed.** Workstream D is not authorized; no execution may start. (`RISK_AND_BLOCKER_REGISTER.md:44`; `EXECUTION_AUTHORIZATION_BOUNDARIES.md:17,45-46`.)
- **A2 — `ODR-D-010` remains `NOT_GRANTED`.** Both reviewers preserve it. (`OWNER_DECISION_REGISTER.md:19`.)
- **A3 — Endpoint/estimand is unresolved and blocking.** No approved lock exists. (`REAL_MODEL_VALIDATION_GATE_LOCK.json:14`; `RISK_AND_BLOCKER_REGISTER.md:20`.)
- **A4 — Model identity and complete training config are not fixed.** D cannot execute. (`REAL_MODEL_VALIDATION_GATE_LOCK.json:12-13`.)
- **A5 — N and seeds are not fixed.** The proposed seeds are not to be treated as locked. (`REAL_MODEL_VALIDATION_GATE_LOCK.json:10-11`.)
- **A6 — `IR-C2-011` is `NOT_VERIFIED` and cannot be treated as satisfied by assertion.** A new record or verification is required. (`RISK_AND_BLOCKER_REGISTER.md:12`; `D_GATE_REQUIREMENT_MATRIX.json:144`.)
- **A7 — B evidence is functionally verified for its own scope** (58/58 regressions both tokenizers).
- **A8 — C establishes no performance winner.** D must not inherit a C performance/superiority claim. (`WORKSTREAM_C_SUMMARY.json:5-7`.)
- **A9 — Runtime/determinism is not approved.** Gaps require explicit owner acceptance. (`RUNTIME_FREEZE_RECORD.json:3`.)
- **A10 — Every requirement needs an owner decision, and execution authorization is separate.** No reviewer grants either.

---

## 4. Disagreements (recorded, not resolved by vote)

### DIS-01 — Is a C waiver for D-entry acceptable? (D-REQ-003)
- **Qwen:** Waiver **DENIED**; "cannot waive inconclusive data in a BLOCKING context without explicit approval of the Lock"; requires risk-mitigation evidence; marks exec auth required "to bypass Lock/UNRESOLVED."
- **Cloud:** A **narrow waiver is defensible** and within the gate's wording ("reviewed or explicit waiver recorded", `REAL_MODEL_VALIDATION_GATE_LOCK.json:20`), provided D inherits no C performance claim, C calibration/RUN_002/pilot blockers are not imported, and P10-R-004/006/007 limits are preserved (`RISK_AND_BLOCKER_REGISTER.md:33-36`).
- **Adjudication against repository:** The gate permits a waiver in principle; it does not require denial. Qwen's "denial" is a policy stance, not a repository fact. However, Qwen's concern that a waiver must not smuggle in C assumptions is supported. **Result:** `UNRESOLVED — owner decision required` (`ODR-D-002`). The repository supports that either `WAIVE_FOR_D_SCOPE` or `REVIEWED_ACCEPTED_FOR_D_SCOPE` is *permissible*; it does not compel either.
- **Severity:** P1.

### DIS-02 — Do the package's proposals "contradict" the locked gate?
- **Qwen:** Proposals 002 (accept B), 003 (waive C), and 010 (N=3) "all imply execution or state changes that contradict this lock."
- **Cloud:** The package is explicitly non-authorizing (`D_REQUIREMENT_DECISIONS.json:5-6`; `D_ENTRY_DECISION_BRIEF.md:4,12,39`); the proposals are owner-decision inputs, not execution acts. There is no contradiction between "propose an owner decision" and "gate locked"; the defect is that some proposals are technically wrong, not that they violate the lock.
- **Adjudication:** The package repeatedly states it grants no approval and no authorization. Qwen's "contradiction" framing overstates a governance boundary into a factual conflict. **Result:** `resolved_by_repo_check — cloud position supported`. Retained as a presentation/interpretation difference only.
- **Severity:** P3.

### DIS-03 — How should wheels-only scope-out of interchange be characterized? (D-REQ-008/009)
- **Qwen:** Scope-out of an unresolved risk is a "CONTRADICTION"; deny unless "Not Applicable" proof is supplied.
- **Cloud:** Scope-out is *permitted with an explicit record*, but wheels-only is a **design change** because the Phase 9 campaign already names exact interchange artifacts (`CAMPAIGN_CONFIG_V1.json:23-24,32-33`). The owner must either authorize those artifacts or formally supersede them and disclose loss of historical comparability.
- **Adjudication:** Both agree a bare assertion is insufficient. The repository confirms the artifacts exist, so the cloud's "design change, not passive clarification" is correct. Qwen's "denial" is directionally protective but not a repository requirement. **Result:** `partially_resolved — cloud characterization supported; final disposition is owner decision` (`ODR-D-007/008`).
- **Severity:** P1.

### DIS-04 — Remedy for D-REQ-005 (endpoint)
- **Qwen:** Treat as provisional data; "do not execute."
- **Cloud:** Reject Option A as written and replace with a source-normalized endpoint (BPB/BPC), or explicitly abandon a cross-tokenizer loss claim.
- **Adjudication:** Not strictly incompatible (both refuse approval), but they are different remedies. The repository comparability policy (`CAMPAIGN_CONFIG_V1.json:106-110`; `model_benchmark_config.json:26-29`) supports the cloud's technical objection; a per-token cross-tokenizer "winner" metric is not comparable. **Result:** `cloud position supported by repo; owner must choose the replacement endpoint` (`ODR-D-003`).
- **Severity:** P0.

### DIS-05 — Remedy for D-REQ-010 (N)
- **Qwen:** Use the proposed seeds as test inputs only; do not lock.
- **Cloud:** Use the preregistered N=5 [42–46] or formally amend N=3 as a pilot with no effect claim.
- **Adjudication:** The preregistered registry (`SEED_REGISTRY_V1.json:7-33,34-95`) and model config (`model_benchmark_config.json:4-11`) fix N=5; reducing to N=3 without an amendment is a protocol deviation. Cloud supported by repo. **Result:** `cloud position supported by repo; owner decision` (`ODR-D-005`).
- **Severity:** P1.

---

## 5. Single-reviewer findings (verified against the repository)

These were raised by only one reviewer. They are retained because the repository supports them, not because of reviewer count.

### 5.1 Cloud-only findings (all verified)

| ID | Finding | Verification | Severity |
|---|---|---|---|
| SR-C1 | Proposed per-token CE/perplexity is invalid cross-tokenizer | `CAMPAIGN_CONFIG_V1.json:107` `NOT_COMPARABLE`; `model_benchmark_config.json:27`; `INTERCHANGE_MANIFEST.json:31,43` (3,301 vs 9,646 tokens, 2.92×) | P0 |
| SR-C2 | Fixed 300 steps × 1 seq × 48 does not hold source exposure constant | 14,400 positions → ~4.36 NRTF passes vs ~1.49 RTF passes; `REAL_MODEL_VALIDATION_PROTOCOL.md:26`; `CAMPAIGN_CONFIG_V1.json:92-96` | P0 |
| SR-C3 | D-REQ-004 blocker inventory incomplete | Package disposes 6; register also lists `BDC-006`, `IR-C2-013/014/015`, `IR-C3-004/005/008/009` (`RISK_AND_BLOCKER_REGISTER.md:11-19`) | P0/P1 |
| SR-C4 | "No model/training config exists" is false | `model_benchmark_config.json:12-25`; `CAMPAIGN_CONFIG_V1.json:55-85`; `SEED_REGISTRY_V1.json:7-33` | P1 |
| SR-C5 | "No interchange artifact set identified" is false | `CAMPAIGN_CONFIG_V1.json:23-24,32-33`; `INTERCHANGE_MANIFEST.json:19-48` | P1 |
| SR-C6 | D-REQ-009 is internally contradictory (`true` vs matrix `MISSING`) | `D_REQUIREMENT_DECISIONS.json:200` vs `D_GATE_REQUIREMENT_MATRIX.json:144` | P1 |
| SR-C7 | Determinism policy targets PyTorch, but Goose owns training | `RUNTIME_AND_DETERMINISM_DECISION.md:25-27` vs `CAMPAIGN_CONFIG_V1.json:99-102`; `GOOSE_CAPABILITY_AND_TRAINING_FEASIBILITY_REPORT.md:139-140` | P1 |
| SR-C8 | N=3 conflicts with preregistered N=5 | `SEED_REGISTRY_V1.json:7-33`; `model_benchmark_config.json:4-11`; `STATISTICAL_ANALYSIS_PLAN_V2.json:9` | P1 |
| SR-C9 | Goose engine feasibility omitted from model/config gate | `GOOSE_CAPABILITY_AND_TRAINING_FEASIBILITY_REPORT.md:100,119-134,136-142`; template `MODEL_AND_TRAINING_CONFIGURATION_PROPOSAL.md:17-38` | P1 |
| SR-C10 | B summary "68/70 each" imprecise | `WORKSTREAM_B_SUMMARY.json:35-38` (NRTF `failed: 1`) | P2 |
| SR-C11 | C waiver rationale too broad; C risks remain open | `RISK_AND_BLOCKER_REGISTER.md:33-36`; `WORKSTREAM_C_SUMMARY.json:22-30` | P2 |
| SR-C12 | "can_be_satisfied_with_existing_evidence" is a category error | `D_REQUIREMENT_DECISIONS.json:37,56,200` | P2 |
| SR-C13 | Endpoint record would omit statistical-plan rules | `STATISTICAL_ANALYSIS_PLAN_V2.json:42-58` vs `ENDPOINT_AND_ESTIMAND_PROPOSAL.md:9-15` | P2 |
| SR-C14 | Package manifest intact (positive control) | 9/9 hashes match | P3 (info) |

### 5.2 Qwen-only findings

| ID | Finding | Assessment | Severity |
|---|---|---|---|
| SR-Q1 | C waiver should be denied outright | Not a repository requirement; conflicts with cloud's permissible-narrow-waiver reading; retained as an owner choice (`ODR-D-002`) | P1 |
| SR-Q2 | Proposals "contradict" the lock | Overstated; package explicitly non-authorizing. Not retained as a factual finding | P3 |
| SR-Q3 | "Conflicting D-gate lock status" for B | Vague; the gate is consistent (B evidence exists, review not recorded). Not retained | P3 |

---

## 6. Claims requiring direct evidence verification

These are claims that should be checked by the owner against the artifacts before any decision is signed. Status reflects the orchestrator's check.

| # | Claim (source) | Direct verification | Status |
|---|---|---|---|
| 1 | "No separate interchange artifact set identified" (package) | `CAMPAIGN_CONFIG_V1.json:23-24,32-33`; `INTERCHANGE_MANIFEST.json:19-48` | **Contradicted** — artifacts exist |
| 2 | "No model identity/training config record exists" (package) | `model_benchmark_config.json:12-25`; `CAMPAIGN_CONFIG_V1.json:55-85` | **Contradicted** — partial config exists |
| 3 | "68/70 pass each" (package) | `WORKSTREAM_B_SUMMARY.json:22-42` | **Imprecise** — NRTF 68 pass / 1 failed / 1 N/A |
| 4 | "N=3 is the smallest defensible design" (package) | `STATISTICAL_ANALYSIS_PLAN_V2.json:6-11,42-74`; `SEED_REGISTRY_V1.json` | **Unsupported** — no power analysis; N=5 preregistered |
| 5 | "Wheels-only removes D-REQ-008/009 blockers" (package) | `CAMPAIGN_CONFIG_V1.json:23-24,32-33`; `INTERCHANGE_AUTHORITY_DECISION.md:21` | **Design change** — needs explicit supersession |
| 6 | "RTX 3050 6GB / 6144 MiB" (package) | `GPU_TELEMETRY_RESULTS.json:9` (6,144 MiB) vs `RUNTIME_FREEZE_RECORD.json:46` (4.29 GB decimal) | **Supported by telemetry**, not by freeze record |
| 7 | "torch 2.13.0+cu130 ⇒ CUDA available" (package) | `RUNTIME_FREEZE_RECORD.json:291` (no CUDA toolkit capture) | **Not established** |
| 8 | "Same model/config except tokenizer" (package) | `INTERCHANGE_MANIFEST.json:24,40` (vocab 37 both) but token streams 2.92× differ | **Not established in strong sense** |
| 9 | "C is irrelevant to D" (package) | `RISK_AND_BLOCKER_REGISTER.md:33-36` (P10-R-004/006/007 OPEN) | **Too broad** — limits remain relevant |
| 10 | "All D-relevant blockers dispositioned" (package) | `RISK_AND_BLOCKER_REGISTER.md:10-24` | **Not established** — 6 of >10 dispositions only |
| 11 | Qwen "Line 44" (no file named) | Resolves to `RISK_AND_BLOCKER_REGISTER.md:44` ("No training validation execution while CAM-* blockers and D prerequisites unresolved") | **Valid but unattributed** |
| 12 | Qwen "Line 12/20/21/23/24" (no file named) | Resolve to `RISK_AND_BLOCKER_REGISTER.md:12,20,21,23,24` | **Valid but unattributed** |

---

## 7. Unsupported, imprecise, misattributed, or limited claims

No fabricated repository path was found in either review. The following are retained as accuracy/quality notes.

### 7.1 Cloud review errata (minor; do not change findings)
- **E1 — field count.** Cloud says `CAMPAIGN_CONFIG_AMENDMENT_V1.json` has "13 configuration fields, 8 PRA + 5 RAE." Actual: **14 fields** = 8 `PROPOSED_REQUIRES_APPROVAL` + 5 `REQUIRES_ADDITIONAL_EVIDENCE` + **1 `UNRESOLVED_BLOCKING`** (`primary_endpoint_estimand`). Substantive point stands.
- **E2 — blocker status grouping.** Cloud groups `IR-C2-015`, `IR-C3-004`, `IR-C3-005`, `IR-C3-008` under "`BLOCKING`." Actual: the first three are `PARTIALLY_REMEDIATED`; only `IR-C3-008` is `BLOCKING` (`RISK_AND_BLOCKER_REGISTER.md:15-18`). Substantive point stands.

### 7.2 Qwen review limitations (preserved; not re-run)
- **Q1 — no repository paths.** Qwen cites "Line 12/20/21/23/24/44" without naming a file. They resolve to `RISK_AND_BLOCKER_REGISTER.md`, but the citation is not self-locating and could be misread as the gate lock (which has only 35 lines, so "Line 44" cannot be the gate lock).
- **Q2 — conceptual conflation.** Qwen row D-REQ-008 maps "wheels" to `CAM-HW` (hardware), which is a category confusion; wheels are tokenizer artifacts, not hardware.
- **Q3 — output corruption/truncation.** `LOCAL_QWEN_REVIEW.md` lines 35-401 are Ollama console spinner/error noise; the "Contradiction Flags" section ends mid-sentence at line 33. This is a capture limitation of a genuine run, not a fabricated review. It does not invalidate the 9-requirement table.
- **Q4 — thin classification.** Qwen's table lacks a separate "unsupported assumptions" column and does not cite exact line references, so its findings are less auditable than the cloud review's.
- **Q5 — "conflicting D-gate lock status" (D-REQ-002)** is not substantiated; the gate lock and entry matrix are mutually consistent.

### 7.3 Claims neither reviewer made that remain owner questions
- Whether Goose can execute a Transformer at all beyond the bounded feasibility report.
- Whether BPB/BPC is mathematically valid for these two tokenizers on the chosen corpus.
- Whether the owner intends D to be comparable to historical Stage D runs (this determines the interchange choice).

---

## 8. Owner-approval recommendations (union; none approved here)

The two reviews jointly imply the following owner actions. **This comparison approves none of them.** Each maps to the existing register.

| # | Recommendation | Register |
|---|---|---|
| 1 | Correct the B review record to state NRTF 68 pass / 1 failed / 1 N/A, and attach an adapter contract | `ODR-D-001` |
| 2 | Record a narrow C disposition (waiver or reviewed-accepted) that preserves P10-R-004/006/007 limits | `ODR-D-002` |
| 3 | Reject Option A as written; adopt a source-normalized endpoint (BPB/BPC) or explicitly forgo cross-tokenizer loss claims | `ODR-D-003` |
| 4 | Use the existing Phase 9 config as the amendment base; fix artifact/hash, init, schedule, eval, checkpoint, stop, and engine feasibility | `ODR-D-004`, `ODR-D-009` |
| 5 | Reconcile training budget to matched source bytes/chars (not fixed token steps) | `ODR-D-004` |
| 6 | Use N=5 [42–46] or formally amend N=3 as a pilot with no effect claim | `ODR-D-005` |
| 7 | Rewrite the determinism policy for the Goose engine; accept/document runtime gaps | `ODR-D-006` |
| 8 | Decide interchange: authorize the recorded artifacts, or formally supersede them with wheels-only and disclose lost comparability | `ODR-D-007` |
| 9 | Record explicit semantic-equivalence disposition naming artifacts/hashes, or scope out with consequences | `ODR-D-008` |
| 10 | Complete D-REQ-004: disposition every campaign/config blocker and every amendment field | `ODR-D-001..009` |
| 11 | Keep `ODR-D-010 = NOT_GRANTED` until 1–10 are recorded and separately approved | `ODR-D-010` |

---

## 9. Conclusion

- **Both independent reviews genuinely executed** (local Qwen; cloud `opencode/deepseek-v4.1-flash-free`).
- **Both outputs are preserved and verified.** The cloud review's citations were cross-checked against the repository; two minor errata were found and recorded. The Qwen review is a genuine preserved run with a corrupted tail; its 9-requirement table is intact and it is not re-run.
- **The comparison is complete** across agreements, disagreements, single-reviewer findings, claims needing direct verification, owner-approval recommendations, and unsupported/imprecise claims. No question was decided by majority vote.
- **The two reviewers converge** on the governance bottom line: the gate stays closed, no owner decision is granted, `ODR-D-010` stays `NOT_GRANTED`, and D is not authorized.
- **They diverge on remedy**, chiefly whether a C waiver is acceptable (Qwen: deny; cloud: narrow waiver permitted) and on the technical severity of the endpoint (Qwen: provisional; cloud: P0-invalid). The repository supports the cloud's technical objections on endpoint comparability, N=5 preregistration, the existence of the Phase 9 config/interchange artifacts, and the Goose-engine determinism mismatch.
- **This is a review result, not an approval.** All owner decisions remain pending; Workstream D execution remains unauthorized.

**Comparison verdict:** `INDEPENDENT_REVIEW_COMPLETE`
**Owner decision effect:** none
**Workstream D execution authorization:** none (`ODR-D-010 = NOT_GRANTED`)
