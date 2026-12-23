# Goose Determinism Policy (Proposal)

**Task:** `D_PILOT_READINESS_CLOSURE_001`
**Date:** 2026-12-13
**Status:** **PROPOSAL ONLY.** This document recommends a determinism policy; it does not measure determinism, approve an endpoint, or authorize execution. `ODR-D-006` remains `PENDING`, `ODR-D-010` remains `NOT_GRANTED`.
**Rule of evidence:** determinism is **never** inferred from `goose check`, from "the code has no RNG", or from the fact that a typecheck passed. It is established only by repeated execution with byte comparison, or not claimed at all.

---

## 1. Scope

This policy covers the two Stage D-family training programs (`logs/train_nrtf/train.goose`, `logs/train_rtf/train.goose`) and their seed-parameterized variants, run single-process on one Windows x64 machine with the pinned `goose.exe` (`7461be2d…`, `goose v2026.5`, runtime `e5a0f153665a`). It does not cover GPU execution, multi-process orchestration, or cross-platform campaigns.

## 2. What the program itself makes deterministic

Static inspection of `train.goose` supports a strong *program-level* determinism argument:

| Property | Evidence |
|---|---|
| One initialization RNG, an explicit integer LCG | `fill_seeded` at `:708-716`: `st=(st*1103515245+12345)%2147483648`, `u=st/2147483648`, `(u*2-1)*0.1` |
| No other RNG | zero occurrences of `rand(`, `rand_int`, `rand_flt`, `rand_gaussian` |
| No dropout, no shuffle | training loop is `si = step % train_n` (`:5134`); no shuffle call exists |
| No time/clock dependency | zero occurrences of `time(`, `now(`, `clock` |
| Single-threaded | zero `thread_fn` / `thread_spawn` / `hardware_threads`; no explicit `simd` in source. (`goose build`'s C compiler may auto-vectorize elementwise loops; reductions are kept scalar, and run-mode TinyCC does not optimize.) |
| Fixed data order | dataset arrays embedded in the program; step→sample mapping is arithmetic |
| Fixed evaluation points | `step==0/49/99/149/199/299` (`:5146`), then full train/val/test (`:5152-5154`) |
| No file I/O during training | parameters and data are compile-time arrays; output is stdout |
| Fixed arithmetic order | source-order loops; no parallel reduction, no atomics, no reduction tree |

This means: **given the same initial vector, same program, same engine, and same machine state, the computation has no source of run-to-run variation.** That is an argument, not a measurement — see §6.

## 3. The engine-level facts that bound the argument

These are quotes/paraphrases from the pinned Goose v2026.5 documentation shipped beside the binary (`docs/command_line.md`, `docs/stdlib.md`, `docs/implementation.md`).

| Fact | Consequence |
|---|---|
| `goose run` compiles to C and executes via the embedded TinyCC, **without optimization** (`command_line.md:68-70,98-99`). | A run is an interpreter-class execution; timing is not representative, but arithmetic order is the source order. |
| `goose build` compiles the C optimized (`/O2` or `-O2`, `command_line.md:157`); `--debug` builds `-O0 -g`. | Run-mode and build-mode are **different code-generation paths**. Their numerical equality is plausible but must be measured, not assumed. |
| Float→text is the fewest digits that read back, nearest, ties-to-even, computed in integer arithmetic; "every backend prints the same text" (`implementation.md:5894-5905`). | **Text serialization is backend-stable.** A printed parameter can be compared as a string across engines without formatting noise. |
| `sqrt` is implemented in the runtime (`gs_sqrt`), "the same correctly rounded root as C" (`stdlib.md:1058-1060`). | `sqrt` is IEEE-correctly-rounded and stable. |
| `exp`, `log`, and the other errno-setting functions are **libm's own** functions under runtime names (`gs_exp`, …), marked as argument-only dependencies (`stdlib.md:1061-1066`). | **`exp`/`log` are the portability hole.** libm implementations are not required to be correctly rounded and can differ by platform/version. The softmax and cross-entropy use `exp`/`log`. |
| FP contraction (FMA fusion) is explicitly disabled for the whole translation unit (`#pragma clang fp contract(off)`, etc., `implementation.md:6330-6337`). | A multiply-add in source is not silently fused into an FMA on one machine and not another. This removes a classic source of last-bit divergence. |
| Float sums are deliberately not reassociated: "Floating-point addition is not associative, so clang keeps such a loop scalar" (`implementation.md:4481-4491`). | The summation order in the source is preserved through optimization. |
| `goose run` resolves `extern fn` C-library bindings only for C99 `<math.h>` functions (`command_line.md:100-102`). | The math the program uses resolves under `goose run`; no build is required for this program. |
| A program that starts threads must be built; `goose run` refuses it (`command_line.md:95-97`). | Not applicable here — the program starts no threads. |

## 4. Determinism levels (definitions)

| Level | Claim | Status here |
|---|---|---|
| **D0** | Same program, same binary, same machine, same invocation, two runs → identical stdout bytes | **Expected; unmeasured** |
| **D1** | Same as D0 but with the eval split files re-read (not applicable — data is embedded) | n/a |
| **D2** | Same binary + same invocation, **different machine** with the same OS/arch → identical | **Not guaranteed** (`exp`/`log` libm; CPU dispatch) |
| **D3** | `goose run` vs `goose build` (or `--debug`) → identical | **Unmeasured; plausible** (contraction off, order preserved) |
| **D4** | Different Goose version / different libm / different OS → identical | **Not guaranteed** |
| **D5** | GPU execution matches CPU | **No GPU path exists in this program; no claim is possible.** |

Any report must state which level it established. A D0 result must never be written up as D2/D4 reproducibility.

## 5. Checkpoint and recovery limits

| Property | Fact | Consequence |
|---|---|---|
| Checkpoint content | `CKPT_BEGIN`, 6 `ckpt.*` header lines, 4,245 `p.<i>=` lines, `CKPT_END` (`train.goose:5158-5166`) | Parameters only |
| Optimizer velocity | **not written** | Cannot resume SGD-with-momentum exactly |
| Step counter | **not written** | Cannot know where to resume |
| RNG state | not needed (no RNG after init) | Restart-from-seed is exact for initialization |
| Checkpoint cadence | final only (after all 300 steps) | A crash at step 299 loses the run |
| Persistence | stdout text, parsed by an external harness; the original parser is not preserved | Checkpoint interpretation depends on a reconstructed contract (`TRAINING_HARNESS_IO_CONTRACT.md`) |
| Inference reload | separate `infer.goose` reads params and reproduces forward evaluation | Reload is possible and was demonstrated in Stage D |
| Mid-run recovery | **impossible with the current checkpoint** | Recovery = rerun from step 0 with the same seed |

**Policy consequence:** for a bounded pilot, the only honest recovery unit is a **whole run**, not a checkpoint. A 300-step run is ~4 s (NRTF) to ~16 s (RTF) in the recorded environment, so restart-from-seed is cheap. Claiming "resumable" on the current checkpoint would be false. If resumability is later required, the program must be changed to emit optimizer velocity and step, and the change must be re-verified.

## 6. Mandatory evidence before any determinism claim

1. **D0 test:** two identical invocations, same machine, same binary, stdout+stderr captured to files, `sha256` of normalised stdout compared. (The seed plan's cells C1a/C1b, C2a/C2b, C4a/C4b, C9a/C9b do this.)
2. **Environment record:** binary hash, invocation mode, OS build, CPU model, RAM, locale, `GS_*` environment variables (none expected), and working directory.
3. **Text-level comparison**, not float tolerance, for D0/D3. Because float text is backend-stable, a byte mismatch is a real numerical difference, not formatting.
4. **Tolerance only for D2/D4**, if such a claim is ever wanted: pre-register the metric and tolerance *before* seeing results; report deltas, not just pass/fail. Default position: **do not make D2/D4 claims at all.**
5. **Negative control:** seed 43 must differ from seed 42 (the seed plan's E3). If two different seeds produce identical output, the seed plumbing is broken and "determinism" is actually "seed insensitivity".

## 7. Proposed policy statements

These are proposed for owner adoption under `ODR-D-006`; none is in force.

- **P-DET-01.** A result is **reproducible** only if a second run on the same machine, binary, invocation mode, and inputs produces byte-identical normalised stdout and identical stderr. Anything weaker is "consistent to a tolerance", and must be labelled as such.
- **P-DET-02.** No cross-machine or cross-engine-version bitwise claim is permitted. Report such comparisons as deltas with a pre-registered tolerance, or not at all.
- **P-DET-03.** Every run record must include the engine hash, invocation mode (`run`/`build`/`build --debug`), OS build, CPU model, and program hash. A run missing any of these is invalid.
- **P-DET-04.** `SEED_USED=` must be captured and checked against the run record. A run whose declared seed and printed seed disagree is invalid.
- **P-DET-05.** Determinism is established by execution, never by `goose check`, lint, static reading, or the absence of an RNG call. `goose check` is a necessary gate, not evidence of determinism.
- **P-DET-06.** Checkpoints are declared **parameters-only and non-resumable**. Recovery is a full rerun from step 0 with the same seed. "Resume" must not appear in a run record.
- **P-DET-07.** No GPU, multi-thread, or SIMD claim is permitted for this program. It uses none of them.
- **P-DET-08.** If a determinism test fails, execution pauses; the failure is recorded with both stdout hashes; no model-quality interpretation is made from the affected runs.
- **P-DET-09.** A rerun after infrastructure failure is a **new run**, not a continuation. It keeps the same seed and is recorded as a rerun with a reason; the original run and its evidence are retained.
- **P-DET-10.** Cross-pipeline comparison is token-budget and source-budget descriptive only; determinism of one pipeline says nothing about the other pipeline's numerics.

## 8. Residual uncertainty (explicit)

- D0 has **not** been measured. The argument in §2 is strong but is not a measurement.
- The historical Stage D invocation mode (`goose run` vs built executable) was **not preserved**, so it is not known which code path produced the preserved numbers.
- The libm used by `goose.exe` on the target Windows machine is not pinned as a separate artifact; only the executable hash is pinned.
- Cross-machine behaviour of `exp`/`log` is a real, documented-by-analogy risk; this policy treats it as unmeasured and therefore unclaimable.
- `fill_seeded`'s `%` on negative products: the program takes the absolute value after the modulus (`:711-712`), which is deterministic in Goose's Euclidean `%`; no signed-remainder ambiguity exists in this runtime.

## 9. Conclusion

**Proposed status: `DETERMINISM_POLICY_PROPOSED`, evidence `D0_UNMEASURED`.**

The program is deterministic *by construction* in every source-level sense that can be checked statically: fixed LCG, no post-init RNG, no shuffle, no time, no threads, fixed order. The engine's float text is backend-stable and FMA contraction is disabled. The two things that could still break bitwise reproducibility are (a) the libm `exp`/`log` implementation and (b) the unmeasured `goose run` vs `goose build` code path. Both are cheap to test and neither may be assumed.

No determinism claim is made by this document.
