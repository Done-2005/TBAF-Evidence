# Training Harness I/O Contract (Proposal)

**Task:** `D_PILOT_READINESS_CLOSURE_001`
**Date:** 2026-12-13
**Status:** **PROPOSED, NOT ADOPTED.** `ODR-D-006` is `PENDING`. This contract is a specification for an authorized pilot; no harness was run and no file was modified.
**Why it exists:** the original Stage D harness that parsed training stdout was **not preserved** (`STAGE_D_REPRODUCTION.md` says only "harness captures stdout"), and the seed patch adds a `SEED_USED=` line. Without a written contract, a parser can silently mis-read a run.

---

## 1. Boundary model

```
tokenizer wheel + corpus
        │  (encoding; Python adapters)
        ▼
interchange JSON  ──►  dataset JSON  ──►  embedded i64 arrays in train.goose
                                              │
                                              │  goose run <program>
                                              ▼
                                    stdout text (the only runtime output)
                                              │  (harness parse)
                                              ▼
                              run_record.json / ckpt.json / results.json
```

Two consequences drive the whole contract:

1. **The training program does no file I/O.** It cannot read a dataset, a config, a checkpoint, or a clock. Everything it consumes is compiled into the `.goose` file.
2. **The only runtime product is stdout text.** The checkpoint is emitted as `p.<i>=<value>` lines inside stdout; a harness must parse and persist it.

Therefore the **program hash is the runtime input identity**. Dataset and tokenizer hashes are *provenance* for that program, not runtime inputs. A tokenizer change cannot affect a run whose program hash is unchanged — but it also means a "new tokenizer" is only in effect after re-embedding, which changes the program hash.

## 2. Input identity (must be recorded before a run)

| Input | Path | Pinned value |
|---|---|---|
| Training program (NRTF) | `phase9/stage_d/logs/train_nrtf/train.goose` | `3e82f126a7af2351db82aad4343e57a5c31912f02a31e9ac5dd5e8748765dca3` |
| Training program (RTF) | `phase9/stage_d/logs/train_rtf/train.goose` | `d2760c5dd71633205a7c8042987b6758b828207b709beb3bb86a0b57d4b262ce` |
| Patched NRTF | `phase10/d_entry_remediation_001/patched/train_nrtf.seedparam.goose` | `02ac9aac52d011a5d3007d3dd0753f76a736d2ac08cc1652304500944bd10a79` |
| Patched RTF | `phase10/d_entry_remediation_001/patched/train_rtf.seedparam.goose` | `2cebd64d72f5e9a001eca2c9b140b7c9f194b942b327e29ac959661573976868` |
| Engine | `.../goose-v2026.5-windows-x64/goose.exe` | `7461be2d7417bfac6c6fe7abb05a14be5edaca3322e4d8c2dc8b57424f13dc01`, 8,796,672 bytes, `goose v2026.5 (runtime e5a0f153665a)` |
| Model config | `phase9/stage_d_completion/configs/model_benchmark_config.json` | `93f1f710dba5774fca4e9f8aca932c6b7c8c84c6e90b801f25d86042b3d620ac` |
| Corpus | `phase9/stage_d/datasets/corpus.json` | `869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc` |
| Split manifest | `phase9/stage_d_completion/datasets/split_manifest.json` | `b459970865f2ba63c850bbf77fdca9b23033c0b88c9414488cb7a4fbe383d8cf` |
| NRTF interchange | `phase9/stage_d/interchange/nrtf_encoded.json` | `c5b197e451fdfd57bf67ed777df34c93985539b43a9f869d5a30f675b13bf4c1` |
| RTF interchange (historical, quarantined) | `phase9/stage_d/interchange/rtf_encoded.json` | `2a6d30a7…` — **not authoritative** |
| RTF interchange (Cycle 2, provenance-verified, unapproved) | `.../cycle2/rtf_revalidation/rtf_interchange_cycle2.json` | `0c166bd23550038780906a1ba2eb49914f852cd80066c864028bcc7be4252e8b` |
| NRTF wheel | `nrtf-aww-cleanroom-prototype==0.1.0` | `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17` |
| RTF wheel | `relational_token_framework==0.2.2rc1` | `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64` |

