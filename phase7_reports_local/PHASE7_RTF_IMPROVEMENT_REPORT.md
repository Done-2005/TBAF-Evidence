# Phase 7 Track A — RTF Improvement Report (`RTF v0.3.0`)

**Baseline Preserved Untouched:** Canonical `RTF 0.2.1` (`packages/relational_token_framework`)  
**Improved Candidate Version:** **`RTF v0.3.0`** (`packages/rtf_v0_3_0`, `relational-token-framework-v3`)  
**Cross-Tokenizer Boundary:** Strictly independent of NRTF; preserves RTF's semantic `[T, R, V]` relational atom architecture.  
**Acceptance Verdict:** **`IMPROVED_BUT_PARTIALLY_VALIDATED`** *(All correctness, zero-OOV, serialization, raw byte-exactness, and lossless LM BPB gates pass; marked partially validated rather than unconstrained due to pure-Python CPU decode latency regression when reconstructing exact whitespace and single-budget `0.567`-epoch Stdlib LM exposure.)*

---

## 1. Original Weaknesses & Root Causes (`RTF 0.2.1`)

1. **Defect `RTF-SER-01` (Broken `char` Serialization):** `kind="char"` save/load dropped or corrupted escape state across persistence boundaries.
2. **Unsupported Raw-Text Reconstruction (`0.0%` raw round-trip):** `RTF 0.2.1` discarded formatting whitespace and punctuation spacing, preventing reversible source recovery and prohibiting valid bits-per-byte (`BPB`) comparison.
3. **Unbounded Vocabulary & OOV Lossiness:** Held-out tokens absent from training vocab collapsed to `<unk>` (`0.83%` GSM8K, `3.69%` CPython Stdlib, `5.24%` MBPP) alongside runaway `62,759`-token CPython vocabulary (`31.29%` singletons, `12.13%` test utilization).
4. **Missing Compound Operators & Weak Integrity Guard:** Multi-char Python/math operators (`:=`, `**`, `//`, `<<`, `>>`) split ambiguously, and saved vocab JSONs lacked SHA-256 tamper verification.

---

## 2. Implemented Engineering Changes (`RTF v0.3.0`)

- **Fixed `kind="char"` Serialization (`RTF-SER-01`):** Preserves complete lossless `char` state across `save()`/`load()`.
- **Lossless `[T, R:UTF8_BYTE, V:B_xx]` Byte Fallback + Subword Splitting:** Paired with `min_freq=2` pruning so singletons no longer bloat embeddings while achieving **`0.00%` OOV** on arbitrary Unicode, identifiers, and formatting.
- **Optional `preserve_whitespace=True` (`exact_ws`) & `decode_source()`:** Encodes whitespace spans explicitly inside `[T, R, V]` roles (`WS`) so raw UTF-8 bytes reconstruct identically without sacrificing non-whitespace structural `[T, R, V]` compatibility when disabled.
- **Compound Lexer Operators + SHA-256 Persistence + Batch APIs:** Added `:=`, `**`, `//`, `<<`, `>>`, save/load SHA-256 validation, and `encode_batch`/`decode_batch`.

---

## 3. Before-and-After Empirical Results (`PHASE7_RTF_BASELINE_VS_IMPROVED.csv`)

### Table 1: Intrinsic & CPU Performance Across Full Held-Out Splits

