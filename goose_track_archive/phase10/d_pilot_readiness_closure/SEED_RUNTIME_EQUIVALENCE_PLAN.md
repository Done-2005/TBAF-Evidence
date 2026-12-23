# Seed Runtime Equivalence Plan

**Task:** `D_PILOT_READINESS_CLOSURE_001`
**Date:** 2026-12-13
**Purpose:** define the exact, pre-registered procedure that would prove the seed-parameterized training programs are runtime-equivalent to the originals at seed 42, differ correctly at seed 43, and are repeatable.
**Execution status:** **NOT EXECUTED.** `ODR-D-010 = NOT_GRANTED`. This document is a procedure and an expected-value register, not a result.

---

## 1. What is being tested

The remediation patch changed 7 lines per file and nothing else (`SEED_PATCH_VERIFICATION.md` §3):

```diff
+import os;
-    var p = tf_init_params(cfg, 42);
+    var seed:i64 = 42;
+    let a = args();
+    if a.len > 1 { let s, ok = parse_int(a[1]); if ok { seed = s; } }
+    print("SEED_USED=", seed);
+    var p = tf_init_params(cfg, seed);
```

`goose check` proves the patch **typechecks** with warning parity (exit 0, 6 pre-existing warnings). It proves nothing about runtime. Four runtime claims must be established:

| ID | Claim | Falsified if |
|---|---|---|
| E1 | patched default (no argument) ≡ original at seed 42 | init line or any parameter differs |
| E2 | patched `-- 42` ≡ patched default | outputs differ |
| E3 | patched `-- 43` ≠ seed 42, and is itself repeatable | identical to 42, or two runs at 43 differ |
| E4 | seeds 44–46 are supplied correctly and are internally repeatable | `SEED_USED` wrong, or init values differ from prediction |

The initialization is *statically predicted* here, so E1–E4 are not open-ended: there is a pre-registered expected value for every seed, and the recorded Stage D seed-42 init line has already been reproduced exactly by an independent scalar reimplementation (§4). A runtime run either matches or it does not.

## 2. Preconditions (all must hold before the first run)

1. **Authorization:** a recorded decision permitting the bounded pilot, including this test. Today: absent. `ODR-D-010` is `NOT_GRANTED`.
2. **Engine pinned:** `goose.exe` SHA-256 `7461be2d7417bfac6c6fe7abb05a14be5edaca3322e4d8c2dc8b57424f13dc01`, 8,796,672 bytes, `goose v2026.5 (runtime e5a0f153665a)`. Record the invocation mode (`goose run` vs a built executable); the historical Stage D invocation mode was **not preserved** and is itself an open question.
3. **Programs pinned:**

   | Program | SHA-256 |
   |---|---|
   | original `logs/train_nrtf/train.goose` | `3e82f126a7af2351db82aad4343e57a5c31912f02a31e9ac5dd5e8748765dca3` |
   | original `logs/train_rtf/train.goose` | `d2760c5dd71633205a7c8042987b6758b828207b709beb3bb86a0b57d4b262ce` |
   | patched `train_nrtf.seedparam.goose` | `02ac9aac52d011a5d3007d3dd0753f76a736d2ac08cc1652304500944bd10a79` |
   | patched `train_rtf.seedparam.goose` | `2cebd64d72f5e9a001eca2c9b140b7c9f194b942b327e29ac959661573976868` |

4. **Data pinned:** the arrays are embedded in the program; their source hashes are `nrtf_train bddd9812…`, `rtf_train aa6778cb…` etc. (`results/embedded_dataset_consistency.json`). No dataset file is read at run time.
5. **Machine pinned:** record OS build, CPU model, RAM, and the `goose` binary hash. Same physical machine for every run in the equivalence matrix.
6. **Output capture:** stdout and stderr to separate files, binary mode, no newline translation, no truncation. Time each run.

## 3. Test matrix

Every cell is one fresh process. `N` = NRTF program, `R` = RTF program, `O` = original, `P` = patched.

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
| C11 | N patched | `-- 4x` (malformed) | 1 | documents the silent-fallback behaviour (§8); not an acceptance test |

19 runs (2+2+1+2+3+1+1+1+2+3+1). At the recorded Stage D durations (NRTF ≈ 4.2 s, RTF ≈ 15.7 s per 300-step run) the whole matrix is roughly **3 minutes of compute**, plus hashing. This is cheap by design.

Canonical commands (per `command_line.md:32-33,55-57`):

```
goose run <program>                    # default seed
goose run <program> -- 42              # a[1] = "42"
goose run <program> -- 43
```

Everything after `--` belongs to the program; `os.args()` makes argument 0 the root file path, so `a[1]` is the first user argument and `parse_int(a[1])` yields `(43, true)`.

## 4. Pre-registered expected values

These are computed statically from `train.goose:117-129,684-730` by `tools/predict_seed_init.py` and `tools/predict_seed_runs.py`, and written to `results/seed_expectations.json`. They are **not** runtime results.

