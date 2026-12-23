# Goose Determinism Characterization — Verification Authorization Proposal

**Task:** `PHASE10_OWNER_DECISION_RESOLUTION_001`
**Date:** 2026-12-13
**Instrument type:** **proposal only** — requests authorization; grants none.
**Status:** `PROPOSED_NOT_AUTHORIZED`
**Execution by this task:** **none.**
**Execution authorization gate:** `ODR-D-010 = NOT_GRANTED`.
**Governing policy (unchanged):** `phase10/d_pilot_readiness_closure/GOOSE_DETERMINISM_POLICY.md` (SHA-256 `602cd2d90e4a94104a144e24e73d8d48ea543fba9d5ba96ff7701cd9bb85af32`).

---

## 1. Purpose

Characterize — not assume — the reproducibility actually available from the pinned Goose engine, at a bounded and disclosed level:

- **D0 (acceptance):** same program + same `goose.exe` + same machine + same invocation → byte-identical stdout, repeated.
- **D3 (exploratory characterization only):** `goose run` (TinyCC, no optimization) vs `goose build` (`-O2`) → whether stdout is identical. This is **measured and reported**, never assumed; a difference is a valid result, not a failure of the pilot.

The proposal explicitly **does not** claim D2 (different machine), D4 (different engine version/libm), or D5 (GPU). No GPU path exists in these programs.

## 2. What typechecking does and does not prove

`goose check` proves the program parses and typechecks; it writes and runs nothing (`command_line.md:40`). **It is not determinism evidence.** This proposal measures emitted runtime bytes.

## 3. Exact files and programs

| Role | Path | SHA-256 |
|---|---|---|
| Engine | `.../goose-v2026.5-windows-x64/goose.exe` | `7461be2d7417bfac6c6fe7abb05a14be5edaca3322e4d8c2dc8b57424f13dc01` |
| NRTF program | `phase9/stage_d/logs/train_nrtf/train.goose` | `3e82f126a7af2351db82aad4343e57a5c31912f02a31e9ac5dd5e8748765dca3` |
| RTF program | `phase9/stage_d/logs/train_rtf/train.goose` | `d2760c5dd71633205a7c8042987b6758b828207b709beb3bb86a0b57d4b262ce` |
| Harness contract | `phase10/d_pilot_readiness_closure/TRAINING_HARNESS_IO_CONTRACT.md` | `416cbdc6a94dfb00290f9aa8b8aa2842f948594a093b802203608ab2d109ce21` |
| Determinism policy | `phase10/d_pilot_readiness_closure/GOOSE_DETERMINISM_POLICY.md` | `602cd2d9…` |
| Engine docs (read-only) | `command_line.md`, `implementation.md`, `stdlib.md` | `3298b8c9…`, `b3658aeb…`, `97dbaaf7…` |

Original programs are used so the measurement does not depend on the seed patch. The seed patch is characterized separately (see `SEED_RUNTIME_VERIFICATION_AUTHORIZATION_PROPOSAL.md`).

## 4. Does an executable run?

**Yes, if authorized**, and this is the material difference from the seed proposal:

- **D0 arm:** runs `goose run <program>` (embedded TinyCC, no optimization). No build.
- **D3 arm (optional, exploratory):** runs `goose build <program>` to produce a native executable, then runs that executable. This **invokes a native C compiler** and **creates a derived binary artifact**. It is disclosed as a build step, not a passive read.

**Not authorized here.** This document executes nothing.

## 5. Command set

```
# D0 arm — same invocation, repeated
goose run <program>            # x3 per program, fresh process each time
goose --version                # record once per session

# D3 arm — exploratory only, if the owner authorizes the build
goose build <program>          # produces a native executable in a designated dir
<built-executable>             # x3, fresh process each time
```

No `--` program args are needed (default seed 42); if the seed patch is also authorized, the same arm can be repeated with `-- 42`.

## 6. Run matrix

| Cell | Program | Mode | Runs | Purpose |
|---|---|---|---|---|
| D0-N | NRTF original | `goose run` | 3 | byte-identity across repeats |
| D0-R | RTF original | `goose run` | 3 | byte-identity across repeats |
| D3-N | NRTF original | `goose build` + run | 1 build + 3 runs | run-vs-build characterization |
| D3-R | RTF original | `goose build` + run | 1 build + 3 runs | run-vs-build characterization |

Minimum authorized set for D0 acceptance: **6 runs** (D0-N, D0-R). The D3 arm (2 builds + 6 runs) is **optional** and separately flagged; if not authorized, D3 is recorded `UNMEASURED`.

