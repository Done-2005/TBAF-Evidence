# Cloud Review — Workstream D Entry Decision Package

**Reviewer identity:** `opencode/deepseek-v4.1-flash-free` (provider: OpenCode API)
**Model display name (local catalog):** DeepSeek V4.1 Flash (Free)
**Review type:** Independent, read-only, evidence-grounded
**Date:** 2026-12-12
**Execution path:** background subagent session `ses_d97d70326ffevWevE64j7Rex0i`, launched with model `opencode/deepseek-v4.1-flash-free`
**Capture order:** cloud output was captured in-session **before** `LOCAL_QWEN_REVIEW.md` was read, so Qwen conclusions could not contaminate it.
**Status:** EXECUTED_AND_VERIFIED (with the disclosed limitations below)

---

## 1. Identity, cost, and external-processing disclosure

| Item | Record |
|---|---|
| Provider | OpenCode API (`opencode`) |
| Exact model ID used at invocation | `opencode/deepseek-v4.1-flash-free` |
| Cost per local model catalog at invocation | input `$0`, output `$0`, cache read/write `$0` (free tier) |
| Paid fallback used | **No** |
| Automatic provider switching | **No** |
| Reviewer session | `ses_d97d70326ffevWevE64j7Rex0i` (background subagent, independent context) |
| Independence from local Qwen | Different model, different provider, fresh session; prohibited from reading the Qwen review |

**Data transmitted to the external model (minimum necessary).** Only the Workstream D decision-package files and the named controlling Phase 9/10 evidence files were referenced/read for the review:

- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_entry_decision_package/` (all 8 substantive files)
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_a/WORKSTREAM_A_SUMMARY.json`
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_b/WORKSTREAM_B_SUMMARY.json`
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c/WORKSTREAM_C_SUMMARY.json`
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_exit_assessment_2026-12-11/WORKSTREAM_C_EXIT_ASSESSMENT.md`
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_entry_assessment/D_GATE_REQUIREMENT_MATRIX.json`
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/planning/` (gate lock, risk register, protocol, authorization boundaries, execution plan, dependency map)
- Phase 9 controlling artifacts named in the review (campaign config, model config, seed registry, statistical plan, interchange manifest, Goose capability report)
- Phase 10 runtime/telemetry records named in the review

**Explicitly excluded from transmission / forbidden to the reviewer:** `workstream_d_independent_review/` (including `LOCAL_QWEN_REVIEW.md`), `reviews/COMPARATIVE_REVIEW_REPORT.md`, all other model-review transcripts, and any unrelated personal/project files.

**Terms / privacy retrieval limitation (recorded honestly).**
- `https://opencode.ai/terms` → HTTP 404.
- `https://opencode.ai/privacy` → HTTP 404.
- Web search for provider terms → HTTP 402 in this environment.
- Therefore the free-tier data-processing/privacy text could not be independently confirmed in-environment. Cost was taken from the local model catalog (all zero). The owner authorized transmission. This limitation is a condition on how much weight the review metadata can bear; it is not a finding about the review content.

**Independence statement (from the reviewer, preserved):** the reviewer did not open, read, grep, or inspect anything under `workstream_d_independent_review/`, did not read `COMPARATIVE_REVIEW_REPORT.md` or any other transcript, and did not see another reviewer's conclusions before forming its findings.

---

## 2. Orchestrator verification of the cloud output

Before accepting the review, the orchestrator cross-checked its factual claims against the repository.

**Repository paths cited by the reviewer — all exist (10/10 spot-checked).** No fabricated file path was found.

**Line/field citations — checked against source. Substantively accurate, with two minor errata:**

1. **Erratum E1 (minor, count only).** The review states `CAMPAIGN_CONFIG_AMENDMENT_V1.json:15-99` contains "13 configuration fields, 8 `PROPOSED_REQUIRES_APPROVAL` and 5 `REQUIRES_ADDITIONAL_EVIDENCE`." Actual file: **14 fields** = 8 `PROPOSED_REQUIRES_APPROVAL` + 5 `REQUIRES_ADDITIONAL_EVIDENCE` + **1 `UNRESOLVED_BLOCKING`** (`primary_endpoint_estimand`). The review's substantive point (the package dispositions none of the field-level decisions) stands; the count is slightly off and omits the one blocking field.
2. **Erratum E2 (minor, status grouping).** `Findings F3` lists `IR-C2-015`, `IR-C3-004`, `IR-C3-005`, `IR-C3-008` and appends "(`BLOCKING`)". Per `planning/RISK_AND_BLOCKER_REGISTER.md:15-18`, `IR-C2-015`, `IR-C3-004`, and `IR-C3-005` are **`PARTIALLY_REMEDIATED`**, not `BLOCKING`; only `IR-C3-008` is `BLOCKING`. The review's point (these blockers are not dispositioned by the package) stands.

**Verified as correct (representative, not exhaustive):**

- `WORKSTREAM_B_SUMMARY.json:4` = `WORKSTREAM_B_VERIFIED`; RTF `:22-25` 70/68/0/2; NRTF `:35-38` 70/68/**1**/1; regressions `:26`/`:39` 58/58; `:45-66` findings; `:67-70` zero unresolved failures/timeouts/memory breaches. The package's "68/70 pass each" (`D_REQUIREMENT_DECISIONS.json:18`) is indeed imprecise for NRTF.
- `model_benchmark_config.json:4-11` = 5 runs, seeds 42–46; `:12-25` = 300 steps, batch 1 seq/step, `sgd_momentum`, lr 0.03, d_model 16, seq 48, f64; `:26-29` = token-level metrics not cross-tokenizer comparable.
- `SEED_REGISTRY_V1.json:7-33` = 5 seeds 42–46; `:34-95` = 10 runs (NRTF/RTF × 5).
- `STATISTICAL_ANALYSIS_PLAN_V2.json:6-11` = unresolved blocking endpoint with a 5-seed candidate; `:42-58` = aggregation/CI/paired/missing/outlier/multiplicity/significance/rerun rules.
- `INTERCHANGE_MANIFEST.json:31` = 3,301 NRTF tokens; `:43` = 9,646 RTF tokens; `:24,40` vocab size 37.
- `CAMPAIGN_CONFIG_V1.json:23-24,32-33` = exact `nrtf_encoded.json`/`rtf_encoded.json` paths + SHA-256; `:92-96` matched-source budget PRIMARY; `:99-102` `goose_owns_training_ops: true`; `:106-110` raw token cross-tokenizer `NOT_COMPARABLE`.
- `GOOSE_CAPABILITY_AND_TRAINING_FEASIBILITY_REPORT.md:100,119-134,136-142` = linear-regression learning proof only; Transformer path `PARTIALLY VERIFIED / REQUIRES FURTHER PROOF`; no C compiler; JIT threads blocked; no GPU/CUDA/BLAS evidence.
- `RUNTIME_FREEZE_RECORD.json:3` = `CAPTURED_PENDING_REVIEW`; `:46` WMI `AdapterRAM` 4,293,918,720 B; `:61` system Python path; `:287-296` missing lockfile/image/wheel hashes/CUDA toolkit/thermal/freeze approval.
- `GPU_TELEMETRY_RESULTS.json:9` = `RTX 3050 6GB Laptop GPU ... 6144` MiB.
- `RISK_AND_BLOCKER_REGISTER.md:12` IR-C2-011 `NOT_VERIFIED`; `:20` CAM-ENDPOINT `UNRESOLVED_BLOCKING`; `:21` CAM-RTF-AUTH `PROPOSED_REQUIRES_APPROVAL`; `:22` CAM-GOOSE-IDENT `REQUIRES_ADDITIONAL_EVIDENCE`; `:23` CAM-HW; `:24` CAM-DET; `:33-36` P10-R-004/006/007 (and P10-R-005) `OPEN`.
- `D_GATE_REQUIREMENT_MATRIX.json:39-42` B `EVIDENCE_EXISTS_REVIEW_NOT_RECORDED` + blocks D; `:57` C `EVIDENCE_EXISTS_EXPLICIT_D_WAIVER_OR_REVIEW_NOT_RECORDED`.
- `REAL_MODEL_VALIDATION_GATE_LOCK.json:10-14` N/seeds/model/config unresolved, endpoint `UNRESOLVED_BLOCKING`; `:20-26` hard gates.
- `OWNER_DECISION_REGISTER.md:10-19` ODR-D-001..010; `:19` ODR-D-010 `NOT_GRANTED`.
- `D_ENTRY_DECISION_BRIEF.md:4,12,39`; `PHASE10_EXECUTION_PLAN.md:41-42`; `EXECUTION_AUTHORIZATION_BOUNDARIES.md:17,19,45-46`; `REAL_MODEL_VALIDATION_PROTOCOL.md:26,32,35,70-71`.

