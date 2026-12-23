# A1 Bounded Pilot — Authorization Proposal

**Task:** `PHASE10_OWNER_DECISION_RESOLUTION_001`
**Date:** 2026-12-13
**Instrument type:** **proposal only** — requests authorization; grants none.
**Status:** `PROPOSED_NOT_AUTHORIZED`
**Execution by this task:** **none.**
**Execution authorization gate:** `ODR-D-010 = NOT_GRANTED`.
**A2 (full campaign):** **UNAVAILABLE** — not proposed, not available.
**Readiness basis (unchanged):** `phase10/d_pilot_readiness_closure/A1_READINESS_MATRIX.json` (SHA-256 `b8c5f76b…`; verdict `PILOT_READINESS_PARTIAL`).

---

## 1. What A1 is, and what it is not

**A1** is a **bounded pilot**: the fixed 300-step, 1-sequence/step training program, run for **N=5 seeds × 2 tokenizer pipelines = 10 runs**, on the single pinned machine and engine, evaluated over the approved endpoint only.

**A1 is not:** a full campaign (A2), a tokenizer-superiority claim, a general NL performance claim, a benchmark, a calibration, or a publication. A1 produces a bounded, descriptive dataset under the approved endpoint and the disclosed limits.

**A2 remains unavailable.** Campaign blockers are unresolved, determinism is unmeasured, checkpoints are non-resumable, RTF authority and equivalence are unapproved, and no owner decision is recorded. A2 is not requested here.

---

## 2. The five dimensions, kept separate

These must not be collapsed. Current state:

| Dimension | State | Basis |
|---|---|---|
| **Technical feasibility** | `FEASIBLE_FOR_BOUNDED_PILOT` | 4,245-param Transformer already trained in Goose; ~4.2 s NRTF / ~15.7 s RTF per 300-step run; no GPU path needed. |
| **Configuration completeness** | `PARTIAL` | Model config fixed (`93f1f710…`); initialization, constant LR, eval/checkpoint cadence, stop criteria, hardware record, and engine invocation mode still need to be recorded in the amended config. |
| **Owner approvals** | `0 OF 9 RECORDED` | `ODR-D-001..009` all `PENDING`; `ODR-D-010` `NOT_GRANTED`. |
| **Runtime verification** | `UNMEASURED` | Seed-42 equivalence and D0 determinism are proposed, not executed. `goose check` is not evidence. |
| **Execution authorization** | `NOT GRANTED` | Separate instrument required; nothing runs. |

**Conclusion:** A1 is **technically feasible but not authorization-ready.** A1 is bounded to the approved configuration; if a value is not recorded, A1 does not inherit a default.

---

## 3. Preconditions before A1 may be authorized

A1 authorization requires **all** of the following, in order:

1. `ODR-D-001..009` **recorded** (not necessarily all "accept"; each must have a recorded owner decision).
2. The amended config applied, including initialization, constant schedule, eval/checkpoint cadence, stop criteria, hardware record, and **engine invocation mode**.
3. A versioned campaign config that cites the **approved** RTF artifact by exact path/hash (Cycle 2 recommended), with the historical file quarantined.
4. Seed runtime equivalence **executed and passed** (separate authorization; E1–E4), including seed-42 default = `-- 42`.
5. Determinism **executed and characterized** at D0 (separate authorization), with the result recorded.
6. Harness built and validated against the five contract acceptance tests.
7. A **separate explicit `ODR-D-010` grant** for A1 naming the exact scope.

If any precondition fails, A1 is not authorized; the failure is reported, not worked around.

---

## 4. Exact files and programs for an authorized A1

| Role | Path | SHA-256 |
|---|---|---|
| Engine | `.../goose-v2026.5-windows-x64/goose.exe` | `7461be2d7417bfac6c6fe7abb05a14be5edaca3322e4d8c2dc8b57424f13dc01` |
| NRTF program (patched, seed-parameterized) | `phase10/d_entry_remediation_001/patched/train_nrtf.seedparam.goose` | `02ac9aac52d011a5d3007d3dd0753f76a736d2ac08cc1652304500944bd10a79` |
| RTF program (patched, seed-parameterized) | `phase10/d_entry_remediation_001/patched/train_rtf.seedparam.goose` | `2cebd64d72f5e9a001eca2c9b140b7c9f194b942b327e29ac959661573976868` |
| Model config (amended) | `phase9/stage_d_completion/configs/model_benchmark_config.json` (amendment additive) | `93f1f710dba5774fca4e9f8aca932c6b7c8c84c6e90b801f25d86042b3d620ac` |
| Seed registry | `phase9/stage_d_completion/cycle3/campaign_design/SEED_REGISTRY_V1.json` | `98c3baa3635c0b6833b2e89a58d5067ef435bb2ccbd77e4952949cf8ac4867c2` |
| Approved RTF interchange (recommended) | `.../cycle2/rtf_revalidation/rtf_interchange_cycle2.json` | `0c166bd23550038780906a1ba2eb49914f852cd80066c864028bcc7be4252e8b` |
| Harness contract | `phase10/d_pilot_readiness_closure/TRAINING_HARNESS_IO_CONTRACT.md` | `416cbdc6…` |
| Expected init values | `phase10/d_pilot_readiness_closure/results/seed_expectations.json` | `eaae8a42…` |

A1 uses the **patched** programs (so `SEED_USED=` is emitted and seeds 42–46 are selectable). Originals are retained for equivalence evidence only.

