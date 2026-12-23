# Owner Decision Brief — Phase 10 Decision Resolution

**Task:** `PHASE10_OWNER_DECISION_RESOLUTION_001`
**Date:** 2026-12-13
**Nature:** decision preparation and authorization proposals only. **No decision is recorded here, none is approved, and no execution is authorized.**
**Register of record:** `phase10/workstream_d_entry_decision_package/OWNER_DECISION_REGISTER.md` (SHA-256 `a209605f…`, unchanged).
**Execution authorization:** `ODR-D-010 = NOT_GRANTED`.
**Final verdict:** **`OWNER_DECISION_PACKAGE_COMPLETE`** (the package is complete; the decisions are still the owner's).

This brief references the existing ODR IDs. It does not renumber, replace, amend, or approve them. Where the task's topic labels differ from the register text, both are shown; the register's ID is kept.

---

## 1. Why this package exists

The readiness investigation is finished (`PILOT_READINESS_PARTIAL`). The remaining gap is not technical absence; it is **decision and authorization**. Nine substantive decisions are `PENDING`, one execution gate is withheld, and two empirical properties (seed runtime equivalence and same-machine determinism) are unmeasured because nothing may run.

This package turns that into a decision-ready set:

- one brief covering all ten ODRs, with status, controlling evidence, recommendation, alternatives, consequences, and the exact approval required;
- four focused decision documents (endpoint, model/seed, interchange/authority, engine/determinism);
- two narrowly scoped **verification authorization proposals** (seed-42 equivalence; determinism characterization);
- a separate **A1 bounded-pilot** proposal that keeps technical feasibility, configuration completeness, owner approvals, runtime verification, and execution authorization visibly distinct;
- a blocker inventory and a hash manifest.

**Nothing below authorizes a run.** `ODR-D-010` stays `NOT_GRANTED`, and each proposal is a request the owner may decline.

---

## 2. Register-to-task mapping (read this before the decision table)

The authoritative register assigns the IDs as follows. Four task topic labels differ; the differences are recorded rather than silently resolved.

| ODR | Register subject (authoritative) | Task topic label | Difference |
|---|---|---|---|
| `ODR-D-001` | Accept Workstream A/B evidence for D entry | “Model identity and configuration” | **Different.** Model identity is `ODR-D-004`; 001 is A/B evidence acceptance. |
| `ODR-D-002` | Workstream C review/waiver for D scope | Workstream C disposition | Same. |
| `ODR-D-003` | Primary endpoint/estimand (`CAM-ENDPOINT`) | Endpoint/estimand incl. BPC | Same. |
| `ODR-D-004` | Model identity + complete training config | Model/seed reproduction requirements | **Broader in the task.** Reproduction is an input to 004/005. |
| `ODR-D-005` | N and seed list | N=5 and seeds 42–46 + budget policy | Same subject; budget policy is an input. |
| `ODR-D-006` | Runtime target + gap acceptance + determinism policy | Training harness, checkpoint, recovery | **Different emphasis.** Harness/checkpoint are treated as inputs to 006. |
| `ODR-D-007` | RTF artifact scope/authority (`CAM-RTF-AUTH`) | RTF authority + interchange scope | Same. |
| `ODR-D-008` | Semantic-equivalence disposition (`IR-C2-011`) | `IR-C2-011` disposition | Same. |
| `ODR-D-009` | `CAM-GOOSE-IDENT`; register text says “model identity (same as ODR-D-004)” | Goose engine identity + determinism | **Object ambiguous.** Risk register defines it as engine identity. |
| `ODR-D-010` | Separate D execution authorization | Separate execution authorization | Same. |

**Recommendation to the owner:** when recording `ODR-D-009`, confirm in the register that it covers the **Goose engine**, not a duplicate of `ODR-D-004`. Determinism evidence stays under `ODR-D-006`.

---

## 3. Decision-by-decision summary

Legend: **Status** = register state today. **Approval** = the exact owner act required. No entry is approved.

| ODR | Status | Current recommendation (short) | Approval required |
|---|---|---|---|
| `ODR-D-001` | `PENDING` | Accept A/B evidence with corrected B counts (NRTF 68/1/1; RTF 68/0/2; 58/58 regressions) and an adapter contract | Record ACCEPT |
| `ODR-D-002` | `PENDING` | Narrow C waiver/reviewed-acceptance; preserve P10-R-004/006/007; import no C claim | Record narrow disposition |
| `ODR-D-003` | `PENDING` | Adopt **R1 BPC** (0.369695 vs 0.628654 on the same 2,103 test chars) as the only cross-tokenizer unit, with the 360/360 alignment audit adopted; else R3 descriptive-only | Select one endpoint + attach analysis rules |
| `ODR-D-004` | `PENDING` | **Amend** the Phase 9 config; record 4,245-param identity (config `93f1f710…`); adopt reproduction contract **P2** | Record identity + full config + P2 |
| `ODR-D-005` | `PENDING` | **N=5 seeds [42–46]** controlling; source-primary/token-secondary budget; disclose 3.1741× exposure | Record N/seeds + budget policy |
| `ODR-D-006` | `PENDING` | Adopt Goose determinism policy (**D0 only**), harness I/O contract, params-only non-resumable checkpoints, max wall-clock | Adopt policy + contract + stop criterion |
| `ODR-D-007` | `PENDING` | Select **Cycle 2** `0c166bd2…` as authoritative; keep historical `2a6d30a7…` quarantined; apply versioned config correction | Select artifact + approve authority |
| `ODR-D-008` | `PENDING` | Record `IR-C2-011` as **evidence-provided, owner-accepted for token-stream identity** (360/360); do not claim RTF raw-text equivalence; or scope out with consequences | Record disposition |
| `ODR-D-009` | `PENDING` | Confirm the object is the **engine**; approve `goose.exe` `7461be2d…`, 8,796,672 bytes, v2026.5; require invocation mode per run | Confirm object + approve engine identity |
| `ODR-D-010` | **`NOT_GRANTED`** | Keep withheld until 001–009 are recorded and A1 gates pass; then **A1 only** | Separate explicit grant (not now) |

---

## 4. Superseded recommendations — explicitly identified

These are the stale items the owner should **not** copy into a decision. The historical text is preserved; the correction is additive.

| ODR | Stale recommendation (preserved) | Why it is superseded | Current position |
|---|---|---|---|
| `ODR-D-001` | Package: “68/70 each” | NRTF is 68 pass / 1 failed / 1 N/A; RTF is 68 / 0 / 2 | Accept with corrected counts |
| `ODR-D-003` | Per-token CE / perplexity as primary | Invalid cross-tokenizer: 3,301 vs 9,646 tokens (2.92×); policy marks token metrics `NOT_COMPARABLE` | BPC (R1) or descriptive-only (R3) |
| `ODR-D-004` | “No model identity/config exists” | Partial config + executed checkpoints exist; 4,245 params reproduced | Amend, do not invent |
| `ODR-D-005` | **N=3 `[42,1337,20261212]`** | Not in any preregistration; two seeds unregistered; `20261212` is the package date | **N=5 `[42–46]`** controlling; N=3 only as a formal `[42–44]` pilot amendment |
| `ODR-D-006` | PyTorch determinism policy | Goose owns training; no PyTorch in the run | Goose-specific D0 policy |
| `ODR-D-007` | Wheels-only scope | A design change, not an approved fact; campaign names an interchange | Cycle 2 authority + config correction |
| `ODR-D-008` | Bare scope-out | The 360/360 audit now exists | Evidence-accepted token-stream, or explicit scope-out |
| `ODR-D-009` | “model identity (same as ODR-D-004)” | `CAM-GOOSE-IDENT` is the executable | Confirm engine object |

**Hard rule for the record:** N=3 must not be presented as the authoritative experiment count; N=5 and seeds 42–46 remain the controlling preregistration unless formally amended. The historical quarantined RTF file is not authorized. Wheels-only is not approved. Typechecking is not determinism evidence.

---

## 5. The ten decisions in detail

Each entry below gives the six required elements: current status; controlling evidence; technical recommendation; available alternatives; consequences; exact owner approval. Full detail for the substantive ones is in the four thematic documents.

### ODR-D-001 — Accept Workstream A/B evidence for D entry

- **Status:** `PENDING`.
- **Controlling evidence:** `WORKSTREAM_A_SUMMARY.json` (`WORKSTREAM_A_VERIFIED`; wheels `e1ffdb9b…`/`ce475cd3…`); `WORKSTREAM_B_SUMMARY.json` (`WORKSTREAM_B_VERIFIED`; 58/58 both; corrected B counts); `D_GATE_REQUIREMENT_MATRIX.json` D-REQ-001 `PASS_TECHNICAL_EVIDENCE_EXISTS`.
- **Recommendation:** ACCEPT with corrected counts and an adapter-contract note. B observations (RTF fit-probe `PROBE_MISUSE`; NRTF B08 lossy OOV) are non-defect and documented.
- **Alternatives:** ACCEPT_WITH_CORRECTIONS (recommended) / ACCEPT_AS_WRITTEN (carries the imprecise count) / REJECT (no technical basis).
- **Consequences:** acceptance satisfies the evidence prerequisite only; it authorizes nothing.
- **Exact approval:** record ACCEPT for D-REQ-001/002 with corrected counts.

### ODR-D-002 — Workstream C disposition for D scope

- **Status:** `PENDING`.
- **Controlling evidence:** `WORKSTREAM_C_SUMMARY.json` (`INCONCLUSIVE`, no winner, 108 inconclusive cell metrics); exit assessment (`calibration/RUN_002/pilot/publication not imported`); gate lock permits “reviewed or explicit waiver”; `P10-R-004/006/007` remain open.
- **Recommendation:** a **narrow** `WAIVE_FOR_D_SCOPE` or `REVIEWED_ACCEPTED_FOR_D_SCOPE`: D inherits no C performance claim, the named limits are preserved, and no C execution gate is imported.
- **Alternatives:** narrow waiver (recommended) / reviewed-acceptance (equivalent) / REJECT (keeps D closed; not compelled by the repository).
- **Consequences:** either acceptable form unblocks the C prerequisite; a blanket “C is irrelevant” is wrong and must be avoided.
- **Exact approval:** record the narrow disposition and name the preserved `P10-R-004/006/007` limits.

### ODR-D-003 — Evaluation endpoint and estimand, including BPC

- **Status:** `PENDING`.
- **Controlling evidence:** alignment 360/360 and 13,191 characters tiled; BPC NRTF `0.36969515916733664`, RTF `0.6286543348368893` on the same 2,103 test characters (test target tokens 469 vs 1,459); token counts 3,301 vs 9,646 (2.92×); comparability policy `NOT_COMPARABLE` for token metrics; statistical plan’s required rules.
- **Recommendation:** **R1 BPC** as the single cross-tokenizer unit, with the completed alignment audit adopted as the preregistered precondition, and the analysis rules attached. If no cross-tokenizer loss claim is wanted, **R3** descriptive-only.
- **Alternatives:** R1 BPC (recommended if a loss claim is wanted) / R2 task endpoint (needs a fixed task) / R3 descriptive-only (smallest defensible) / defer (keeps A1 blocked).
- **Consequences:** R1 without adopting the audit would recreate the original defect under a new name; R3 yields no effect claim; R2 needs a new preregistered task.
- **Exact approval:** select one primary endpoint and attach the rules (per-seed table; descriptive mean/median/min/max; paired-vs-unpaired; invalid-run; outlier/multiplicity; practical-significance; interpretation boundary).

Full detail: `ENDPOINT_AND_ESTIMAND_DECISION.md`.

### ODR-D-004 — Model identity and complete training configuration

- **Status:** `PENDING`.
- **Controlling evidence:** `model_benchmark_config.json` (`93f1f710…`) fixes d_model 16, n_heads 2, d_ff 32, seq 48, block 1, f64, SGD-momentum lr 0.03, momentum 0.9, grad_clip 1.0, 300 steps, batch 1 sequence/step, vocab 37; checkpoints `3abbcadb…`/`352c24e6…` each 4,245 params; additive v2 verifier reproduces 4,245 from the real `training` schema; the original v1 read non-existent keys and silently used defaults.
- **Recommendation:** **amend** the existing config and record the identity; adopt reproduction contract **P2** (recorded runnable program + seed patch canonical and hashed; no regeneration claim) for the pilot; fix initialization, constant LR, program-fixed eval cadence, params-only checkpoint cadence, stop criteria, hardware record.
- **Alternatives:** P2 recorded programs canonical (recommended for a pilot) / P1 regenerate from a generator (generator not preserved) / invent a new config (forbidden).
- **Consequences:** P2 is executable and honest; P1 would be new engineering; inventing breaks comparability and the frozen architecture.
- **Exact approval:** record 4,245-param identity + complete amended config + P2.

Full detail: `MODEL_AND_SEED_DECISION.md`.

### ODR-D-005 — N=5, seeds [42–46], and training-budget policy

- **Status:** `PENDING`.
- **Controlling evidence:** `SEED_REGISTRY_V1.json` (seeds 42–46, 10 slots); `model_benchmark_config.json` (`seed_set` 42–46); `CAMPAIGN_CONFIG_V1.json` (seeds 42–46; `matched_source_budget` `REQUIRED_PRIMARY`, `matched_token_budget` `SECONDARY`); reconciliation S1/S2; pre-registered expectations for all five seeds.
- **Recommendation:** record **N=5 seeds [42,43,44,45,46]** as controlling. Budget: **matched source primary, matched token secondary**; the fixed 300-step schedule equalizes sequence passes (~1.195) but not token exposure (2,412 vs 7,656 = 3.174129353233831×), which must be documented, not silently changed. S2 (N=3 prefix 42–44) is only a formal pilot amendment with no effect claim.
- **Alternatives:** S1 N=5 (recommended) / S2 N=3 prefix (formal amendment, no effect claim) / S3 defer / the stale register N=3 `[42,1337,20261212]` (**reject**).
- **Consequences:** S1 preserves the preregistration; S2 is a deviation that must be labelled; the stale N=3 is not defensible.
- **Exact approval:** record N=5 and the seed list, plus the budget policy and exposure disclosure.

Full detail: `MODEL_AND_SEED_DECISION.md`.

### ODR-D-006 — Runtime, determinism, harness, checkpoint, and recovery

- **Status:** `PENDING`.
- **Controlling evidence:** `GOOSE_DETERMINISM_POLICY.md` (D0 only; `exp`/`log` extern libm; `goose run` vs `goose build`; contraction off; float text backend-stable); `TRAINING_HARNESS_IO_CONTRACT.md` (stdout grammar; 5 acceptance tests; params-only checkpoints); runtime record captured, not approved; `CAM-HW`/`CAM-DET` `REQUIRES_ADDITIONAL_EVIDENCE`.
- **Recommendation:** adopt the Goose policy: single machine, CPU-only, single process; **D0 same-machine byte-identical stdout is the only reproducibility claim**; no cross-machine/cross-version bitwise claim; invocation mode recorded; adopt the harness contract; checkpoints are params-only and **non-resumable** (recovery = rerun from step 0 with the same seed); approve a maximum wall-clock stop criterion and the five harness acceptance tests.
- **Alternatives:** H1 pilot-grade (recommended) / H2 campaign-grade (requires emitting momentum/step/RNG — a program change and new hash) / reject (A1 stays blocked).
- **Consequences:** H1 is sufficient for a bounded pilot; H2 is not available without a new program.
- **Exact approval:** adopt the policy, contract, checkpoint rule, stop criterion, and harness tests.

Full detail: `GOOSE_ENGINE_DECISION.md`.

### ODR-D-007 — RTF artifact authority and interchange scope

- **Status:** `PENDING`.
- **Controlling evidence:** historical `2a6d30a7…` `HISTORICAL_UNPROVENANCED_QUARANTINED`; Cycle 2 `0c166bd2…` provenance-verified against wheel `e1ffdb9b…` (manifest `5760623f…`) but `PROPOSED_REQUIRES_APPROVAL`; the two are token-identical 360/360; base config still cites the quarantined path/hash.
- **Recommendation:** select **Cycle 2** as authoritative, keep the historical file quarantined, and apply a new versioned config that points at Cycle 2. This is a provenance/fairness correction with no data change. Do not assume wheels-only is approved.
- **Alternatives:** I2 Cycle 2 authoritative (recommended) / I1 recorded historical (requires accepting unprovenanced provenance) / I3 wheels-only (a design change with explicit supersession and lost comparability) / defer.
- **Consequences:** I2 removes the config defect without changing a token; I1 authorizes the unprovenanced file; I3 loses historical comparability and must be recorded.
- **Exact approval:** select the artifact/procedure by exact hash; approve `CAM-RTF-AUTH`; approve the config correction.

Full detail: `INTERCHANGE_AND_AUTHORITY_DECISION.md`.

### ODR-D-008 — IR-C2-011 semantic-equivalence disposition

- **Status:** `PENDING`.
- **Controlling evidence:** `IR-C2-011` `NOT_VERIFIED`; the read-only audit now shows 360/360 text hashes, ids, token counts, and decoded token lists equal (9,646 tokens, 0 mismatches); datasets/embedded arrays equal both streams; RTF decode returns token strings, not raw text.
- **Recommendation:** record **evidence-provided, owner-accepted for token-stream identity**, with an explicit statement that raw-text semantic equivalence of RTF decode is **not** claimed. Alternatively, scope it out with consequences. Do not silently drop it.
- **Alternatives:** E2 evidence-accepted token-stream (recommended) / E1 scope-out with consequences / E3 further raw-text audit (may be unattainable).
- **Consequences:** E2 closes the “missing audit” gap honestly; E1 keeps historical comparability unclaimed; E3 adds work with an uncertain endpoint.
- **Exact approval:** record the disposition; changing the register status is the owner’s act.

Full detail: `INTERCHANGE_AND_AUTHORITY_DECISION.md`.

### ODR-D-009 — Goose engine identity and determinism object

- **Status:** `PENDING`.
- **Controlling evidence:** `goose.exe` `7461be2d…`, 8,796,672 bytes, `goose v2026.5` (runtime `e5a0f153665a`); `goose run` TinyCC no-opt vs `goose build` clang/gcc `-O2`; float text backend-stable; FP contraction off; historical invocation mode unrecorded; register text says “model identity (same as ODR-D-004)” while `CAM-GOOSE-IDENT` is the executable.
- **Recommendation:** confirm the object is the **engine**, approve the exact identity, and require the invocation mode per run. Determinism claims remain under `ODR-D-006`.
- **Alternatives:** approve engine identity (recommended) / reclassify as model identity (duplicates 004, leaves engine unpinned) / block (adds nothing technical).
- **Consequences:** approval makes runs attributable; it does not by itself prove determinism.
- **Exact approval:** confirm the object definition and approve the engine path/hash/version/size.

Full detail: `GOOSE_ENGINE_DECISION.md`.

### ODR-D-010 — Separate execution authorization

- **Status:** **`NOT_GRANTED`**.
- **Controlling evidence:** register; execution-authorization boundaries; gate lock `LOCKED_FOR_FUTURE_EXECUTION_AUTHORIZATION`.
- **Recommendation:** keep withheld until 001–009 are recorded and the A1 gates pass; then grant **A1 only**, as a separate instrument.
- **Alternatives:** A0 (status quo) / A1 bounded pilot (only after preconditions) / A2 full campaign (**unavailable**).
- **Consequences:** A1 permits the bounded pilot only; A2 remains blocked by campaign blockers and unmeasured determinism.
- **Exact approval:** a separate explicit `ODR-D-010` A1 grant naming scope, programs, engine, commands, stop conditions, evidence, and exclusions. This package does not request it now.

---

## 6. Technical feasibility vs configuration completeness vs approvals vs runtime verification vs authorization

The A1 proposal must not blur these five. Their current states:

| Dimension | State | Basis |
|---|---|---|
| **Technical feasibility** | `FEASIBLE_FOR_BOUNDED_PILOT` | Tiny 4,245-param Transformer already trained in Goose; 300 steps ≈ 4.2 s NRTF / 15.7 s RTF; no GPU path needed. |
| **Configuration completeness** | `PARTIAL` | Model/config values fixed; initialization, schedule, eval/checkpoint cadence, stop criteria, hardware record, and engine invocation mode still need to be recorded in the amended config. |
| **Owner approvals** | `0 OF 9 RECORDED` | All substantive ODRs `PENDING`; `ODR-D-010` `NOT_GRANTED`. |
| **Runtime verification** | `UNMEASURED` | Seed-42 equivalence and D0 determinism are proposed but not executed; `goose check` is not evidence. |
| **Execution authorization** | `NOT GRANTED` | Separate instrument; nothing runs. |

A1 is therefore **technically feasible but not authorization-ready**. A2 remains unavailable.

---

## 7. What this package does not do

- It does not record any owner decision; the register is untouched.
- It does not approve an endpoint, model, N, seed set, artifact, engine, harness, or determinism policy.
- It does not authorize training, inference, a pilot, a benchmark, or calibration.
- It does not modify any dataset, tokenizer, model, architecture, frozen spec, checkpoint, or historical evidence.
- It does not merge or publish anything; the workspace has no root Git repository.
- It does not execute either verification proposal.

`ODR-D-010` remains `NOT_GRANTED`. The package is complete; the decisions are the owner's.

---

## 8. Outputs

`OWNER_DECISION_BRIEF.md` (this file), `ODR_STATUS_AND_SUPERSESSION_MATRIX.json`, `ENDPOINT_AND_ESTIMAND_DECISION.md`, `MODEL_AND_SEED_DECISION.md`, `INTERCHANGE_AND_AUTHORITY_DECISION.md`, `GOOSE_ENGINE_DECISION.md`, `SEED_RUNTIME_VERIFICATION_AUTHORIZATION_PROPOSAL.md`, `DETERMINISM_VERIFICATION_AUTHORIZATION_PROPOSAL.md`, `A1_BOUNDED_PILOT_AUTHORIZATION_PROPOSAL.md`, `REMAINING_BLOCKERS.md`, `MANIFEST.sha256`.

**End of brief. Verdict: `OWNER_DECISION_PACKAGE_COMPLETE`. No decision recorded; no execution authorized.**
