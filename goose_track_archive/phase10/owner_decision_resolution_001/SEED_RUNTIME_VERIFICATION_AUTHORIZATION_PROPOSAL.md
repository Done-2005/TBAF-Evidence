# Seed Runtime Equivalence — Verification Authorization Proposal

**Task:** `PHASE10_OWNER_DECISION_RESOLUTION_001`
**Date:** 2026-12-13
**Instrument type:** **proposal only** — requests authorization; grants none.
**Status:** `PROPOSED_NOT_AUTHORIZED`
**Execution by this task:** **none.**
**Execution authorization gate:** `ODR-D-010 = NOT_GRANTED`.
**Governing plan (unchanged):** `phase10/d_pilot_readiness_closure/SEED_RUNTIME_EQUIVALENCE_PLAN.md` (SHA-256 `ed549bd89960c3c4a449d01d92c36099bcb418ca70f74ae1e2700e6f1e0b0d75`).

---

## 1. Purpose

Measure, at runtime, that the additive seed patch is behavior-preserving for the default seed and that the `-- <seed>` interface produces the preregistered per-seed initialization:

- **E1** — patched default run equals original default run (seed 42), modulo the single documented `SEED_USED=` line.
- **E2** — patched default equals patched `-- 42`.
- **E3** — patched `-- 43` differs from `-- 42` and is repeatable.
- **E4** — patched `-- 44/45/46` match preregistered expectations.

This proposal **does not** establish tokenizer comparability, an endpoint, or a pilot result. It establishes only that the seed interface is exact and that runs are repeatable at the program level.

## 2. Exact files and programs

| Role | Path | SHA-256 | Bytes |
|---|---|---|---|
| Engine | `phase9/continuation/compiler/install/goose-v2026.5-windows-x64/goose.exe` | `7461be2d7417bfac6c6fe7abb05a14be5edaca3322e4d8c2dc8b57424f13dc01` | 8,796,672 |
| NRTF original | `phase9/stage_d/logs/train_nrtf/train.goose` | `3e82f126a7af2351db82aad4343e57a5c31912f02a31e9ac5dd5e8748765dca3` | — |
| RTF original | `phase9/stage_d/logs/train_rtf/train.goose` | `d2760c5dd71633205a7c8042987b6758b828207b709beb3bb86a0b57d4b262ce` | — |
| NRTF patched | `phase10/d_entry_remediation_001/patched/train_nrtf.seedparam.goose` | `02ac9aac52d011a5d3007d3dd0753f76a736d2ac08cc1652304500944bd10a79` | — |
| RTF patched | `phase10/d_entry_remediation_001/patched/train_rtf.seedparam.goose` | `2cebd64d72f5e9a001eca2c9b140b7c9f194b942b327e29ac959661573976868` | — |
| Expected values | `phase10/d_pilot_readiness_closure/results/seed_expectations.json` | `eaae8a42512e81c8e053f1958db78436cdf5c3bcb74930b081f3c21ed20eaaf2` | — |
| Predictor validation | `phase10/d_pilot_readiness_closure/results/seed_init_forward_check.json` | `8ed87055cbcdd2f77a494d0184d79d4547cf1318c75959af0d7c883cec4e46ff` | — |

Patches are 7-line additive changes per file and reverse to the original byte-for-byte; `goose check` exits 0 with warning parity (`SEED_PATCH_VERIFICATION.md`, SHA-256 `9325ce23…`).

## 3. Does an executable run?

**Yes, if authorized.** This proposal would execute the pinned `goose.exe` in **`goose run` mode only** (TinyCC, no optimization). No `goose build`, no native compiler, no network, no package install, no Python training framework. Each run is a fresh process.

**Not authorized here.** This document itself executes nothing.

## 4. Command set (canonical)

```
goose run <program>                    # default seed (42)
goose run <program> -- 42              # a[1] = "42"
goose run <program> -- 43
goose run <program> -- 44
goose run <program> -- 45
goose run <program> -- 46
goose run <program> -- 4x              # C11 only: malformed-arg documentation
```

Working directory fixed; `goose.exe` invoked by absolute path; `--` separates program args (per `command_line.md:32-33,55-57`).

## 5. Run matrix (19 runs)

| Cell | Program | Args | Runs | Purpose |
|---|---|---|---|---|
| C1 | N original | none | 2 | seed-42 baseline + same-binary repeatability |
| C2 | N patched | none | 2 | E1 + repeatability |
| C3 | N patched | `-- 42` | 1 | E2 |
| C4 | N patched | `-- 43` | 2 | E3 |
| C5 | N patched | `-- 44`, `-- 45`, `-- 46` | 1 each | E4 |
| C6 | R original | none | 1 | RTF seed-42 baseline |
| C7 | R patched | none | 1 | E1 (RTF) |
| C8 | R patched | `-- 42` | 1 | E2 (RTF) |
| C9 | R patched | `-- 43` | 2 | E3 (RTF) |
| C10 | R patched | `-- 44`, `-- 45`, `-- 46` | 1 each | E4 (RTF) |
| C11 | N patched | `-- 4x` | 1 | document silent-fallback; **not** an acceptance test |