**Package integrity:** the decision-package `MANIFEST.sha256` verifies 9/9 entries with no mismatch. The cloud reviewer's claim that the package is internally hash-consistent is correct.

**Net verification result:** the cloud review is substantive, independently reasoned, and citation-grounded. The two errata are minor and do not change any finding. The review is accepted as a genuine second independent review.

---

## 3. Reviewer output (verbatim capture)

> The text below is the reviewer's final message, preserved as captured. Minor markdown formatting is untouched. The orchestrator's errata are recorded in §2 and are not edited into this verbatim section.

**Reviewer identity:** `opencode/deepseek-v4.1-flash-free` (provider: OpenCode API)
**Review type:** Read-only, independent, evidence-grounded
**Date:** 2026-12-12
**Workspace:** `C:\Users\Done m s\RTF-V5`

**Independence statement.** I did not open, read, grep, or inspect anything under `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_independent_review/`, including `LOCAL_QWEN_REVIEW.md`. I did not read `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/reviews/COMPARATIVE_REVIEW_REPORT.md` or any other model-review transcript. I did not see another reviewer's conclusions before forming or writing the findings below. The package's own `INDEPENDENT_REVIEW_COMPARISON.md` was read only as package context, as instructed.

**Overall verdict:** `CLOUD_REVIEW_COMPLETE_WITH_CONDITIONS`

**Definition of verdict.** `CLOUD_REVIEW_COMPLETE_WITH_CONDITIONS` means all nine assigned requirements were assessed against original package text and controlling repository evidence, with citations; the package is internally intact; but its recommended minimum decisions are **not fit to be converted into owner approvals as written**. Material corrections are required before any owner decision record is signed. This is not a partial review and not a finding of bad faith: the package is honest about being non-authorizing and about missing owner inputs, but several technical recommendations contradict controlling evidence.

**No approval is granted by this review.** No owner decision is approved. `ODR-D-010` remains `NOT_GRANTED` as recorded in `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_entry_decision_package/OWNER_DECISION_REGISTER.md:19`. Workstream D is **not authorized**.

---

## 1. Summary table

Status definitions used here:
- `VERIFIED` — the requirement is satisfied by existing, citable evidence.
- `PARTIAL` — relevant evidence exists, but the requirement itself (review, approval, binding, or fixed value) is not satisfied.
- `MISSING` — no satisfying record exists.
- `NOT_ESTABLISHED` — evidence is contradictory or insufficient to determine status.

| Req | Requirement | Status | Primary reason | Owner action |
|---|---|---|---|---|
| D-REQ-002 | B evidence reviewed | `PARTIAL` | B evidence verified; no D-entry review record | Yes |
| D-REQ-003 | C evidence reviewed or waived | `PARTIAL` | C evidence and exit assessment exist; no D waiver/review record | Yes |
| D-REQ-005 | Endpoint/estimand fixed and approved | `MISSING` | No approved lock; proposed endpoint is technically invalid cross-tokenizer | Yes |
| D-REQ-006 | Model identity + full training config fixed | `MISSING` | Not fixed; partial Phase 9 config exists but is ignored; engine feasibility gap | Yes |
| D-REQ-007 | Hardware/runtime/determinism policy recorded | `PARTIAL` | Runtime captured, not approved; policy mismatched to actual training engine | Yes |
| D-REQ-008 | RTF interchange authority for exact artifact set | `PARTIAL` | Wheels verified; authority absent; exact interchange artifacts do exist | Yes |
| D-REQ-009 | Historical vs regenerated semantic equivalence resolved/scoped out | `MISSING` | IR-C2-011 not verified; no scope-out record; scope-out has design consequences | Yes |
| D-REQ-010 | Fixed N and seeds | `PARTIAL` | Existing registry N=5 [42–46]; package proposes N=3 unreconciled | Yes |
| D-REQ-011 | Separate human D execution authorization | `MISSING` | Not granted, correctly; must remain separate | Yes |

**Package integrity note.** I computed SHA-256 for the nine package files and all match `MANIFEST.sha256:1-9` exactly. The package's internal hash manifest is sound. That is a positive finding and is the only integrity claim I independently re-verified at the package level.

---

## 2. Per-requirement assessment

### D-REQ-002 — Workstream B evidence has been reviewed

**1. VERIFIED EVIDENCE**
- B verdict and scope: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_b/WORKSTREAM_B_SUMMARY.json:4` (`"verdict": "WORKSTREAM_B_VERIFIED"`), `:5-8`.
- RTF: `packages.rtf.functional` = 70 executed, 68 passed, 0 failed, 2 not applicable (`WORKSTREAM_B_SUMMARY.json:22-25`); regression 58/58 (`:26`).
- NRTF: `packages.nrtf.functional` = 70 executed, 68 passed, **1 failed**, 1 not applicable (`WORKSTREAM_B_SUMMARY.json:35-38`); regression 58/58 (`:39`).
- Findings F-01 (RTF fit probe `PROBE_MISUSE`) and F-02 (NRTF B08 `CONTRACT_LIMITED_LOSSY_OOV_ROUNDTRIP`), both `is_tokenizer_defect: false` and `silent_corruption: false` (`WORKSTREAM_B_SUMMARY.json:45-66`).
- `unresolved_failures: 0`, `timeouts: 0`, `memory_limit_breaches: 0` (`WORKSTREAM_B_SUMMARY.json:67-70`).
- The entry matrix correctly records `EVIDENCE_EXISTS_REVIEW_NOT_RECORDED` and that D is blocked (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_entry_assessment/D_GATE_REQUIREMENT_MATRIX.json:39-42`).