## 5. Does an executable run?

**Yes, if authorized.** `goose run` only (TinyCC, no optimization). No `goose build`, no native compiler, no network, no package install, no PyTorch. Each run is a fresh process. **This document executes nothing.**

## 6. A1 run matrix (10 runs)

| Cell | Program | Args | Runs |
|---|---|---|---|
| N-42..N-46 | NRTF patched | `-- 42` … `-- 46` | 5 |
| R-42..R-46 | RTF patched | `-- 42` … `-- 46` | 5 |

Each run: 300 steps, batch = 1 sequence/step, seed as declared. Evaluation and checkpoint cadence are the program-fixed points (step lines 1/50/100/150/200/300; init/final full splits; checkpoint at end).

**Optional determinism repeats are not part of A1**; they belong to the determinism proposal. If the owner wants per-run repeats inside A1, that must be stated and separately bounded (it would add runs and must be declared before execution).

## 7. I/O boundaries

| Direction | Boundary |
|---|---|
| **Read** | the two patched programs, `goose.exe` and its runtime; approved dataset/interchange for identity checks; config/registry for declared values |
| **Write** | captured stdout, parsed ledger, and derived endpoint table to a designated results directory only |
| **Network** | none |
| **Environment** | no `GOOSE_*` overrides; record OS build, CPU model, engine `--version`, invocation mode |
| **Filesystem** | no writes to frozen artifacts; no reads outside the declared evidence set |

## 8. Resource limits

| Limit | Value |
|---|---|
| Per-run wall clock | 120 s hard timeout (observed ~4.2 s NRTF / ~15.7 s RTF) |
| Whole-pilot wall clock | 60 min hard timeout |
| Memory | ≤ 1 GiB per process |
| Processes | 1 at a time; no concurrency |
| Disk | ≤ 100 MiB captured output |
| Retries | at most 1 per cell, infrastructure faults only, recorded |

## 9. Expected duration

10 runs ≈ 5×4.2 s + 5×15.7 s ≈ **100 s of compute**, plus parsing/hashing and endpoint computation. Well within 60 minutes.

## 10. Endpoint (bounded to the owner's ODR-D-003 choice)

- If **R1**: compute BPC for each seed/pipeline over the fixed 2,103 test characters; report per-seed Δ, descriptive mean/median/min/max; descriptive only, no confirmatory superiority claim.
- If **R3**: report feasibility metrics and BPC as a diagnostic only; no effect claim.
- If **R2**: not available unless a fixed task is preregistered first.

A1 **cannot** use per-token CE/perplexity across tokenizers; that endpoint is rejected.

## 11. Stop conditions (abort)

Stop and record `ABORTED` if:

1. a run exceeds 120 s;
2. `FAIL_STEP` appears;
3. stdout has `\r` or is not strict UTF-8;
4. a checkpoint block is malformed (4,245 params, contiguity, duplicates, truncation);
5. `SEED_USED` ≠ declared seed;
6. `nan`/`inf` appears;
7. the engine hash changes;
8. a write outside the designated results directory is detected;
9. the approved config/artifact differs from the recorded hash.

A failed run is retained and excluded from effect claims; it is never silently dropped.

## 12. Evidence capture

Per run: raw stdout + SHA-256; normalized stdout + SHA-256; parsed init/step/final lines; checkpoint block + reconstructed-vector SHA-256; BPC inputs; wall time; memory; engine/OS/CPU/invocation. Produce a 10-run ledger, a per-seed endpoint table, and a pilot report stating the endpoint, the analysis rules, the disclosed limits, and the exact reproducibility level (D0).

## 13. Frozen-artifact read-only attestation

A1 would **read** programs, engine, config, registry, and approved interchange; **write** only to the designated results directory; and **not modify** the register, evidence, datasets, tokenizers, model configs, checkpoints, frozen specs, or programs. Pre/post SHA-256 comparison of every referenced frozen artifact is required.

## 14. Risks and rollback

| Risk | Mitigation / rollback |
|---|---|
| Running before decisions are recorded | Hard precondition gate (§3); no default inheritance |
| Quarantined RTF silently loaded | Config must cite the approved hash; hash check aborts otherwise |
| Overclaiming at N=5 | Endpoint restricted to descriptive; no confirmatory claim |
| Checkpoint treated as resumable | Params-only; recovery = full rerun |
| Non-D0 result written up as D2/D4 | Report must state the level actually established |
| Frozen artifact touched | Pre/post hash diff; abort |
| Partial pilot | Whole-run recovery; failed runs retained/excluded |

**Rollback:** delete only the designated results directory; no other state changes.

## 15. Explicit non-scope

No A2; no benchmark; no calibration; no publication; no model/tokenizer/dataset/spec change; no cross-machine or GPU claim; no tokenizer-superiority claim at N=5.

## 16. Authorization requested

A **separate, explicit `ODR-D-010` grant for A1 only** that:

- names this proposal and the 10-run matrix;
- references the recorded `ODR-D-001..009` and the applied amended config;
- cites the approved RTF artifact by exact hash;
- fixes the results directory, resource limits, stop conditions, and evidence capture;
- states the endpoint and analysis rules (from `ODR-D-003`);
- confirms frozen artifacts are read-only;
- states that A2 is **not** authorized.

**No such grant exists today.** `ODR-D-010` remains `NOT_GRANTED`; this proposal executes nothing.
