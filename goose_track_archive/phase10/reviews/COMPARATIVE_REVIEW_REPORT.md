# Comparative Review Report — Nemotron vs DeepSeek (Phase 10)

**Verdict:** `COMPARATIVE_REVIEW_PARTIAL`  
**Date (analysis):** 2026-12-11  
**Scope:** Document-analysis comparative assessment only. No new model invocation, no experiments/benchmarks/training/inference, no project phase/authorization changes.

## 1) Source material located

### DeepSeek (original workspace package)
Path: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/reviews/INDEPENDENT_MODEL_REVIEW_DEEPSEEK_V4_1_FLASH_FREE_2026-12-11/`
- `PROMPT_SENT_TO_DEEPSEEK.txt` — present
- `METADATA.json` — present
- `DEEPSEEK_INTERVIEW_TRANSCRIPT.md` — present
- `MANIFEST.sha256` — present
- Manifest verification (SHA-256, recomputed): **PASS** (3/3 entries match).

### Nemotron (original session record recovered; no standalone workspace package found)
Recovered package path (created for preservation/audit in this task): `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/reviews/INDEPENDENT_MODEL_REVIEW_NEMOTRON_3_5_LIGHTNING_FREE_2026-12-11/`
- `PROMPT_SENT_TO_NEMOTRON.txt` — recovered from local OpenCode DB session `ses_d9d2b3103ffe6G80qlt1MEbyxF` (user message)
- `METADATA.json` — created from session metadata (read-only DB recovery)
- `NEMOTRON_INTERVIEW_TRANSCRIPT.md` — recovered from session assistant text part
- `MANIFEST.sha256` — created for recovered files
- Manifest verification (SHA-256, recomputed): **PASS** for recovered files (3/3).

**Limitation:** No original Nemotron standalone transcript/prompt/metadata/manifest package was found in workspace evidence folders. The source was recovered read-only from local OpenCode DB; not reconstructed from summaries.

## 2) Integrity and provenance

| Field | Nemotron (Reviewer 1) | DeepSeek (Reviewer 2) |
|---|---|---|
| Exact model ID | `openrouter/nvidia/nemotron-3.5-lightning:free` (session metadata; self-reported as `nvidia/nemotron-3.5-lightning:free`) | `opencode/deepseek-v4.1-flash-free` (metadata/catalog invocation) |
| Provider | `openrouter` (self-reported + session metadata) | `opencode` / OpenCode API (metadata; no self-ID line in response) |
| Session ID | `ses_d9d2b3103ffe6G80qlt1MEbyxF` (parent `ses_e041f4aa2ffeX7nvE8Fnz8YZlH`) | `ses_d9d0d9bd7ffer44y9kWMHwSUsj` |
| Invocation status | COMPLETED (`idle_outcome=succeeded`, finish=`stop`) | COMPLETED (single invocation; no retries/fallback; no parallel model calls) |
| Questions answered | 12/12 (Q1–Q12 headings present) | 12/12 (Q1–Q12 headings present) |
| Evidence package | Inline CONTEXT PACKET inside prompt (recovered from DB). No standalone package found. | Workspace package with explicit evidence artifacts/hashes listed in prompt + saved files. |
| Original package modified? | No original workspace package existed; recovered copy created in separate review folder. | No, unchanged. |

## 3) Actual question/evidence differences (material)

**Nemotron questions (recovered prompt):** asked for overall assessment; Copy-3 coherence/strengths/weaknesses and needed evidence; tokenizer correctness & package/provenance risks; benchmarking/statistical methods including C-R3.9/run002_drift concepts as described; Workstream C calibration sufficiency/overlooked items; over-investment in docs/process; blockers critical vs administrative; engineering/research approach changes; **next three project milestones (realistic, evidence-gated)**; evidence of meaningful technical contribution; strongest arguments against continuing; recommend continue? plus required end sections (criticisms/recommendations/top 3 risks/opportunities/milestones/confidence).

**DeepSeek questions (package prompt):** similar coverage but different wording/focus; Q9 asked for **evidence that would most improve confidence** (not milestones). Required labels `[VE]/[DS]/[ME]/[AS]/[REC]` and evidence-limitations section.

**Evidence exposure difference (major):** Nemotron received an inline context packet (hashes/status facts) but no C-R3.9 lock rule extract. DeepSeek received lock compact extract including A7/CV-A/HOLM-C rules, decision/approval registers, and review/blocker docs. This explains much of the benchmark-method disagreement.

## 4) Comparative matrix (12 dimensions)

| # | Dimension | Classification | Summary |
|---:|---|---|---|
| 1 | Overall project assessment | **Agreement** | Both: blocked/unexecuted, empirically unproven, design/governance-heavy. (Nemotron Q1/Q12; DeepSeek Q1/Q12) |
| 2 | Copy-3 architecture & technical coherence | **Partial agreement** | Both: Copy-3 internals not supplied/unverifiable. DeepSeek also judged surrounding statistical/decision layer coherent on paper from lock extract (Q2). |
| 3 | Research contribution & novelty | **Partial agreement** | Both: no demonstrated contribution yet; novelty unconfirmed. DeepSeek named plausible candidate contributions (Q10); Nemotron stayed stricter on missing executed evidence (Q10). |
| 4 | Benchmark methodology & statistical defensibility | **Disagreement (evidence-exposure-driven)** | Nemotron: underspecified/not defensible from supplied packet (Q4). DeepSeek: defensible on paper but unvalidated/conditional (Q2/Q4) using A7/CV-A/HOLM-C lock details. |
| 5 | Workstream C readiness | **Agreement** | Both: not ready; design/spec work exists but execution blocked and required approvals/evidence missing (Nemotron Q5; DeepSeek Q5). |
| 6 | Calibration & execution authorization boundaries | **Partial agreement** | Both: technical acceptance != approval != authorization. Nemotron emphasizes approval limbo/process drag (Q6/Q8); DeepSeek credits boundary separation but flags terminology hazard (Q1/Q11). |
| 7 | Corpus provenance & legal clearance | **Agreement** | Both: pending legal/provenance/redistribution/freeze-owner clearance is blocking; synthetic/local declaration/hash identity is not legal clearance (Nemotron Q3/Q7; DeepSeek Q3/Q5/Q7). |
| 8 | Runtime reproducibility | **Agreement** | Both: runtime not frozen/immutable enough; missing hashes/digest/wheel-origin/CUDA/tool telemetry/accepted-risk approval (Nemotron Q3/Q8; DeepSeek Q3/Q9). |
| 9 | Documentation/process overhead | **Agreement** | Both: process/docs exceed empirical evidence (Nemotron Q6/Q11; DeepSeek Q6/Q11/Q12). |
| 10 | Main technical risks | **Partial agreement** | Shared: measurement validity, reproducibility, approval/legal deadlock. DeepSeek adds verified artifact-drift/spec-ambiguity/register inconsistency (Q11) and statistical fragility details; Nemotron emphasizes authorization vacuum. |
| 11 | Recommended next steps | **Partial agreement** | Shared: resolve approvals/legal/runtime freeze before any execution; bounded calibration first. Differences: DeepSeek adds synthetic dry-run, OD-05/halfwidth clarity, CV-n/power, parallel legal, timebox/descope (Q8/Q9/Q12); Nemotron gives 3-milestone sequence (Q9). |
| 12 | Continue/pause/change direction | **Agreement** | Both: continue conditionally (no execution now). DeepSeek stronger on timebox/descope and artifact-binding cleanup (Q12). |

(See `REVIEWER_COMPARISON_MATRIX.json` for structured fields and evidence references.)

## 5) Critical evaluation (agreement != correctness)

### A. Shared conclusion: "No execution authorized / project unproven"
- **Evidence supporting:** both cite supplied status facts (lock/register/blockers). DeepSeek additionally cites lock status/IDs [VE]; Nemotron cites supplied context [SUPPLIED FACT].
- **Sufficiency:** sufficient for status conclusion.
- **Unsupported assumptions:** none material.
- **Fact vs opinion:** status is factually grounded; "unproven research value" is an inference.
- **Authorization confusion:** neither confused technical readiness with authorization; both explicitly separated them.

### B. Shared conclusion: "Documentation/process heavier than evidence"
- **Evidence supporting:** visible absence of executed calibration/benchmark and presence of many governance artifacts (DeepSeek enumerated registers/manifests; Nemotron reasoned from supplied state).
- **Sufficiency:** moderate-high.
- **Assumption risk:** "too heavy" is normative; some controls may be justified for legal/safety.
- **Mistaking missing evidence for failure?** No — both framed as missing empirical evidence, not proof the method fails.

### C. Disagreement: benchmark defensibility
- **Nemotron:** defensible intent but not specified enough (Q4) — reasonable given missing formulas/stat plan in its packet.
- **DeepSeek:** defensible on paper, conditional (Q4) — reasonable given lock extract with A7/CV-A/HOLM-C.
- **Critical check:** Nemotron’s claim "no benchmark specification..." is **packet-relative**, not globally false. DeepSeek’s "defensible on paper" is **documentation-relative**, not execution-validated. Neither had code execution evidence.
- **Conclusion:** disagreement is mainly explained by different evidence exposure; neither should be treated as proof of benchmark validity/invalidity.

### D. DeepSeek-only artifact drift/spec ambiguity findings
- **Evidence supporting:** DeepSeek reported read-only hash observations (two spec hashes; two run002_drift versions) (Q11).
- **Sufficiency:** concrete but advisory; requires project-side confirmation and path-binding policy.
- **Risk:** could be real binding hazard or benign historical copies; without governance rule, ambiguity remains.
- **No execution implication authorized.**

### E. Nemotron-specific risks
- Nemotron’s "execution authorization vacuum / approval limbo" (Q11) is supported by supplied NO_NEW_FORMAL_APPROVALS / NOT_AUTHORIZED facts.
- Its recommendation sequencing is reasonable but opinion.

## 6) Evidence limitations (summary)
- Nemotron original standalone package missing in workspace; recovered from local OpenCode DB (read-only). Provenance is weaker than DeepSeek’s saved package.
- Different prompts/evidence packages/question wording (major confound).
- DeepSeek disclosed inability to inspect architecture spec/code/raw corpora/full lock/A5/A6.2/A10 texts and to independently recompute two manifest-line-named files.
- Neither review is experimental validation; both advisory.
- Comparison is **not** a controlled model benchmark.

## 7) Strongest evidence-supported findings / recommendations

**Findings (strongest):**
1. No authorized/executed calibration/QW/OD-05/benchmark/RUN_002/pilot/training/inference; project remains empirically unproven. (High confidence)
2. Legal/provenance clearance and runtime freeze/reproducibility remain unresolved blocking gates. (High confidence)
3. Documentation/governance currently outweighs empirical evidence; further doc growth without bounded evidence is high-risk. (High confidence)
4. Benchmark-method disagreement is mainly evidence-exposure-driven; method may be specified in lock docs but is not execution-validated. (High confidence)
5. DeepSeek’s artifact-binding/spec-hash drift observations are actionable governance risks to confirm. (Medium confidence)

**Recommendations (advisory, no authorization):**
- R0: Keep all execution/authorization states unchanged.
- R1: Bind one canonical calibration-spec hash and one canonical `run002_drift.py` path/hash before any future authorized bounded calibration; resolve register terminology for legal items.
- R2: Complete minimum scientific/legal gates (formal approvals, legal clearance, runtime freeze/accepted-risk, OD-05, instrumentation cal, quiet window, pilot variance/budget, explicit bounded authorization).
- R3: Prefer one bounded calibration + one confirmatory benchmark path (with synthetic estimator dry-run where already in-scope) over more governance artifacts.
- R4: If approvals/legal cannot be timeboxed, descope to methods paper; do not start Workstream D/E.

**No project-wide execution authorization or phase-status change is issued.**