**2. MISSING EVIDENCE**
- No signed or recorded D-entry review/acceptance referencing B summary/report hashes. `D_GATE_REQUIREMENT_MATRIX.json:40` explicitly requires it.
- No D adapter acceptance test showing the RTF `fit_texts` path and the NRTF unknown/decode policy will be used correctly. B summary notes `fit()` expects structured tables and `fit_texts()` is the raw-text API (`WORKSTREAM_B_SUMMARY.json:54`), and that NRTF `decode(skip_special=True)` drops `<unk>` (`:64`); B execution report states RTF and NRTF are "not interchangeable" (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_b/WORKSTREAM_B_EXECUTION_REPORT.md:58`).
- No review of whether the one NRTF failed case is acceptable specifically for the D adapter, as opposed to acceptable for B closure.

**3. UNSUPPORTED ASSUMPTIONS**
- `D_REQUIREMENT_DECISIONS.json:37` says `"can_be_satisfied_with_existing_evidence": true`. Existing evidence cannot satisfy "has been reviewed"; review is a new governance act. The entry matrix says it blocks D (`D_GATE_REQUIREMENT_MATRIX.json:42`).
- The package summary "68/70 pass each" (`D_REQUIREMENT_DECISIONS.json:18`) is imprecise: NRTF has 68 passes, 1 failed, and 1 not applicable. `unresolved_failures: 0` is a classification result, not zero failed cases.
- The recommendation to ACCEPT assumes the B non-pass observations are benign for D. That is plausible but not established for the D adapter, which must map tokens and labels into a model.

**4. TECHNICAL RECOMMENDATION**
Record acceptance with the corrected per-package counts, and attach an explicit adapter contract: RTF uses `fit_texts`/`encode_text`/`decode`; NRTF must declare `unknown_policy` and decode behavior; the D run manifest must record tokenizer revision and adapter version. Do not treat B functional pass as evidence of training comparability (which the package itself correctly notes at `D_REQUIREMENT_DECISIONS.json:41`).

**5. OWNER DECISION REQUIRED**
Yes — `ODR-D-001` (`OWNER_DECISION_REGISTER.md:10`). No approval is granted here.

**6. EXECUTION AUTHORIZATION REQUIRED**
No execution is needed to record the review. Any adapter smoke test is execution-adjacent and should be named in the separate D authorization or a separately authorized preflight.

---

### D-REQ-003 — Workstream C evidence has been reviewed or explicitly waived

**1. VERIFIED EVIDENCE**
- C verdict: `WORKSTREAM_C_INCONCLUSIVE`, `winner_declared: false`, 108 inconclusive cell metrics, 0 invalid commands (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c/WORKSTREAM_C_SUMMARY.json:5-10,15`).
- NL claim not supported; CPU and memory tokenizer-isolated measurement `NOT_AVAILABLE` (`WORKSTREAM_C_SUMMARY.json:20-29`).
- Exit assessment complete; boundaries preserved, including `PILOT_AUTHORIZATION=NOT_GRANTED`, `RUN_002_AUTHORIZATION=NONE`, D/E not started (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_exit_assessment_2026-12-11/WORKSTREAM_C_EXIT_ASSESSMENT.md:3,13`).
- The gate permits "reviewed or explicit waiver recorded" (`REAL_MODEL_VALIDATION_GATE_LOCK.json:20`; `D_GATE_REQUIREMENT_MATRIX.json:46-60`).

**2. MISSING EVIDENCE**
- No explicit D-scope review acceptance or waiver record. The entry matrix correctly says `EVIDENCE_EXISTS_EXPLICIT_D_WAIVER_OR_REVIEW_NOT_RECORDED` (`D_GATE_REQUIREMENT_MATRIX.json:57`).
- No statement of what D may and may not inherit from C.

**3. UNSUPPORTED ASSUMPTIONS**
- The waiver rationale "C is descriptive/inconclusive; D has its own endpoint" (`D_REQUIREMENT_DECISIONS.json:57`) is too broad. C's open risks P10-R-004 (process-wide RSS mistaken for tokenizer-isolated memory), P10-R-006 (cold/warm variance), and P10-R-007 (synthetic scaling mistaken for NL performance) remain OPEN (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/planning/RISK_AND_BLOCKER_REGISTER.md:33-36`). They do not block D entry, but they do constrain any D performance claim and any use of C as a prior.
- `"can_be_satisfied_with_existing_evidence": true` (`D_REQUIREMENT_DECISIONS.json:56`) again confuses "decision can be informed by existing evidence" with "requirement is satisfied."

**4. TECHNICAL RECOMMENDATION**
Record a narrow waiver: C establishes no performance winner and no tokenizer-isolated resource result; D may not cite C as prior evidence of superiority; C calibration/RUN_002/pilot blockers are not imported; D must independently establish its own comparability. That is defensible and within the gate.

**5. OWNER DECISION REQUIRED**
Yes — `ODR-D-002` (`OWNER_DECISION_REGISTER.md:11`).

**6. EXECUTION AUTHORIZATION REQUIRED**
None for the waiver. Do not import C execution authorizations.

---

### D-REQ-005 — Primary endpoint and estimand fixed and approved

**1. VERIFIED EVIDENCE**
- No endpoint/estimand lock exists; the gate marks `primary_endpoint_estimand` `UNRESOLVED_BLOCKING` (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/planning/pre_execution_locks/REAL_MODEL_VALIDATION_GATE_LOCK.json:14`); risk register `CAM-ENDPOINT` is `UNRESOLVED_BLOCKING` (`RISK_AND_BLOCKER_REGISTER.md:20`).
- A candidate already exists but is unresolved: "final test loss on frozen test split per run," estimand "mean difference (NRTF-RTF) in final test loss across 5 independent seeds" (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/cycle4/campaign_design/STATISTICAL_ANALYSIS_PLAN_V2.json:6-11`).
- Controlling comparability policy: raw token-level accuracy cross-tokenizer is `NOT_COMPARABLE`; normalized BPB/BPC only if mathematically valid (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/cycle3/campaign_design/CAMPAIGN_CONFIG_V1.json:106-110`); token-level metrics "reported separately, not cross-tokenizer comparable" (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/configs/model_benchmark_config.json:26-29`).
- The same corpus produces materially different token counts: NRTF 3,301 tokens versus RTF 9,646 tokens (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d/interchange/INTERCHANGE_MANIFEST.json:31,43`) — a 2.92× difference.
- The Phase 10 plan itself names `STATISTICAL_ANALYSIS_PLAN_V2.json` as an input ("Not final") (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/planning/PHASE10_EXECUTION_PLAN.md:42`).

**2. MISSING EVIDENCE**
- No approved endpoint record defining: metric unit (per token vs per source byte), denominator, treatment of special tokens, eval split hash, aggregation rule, practical-significance threshold, invalid-run handling, and interpretation boundary.
- No power/precision analysis for the chosen N.
- No reconciliation with the existing candidate endpoint and its caveats.

