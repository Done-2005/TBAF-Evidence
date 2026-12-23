# Goose Engine Identity and Determinism Review

**Task:** `D_REMEDIATION_INDEPENDENT_VERIFICATION_001`
**Scope:** engine executable identity (`7461BE2D…`), version, provenance, interfaces, determinism guarantees/limits, and whether the engine can support the proposed controlled campaign
**Method:** independent `Get-FileHash`, size, and version query; cross-check against the Phase 9 acquisition receipt; read of the shipped docs for interface and determinism statements.
**Verdict:** **Identity CONFIRMED and provenance good. Determinism UNPROVEN.** Typecheck success is **not** evidence of determinism.

---

## 1. Executable identity

| Property | Value |
|---|---|
| Path | `phase9/continuation/compiler/install/goose-v2026.5-windows-x64/goose.exe` |
| SHA-256 | `7461BE2D7417BFAC6C6FE7ABB05A14BE5EDACA3322E4D8C2DC8B57424F13DC01` |
| Size | 8,796,672 bytes |
| Version | `goose v2026.5 (runtime e5a0f153665a)` |

Commands run:

```
Get-FileHash -LiteralPath <goose.exe> -Algorithm SHA256
(Get-Item -LiteralPath <goose.exe>).Length
& <goose.exe> version
```

Output matched the remediation's reported prefix `7461BE2D…` exactly.

## 2. Provenance

`phase9/continuation/compiler/compiler_acquisition_receipt.json` records:

```
release:            v2026.5
asset_name:         goose-v2026.5-windows-x64.zip
asset_url:          https://github.com/aardappel/goose/releases/download/v2026.5/goose-v2026.5-windows-x64.zip
asset_digest:       sha256:2dbf66970368896cd02c2f04c1cd0a722d4a0bd11cc30b178aff2e825c2842aa
downloaded_zip_sha256: 2dbf6697... (matches)
sha256sums_digest:  sha256:78d089cd385b6a82bdad42c9988ea76916a8fbac562d57bd996ff206f5322a1d
downloaded_sha256sums_sha256: 78d089cd... (matches)
```

`phase9/continuation/compiler/compiler_identity_and_env.json` records:

```
compiler_path: <the same path>
compiler_version_output: "goose v2026.5 (runtime e5a0f153665a)"
os: Microsoft Windows NT 10.0.26300.0 ; arch: AMD64
```

So the engine is a pinned upstream release whose archive hash was verified at acquisition, and the executable's own hash is now recorded here. This is adequate **identification**. It is **not** an approval record (`ODR-D-009` is still `PENDING`).

## 3. Relevant interfaces

From `docs/command_line.md`:

| Interface | Meaning | Lines |
|---|---|---|
| `goose run file.goose [-- program args...]` | Compile and run in-process; `goose file.goose` is the same | 32-39 |
| `goose build file.goose` | Build an executable using a C compiler on the machine | 39, 125-133 |
| `goose check file.goose` | Parse/typecheck only; runs nothing | (used throughout) |
| `-- program args...` | Everything after `--` belongs to the program | 57 |
| `args()` | Indexable; **argument 0 is the program path** | 74-75, 82; `stdlib.md:1160` |
| `goose run` | Compiles to C and compiles that C **in memory with TinyCC** | 68 |
| Threads | A program that starts threads **must be built**; `goose run` refuses it (TinyCC cannot place thread-local storage) | 95-97 |

Two consequences for this campaign:

1. **`goose run` is the only viable execution path.** `compiler_identity_and_env.json:8` records that no C compiler is present (`cannot find a C compiler ... install Visual Studio with C++ or LLVM, or set GOOSE_CC`), so `goose build` cannot run. This matches the recorded blocker "C compiler absent → no `goose build` timing".
2. **The training program is single-threaded.** It uses no `thread_fn`/thread primitives, so the `goose run` thread restriction does not apply. The engine can execute the program (it did in Stage D).

## 4. Determinism — what is and is not guaranteed

### 4.1 No documented guarantee