**Disclosure:** the D3 arm compiles native code and writes executables. The exact compiler identity, flags (`-O2`), and produced-binary hashes must be recorded. Build output is not a frozen artifact; it lives only in the designated build directory.

## 7. I/O boundaries

| Direction | Boundary |
|---|---|
| **Read** | the two program files, `goose.exe`, its shipped runtime; embedded data only |
| **Write** | captured stdout to a designated results directory; D3 arm also writes built executables to a designated build directory — nothing else |
| **Network** | none |
| **Environment** | no `GOOSE_*` overrides; record OS build, CPU model, compiler identity (D3 only) |
| **Filesystem** | no dataset/tokenizer/model/spec reads outside program files and manifest-listed evidence |

## 8. Resource limits

| Limit | Value |
|---|---|
| Per-run wall clock | 120 s hard timeout (observed ~4.2 s NRTF / ~15.7 s RTF) |
| Per-build wall clock (D3) | 300 s hard timeout |
| Whole-proposal wall clock | 30 min hard timeout |
| Memory | ≤ 1 GiB per process |
| Processes | 1 at a time; no concurrency |
| Disk | ≤ 100 MiB (captured stdout + built binaries) |
| Retries | at most 1 per cell, infrastructure faults only, recorded |

## 9. Expected duration

D0 arm: **~6 runs ≈ 1 minute**. Full matrix with the D3 arm: build steps plus ~12 runs, well under 30 minutes. Cheap by design.

## 10. Stop conditions (abort)

Stop and record `ABORTED` if:

1. any run/build exceeds its timeout;
2. a run emits `FAIL_STEP` (exit 0 does not imply a clean run);
3. stdout has `\r` or is not strict UTF-8;
4. a checkpoint block is malformed (headers, 4,245 params, contiguity, duplicates, truncation);
5. `nan`/`inf` appears in any metric or parameter;
6. the engine hash changes mid-session;
7. a write outside the designated directories is detected;
8. (D3) the compiler identity cannot be recorded.

A D0 byte difference is a **finding**, not necessarily an abort: D0-N/D0-R are capped at the planned repeats, the difference is captured, and the claim is downgraded/reported rather than forced.

## 11. Evidence capture

Per run: raw stdout bytes + SHA-256; normalized stdout + SHA-256 (no `SEED_USED` expected on originals); parsed init/step/final lines; checkpoint headers + 4,245 params + reconstructed-vector SHA-256; wall time; peak memory; engine `--version`; OS/CPU. For D3: compiler version, command line, flags, built-binary SHA-256, and run-mode vs build-mode stdout comparison (hash equality, first differing line, parsed-value deltas).

Produce a determinism report stating the level actually established (D0 yes/no; D3 identical/different/unmeasured) and the exact bytes compared.

## 12. Frozen-artifact read-only attestation

- **Read** the two programs, `goose.exe`, and its docs only.
- **Write** only to the designated results and build directories.
- **Do not modify** the register, any evidence, datasets, tokenizers, model configs, checkpoints, frozen specs, or programs.
- Pre/post SHA-256 comparison of every referenced frozen artifact is a required acceptance step. Built binaries are transient and excluded from frozen-artifact claims.

## 13. Risks and rollback

| Risk | Mitigation / rollback |
|---|---|
| Overclaiming cross-machine reproducibility | Only D0 is claimed; D2/D4/D5 explicitly not claimed |
| Treating `goose check` as proof | Typecheck is documented as non-evidence |
| Assuming run == build | D3 is measured, not assumed; a difference is a valid finding |
| Build modifies workspace | Builds confined to a designated build dir; hashes recorded; delete dir to roll back |
| libm variance mistaken for program variance | Same machine/binary only; environment recorded |
| Checkpoint/parse error | Contract parser rejects malformed blocks and `FAIL_STEP` |
| Frozen artifact touched | Pre/post hash diff; abort on change |

**Rollback:** delete the designated results and build directories; no other state changes. Nothing outside those directories is written.

## 14. Explicit non-scope

No training beyond the fixed 300 steps; no endpoint claim; no pilot result; no benchmark; no calibration; no cross-machine, cross-version, or GPU claim. This characterizes reproducibility only.

## 15. Authorization requested

A **separate, explicit** authorization that:

- names this proposal;
- authorizes the **D0 arm** (6 runs minimum);
- states whether the **optional D3 arm** (build + 6 runs) is included, given it invokes a native compiler and creates derived binaries;
- fixes the results/build directories, resource limits, and stop conditions;
- confirms frozen artifacts are read-only.

It may be granted independently of the seed proposal, but both are prerequisites for A1. **No such authorization exists today.** `ODR-D-010` remains `NOT_GRANTED`, and this proposal executes nothing.