| Dataset | Variant | Vocab Size | Tokens/Byte | OOV Rate | Raw Exact Round-Trip | Vocab Utilization | Singletons | Rényi Eff. ($\alpha=2.5$) | Encode (MB/s) | Decode (MB/s) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| GSM8K (`1,319` docs) | `RTF_0_2_1_orig` | `15,107` | `0.5672` | `0.83%` | `0.0%` | `34.46%` | `20.55%` | `0.2258` | `2.08` | `21.87` |
| GSM8K (`1,319` docs) | `RTF_0_3_0_struct_bf` | `11,990` | `0.6110` | **`0.00%`** | `0.0%` *(ws off)* | **`41.37%`** | **`17.96%`** | **`0.2477`** | `2.05` | **`26.30`** |
| GSM8K (`1,319` docs) | `RTF_0_3_0_exact_ws` | `12,002` | `0.9753` | **`0.00%`** | **`100.0%`** | **`41.41%`** | **`17.97%`** | `0.2345` | `1.53` | `4.19` |
| CPython Stdlib (`179`) | `RTF_0_2_1_orig` | `62,759` | `0.2598` | `3.69%` | `0.0%` | `12.13%` | `31.29%` | `0.2049` | `4.52` | `43.66` |
| CPython Stdlib (`179`) | `RTF_0_3_0_struct_bf` | `21,566` | `0.9868` | **`0.00%`** | `0.0%` *(ws off)* | **`30.06%`** | **`23.74%`** | `0.1678` | `2.85` | `17.57` |
| CPython Stdlib (`179`) | `RTF_0_3_0_exact_ws` | `21,706` | `1.1268` | **`0.00%`** | **`100.0%`** | **`30.28%`** | **`23.58%`** | `0.1882` | `2.29` | `3.91` |
| MBPP (`257` docs) | `RTF_0_2_1_orig` | `1,303` | `0.5887` | `5.24%` | `0.0%` | `41.29%` | `17.47%` | `0.3264` | `2.36` | `23.38` |
| MBPP (`257` docs) | `RTF_0_3_0_struct_bf` | `902` | `0.9536` | **`0.00%`** | `0.0%` *(ws off)* | **`59.87%`** | **`5.37%`** | **`0.3624`** | `1.78` | `17.41` |
| MBPP (`257` docs) | `RTF_0_3_0_exact_ws` | `935` | `1.2585` | **`0.00%`** | **`100.0%`** | **`60.96%`** | **`5.26%`** | **`0.3797`** | `1.65` | `3.68` |

---

## 4. Downstream Language-Model Integration (`RTF_0_3_0_EXACT`, `600` steps, `n=3` seeds)

Because `RTF_0_3_0_EXACT` guarantees `100.0%` raw byte-exact reconstruction with `0.00%` OOV, **held-out Test BPB becomes `MEASURED_BYTE_EXACT_100PCT`** (previously `NOT_COMPARABLE (lossy)` in RTF 0.2.1):

- **GSM8K (`V=11,996`, `6,296,064` total params, `1.153` epochs, `~146.4s`/run):**
  - **Lossless Test BPB:** **`2.0914 ± 0.0082`** (per-seed: `2.0957`, `2.0819`, `2.0965`), dramatically outperforming Phase 6 `BYTE_260` (`2.9213` at 600st / `2.3964` at 2.0ep) and approaching `BPE_2K` (`1.9024`).
  - **Test BPT:** `2.1547 ± 0.0085`; **Value-Known Content Acc:** **`53.01% ± 0.24%`** *(up from `31.91%` in `0.2.1`)*; **Rep. Overfit Gap:** `+0.0273` nats.
- **CPython Stdlib (`V=29,629`, `10,810,112` total params, `0.567` epochs, `~429.8s`/run):**
  - **Lossless Test BPB:** **`2.7592 ± 0.0051`** (per-seed: `2.7541`, `2.7643`, `2.7592`) — trails `BPE_2K` (`1.9255`), reflecting both under-trained `0.567` corpus epochs and `1.127 tok/B` expansion from explicit structural/whitespace/byte atoms.
  - **Test BPT:** `2.3192 ± 0.0043`; **Value-Known Content Acc:** `32.87% ± 0.14%`; **Rep. Overfit Gap:** `-0.0138` nats.

---

## 5. Correctness, Regressions & Recommended Next Version (`v0.4.0`)

- **Defects Resolved:** `RTF-SER-01` (`char` persistence), OOV (`0.00%`), lossy source reconstruction (`100.0%` exact under `exact_ws`), compound operator tokenization, SHA-256 tamper protection, and uncontrolled CPython singleton inflation (`-65.4%` vocab).
- **Remaining Trade-Off / Regression:** Pure-Python `exact_ws` decode dropped from `43.66` to `3.91 MB/s` (Stdlib) and encode from `4.52` to `2.29 MB/s`, while `tok/B` rose (`0.260 -> 1.127` Stdlib) due to `[T, R, V]` triples for whitespace and fallback bytes.
- **Recommended `v0.4.0` Roadmap:** Implement Cython/Rust fast-path lexer & decoder, merge frequent structural `[T, R]` bigrams or combine `RTF_FACTORED_V2` masking directly with `RTF 0.3.0` exact byte fallback so `exact_ws` does not carry `2x` structural position overhead.