**3. UNSUPPORTED ASSUMPTIONS**
- The proposal makes token-level cross-entropy loss the primary endpoint and `perplexity = exp(loss)` its derived form (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_entry_decision_package/ENDPOINT_AND_ESTIMAND_PROPOSAL.md:11-13`). Cross-tokenizer per-token loss/perplexity is not comparable when token granularity differs; the 9,646 vs 3,301 token counts demonstrate the problem directly. This is the package's most serious technical error.
- The estimand claims "identical model/config/data/runtime/seed policy except tokenizer pipeline" (`ENDPOINT_AND_ESTIMAND_PROPOSAL.md:13`). Different tokenizers imply different token streams, different sequence lengths, different label distributions, and possibly different embedding-row semantics. "Identical" is not achievable in the strong sense used.
- "Final/best-by-rule eval loss" (`ENDPOINT_AND_ESTIMAND_PROPOSAL.md:12`) leaves "best-by-rule" undefined. An undefined selection rule is not a fixed endpoint.
- "Paired within-seed" is treated as settled, but `STATISTICAL_ANALYSIS_PLAN_V2.json:47` marks paired-vs-unpaired as `PROPOSED_REQUIRES_APPROVAL` and warns that seed pairing across different tokenizations may not remove major variance sources.

**4. TECHNICAL RECOMMENDATION**
Do not approve Option A as written. Use a source-normalized primary endpoint — bits per byte (BPB) or bits per character on the same fixed, hash-manifested source split — with per-token CE/perplexity reported as within-tokenizer secondary metrics. Predefine the denominator using original source bytes/characters, not decoded token counts. Report per-seed raw values and descriptive summaries only; at N=3 or N=5, no confirmatory superiority claim. If BPB is not mathematically supportable for these tokenizers, D cannot make a cross-tokenizer loss comparison and must either choose a task endpoint or remain a pipeline-feasibility study.

**5. OWNER DECISION REQUIRED**
Yes — `ODR-D-003` (`OWNER_DECISION_REGISTER.md:12`).

**6. EXECUTION AUTHORIZATION REQUIRED**
No execution until the endpoint is approved. Any endpoint pilot that computes loss is execution and requires separate authorization.

---

### D-REQ-006 — Model identity and complete training configuration fixed

**1. VERIFIED EVIDENCE**
- Gate marks `model_identity` and `training_configuration` UNRESOLVED for the separate D authorization (`REAL_MODEL_VALIDATION_GATE_LOCK.json:12-13`).
- A partial Phase 9 model/training config exists: `steps: 300`, `batch: "1 sequence/step deterministic cycling"`, `optimizer: sgd_momentum`, `lr: 0.03`, `momentum: 0.9`, `grad_clip: 1.0`, `d_model: 16`, `n_heads: 2`, `d_ff: 32`, `seq: 48`, `block: 1`, `dtype: f64` (`model_benchmark_config.json:12-25`), plus pipelines for both wheels (`:32-42`).
- `CAMPAIGN_CONFIG_V1.json:55-85` records model family and dimensions but leaves initialization, LR schedule, checkpoint frequency, and evaluation procedure `UNRESOLVED` (`:72-77`).
- Phase 9 explicitly records that no Goose executable path/version/SHA-256 was found in workspace evidence (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/cycle4/campaign_design/CAMPAIGN_CONFIG_AMENDMENT_V1.json:17-20`).
- Goose engine capability is bounded: custom C build is BLOCKED (no C compiler), threads are blocked in JIT, the learning proof is linear regression only, and the decoder-only Transformer path is only "PARTIALLY VERIFIED / REQUIRES FURTHER PROOF" (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/continuation/reports/GOOSE_CAPABILITY_AND_TRAINING_FEASIBILITY_REPORT.md:73-86,100,119-134,136-142`).

**2. MISSING EVIDENCE**
- Exact model artifact identity and SHA-256.
- Initialization scheme and seed derivation.
- LR schedule, eval cadence, checkpoint policy, stop criteria, max wall time.
- Evidence that the selected engine can execute the selected model architecture and tokenizer boundary.
- Separate authorization for any model compilation/build step.

**3. UNSUPPORTED ASSUMPTIONS**
- `D_REQUIREMENT_DECISIONS.json:146` says "No model identity or training config record exists." That is false at the workspace level: a partial training config exists and is named by the Phase 10 plan as an input (`PHASE10_EXECUTION_PLAN.md:41-42`). The accurate statement is "no approved/fixed D config exists; a partial Stage D config exists with unresolved fields."
- The template (`MODEL_AND_TRAINING_CONFIGURATION_PROPOSAL.md:17-38`) implies the owner can simply fill values. It omits the engine feasibility/build prerequisite. If the model must be compiled from a `.goose` spec, that is a build action currently outside the authorization boundary (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/planning/EXECUTION_AUTHORIZATION_BOUNDARIES.md:19`).
- `ODR-D-009` folds `CAM-GOOSE-IDENT` into "provide model identity (same as ODR-D-004)" (`OWNER_DECISION_REGISTER.md:18`). This may be directionally right because the model family is a Goose `.goose` executable (`CAMPAIGN_CONFIG_V1.json:59`), but the package does not demonstrate that the executable hash and the model artifact/hash are the same object. That equivalence needs an explicit definition.

**4. TECHNICAL RECOMMENDATION**
Treat the existing Phase 9 config as the starting point and amend it, rather than asserting no config exists. Add three prerequisites before D-REQ-006 can be marked fixed: (a) named model artifact and hash, (b) resolved init/schedule/eval/checkpoint/stop fields, (c) evidence that the Goose engine can execute the Tiny Transformer and tokenizer boundary, or a decision to use a simpler validated model. Any compile/build must be separately authorized.

**5. OWNER DECISION REQUIRED**
Yes — `ODR-D-004` and `ODR-D-009` (`OWNER_DECISION_REGISTER.md:13,18`).

**6. EXECUTION AUTHORIZATION REQUIRED**
Yes for any model build/compile or training. The current package grants none.

---

### D-REQ-007 — Hardware, runtime and determinism policy recorded

**1. VERIFIED EVIDENCE**
- Runtime capture exists: Windows 11 10.0.26300, MSI Thin 15 B13UDX, i5-13420H 8C/12T, 16,869,146,624 bytes RAM, RTX 3050 6GB Laptop GPU driver 32.0.16.2114, Intel UHD 32.0.101.6078, Python 3.12.10, 21 packages including torch 2.13.0+cu130 (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_runtime_corpus_evidence_closure/RUNTIME_FREEZE_RECORD.json:16-77,79-194`).
- The record explicitly is `CAPTURED_PENDING_REVIEW`, not frozen or approved (`RUNTIME_FREEZE_RECORD.json:3,297-303`), and lists missing lockfile, immutable image, wheel hashes, CUDA toolkit capture, microcode, thermal/AC state, and freeze approval (`:287-296`).
- The runtime/determinism proposal records single-machine scope, max 1 concurrent run, pre-run capture, and accepted gaps (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_d_entry_decision_package/RUNTIME_AND_DETERMINISM_DECISION.md:15-29`).