Embedded-array identity (checked in `results/embedded_dataset_consistency.json`; source values in `results/data_lineage.json`):

| Pipeline | Split | Dataset SHA-256 | n | tokens |
|---|---|---|---|---|
| NRTF | train | `bddd9812…` | 251 | 2,259 |
| NRTF | val | `aafa9000…` | 54 | 518 |
| NRTF | test | `047b97fe…` | 55 | 524 |
| RTF | train | `aa6778cb…` | 251 | 6,638 |
| RTF | val | `ef5337bc…` | 54 | 1,494 |
| RTF | test | `ecd35140…` | 55 | 1,514 |

A run is **invalid** if the program hash differs from the pinned value for the declared pipeline, or if the embedded arrays do not equal the declared dataset hashes.

## 3. Encoding boundary

- **Before freeze:** Python adapters run the pinned tokenizer wheels over the pinned corpus, producing interchange JSON; dataset JSON is assembled in `split_manifest.json` document order; the integer arrays are embedded into the `.goose` source.
- **At freeze:** the program hash captures *all* of it. Nothing about the tokenizer is consulted again.
- **At run time:** no tokenizer, no encoding, no text. Only `i64` token ids and `i64` arrays.
- **Consequence:** text-level RTF/NRTF alignment cannot drift during a run. It is fixed by the program. Conversely, any tokenizer or encoding change requires a new embedding and therefore a new program hash, a new run record, and a fresh equivalence check.
- **Traceability:** each embedded array must be reproducible from `corpus.json` → `split_manifest.json` → interchange → dataset JSON. This chain is audited in `results/data_lineage.json` (`ALL_LINEAGE_OK True`) for every document, every split, and both pipelines.

## 4. Invocation

```
goose run <program> [-- <seed>]
```

- Original programs: no `--` argument; seed is the literal `42`.
- Patched programs: no argument → 42; `-- 42` → 42; `-- 43` → 43.
- `--` and everything after it belong to the program. `os.args()[0]` is the root file path; `a[1]` is the first user argument.
- Only one run at a time (proposed max parallelism 1). No shared temp directory, no concurrent output redirection to the same file.
- Invocation mode (`run` vs `build` vs `build --debug`) is part of the run record. The historical mode is unknown; a pilot must record its own.

## 5. stdout grammar

The program emits exactly these line classes. `print` concatenates with **no separator**, so the literals carry the spaces.

### 5.1 Initialization — exactly 1 line, first

```
init_train_loss=<float> init_train_acc=<float>
```

Computed on the **full train split** before any step. Recorded seed-42 NRTF value: `3.6973522498968374 / 0.0034860557768924302`; RTF: `3.7465631004498 / 0.017848755284170972`.

### 5.2 Step line — exactly 6, in order

```
step=<n> sample_loss=<float> train_loss=<float> train_acc=<float> val_loss=<float> val_acc=<float>
```

| `n` | Train-eval scope | Val-eval scope |
|---|---|---|
| 1 | first **64** train sequences | full val |
| 50, 100, 150, 200, 300 | first 64 train sequences | full val |

Important: the step-line `train_loss` is **not** full-train loss. Only the init line and the final line use the full train split. A parser or report that treats step-line `train_loss` as full-train loss is wrong.

### 5.3 Final lines — exactly 3, in order

```
final_train_loss=<float> final_train_acc=<float>
final_val_loss=<float> final_val_acc=<float>
final_test_loss=<float> final_test_acc=<float>
```

Computed on the **full** train / val / test splits after step 300.

### 5.4 Checkpoint block — exactly one

