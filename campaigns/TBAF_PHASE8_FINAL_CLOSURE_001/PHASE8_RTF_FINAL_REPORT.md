# Phase 8 Track A — RTF Final Engineering & Scientific Report (`RTF v0.4.0`)

**Canonical Baseline Preserved Untouched:** `RTF 0.2.1` (`packages/relational_token_framework`)  
**Phase 7 Intermediate Version Preserved:** `RTF v0.3.0` (`TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/packages/rtf_v0_3_0`)  
**Final Phase 8 Validated Engineering Version:** **`RTF v0.4.0`** (`TBAF_PHASE8_FINAL_CLOSURE_001/packages/rtf_v0_4_0`, package `relational-token-framework-v4`)  
**Architectural Independence:** Zero NRTF dependencies or cross-imports; preserves strict `[T:<DOMAIN>, R:<ROLE>, V:<VALUE>]` typed semantics.  
**Final Status Classification:** **`Validated engineering release (v0.4.0 engineering candidate; preserves v0.2.1 canonical release untouched)`**

---

## 1. Engineering Problems Resolved Since Phase 7

1. **`DEF-RTF-01` (Decode Throughput Bottleneck):** Replaced `0.3.0` three-pass `decode()` string allocation + per-token `.startswith` / `int(..., 16)` / `bytes.fromhex()` / `.encode("utf-8")` with precomputed `_id_to_literal_bytes`, `_id_to_ws_bytes`, and `_id_to_byte_val` lookup tables paired with role ID disambiguation (`_r_byte_id`, `_r_ws_id`).
   - Result: CPython Stdlib byte-exact decode jumped **`3.05x`** (`4.18 -> 12.73 MB/s`); GSM8K jumped **`2.08x`** (`4.26 -> 8.87 MB/s`); MBPP jumped **`1.95x`** (`3.87 -> 7.54 MB/s`).
2. **`DEF-RTF-02` (Byte-Fallback Explosion & Encode String Churn):** Phase 7 `0.3.0` emitted **`31.54%`** single-byte `V:B_xx` value tokens (`63.1%` total tokens including `R:UTF8_BYTE`) on CPython Stdlib due to unchunked multi-space whitespace (`\n        `) and un-split `STRING_LITERAL`s. Phase 8 `0.4.0` adds greedy whitespace span chunking + string-literal/subword decomposition (`_LITERAL_PIECE_RE`), C-level `_fast_classify` (eliminating `416k` `.fullmatch()` calls), precomputed `_rv` lookups + bounded LRU pair cache, and direct 256-entry `_byte_pair_ids`.
   - Result: CPython Stdlib byte-fallback token share plunged from **`31.54%` -> `4.73%`** (`-85.0%`), `tok/B` dropped **`-38.1%`** (`1.1268 -> 0.6975`), and encode throughput nearly doubled (`2.66 -> 5.23 MB/s`, **`+96.6%`**).
3. **`DEF-RTF-03` (Raw Bytes, NUL `\x00`, Lone Surrogates):** Added `encode_bytes()` / `decode_bytes()` handling arbitrary `bytes` including NUL `\x00` and non-UTF-8 sequences (`0xFF 0xFE`), with explicit strict `ValueError` rejection on lone surrogates in `encode_text()`.
4. **`DEF-RTF-04/05/06` (Hard `max_vocab` Cap, Policy Cleanup & Snapshot Footprint):** Enforced `max_vocab` strictly, unified `split_subwords` (`"fallback" | "always" | "never"`), eliminated redundant `stoi` storage in snapshots (`796,785 B -> 618,806 B` Stdlib; `360,641 B -> 144,766 B` GSM8K **`-59.9%`**), and added `strict=True` pair-stream validation.

---

## 2. Quantified Evolution (`0.2.1` $\to$ `0.3.0` $\to$ `0.4.0`, `repeat=5`, Idle Host)