**2. MISSING EVIDENCE**
- No approved D runtime policy or freeze acceptance.
- No CUDA runtime/toolkit capture beyond the wheel tag; the record says `nvidia-smi` was not invoked (`RUNTIME_FREEZE_RECORD.json:270,291`).
- No thread-count, clock, thermal, or power-state controls; no `PYTHONHASHSEED`, no explicit cuDNN benchmark value, no CPU/GPU selection statement.
- No venv capture: the record points to the system Python executable (`RUNTIME_FREEZE_RECORD.json:61`), while the proposal says "venv" (`RUNTIME_AND_DETERMINISM_DECISION.md:17`).

**3. UNSUPPORTED ASSUMPTIONS**
- The determinism policy is written for PyTorch (`torch.use_deterministic_algorithms`, cuDNN settings: `RUNTIME_AND_DETERMINISM_DECISION.md:25-27`), but the controlling campaign design says `goose_owns_training_ops: true` and Python is "orchestration, provenance, telemetry capture, manifesting only" (`CAMPAIGN_CONFIG_V1.json:99-102`). If Goose owns training, torch determinism flags may not control the training computation. The policy must be rewritten for the actual engine.
- The Goose report says there is "No GPU/CUDA/BLAS evidence in Goose runtime" and threads are blocked (`GOOSE_CAPABILITY_AND_TRAINING_FEASIBILITY_REPORT.md:139-140`). A runtime policy that discusses CUDA determinism without addressing Goose's execution path is incomplete.
- "6GB" is supported by the one-shot `nvidia-smi` query result (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_live_backend_smoke/GPU_TELEMETRY_RESULTS.json:9`), but the cited runtime record itself reports WMI `AdapterRAM` ≈ 4.29 GB (`RUNTIME_FREEZE_RECORD.json:46`). The package should cite the telemetry source, not the freeze record, for 6144 MiB.
- `torch 2.13.0+cu130` is an installed wheel tag, not evidence of a captured CUDA 13.0 runtime.

**4. TECHNICAL RECOMMENDATION**
Rewrite the policy around the actual training engine. State CPU-only vs GPU, f64 behavior, Goose thread/worker settings, deterministic data ordering, seed derivation for initialization and shuffling, and exactly which nondeterministic operations are accepted. Keep the single-machine, descriptive-claim limitation. Do not claim environment reproducibility beyond "captured, not frozen." If GPU is used, capture `nvidia-smi` and `torch.version.cuda` at run start, and record that Goose has no demonstrated GPU path.

**5. OWNER DECISION REQUIRED**
Yes — `ODR-D-006` (`OWNER_DECISION_REGISTER.md:15`).

**6. EXECUTION AUTHORIZATION REQUIRED**
No execution until the policy is approved. Runtime capture may be repeated only as an authorized preflight.

---

### D-REQ-008 — RTF interchange authority covers the exact artifact set

**1. VERIFIED EVIDENCE**
- A-verified wheels and hashes: RTF `e1ffdb9...`, NRTF `ce475cd...` (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_a/WORKSTREAM_A_SUMMARY.json:6-23`; `INTERCHANGE_AUTHORITY_DECISION.md:8-10`).
- `CAM-RTF-AUTH` remains `PROPOSED_REQUIRES_APPROVAL` (`RISK_AND_BLOCKER_REGISTER.md:21`).
- Exact interchange artifacts **do exist and are named** in the controlling campaign design: NRTF `.../stage_d/interchange/nrtf_encoded.json` SHA-256 `c5b197e4...`, RTF `.../stage_d/interchange/rtf_encoded.json` SHA-256 `2a6d30a7...` (`CAMPAIGN_CONFIG_V1.json:23-24,32-33`), corroborated by `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d/interchange/INTERCHANGE_MANIFEST.json:19-48`.
- The D protocol describes the factor under test as "Tokenizer package/encoding pipeline only" (`REAL_MODEL_VALIDATION_PROTOCOL.md:32`).

**2. MISSING EVIDENCE**
- No authority/approval record for any exact artifact set.
- No decision record choosing between the recorded interchange artifacts and fresh encoding from wheels.
- No statement that choosing wheels-only formally supersedes the Phase 9 campaign's interchange inputs.

**3. UNSUPPORTED ASSUMPTIONS**
- `INTERCHANGE_AUTHORITY_DECISION.md:13` and `D_REQUIREMENT_DECISIONS.json:182` say no separate interchange artifact set was identified. That is false for the controlling Phase 9 campaign design: `CAMPAIGN_CONFIG_V1.json:23-24,32-33` names the exact paths and hashes. The package's qualifier "in phase10 D planning" is technically narrow but misleading in context, because Phase 10 names the Phase 9 campaign config as an input (`PHASE10_EXECUTION_PLAN.md:41-42`).
- The claim that wheels-only "eliminates need to resolve IR-C2-011" (`INTERCHANGE_AUTHORITY_DECISION.md:21`) is only true if D does not use the recorded interchange files. The existing campaign design says it does. Therefore wheels-only is a design change, not a passive scope clarification.
- The package treats `CAM-RTF-AUTH` as removable by scope-out. That is permissible only with an explicit design-change record; otherwise D-REQ-008 remains a real gate.

**4. TECHNICAL RECOMMENDATION**
Correct the factual statement. Present two concrete options: (A) use the recorded `rtf_encoded.json`/`nrtf_encoded.json` with explicit authority and IR-C2-011 handling; or (B) regenerate encodings from the verified wheels, with an explicit supersession of the Phase 9 interchange inputs and a statement that results are not comparable to historical Stage D runs. Do not describe B as "no interchange artifacts exist."

**5. OWNER DECISION REQUIRED**
Yes — `ODR-D-007` (`OWNER_DECISION_REGISTER.md:16`).

**6. EXECUTION AUTHORIZATION REQUIRED**
Any authority grant must be a separate explicit owner record. Using the artifacts is execution input and must be named in the D authorization.

---

### D-REQ-009 — Historical vs regenerated interchange semantic equivalence

**1. VERIFIED EVIDENCE**
- `IR-C2-011` is `NOT_VERIFIED` and blocks "Campaign/training" (`RISK_AND_BLOCKER_REGISTER.md:12`).
- The gate requires resolution or explicit scope-out (`REAL_MODEL_VALIDATION_GATE_LOCK.json:25`).
- No resolution or scope-out record exists (`D_GATE_REQUIREMENT_MATRIX.json:135-147`).
- The historical/regenerated distinction is real: the Phase 9 interchange manifest records one tokenization of the corpus, while a wheel-based re-encoding may differ.

**2. MISSING EVIDENCE**
- No verification record comparing historical and regenerated interchange artifacts.
- No explicit scope-out record with risk acceptance.
- No analysis of whether D's result would be comparable to prior Stage D evidence if encodings are regenerated.

**3. UNSUPPORTED ASSUMPTIONS**
- `D_REQUIREMENT_DECISIONS.json:200` says `"can_be_satisfied_with_existing_evidence": true`. This is internally inconsistent with the entry matrix's `MISSING` (`D_GATE_REQUIREMENT_MATRIX.json:144`) and with the absence of any scope-out record. A new decision record is required; existing evidence alone does not satisfy the requirement.
- The package assumes scope-out is costless (`SEMANTIC_EQUIVALENCE_DISPOSITION.md:14-17`). In fact, if D regenerates encodings from wheels, D loses comparability with the historical interchange used in prior Stage D work; if D uses the historical files, verification is required. Either way, a consequence must be recorded.