```
CKPT_BEGIN
ckpt.vocab=<int>
ckpt.seq=<int>
ckpt.d_model=<int>
ckpt.n_heads=<int>
ckpt.d_ff=<int>
ckpt.n=<int>
p.0=<float>
p.1=<float>
...
p.4244=<float>
CKPT_END
```

- 6 header lines, then exactly 4,245 parameter lines, then `CKPT_END`.
- Header values must be `37, 48, 16, 2, 32, 4245`.
- Parameter indices must be contiguous `0..4244`, each exactly once, in ascending order.
- Values are parameters **only**. No optimizer velocity, no step counter, no RNG state.

### 5.5 Optional line

```
SEED_USED=<int>
```

Present **only** in patched programs, immediately before the init line. Absence in an original run is correct. Presence in an original run is a program-identity failure.

### 5.6 Line counts

| Class | Count |
|---|---|
| `SEED_USED` | 0 or 1 |
| init | 1 |
| step | 6 |
| final | 3 |
| `CKPT_BEGIN` / `CKPT_END` | 1 / 1 |
| `ckpt.*` | 6 |
| `p.<i>=` | 4,245 |
| **total (original)** | **4,263** |
| **total (patched)** | **4,264** |

Verified against both preserved Stage D stdout files: 4,263 lines, 4,245 `p.` lines, `CKPT_END` at line 4,263 (`results/harness_artifact_consistency.json`).

### 5.7 Float text

Values are Goose's shortest round-trip text (fewest digits that read back, nearest, ties-to-even; `implementation.md:5894-5905`). This is the same rule as Python `repr` for a double. Parse with `float()` and compare strings first. Never re-format, round, or `%.17g` the captured text before hashing — that destroys the evidence.

### 5.8 stderr

The programs emit six pre-existing `redundant 'as f64'` warnings on stderr (1,679 bytes NRTF / 1,675 bytes RTF at Stage D). stderr is captured and hashed. Any **new** warning or any error is a failure to investigate; it does not necessarily invalidate the numbers, but it invalidates the run until explained.

## 6. Parser rules

1. Read stdout as bytes; decode UTF-8 strictly. A `\r` anywhere is a failure: the runtime writes stdout in binary mode with `\n` only (`implementation.md:5921-5925`).
2. Split on `\n`; drop exactly one trailing empty element. Do not `.strip()` lines (it would hide malformed output).
3. Match by **line prefix and fixed field order**, not by position in the file. `SEED_USED` may or may not be present; the rest is positional *within its class*.
4. Reject: unknown non-empty lines; duplicate init/final/CKPT_BEGIN/CKPT_END; wrong step set or order; any `ckpt.*` mismatch; parameter count ≠ 4,245; non-contiguous or duplicate indices; a second checkpoint block; a truncated trailing line.
5. Reject any run containing a `FAIL_STEP` line. The program prints `FAIL_STEP <step>` on forward/backward failure and **continues** (`train.goose:5143`), so exit code 0 does not imply a clean run.
6. Parse floats with Python `float()`; reject `nan`/`inf` in any metric or parameter unless the contract explicitly allows them (it does not).
7. Require `SEED_USED` to equal the declared seed in the run record.

## 7. Derived quantities (harness-computed, never program-computed)

| Quantity | Definition | Notes |
|---|---|---|
| Supervised tokens (run) | `sum(len(seq)-1)` over the sequences actually consumed in 300 steps (`si = step % 251`) | NRTF 2,412; RTF 7,656; ratio 3.1741× |
| Test target tokens | `sum(len(seq)-1)` over test split | NRTF 469; RTF 1,459 |
| Test source chars | characters of the 55 test documents | 2,103 (both pipelines, same documents) |
| Bits per character | `test_loss * test_target_tokens / test_source_chars / ln(2)` | NRTF 0.369695…; RTF 0.628654… |
| Parameter count | `4,245` from the layout, confirmed by checkpoint | reported, required |
| Token accuracy | program-emitted only | **never cross-tokenizer comparable** |