I searched the shipped docs for `determinis`, `reproducib`, `thread`, `random`, `floating`, `f64`, `NaN`. There is **no** statement that the engine guarantees bitwise-reproducible floating-point execution. The only "deterministic" mention is about the language-server test (`docs/testing.md:23`), unrelated to numeric execution.

### 4.2 Static argument that the *program* is deterministic in principle

The training program (`phase9/stage_d/logs/train_nrtf/train.goose`) has:
- no post-initialization RNG (no `rand`, no dropout, no shuffle);
- no threads (`goose run`-compatible);
- no time/date input;
- fixed data order (`si = step % train_n`, `:5134`);
- all arithmetic in `f64` with loop-ordered reductions.

Given the same executable, same program text, same inputs, same machine, and same runtime, this **should** be bitwise repeatable.

### 4.3 Remaining determinism risks

1. **Transcendental functions.** The program calls `exp`, `log`, `sqrt` (e.g. `:273, 317, 330, 507, 533, 780, 861-862, 1021`). Their last-bit results come from the platform's math library and can differ across libc/CPU/compiler-version combinations. **Same machine + same build = likely identical; different machine = not guaranteed.**
2. **TinyCC codegen.** `goose run` compiles with the bundled TinyCC. The same `goose.exe` carries the same TinyCC, so this is stable *for this executable*, but it is not separately versioned in the run output.
3. **Environment.** CPU (SSE/AVX paths), OS, and locale are not recorded per run. The acquisition receipt records OS/arch at install time, not per run.
4. **No per-run environment capture.** Stage D's `STAGE_D_REPRODUCTION.md:10` says only "with Goose v2026.5"; per-run hardware/OS/libm versions are not captured.

### 4.4 Why typecheck cannot establish determinism

`goose check` only parses and typechecks. It executes nothing, allocates no tensors, and evaluates no `exp`/`log`. A successful check says nothing about numeric repeatability. Determinism must be established by **repeated identical runs compared byte-for-byte** (stdout and, where applicable, checkpoint hashes).

## 5. Can the engine support the proposed controlled campaign?

**Technically, yes, with conditions:**

| Requirement | Assessment |
|---|---|
| Execute the training program | Yes — Stage D already ran it; `goose run` works; single-threaded so no build needed |
| Parameterize seeds 43–46 | Yes — `args()` + `parse_int` patch typechecks (runtime unproven; see `SEED_PATCH_VERIFICATION.md`) |
| Capture outputs | Only via stdout (no general file I/O; harness-mediated) — requires a formal I/O contract |
| Bitwise-repeatable runs | Plausible within one pinned machine; **unproven**; needs an authorized repeat test |
| Cross-machine reproducibility | **Not guaranteed** (libm/TinyCC/CPU); must be scoped out or measured |
| Parallel speedup measurement | No — threads need `goose build`, which needs a C compiler that is absent |
| GPU / large-scale training | No — CPU-only f64, 4,245-parameter model |

So the engine is **capable of the bounded pilot**; the gates are **authorization, the I/O contract, and an empirical determinism test**, not engine capability.

## 6. Minimal determinism test (proposed, NOT executed)

Under authorization, run the same program with identical inputs twice on the same machine and compare:
1. stdout byte-for-byte;
2. checkpoint parameter vectors bit-for-bit (or hash);
3. a second pair after a fresh process;
4. (optional) a third pair under a documented CPU-affinity / no-other-load condition.

Pass criterion: all pairs identical. If any differ, record the divergence and decide whether to pin the environment more tightly or relax to a documented tolerance. This test is explicitly **not** part of this verification task and was not run.

## 7. Uncertainty

- Identity is exact and reproducible.
- Determinism is a property that cannot be established statically; the strongest statement supported here is "the program contains no stochastic operations, so determinism reduces to engine/libm stability, which is undocumented and unmeasured."
- The engine's approval status (`ODR-D-009`) is unchanged and `PENDING`.

**Status:** engine identity `CONFIRMED`; provenance `CONFIRMED`; determinism `UNPROVEN`; campaign support `CONDITIONAL` on authorization + I/O contract + determinism test.