**4. TECHNICAL RECOMMENDATION**
Do not mark this satisfied. Require an explicit record that either (a) verifies equivalence for the exact artifacts, or (b) scopes out IR-C2-011 and states that D makes no historical-comparability claim and will use freshly generated encodings only. The record must name the artifacts and hashes.

**5. OWNER DECISION REQUIRED**
Yes — `ODR-D-008` (`OWNER_DECISION_REGISTER.md:17`).

**6. EXECUTION AUTHORIZATION REQUIRED**
Any verification work requires separate authorization; it is technical work, not a documentation edit.

---

### D-REQ-010 — Fixed experiment count and seeds

**1. VERIFIED EVIDENCE**
- Gate defers `sample_count_N` and `seed_list` to the separate D authorization (`REAL_MODEL_VALIDATION_GATE_LOCK.json:10-11`).
- An existing preregistered design fixes 5 seeds [42, 43, 44, 45, 46] and 10 runs (`NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/cycle3/campaign_design/SEED_REGISTRY_V1.json:7-33,34-95`).
- Model config also says 5 independent runs per tokenizer and seed set 42–46 (`model_benchmark_config.json:4-11`).
- The existing statistical plan's estimand is a mean difference across 5 seeds (`STATISTICAL_ANALYSIS_PLAN_V2.json:9`).
- The protocol allows "2 tokenizers x N seeds (N preregistered; 5-seed campaign remains separately blocked)" (`REAL_MODEL_VALIDATION_PROTOCOL.md:35`).

**2. MISSING EVIDENCE**
- No approved N/seed list in a D authorization record.
- No amendment record explaining why the preregistered N=5 is reduced to N=3.
- No power/precision rationale or variance estimate.

**3. UNSUPPORTED ASSUMPTIONS**
- "N=3 [42, 1337, 20261212]" is called "smallest defensible" (`D_REQUIREMENT_DECISIONS.json:218`). N=3 is an engineering shakeout size, not a defensible effect-estimation size. It cannot support a stable variance estimate or a meaningful interval.
- The seed set discards 43–46 from the preregistered registry and adds two new values, one of which (`20261212`) is the package date and has no preregistration rationale. This is a protocol deviation presented as a parameter choice.
- Reducing N after C returned inconclusive could be perceived as shrinking the design to fit the result. The package does not address that appearance.
- `"can_be_satisfied_with_existing_evidence": false` (`D_REQUIREMENT_DECISIONS.json:217`) is correct, but the package simultaneously ignores the existing N=5 registry, so the status should be `PARTIAL`, not a blank-slate `MISSING`.

**4. TECHNICAL RECOMMENDATION**
Use the preregistered N=5, seeds 42–46, unless the owner formally amends the design. If N=3 is chosen, label D as a pipeline/feasibility pilot with no tokenizer-effect claim, and record the amendment and its consequences. Fix N/seeds in the separate D authorization as the gate requires; do not treat the decision-package recommendation as the binding record.

**5. OWNER DECISION REQUIRED**
Yes — `ODR-D-005` (`OWNER_DECISION_REGISTER.md:14`).

**6. EXECUTION AUTHORIZATION REQUIRED**
Yes for any run. No runs are authorized now.

---

### D-REQ-011 — Separate human D execution authorization

**1. VERIFIED EVIDENCE**
- No D authorization exists; the gate/protocol require a separate explicit record naming config, endpoint, seeds, hardware, runtime, tokenizer artifacts, data manifests, stop criteria, and reviewer (`REAL_MODEL_VALIDATION_GATE_LOCK.json:26`; `REAL_MODEL_VALIDATION_PROTOCOL.md:70-71`).
- The authorization boundaries say D execution is **No** without separate training authorization (`EXECUTION_AUTHORIZATION_BOUNDARIES.md:17`), and default is not authorized (`:45-46`).
- `ODR-D-010` is correctly recorded as `NOT_GRANTED` (`OWNER_DECISION_REGISTER.md:19`).

**2. MISSING EVIDENCE**
- The authorization itself. This is correct and intentional.

**3. UNSUPPORTED ASSUMPTIONS**
- None material. The package correctly states it does not authorize execution (`D_ENTRY_DECISION_BRIEF.md:4,12,39`; `D_REQUIREMENT_DECISIONS.json:5-6`).
- One process risk: the package's sequence "approve 1–7, then issue authorization" (`D_ENTRY_DECISION_BRIEF.md:39`) could be read as making the authorization a formality. It is not; it must be a separate, explicit owner instrument.

**4. TECHNICAL RECOMMENDATION**
Keep `NOT_GRANTED`. Issue authorization only after D-REQ-002–010 are satisfied with corrected evidence and after the endpoint/config/N issues above are resolved.

**5. OWNER DECISION REQUIRED**
Yes — separate authorization; not this package.

**6. EXECUTION AUTHORIZATION REQUIRED**
Yes, and it is the only thing that can authorize execution. This review does not authorize it.

---

## 3. Findings

### F1 — P0 — The proposed primary endpoint is invalid for cross-tokenizer comparison
**Evidence:** `ENDPOINT_AND_ESTIMAND_PROPOSAL.md:11-14` makes token-level cross-entropy loss and `perplexity = exp(loss)` the primary endpoint and paired within-seed delta the estimand. Controlling evidence says the opposite: `CAMPAIGN_CONFIG_V1.json:107` marks raw token cross-tokenizer accuracy `NOT_COMPARABLE`; `model_benchmark_config.json:27` says token-level metrics are "reported separately, not cross-tokenizer comparable"; `INTERCHANGE_MANIFEST.json:31,43` shows 3,301 NRTF tokens vs 9,646 RTF tokens for the same corpus. Per-token loss differences are therefore dominated by token granularity, not model quality. **Impact:** If approved, D would produce an uninterpretable "winner" metric. **Fix:** BPB/BPC primary; per-token metrics secondary and within-tokenizer only.

### F2 — P0 — The proposed training budget does not hold source exposure constant
**Evidence:** `model_benchmark_config.json:13-14,22` fixes 300 steps, batch 1 sequence/step, sequence length 48. That is 14,400 token positions. With 3,301 NRTF tokens, that is ~4.36 corpus passes; with 9,646 RTF tokens, ~1.49 passes (`INTERCHANGE_MANIFEST.json:31,43`). `REAL_MODEL_VALIDATION_PROTOCOL.md:26` requires "same training budget (steps/epochs/tokens seen)," which is impossible to satisfy simultaneously across different tokenizers. `CAMPAIGN_CONFIG_V1.json:92-96` already resolves this by making matched source bytes/chars/documents the primary budget and matched token budget secondary. **Impact:** D would compare models trained on materially different amounts of text. **Fix:** define a source-byte/char budget and vary steps per tokenizer, or use fixed source windows; report both tokens and source units.