### 4.1 Initialization fingerprints (static predictor identity)

Fingerprint = `sha256(",".join(format(v, ".17g") for v in the 4245-element init vector))`, computed over the **predicted** vector.

**Important:** this fingerprint is **not directly observable in the current program's stdout.** The program prints parameters only once, at the *end* of training (`CKPT_BEGIN` / `p.<i>=` / `CKPT_END`), and those are trained values, not initialization values. The fingerprint is a static identity of the predictor — useful to detect predictor drift and to cross-check the seed derivation — not a runtime acceptance value. The observable runtime fingerprint of the initialization is the `init_train_loss` / `init_train_acc` line in §4.2, and that is what the runtime test checks.

| Seed | Predicted init-vector SHA-256 |
|---|---|
| 42 | `4c89606177bfc06517833d80608249f125d096e80d331f001035046b64109b31` |
| 43 | `faf687736b33465f444a8ab70fd4e8b6d1ce3e4bb6bb2b4a7fc490cce814443c` |
| 44 | `43afa5b5ccb2acc900c7e3fa9a2c55c62dbcaa4bc7124578b87b8474a211983a` |
| 45 | `19fc386997f58fbe61d15dcd90b7fd3c32c4a9a3db9faa9ed164620562997aa0` |
| 46 | `c21943fd70ad9a4818467c75e58382b9e94aaa9b3a4991b74d6c050671b21935` |

Note the text caveat: Goose prints the **shortest** round-trip text (`-0.08076561614871025`), while `.17g` prints `-0.080765616148710251` for the same double. Any comparison must parse to `float` first. Never compare the printed shortest text to a `.17g` string.

### 4.2 Expected `init_train_loss` / `init_train_acc`

| Seed | NRTF loss | NRTF acc | RTF loss | RTF acc |
|---|---|---|---|---|
| 42 | `3.6973522498968374` | `0.0034860557768924302` | `3.7465631004498` | `0.017848755284170972` |
| 43 | `3.6816928419073367` | `0.035856573705179286` | `3.6389835846891043` | `0.035540942539533424` |
| 44 | `3.674059306863076` | `0.00398406374501992` | `3.7319144000955604` | `0.055425082198215125` |
| 45 | `3.5577161339228436` | `0.03884462151394422` | `3.6478082625287853` | `0.004697040864255519` |
| 46 | `3.652500638971339` | `0.00149402390438247` | `3.615675521158388` | `0.026929700955064976` |

The seed-42 rows are **already confirmed against the preserved Stage D stdout**: `init_train_loss=3.6973522498968374 init_train_acc=0.0034860557768924302` (NRTF) and the corresponding RTF line. An independent scalar reimplementation of the forward pass reproduces both with `abs_delta = 0.0` (`results/seed_init_forward_check.json`, verdict `INIT_VECTOR_VALIDATED`). That validates the predictor, the parameter layout, the data order, and the forward semantics **without executing Goose**.

### 4.3 Static init-vector canaries (not runtime-observable)

These are values of the **predicted initialization** at selected offsets. They are recorded so the predictor can be re-run and compared offline. They are **not** values to look for in the program's stdout: the only parameters printed are the post-training checkpoint, and those differ.

| Offset | Seed 42 (`.17g`) | Seed 43 (`.17g`) |
|---|---|---|
| `p.0` | `-0.080765616148710251` | `0.022007249761372805` |
| `p.591` | `-0.082195857632905253` | `0.014156987890601158` |
| `p.592` | `0.022007249761372805` | `-0.075219884328544151` |
| `p.1359` | `0.068128423020243647` | `-0.084368391614407304` |
| `p.1360` (ln1g) | `1` | `1` |
| `p.1376` (ln1b) | `0` | `0` |
| `p.1392` (wq) | `-0.075219884328544151` | `0.027552981581538918` |
| `p.2480` (ln2g) | `1` | `1` |
| `p.3616` (w1) | `-0.05858268886804581` | `0.044190177042037253` |
| `p.4244` (bvocab) | `0` | `0` |

Full lists for seeds 42–46 are in `results/seed_expectations.json`. Compare numerically, never as raw text.

**Structural cross-check already available:** `p.0` at seed 43 equals `p.592` at seed 42, because both are the first draw of `fill_seeded(..., seed+2)`. The same stream-shift relation holds at every seed boundary. This is strong evidence the predictor models `fill_seeded` exactly, including the `seed+n` offset per region.

## 5. Comparison procedure

For each pair being compared, normalise and compare in this order. Stop at the first failure.