Cross-tokenizer rules: raw token accuracy is not comparable; per-token loss is not comparable; BPC is the only constructible common unit, and it must state the char denominator and the target-token numerator. If BPC is not approved (`ODR-D-003`), report no cross-tokenizer loss claim at all.

## 8. Evaluation cadence (fixed by the program, not the harness)

| Point | Train | Val | Test |
|---|---|---|---|
| init | full (251) | — | — |
| step 1 / 50 / 100 / 150 / 200 / 300 | first 64 | full (54) | — |
| final (after 300) | full (251) | full (54) | full (55) |

The harness does not choose, add, or skip evaluation points. If a different cadence is wanted, the program must change, and that is a new program hash and a new readiness cycle.

## 9. Checkpoint persistence

1. Extract the block between `CKPT_BEGIN` and `CKPT_END`.
2. Write `checkpoints/<pipeline>_ckpt.json` with `format`, `pipeline`, `vocab`, `seq`, `d_model`, `n_heads`, `d_ff`, `n`, `params`, and the source program hash.
3. Write a sidecar `<pipeline>_ckpt.sha256` containing the SHA-256 of the checkpoint file.
4. Verify `n == len(params) == 4245` and header values.
5. Record that the checkpoint is **params-only and non-resumable**.

The original converter is not preserved; this format is a proposed reconstruction consistent with the existing `nrtf_ckpt.json` / `rtf_ckpt.json` headers. If it differs from the historical converter, that is a disclosure item, not a silent normalization.

## 10. Failure and recovery rules

| Event | Handling |
|---|---|
| Non-zero exit | Run invalid; capture stdout/stderr; report. |
| `FAIL_STEP` present | Run invalid even if exit 0 and the rest parses. |
| Missing/extra line, count mismatch | Run invalid; do not "repair" the transcript. |
| `SEED_USED` ≠ declared seed | Run invalid. |
| Program hash ≠ pinned | Run invalid; not the declared experiment. |
| New stderr warning/error | Investigate; do not silently accept. |
| Wall-clock exceeds the approved stop criterion | Terminate; record as timeout; do not use partial output as a completed run. |
| Crash mid-run | No resume exists. Rerun from step 0 with the same seed; record as a rerun with reason. |
| Infrastructure rerun | Max 1 per cell (proposed), original evidence retained, rerun is not an independent seed. |
| Determinism failure | Pause; record both stdout hashes; no quality interpretation from affected runs. |

## 11. Required artifacts per run (proposed)

`run_record.json`, `program.sha256`, `config_resolved.json`, `provenance.json`, `train_stdout.log`, `train_stderr.log`, `train_stdout.sha256`, `train_stderr.sha256`, `eval_results.json`, `checkpoints/<pipeline>_ckpt.json`, `checkpoints/<pipeline>_ckpt.sha256`, `fresh_process_reload_check.json`, `resource_metrics.json`, `hashes.sha256`.

## 12. Contract acceptance tests (for the harness itself, before any pilot)

1. Parse both preserved Stage D stdout files → 4,263 lines, 4,245 params, 6 steps, 3 final lines, header 37/48/16/2/32/4245, init and final values equal `STAGE_D_RESULTS.json`.
2. Parse a patched transcript with `SEED_USED=42` → same result after stripping exactly that line; declared seed check passes.
3. Reject a transcript with `FAIL_STEP`, a duplicated step, a missing `p.17`, a `p.4245`, a second `CKPT_BEGIN`, and a `\r`.
4. Reconstruct the parameter vector from both checkpoints and match the published hashes `3abbcadb…` (NRTF) and `352c24e6…` (RTF).
5. Recompute BPC from parsed test loss and pinned char/token counts → NRTF `0.36969515916733664`, RTF `0.6286543348368893`.

Only a harness that passes 1–5 may be used for the pilot.

**Status:** contract `PROPOSED`; harness `NOT_BUILT`; adoption `PENDING` (`ODR-D-006`).