### F3 — P0 — D-REQ-004 blocker inventory is materially incomplete
**Evidence:** The package dispositions six blockers (`D_REQUIREMENT_DECISIONS.json:82-119`: IR-C2-011, CAM-ENDPOINT, CAM-RTF-AUTH, CAM-GOOSE-IDENT, CAM-HW, CAM-DET). The controlling risk register also lists `BDC-006` (`BLOCKING`, campaign/training claims), `IR-C2-013` and `IR-C2-014` (`BLOCKING`, campaign), `IR-C2-015`, `IR-C3-004`, `IR-C3-005`, `IR-C3-008` (`BLOCKING`), and `IR-C3-009` (`PROPOSED_REQUIRES_APPROVAL`) — `RISK_AND_BLOCKER_REGISTER.md:10-19`. The gate says "All campaign and configuration blockers dispositioned" (`REAL_MODEL_VALIDATION_GATE_LOCK.json:21`). The C exit assessment excludes calibration/QW/OD-05/RUN_002/pilot/publication from D (`WORKSTREAM_C_EXIT_ASSESSMENT.md:45`), but it does **not** exclude BDC-006/IR-C2-013/014/015/IR-C3-004/005/008/009. Separately, `CAMPAIGN_CONFIG_AMENDMENT_V1.json:15-99` has 13 configuration fields, 8 `PROPOSED_REQUIRES_APPROVAL` and 5 `REQUIRES_ADDITIONAL_EVIDENCE`; the package disposes none of those field-level decisions. **Impact:** D-REQ-004 cannot be satisfied by the package's record, and "all D-relevant blockers" is an unsupported scoping claim.

### F4 — P1 — The package falsely states that no model/training config exists
**Evidence:** `D_REQUIREMENT_DECISIONS.json:146` says "No model identity or training config record exists." But `model_benchmark_config.json:12-25` records steps, optimizer, LR, dimensions, precision, and seed set; `CAMPAIGN_CONFIG_V1.json:55-85` records model family and dimensions with unresolved subfields; `SEED_REGISTRY_V1.json:7-33` records five seeds. Phase 10 itself lists `CAMPAIGN_CONFIG_AMENDMENT_V1.json` and `STATISTICAL_ANALYSIS_PLAN_V2.json` as inputs (`PHASE10_EXECUTION_PLAN.md:41-42`). The accurate status is "partial, unresolved, not approved for D," not "none exists." **Impact:** The owner may be asked to invent a config when an amendable one exists; the decision record would misstate the evidence base.

### F5 — P1 — The package falsely states that no interchange artifact set exists
**Evidence:** `INTERCHANGE_AUTHORITY_DECISION.md:13` and `D_REQUIREMENT_DECISIONS.json:182` say no separate RTF interchange artifact set was identified. `CAMPAIGN_CONFIG_V1.json:23-24,32-33` names `nrtf_encoded.json` and `rtf_encoded.json` with exact SHA-256 values, and `INTERCHANGE_MANIFEST.json:19-48` records both pipelines. **Impact:** The recommended "wheels-only" scope is presented as a non-change when it is actually a design change. The owner cannot make an informed choice on a false premise.

### F6 — P1 — D-REQ-009 is internally contradictory and cannot be satisfied by "existing evidence"
**Evidence:** `D_REQUIREMENT_DECISIONS.json:200` sets `"can_be_satisfied_with_existing_evidence": true`, while `D_GATE_REQUIREMENT_MATRIX.json:144` correctly records `MISSING` and no scope-out record exists. `SEMANTIC_EQUIVALENCE_DISPOSITION.md:14-17` assumes scope-out is free; it is not, because the existing campaign design uses the historical interchange artifacts.

### F7 — P1 — The determinism policy does not match the actual training engine
**Evidence:** `RUNTIME_AND_DETERMINISM_DECISION.md:25-27` specifies PyTorch/cuDNN controls, but `CAMPAIGN_CONFIG_V1.json:99-102` says Goose owns training and Python is orchestration only. `GOOSE_CAPABILITY_AND_TRAINING_FEASIBILITY_REPORT.md:138-140` records no C compiler for `goose build`, no JIT threads, and no GPU/CUDA/BLAS evidence. **Impact:** The policy may control nothing that actually affects training. **Fix:** write Goose-level determinism controls and state the engine's execution limits.

### F8 — P1 — N=3 conflicts with the preregistered N=5 design
**Evidence:** `SEED_REGISTRY_V1.json:7-33,34-95` fixes 5 seeds and 10 runs; `model_benchmark_config.json:4-11` fixes 5 runs and seeds 42–46; `STATISTICAL_ANALYSIS_PLAN_V2.json:9` defines the estimand across 5 seeds. `D_REQUIREMENT_DECISIONS.json:218` proposes N=3 with two new seeds, without an amendment record or power rationale. **Impact:** A post hoc reduction from 5 to 3 weakens the design and looks like scope-shrinking after an inconclusive C. **Fix:** use N=5, or formally amend and relabel D as a pilot.

### F9 — P1 — Goose engine feasibility is omitted from D-REQ-006/007
**Evidence:** `GOOSE_CAPABILITY_AND_TRAINING_FEASIBILITY_REPORT.md:100,119-134,136-142` states the demonstrated learning proof is linear regression, not a Transformer; the Transformer path requires further proof; custom C build and threads are blocked; tokenizer integration needs an explicit boundary. The package's model/config template (`MODEL_AND_TRAINING_CONFIGURATION_PROPOSAL.md:17-38`) contains no engine-feasibility field. **Impact:** The owner could approve a "fixed" config that the execution engine cannot run.

### F10 — P2 — B evidence review is absent and the summary is imprecise
**Evidence:** `D_GATE_REQUIREMENT_MATRIX.json:39-42` requires a review record; none exists. `WORKSTREAM_B_SUMMARY.json:35-38` shows NRTF `failed: 1`, while `D_REQUIREMENT_DECISIONS.json:18` says "68/70 pass each." The NRTF failure is classified contract-limited (`:57-64`), but the package should state the actual count. **Impact:** Minor accuracy issue; the underlying B verdict is still supportable.

### F11 — P2 — C waiver rationale is broader than the evidence
**Evidence:** `D_REQUIREMENT_DECISIONS.json:57` treats C as merely descriptive and therefore irrelevant to D. But C's P10-R-004/006/007 risks remain OPEN (`RISK_AND_BLOCKER_REGISTER.md:33-36`), and C's tokenizer-isolated CPU/memory measurement is `NOT_AVAILABLE` (`WORKSTREAM_C_SUMMARY.json:22-30`). **Impact:** The waiver is permissible, but the rationale should explicitly preserve these limits and prohibit D from citing C as a performance prior.

### F12 — P2 — "Can be satisfied with existing evidence" is a category error for review/waiver requirements
**Evidence:** `D_REQUIREMENT_DECISIONS.json:37` (D-REQ-002), `:56` (D-REQ-003), `:200` (D-REQ-009). These requirements need a new owner record, not merely existing evidence. **Impact:** The JSON could mislead an automated gate reader into treating a governance act as already satisfied.