| Corpus (Bytes) | Version | Vocab | Tokens/Byte | OOV % | Fallback % | Byte SHA-256 RT % | Encode MB/s (Mean ± SD) | Decode MB/s (Mean ± SD) | Snapshot Bytes |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| GSM8K (`729,560`) | `0.2.1` (orig*) | `15,107` | `0.5672` | `0.83%` | `0.00%` | `0.0%` | `2.53 ± 0.02` | `22.32 ± 0.88` *(sym)* | `479,926` |
| GSM8K (`729,560`) | `0.3.0` (`exact_ws`) | `12,002` | `0.9753` | `0.00%` | `4.03%` | `100.0%` | `1.73 ± 0.14` | `4.26 ± 0.29` *(byte)* | `360,641` |
| GSM8K (`729,560`) | **`0.4.0` (`exact_ws`)** | `12,050` | **`0.9721`** | **`0.00%`** | **`3.73%`** | **`100.0%`** | **`2.60 ± 0.13`** | **`8.87 ± 0.45`** *(byte)* | **`144,766`** |
| Stdlib (`1,301,038`) | `0.2.1` (orig*) | `62,759` | `0.2598` | `3.69%` | `0.00%` | `0.0%` | `5.94 ± 0.11` | `54.71 ± 1.02` *(sym)* | `6,766,786` |
| Stdlib (`1,301,038`) | `0.3.0` (`exact_ws`) | `21,706` | `1.1268` | `0.00%` | `31.54%` | `100.0%` | `2.66 ± 0.18` | `4.18 ± 0.37` *(byte)* | `796,785` |
| Stdlib (`1,301,038`) | **`0.4.0` (`exact_ws`)** | `38,496` | **`0.6975`** | **`0.00%`** | **`4.73%`** | **`100.0%`** | **`5.23 ± 0.42`** | **`12.73 ± 0.13`** *(byte)* | **`618,806`** |
| MBPP (`119,956`) | `0.2.1` (orig*) | `1,303` | `0.5887` | `5.24%` | `0.00%` | `0.0%` | `2.68 ± 0.04` | `25.66 ± 1.12` *(sym)* | `41,465` |
| MBPP (`119,956`) | `0.3.0` (`exact_ws`) | `935` | `1.2585` | `0.00%` | `15.94%` | `100.0%` | `1.76 ± 0.01` | `3.87 ± 0.07` *(byte)* | `25,604` |
| MBPP (`119,956`) | **`0.4.0` (`exact_ws`)** | `1,171` | **`1.2227`** | **`0.00%`** | **`13.21%`** | **`100.0%`** | **`2.84 ± 0.10`** | **`7.54 ± 0.53`** *(byte)* | **`14,525`** |

*\*Note: `0.2.1` decode measures symbol-stream listing rather than lossless byte reconstruction (`0.0%` raw byte RT).*

---

## 3. Bounded LM Integration Check (`CPython Stdlib`, `600` steps, `n=3`)

| Variant | Vocab / Total Params | Corpus Epochs | Lossless Test BPB | Test BPT | Value-Known Acc | Rep. Overfit Gap |
|---|---:|---:|---:|---:|---:|---:|
| `RTF 0.3.0` (Phase 7) | `29,629` / `10.81M` | `0.567` | `2.7592 ± 0.0051` | `2.3192 ± 0.0043` | `32.87% ± 0.14%` | `-0.0138` nats |
| **`RTF 0.4.0` (Phase 8)** | `38,496` / `13.08M` | `0.881` | **`2.0193 ± 0.0108`** | `2.9068 ± 0.0155` | **`42.27% ± 0.29%`** | `+0.1314` nats |

Eliminating Phase 7's `63%` byte-fallback bloat on CPython Stdlib reduced **`Test BPB` by `-0.740` bits/byte (`-26.8%`)** and lifted **`value_known_acc` by `+9.40` percentage points** under the exact same `600`-step optimizer budget, while keeping `0.00%` OOV and `100.0%` SHA-256 byte reversibility.

---

## 4. Documented Limitations & Architectural Boundaries
- Pure-Python `[T, R, V]` emitting `2` tokens per atom still expands encoded streams relative to un-typed byte-pair BPE (`0.6975 tok/B` vs `~0.33 BPE_2K` on Stdlib), and exact byte decode (`12.73 MB/s`) remains slower than native Rust/C tokenizers.
- `RTF 0.4.0` carries `13.08M` parameters on CPython Stdlib (`V=38,496`) due to `2x` subword & role entries (`3.5x` `BPE_2K`'s `3.75M`) and achieved `0.881` epochs in `600` steps (`2.0193 BPB` vs `BPE_2K`'s `1.9255 BPB` at `1.62` epochs), so general superiority over BPE is **not claimed**.
