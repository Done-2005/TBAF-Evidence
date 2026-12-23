# Seed Parameterization — Independent Verification (C-5)

**Task:** `D_REMEDIATION_INDEPENDENT_VERIFICATION_001`
**Scope:** C-5 — original hard-coded seed, parameterized implementation, seed-42 behavioral preservation, seeds 43–46 supply, hidden random state, and whether `goose check` is sufficient
**Method:** independent line-level diff and reverse-patch reconstruction; statically re-derived argument semantics from the Goose docs; separately re-ran `goose check` on both patched files **and** both originals for warning parity; scanned for every randomness/time primitive.
**Verdict for C-5:** **Structural patch CONFIRMED. Runtime equivalence NOT TESTED** (would require executing training, which is outside this task's boundaries). The patch remains **UNAPPROVED** pending a runtime equivalence test and an I/O-contract acceptance.

---

## 1. Original implementation (frozen)

| File | Line | Code |
|---|---|---|
| `phase9/stage_d/logs/train_nrtf/train.goose` | 5126 | `var p = tf_init_params(cfg, 42);` |
| `phase9/stage_d/logs/train_rtf/train.goose` | 11471 | `var p = tf_init_params(cfg, 42);` |

`main()` begins at `:5124` / `:11469`; the seed is a literal argument to `tf_init_params`; there is no `args()` plumbing (`uses_os_args: false` per `results/model_identity_result.json`).

Original file hashes:

| File | SHA-256 | Bytes |
|---|---|---|
| `train_nrtf/train.goose` | `3e82f126a7af2351db82aad4343e57a5c31912f02a31e9ac5dd5e8748765dca3` | 103,032 |
| `train_rtf/train.goose` | `d2760c5dd71633205a7c8042987b6758b828207b709beb3bb86a0b57d4b262ce` | 190,789 |

## 2. Patched implementation

Files:
- `phase10/d_entry_remediation_001/patched/train_nrtf.seedparam.goose` — SHA-256 `02ac9aac52d011a5d3007d3dd0753f76a736d2ac08cc1652304500944bd10a79`, 103,189 bytes.
- `phase10/d_entry_remediation_001/patched/train_rtf.seedparam.goose` — SHA-256 `2cebd64d72f5e9a001eca2c9b140b7c9f194b942b327e29ac959661573976868`, 190,946 bytes.

Patched `main()` head (identical in both files, offset by file):

```
5127 / 11472 :     var seed:i64 = 42;
5128 / 11473 :     let a = args();
5129 / 11474 :     if a.len > 1 { let s, ok = parse_int(a[1]); if ok { seed = s; } }
5130 / 11475 :     print("SEED_USED=", seed);
5131 / 11476 :     var p = tf_init_params(cfg, seed);   (was: tf_init_params(cfg, 42))
```

plus one added import at line 3: `import os;`.

## 3. Reverse-patch proof (the diff is exactly the seed interface)

I reversed the patch textually and compared to the original byte-for-byte.

- `results/seed_patch.json` → `files.nrtf.patch_reverses_to_original = true`, `files.rtf.patch_reverses_to_original = true`.

Exactly **7 changed lines** per file:

```
+import os;
-    var p = tf_init_params(cfg, 42);
+    var seed:i64 = 42;
+    let a = args();
+    if a.len > 1 { let s, ok = parse_int(a[1]); if ok { seed = s; } }
+    print("SEED_USED=", seed);
+    var p = tf_init_params(cfg, seed);
```

No training-loop, model, data, or optimizer line was touched. `results/seed_patch.json` → `all_only_seed_interface = true`.

## 4. Seed-42 preservation and seeds 43–46

- **Seed 42 as default:** `var seed:i64 = 42;` is unchanged when no argument is supplied, and `p = tf_init_params(cfg, seed)` then equals `tf_init_params(cfg, 42)`. The initialization path (`:708-728`) consumes only `seed`, so seed 42 reproduces the original initialization **provided the runtime behaves identically** (§7).
- **Seeds 43–46:** supplied as `goose run train_nrtf.seedparam.goose -- 43`. Argument semantics are confirmed by the engine docs:
  - `docs/command_line.md:32-33`: `goose <command> file.goose [options] [-- program args...]`; `:57` "Everything after `--` belongs to the program being run"; `:74-75` "The `os` module gives them to the program, with argument 0 being the root file's path as it was given"; `:82` `let a = args(); // a[0] is the program`.
  - `docs/stdlib.md:1160`: `fn args() -> u8[:][>..] // indexable; argument 0 is the program`.
  - `docs/stdlib.md:431`: `fn parse_int(s: u8[:], base: i64 = 10) -> i64, bool`; `:80` "Two-outcome scalars return a trailing `bool`: `let v, ok = parse_int(s);`".
  
  Therefore `a[1]` is the first user argument, and `parse_int(a[1])` yields `(43, true)`, setting `seed = 43`. Indexing is correct.
- **Seeds 43–46 change only initialization:** the seed flows only into `tf_init_params`; there is no post-init use of `seed` (see §5). So 43–46 produce different initial weights and otherwise the same trajectory.

## 5. Hidden random state — none after initialization

I scanned both original and patched sources for `random`, `rand(`, `randi`, `dropout`, `shuffle`, `time(`, `now(`, `seed`. Every hit is one of:

- the deterministic LCG initializer (`:117-120`, `:708-728`);
- `fill_seeded` calls that consume `seed+n`;
- the new `seed` plumbing lines.

There is **no** call to a system RNG, no dropout, no data shuffling (the loop uses `si = step % train_n`), and no time/date dependency. So:
- initialization is deterministic given `seed`;
- training is deterministic given `p0`, data, and code;
- **no RNG state ever needs to be saved or restored.**

This is why the "missing RNG state" framing in the remediation is not the real resume gap; the real gaps are optimizer velocity and step counter (`MODEL_AND_CHECKPOINT_VERIFICATION.md` §5).

## 6. Typecheck is necessary but not sufficient

I re-ran `goose check` myself (parse/typecheck only; it runs nothing):

```
goose.exe <check> patched/train_nrtf.seedparam.goose  -> EXIT_CODE=0, 6 warning lines
goose.exe <check> patched/train_rtf.seedparam.goose   -> EXIT_CODE=0, 6 warning lines
```

For **warning parity** I also checked the originals:

```
goose.exe <check> logs/train_nrtf/train.goose         -> EXIT_CODE=0, 6 warning lines
goose.exe <check> logs/train_rtf/train.goose          -> EXIT_CODE=0, 6 warning lines
```

The 6 warnings are **pre-existing** (redundant `as f64` warnings) and unchanged by the patch. `goose check` therefore confirms:
- the added `import os;` resolves;
- `args()` and `parse_int()` resolve with the used signatures;
- the `if`/`let` tuple-destructuring syntax is accepted;
- no new diagnostics.

It does **not** confirm runtime behavior: that `a[1]` receives `43` at run time, that `seed` is actually consumed before any model work, that the printed `SEED_USED=` value matches, or that seed 42 reproduces the original loss trajectory. Those require executing the program, which this task is forbidden to do.

`goose check` output is recorded in `phase10/d_entry_remediation_001/results/goose_check_seedparam.log`; my independent run confirms exit 0 and warning parity.

## 7. Runtime equivalence — required, not yet performed

The seed patch should not be accepted until an authorized test establishes all of:

1. `goose run train_nrtf.seedparam.goose` (no argument) prints `SEED_USED=42` and reproduces the original `train.goose` outputs (at minimum `init_train_loss=3.6973522498968374` for NRTF and the original RTF init value), bit-for-bit.
2. `goose run train_nrtf.seedparam.goose -- 42` produces the **same** outputs as (1).
3. `goose run ... -- 43` prints `SEED_USED=43` and produces **different** initialization than seed 42 while remaining internally reproducible across two runs.
4. A malformed/absent argument does not silently mis-seed (see §8).

None of these was executed. This is a **boundary**, not an oversight: the task forbids training/inference/pilot runs.

## 8. I/O-contract risk introduced by the `SEED_USED=` line

The patch adds one stdout line (`print("SEED_USED=", seed);`). The original Stage D harness that parsed training stdout is **not preserved** (`STAGE_D_REPRODUCTION.md` only says "harness captures stdout"; RF-011 records the I/O boundary as informal). Consequences:

- If the campaign parser keys on line prefixes (`init_train_loss=`, `step=`, `final_test_loss=`, `CKPT_BEGIN`), the extra line is harmless.
- If it requires an exact line count or positional parsing, the extra line breaks it.
- `print` concatenates without a separator in this runtime (cf. `init_train_loss=` output), so the line is `SEED_USED=42`, not `SEED_USED= 42`.

This must be resolved by defining and recording the harness I/O contract as part of `ODR-D-006` before the patch is used. Recommended (not applied) hardening: on a non-parsing argument, **abort** rather than silently fall back to 42, so a typo cannot silently run the default seed.

## 9. Uncertainty

- Static analysis cannot prove runtime equivalence; only an authorized run can.
- The LCG's runtime arithmetic was not exercised here; it is the same code as the original, so the patch does not change its semantics, but "same code" is an argument, not a measurement.
- The `args()`/`parse_int` semantics are established from the engine's own docs and from `goose check` resolving them, not from an executed program.

**Status:** C-5 structural `CONFIRMED`; runtime equivalence `NOT_TESTED` (required); I/O-contract risk `OPEN`; patch **not accepted**.