Total 19 fresh processes.

## 6. I/O boundaries

| Direction | Boundary |
|---|---|
| **Read** | the six program files, `goose.exe`, and its shipped runtime; source data is embedded arrays inside the programs |
| **Write** | stdout captured to a designated results directory **only** (proposed `phase10/owner_decision_resolution_001/results/` if authorized); no writes to any frozen artifact |
| **Network** | none |
| **Environment** | no `GOOSE_*` overrides; record OS build, CPU model, and `goose --version` output |
| **Filesystem** | no dataset/tokenizer/model/spec reads outside the program files and the manifest-listed evidence |

## 7. Resource limits

| Limit | Value |
|---|---|
| Per-run wall clock | 120 s hard timeout (observed ~4.2 s NRTF / ~15.7 s RTF per 300-step run) |
| Whole-matrix wall clock | 30 min hard timeout |
| Memory | ≤ 1 GiB per process (observed program is tiny; 4,245-param model) |
| Processes | 1 at a time; no concurrency |
| Disk | ≤ 50 MiB of captured stdout (each run ~4,263–4,264 lines) |
| Retries | at most 1 retry per cell, only for infrastructure faults (crash/timeout), recorded |

## 8. Expected duration

At recorded Stage D durations: **~3 minutes of compute** for 19 runs, plus hashing/parsing. Under the resource ceilings, the whole matrix must finish well inside 30 minutes.

## 9. Stop conditions (abort the matrix)

Stop immediately and record `ABORTED` if any of:

1. a run exceeds the per-run 120 s timeout;
2. a run emits `FAIL_STEP` (`train.goose:5143` continues after failure, so exit 0 is not sufficient);
3. stdout contains `\r` or is not strict UTF-8;
4. a checkpoint block is malformed (wrong header, parameter count ≠ 4,245, non-contiguous indices, duplicate block, truncation);
5. `SEED_USED` differs from the declared run seed on a patched run;
6. a `nan`/`inf` appears in any metric or parameter;
7. E1 fails after the single allowed infrastructure retry;
8. any write outside the designated results directory is detected;
9. the engine hash changes mid-matrix.

An abort does not imply the patch is defective; it is recorded and reported.

## 10. Evidence capture

For each run, capture:

- raw stdout bytes and its SHA-256;
- normalized stdout (strip exactly one `SEED_USED=` line **only** for original-vs-patched comparison) and its SHA-256;
- parsed init line, 6 step lines, 3 final lines;
- checkpoint block: 6 headers + 4,245 `p.<i>=` values; reconstructed-vector SHA-256;
- BPC inputs (test target tokens, source characters) for reporting only;
- engine `--version`, OS build, CPU, wall time, peak memory, invocation mode (`run`).

Produce a run ledger (JSON) mapping every cell/run to program hash, seed, stdout hash, and PASS/FAIL/ABORTED, plus a comparison report for E1–E4.

## 11. Frozen-artifact read-only attestation

The authorized run would:

- **read** the six program files and `goose.exe` only;
- **write** only to the designated results directory;
- **not modify** `OWNER_DECISION_REGISTER.md`, any `phase9`/`phase10` evidence, datasets, tokenizers, model configs, checkpoints, or frozen specs.

Pre/post SHA-256 comparison of every referenced frozen artifact is a required acceptance step.

## 12. Risks and rollback

| Risk | Mitigation / rollback |
|---|---|
| Misinterpreting `goose check` as determinism proof | This proposal measures runtime stdout; typecheck is explicitly not evidence |
| Silent `FAIL_STEP` masked by exit 0 | Parser rejects any `FAIL_STEP` line |
| Default-seed fallback hides a bad `--` arg | C11 documents the fallback; E2/E3 compare explicitly |
| Text vs numeric compare error | Compare parsed floats; never compare shortest text to `.17g` strings |
| Frozen artifact touched | Pre/post hash diff; abort on any change |
| Run non-repeatable | D0 is the only claimed level; a failure is reported, not hidden |
| Engine mix-up | Pin `7461be2d…`; abort if it changes |

**Rollback:** delete only the designated results directory contents from the authorized run; no other state changes. Because nothing outside that directory is written, rollback is bounded and safe.

## 13. Explicit non-scope

No training beyond the fixed 300 steps; no tokenizer comparison; no endpoint computation for a claim; no pilot result; no benchmark; no calibration; no A2. This is an interface-equivalence test only.

## 14. Authorization requested

A **separate, explicit** authorization that:

- names this proposal;
- authorizes `goose run` of the six programs for the 19-run matrix;
- fixes the results directory, resource limits, and stop conditions above;
- confirms frozen artifacts are read-only.

It may be granted independently of the determinism proposal, but both are prerequisites for A1. **No such authorization exists today.** `ODR-D-010` remains `NOT_GRANTED`, and this proposal executes nothing.
