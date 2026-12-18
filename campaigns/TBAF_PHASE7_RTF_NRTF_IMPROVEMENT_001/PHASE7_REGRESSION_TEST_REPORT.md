# Phase 7 Regression & Shared Validation Test Report

Covers **Track A (`RTF v0.3.0`)** and **Track B (`NRTF v0.2.0`, `NON_CANONICAL_INTERNAL_PROTOTYPE_0_2_0`)** executed against fresh test environments without mutating original `RTF 0.2.1` or `NRTF 0.1.0`.

## 1. Automated Suite Results (`pytest`)

- **Command:** `py -3 -m pytest -v TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/tests`
- **Outcome:** **`10 passed in 0.37s`** (`0 failed`, `0 skipped`: `5` in `test_rtf_v3.py` + `5` in `test_nrtf_v2.py`).

## 2. 16-Category Shared Validation Matrix (`PHASE7_SHARED_VALIDATION_RESULTS.json`)

| # | Required Test Category | Track A (`RTF 0.3.0`) Status | Track B (`NRTF 0.2.0` Prototype*) | Key Quantitative Result |
|---|---|---|---|---|
| 1 | Exact structured `[T,R,V]` / span round-trip | **PASS** | **PASS** | RTF `[T,R,V]` + `<eos>` tokens valid; NRTF exact span match |
| 2 | Exact raw-byte round-trip (`exact_ws` / `v0.2.0`) | **PASS (`100.0%`)** | **PASS (`100.0%`)** | Verified on `1,319` GSM8K, `179` Stdlib, `257` MBPP + stress inputs |
| 3 | Held-out OOV fallback behavior | **PASS (`0.00%` OOV)** | **PASS (`0.00%` OOV)** | Zero `<unk>` emitted across all 3 corpora (down from `0.83%–27.90%`) |
| 4 | Unicode (NFC/NFD, Greek, math symbols, emoji) | **PASS** | **PASS** | Exact round-trip preserved without normalization drift |
| 5 | Whitespace (spaces, `\t`, `\r\n`, `\xa0`, `\x0c`, empty `""`) | **PASS** | **PASS** | Byte-for-byte preservation under `exact_ws` and `NRTF 0.2.0` |
| 6 | Punctuation & compound operators (`:=`, `**`, `//`, `<<`, `>>`) | **PASS** | **PASS** | Exact operator preservation and round-trip |
| 7 | Malformed inputs (`None`, `bool`, invalid IDs, bad config) | **PASS** | **PASS** | Raises explicit `ValueError` / `TokenizerError` |
| 8 | Serialization fixes (`RTF-SER-01` & `<esc>:` collision) | **PASS** | **PASS** | `char` mode persistence & literal marker payloads verified |
| 9 | Save / Load & SHA-256 tamper rejection | **PASS** | **PASS** | Corrupted digest raises error on `load()` |
| 10 | Fresh-process (`subprocess`) parity | **PASS** | **PASS** | Cold Python child process reproduces identical IDs & decoded text |
| 11 | Determinism across repeated `.fit()` calls | **PASS** | **PASS** | Bit-identical vocabulary dictionaries verified |
| 12 | Large-document stress test (`274,400` UTF-8 bytes) | **PASS** | **PASS** | RTF: `448,002` tok (`2.326s`, `21.62 MiB`); NRTF: `238,001` tok (`0.5818s`, `15.18 MiB`); `100%` round-trip |
| 13 | Vocabulary growth curve (`100 -> 500 -> 1000` CPython docs) | **PASS (`3,574 -> 18,442`)** | **PASS (`4,467 -> 8,192 -> 8,192`)** | NRTF stays strictly capped `<= 8,192`; RTF grows sublinearly (`18.4k` at 1k docs vs `62.8k` baseline) |
| 14 | Before/after CPU throughput benchmark | **RECORDED (Trade-off)** | **RECORDED (Trade-off)** | Exact byte preservation slows pure-Python encode/decode vs lossy baselines |
| 15 | Memory usage (`tracemalloc` peak MiB) | **PASS (`<= 9.6 MiB` fit)** | **PASS (`<= 7.2 MiB` fit)** | Stdlib fit peak memory dropped: RTF `11.75 -> 9.60 MiB`, NRTF `31.28 -> 7.16 MiB` |
| 16 | Model-training integration (`12/12` GPU runs, `n=3` seeds) | **PASS (`BPB 2.09 / 2.76`)** | **PASS (`BPB 1.97 / 1.99`)** | Zero OOV + lossless BPB unlocked; major reduction in Stdlib overfitting |

## 3. Regressions Documented Honestly

- **Pure-Python Throughput & Length Trade-off:** Adding lossless UTF-8 fallback and whitespace span reconstruction increased `tok/B` (`0.26 -> 1.13` RTF Stdlib; `0.11 -> 0.51` NRTF Stdlib) and reduced pure-Python decode throughput (`43.7 -> 3.91 MB/s` RTF Stdlib; `30.3 -> 5.45 MB/s` NRTF Stdlib) and encode throughput (`4.52 -> 2.29 MB/s` RTF Stdlib; `36.0 -> 8.16 MB/s` NRTF Stdlib). No correctness regressions were introduced (`0` baseline tests broken, original `0.2.1`/`0.1.0` untouched).