### F13 — P2 — The endpoint record would be incomplete relative to the existing statistical plan
**Evidence:** `STATISTICAL_ANALYSIS_PLAN_V2.json:42-58` requires per-seed tables, CI method, paired-vs-unpaired decision, missing/invalid-run handling, outliers, multiplicity, practical significance, and early-stopping policy. The package's endpoint proposal (`ENDPOINT_AND_ESTIMAND_PROPOSAL.md:9-15`) covers only metric, aggregation, and interpretation boundary. **Impact:** Even if Option A were technically corrected, the approved endpoint record would omit required analysis rules.

### F14 — P3 — Package hash manifest is intact
**Evidence:** Recomputed SHA-256 for all nine files matches `MANIFEST.sha256:1-9`. This is a positive control; the package has not been silently altered. It does not validate the content.

---

## 4. Claims requiring direct evidence verification

The following package claims should not be accepted without a direct, owner-visible check:

1. **"No separate RTF interchange artifact set identified."** Contradicted by `CAMPAIGN_CONFIG_V1.json:23-24,32-33` and `INTERCHANGE_MANIFEST.json:19-48`. Verify file existence and hashes before any owner decision.
2. **"No model identity or training config record exists."** Contradicted by `model_benchmark_config.json:12-25` and `CAMPAIGN_CONFIG_V1.json:55-85`. Verify which parts are approved, proposed, or unresolved.
3. **"68/70 pass each."** Verify against `WORKSTREAM_B_SUMMARY.json:22-42`; NRTF has one failed and one N/A.
4. **"N=3 is the smallest defensible design."** No power analysis or variance estimate is cited. Verify against `STATISTICAL_ANALYSIS_PLAN_V2.json:42-74`; the existing plan assumes N=5.
5. **"Wheels-only scope removes D-REQ-008/009 as blockers."** Verify that the owner intends to supersede the Phase 9 interchange inputs; otherwise this is a design change, not a scope-out.
6. **"RTX 3050 6GB / 6144 MiB."** Supported by `GPU_TELEMETRY_RESULTS.json:9`, not by the WMI `AdapterRAM` field in `RUNTIME_FREEZE_RECORD.json:46`. Cite the correct source.
7. **"torch 2.13.0+cu130" implies CUDA availability.** The wheel tag is captured; the CUDA toolkit/runtime is not (`RUNTIME_FREEZE_RECORD.json:291`). Verify `torch.version.cuda` at run time if GPU is claimed.
8. **"Same model/config except tokenizer."** Verify parameter counts, vocab sizes, embedding mapping, and sequence construction. Both packages report vocab size 37 (`INTERCHANGE_MANIFEST.json:24,40`), which helps, but token streams and fertility differ by 2.92×.
9. **"C is irrelevant to D because D has its own endpoint."** Verify that no C risk or limitation is inherited. C's P10-R-004/006/007 remain open.
10. **"All D-relevant blockers are dispositioned."** Verify against the full `RISK_AND_BLOCKER_REGISTER.md:10-24`, not only the six listed in the package.

---

## 5. Recommendations requiring owner approval

None of the following is approved by this review.

1. **Reject Option A endpoint as written.** Require a source-normalized primary endpoint (BPB/BPC) or an explicit decision that D will not make a cross-tokenizer loss claim. This is the single most important correction.
2. **Reconcile the training budget.** Adopt the existing matched-source-budget rule (`CAMPAIGN_CONFIG_V1.json:92-96`) and specify how steps/epochs vary per tokenizer. Do not claim "same steps" equals "same data exposure."
3. **Complete D-REQ-004.** Disposition every campaign/config blocker in `RISK_AND_BLOCKER_REGISTER.md:10-24` and every field in `CAMPAIGN_CONFIG_AMENDMENT_V1.json:15-99`, with an explicit "in scope / out of scope / accepted risk" rationale for each.
4. **Correct the interchange record.** Either use the recorded `rtf_encoded.json`/`nrtf_encoded.json` with authority and IR-C2-011 handling, or formally supersede them with fresh wheel-based encoding and disclose loss of historical comparability.
5. **Replace or relabel N=3.** Use N=5 seeds 42–46, or record a formal amendment making D a feasibility pilot with no effect claim. Do not present N=3 as "smallest defensible" for effect estimation.
6. **Correct D-REQ-006.** Build on the existing Phase 9 config; add model artifact/hash, init, schedule, eval, checkpoint, stop criteria, and engine-feasibility proof. Any Goose build/compile is a separate authorized action.
7. **Rewrite D-REQ-007.** Make the determinism policy engine-specific (Goose), state CPU/GPU and f64 behavior, capture CUDA/thread/thermal facts, and limit claims to single-machine descriptive evidence.
8. **Keep ODR-D-010 `NOT_GRANTED`.** Do not issue a D execution authorization until items 1–7 are recorded and the owner has separately approved each ODR-D-001..009.
9. **Record a corrected B review.** Include NRTF's one failed case and the adapter contract; do not accept B on a "68/70 each" summary alone.
10. **Record a narrow C waiver.** State what D does not inherit from C and which C limitations remain relevant to interpretation.

---

## 6. Scope and limitations of this review

- **Read-only.** I modified, created, or deleted no files. I ran no training, inference, benchmark, calibration, build, install, package rebuild, or git command. I used no network.
- **Independence preserved.** I did not inspect `workstream_d_independent_review/` or `reviews/COMPARATIVE_REVIEW_REPORT.md`. The conclusions above are mine.
- **Evidence inspected.** All nine package files; `D_GATE_REQUIREMENT_MATRIX.json`; A/B/C summaries; C exit assessment; gate lock; risk register; D protocol; authorization boundaries; Phase 10 execution plan; dependency map; plus the Phase 9 campaign config, model config, seed registry, statistical analysis plan, interchange manifest, Goose capability report, runtime freeze record, and updated blocker matrix where needed to test package claims.
- **Hash verification.** I recomputed SHA-256 for the nine package files and confirmed they match `MANIFEST.sha256`. I did not verify A/B/C artifact hashes against an external trust anchor; I relied on the repository's recorded verification.
- **Not assessed.** Owner intent, legal/license clearance, publication readiness, whether Goose can ever train a Transformer beyond the bounded report, and the merits of any alternative endpoint the owner may choose.
- **No execution-readiness claim.** Nothing in this review should be read as D being ready, approved, or authorized. It is an independent technical/governance assessment of the package's decision recommendations.
- **No owner decision approved.** `ODR-D-010` remains `NOT_GRANTED`. Workstream D remains not authorized.

**Final statement.** The package is well organized, honest about non-authorization, and internally hash-consistent. Its central weakness is that it treats several unresolved or contradictory technical questions as paperwork: cross-tokenizer loss comparability, source-matched training exposure, the existing Phase 9 config/seed/interchange record, and the Goose engine's unproven Transformer path. Those are not formalities. Until they are corrected, the package should not be converted into owner approvals, and Workstream D should not be authorized.

---

*End of captured reviewer output. Orchestrator verification and errata are in §1–§2 above. This review grants no owner decision and no Workstream D execution authorization; `ODR-D-010` remains `NOT_GRANTED`.*