1. **`SEED_USED` line.** Patched runs must print exactly one `SEED_USED=<n>` line with no space (`print` concatenates). Original runs have none. Strip exactly this line before comparing a patched run to an original; never strip it from a patched-vs-patched comparison.
2. **Init line.** Exactly one line matching `^init_train_loss=(\S+) init_train_acc=(\S+)$`. Parse with Python `float()` (shortest round-trip text; exact). Compare to §4.2 by exact string first, then by `float` equality.
3. **Step lines.** Exactly 6 lines, in order, with `step` = 1, 50, 100, 150, 200, 300. Compare every printed field as strings.
4. **Final lines.** Exactly 3, in order: `final_train_*`, `final_val_*`, `final_test_*`.
5. **Checkpoint block.** Exactly one `CKPT_BEGIN`, one `CKPT_END`, the 6 header lines (`ckpt.vocab/seq/d_model/n_heads/d_ff/n`), and exactly 4,245 `p.<i>=<value>` lines, `i` contiguous `0..4244`.
6. **Parameter vector.** Reconstruct in index order and hash `",".join(values)`. Compare hashes **and** per-index strings.
7. **Whole-file hash.** `sha256` of the normalised stdout (§5.1–§5.5 rules applied). This is the primary repeatability evidence.
8. **stderr.** Capture, hash, and check it is the 6 known `redundant as f64` warnings; any new warning fails the run.

Recommended parser: reuse the field extraction already written for `tools/verify_harness_artifacts.py` so the equivalence test and the harness contract agree.

## 6. Acceptance criteria

The patch is **runtime-equivalent and accepted** only if *all* hold:

- **A1 (E1, NRTF):** C2 default normalised stdout hash == C1 original hash; init line and all 4,245 params identical.
- **A2 (E1, RTF):** C7 == C6, same rule.
- **A3 (E2):** C3 == C2 (NRTF) and C8 == C7 (RTF), including the `SEED_USED=42` line.
- **A4 (repeatability):** C1a == C1b, C2a == C2b, C4a == C4b, C9a == C9b (byte-identical normalised stdout).
- **A5 (E3):** C4 prints `SEED_USED=43`, its init line equals §4.2 seed 43 (float equality; string equality reported separately), and it differs from C2 in at least one printed parameter (preferably `p.0`). A seed change that alters only the `SEED_USED` label but not the init line and not the final parameters is a **seed-plumbing failure**. Same rule for C9 vs C7. Note §4.1's init-vector hash is **not** an acceptance value — it is not printed by the program (§4.1).
- **A6 (E4):** seeds 44/45/46 each print the right `SEED_USED`, their init lines equal §4.2 (float), their final parameter vectors are mutually distinct, and at least one non-42 seed is repeated byte-identically. Running every seed twice is optional. §4.1 fingerprints are checked only as a static predictor re-run, not against stdout.
- **A7 (determinism prerequisite):** at least one seed × pipeline pair is byte-identical across two runs. Without this, "repeatable seeds" cannot be claimed and the pilot's determinism gate stays closed.

Failure of any of A1–A6 **rejects** the patch. Failure of A7 does not reject the patch but **blocks the determinism gate** and must be reported as `DETERMINISM_NOT_ESTABLISHED`.

## 7. Resulting model state — what is compared, and what is not

Compared: the initialization as observed through the `init_train_loss` / `init_train_acc` line (the program does not print the initial vector), all printed step/final metrics, and the final 4,245-parameter vector. Those are the complete externally observable state of this program.

Not comparable: **intermediate** optimizer state. The program does not print velocity or step counters, and the checkpoint is params-only. So the test can prove "same starting point + same code + same data ⇒ same final params and same printed trajectory"; it cannot prove the trajectory is identical at unprinted steps. That is sufficient for equivalence of the patch (which touches no training-loop line), but it is **not** a resumability proof.

## 8. Malformed-argument behaviour (known risk, documented not fixed)

`if a.len > 1 { let s, ok = parse_int(a[1]); if ok { seed = s; } }` means a non-parsing argument **silently leaves the seed at 42**. Cell C11 records this. It is not an acceptance failure of the patch, but it is an operational hazard: a typo such as `-- 4x` would run seed 42 while the run record says "4x". The recommended (not applied) hardening is to `exit(2)` on a non-parsing argument, so a typo cannot masquerade as a seed. This is a proposal for the owner; it changes the patch and therefore would require a fresh equivalence test.

## 9. Required record per run

`run_record.json` with: cell id, program path + SHA-256, engine path + SHA-256 + version, invocation mode, argv, OS build, CPU, RAM, start/end UTC, wall-clock seconds, exit code, stdout path + SHA-256, stderr path + SHA-256, `SEED_USED` parsed, init line parsed, parameter-vector hash, and pass/fail per §6.

## 10. What this plan does not authorize

- It does not execute anything.
- It does not accept the patch. Acceptance is an owner act after A1–A7.
- It does not establish cross-machine reproducibility; see `GOOSE_DETERMINISM_POLICY.md`.
- It does not touch the originals. C1 and C6 run the preserved `train.goose` files as-is; the patched files remain in `phase10/d_entry_remediation_001/patched/`.

**Status:** procedure `READY`; expected values `PRE_REGISTERED`; execution `HELD`; patch `NOT_ACCEPTED`.
