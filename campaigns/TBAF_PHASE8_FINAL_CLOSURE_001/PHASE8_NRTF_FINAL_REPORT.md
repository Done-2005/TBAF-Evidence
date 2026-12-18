# Phase 8 Track B — NRTF Final Engineering & Scientific Report (`NRTF v0.3.0`)

**Baseline Prototypes Preserved Untouched:** `NRTF 0.1.0` (`NRTF_AWW_CLEANROOM_IMPLEMENTATION_001`), Phase 7 `NRTF 0.2.0`  
**Phase 8 Package Version:** **`NRTF v0.3.0`** (`TBAF_PHASE8_FINAL_CLOSURE_001/packages/nrtf_v0_3_0`, `nrtf-aww-cleanroom-v3`)  
**Canonical Designation (STRICTLY PRESERVED):** **`NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`**  
**Final Status Classification:** **`Non-canonical research prototype (validated engineering & lossless performance inside clean-room scope; canonical identity/rights/acceptance gates UNRESOLVED)`**

---

## 1. Engineering Problems Resolved Since Phase 7

1. **`DEF-NRTF-01` (Pure-Python Decode Bottleneck):** Replaced Phase 7 `0.2.0`'s per-token `isinstance`, `.startswith("<0x")`, `int(..., 16)`, and `.encode("utf-8")` calls (`1.139s` across `664k` Stdlib tokens) with an immutable `_id_to_bytes: tuple[bytes, ...]` table precomputed in `_set_vocab()` and pointer-level `type(idx) is int` validation.
   - Result: Byte-exact SHA-256 decode throughput surged **`3.97x`** on CPython Stdlib (`5.61 -> 22.28 MB/s`), **`2.63x`** on GSM8K (`6.24 -> 16.41 MB/s`), and **`3.46x`** on MBPP (`4.22 -> 14.61 MB/s`).
2. **`DEF-NRTF-02` (`30.0%` `<0x..>` Byte Fallback & Span Churn):** Extended `_SPAN_RE` and seeded vocab with common Python multi-level indents (`8`/`12`/`16` spaces, `\n    `..`\n                `) and multi-char operators (`==`, `!=`, `<=`, `>=`, `:=`, `->`, `**`, `//`), added lossless camel/snake sub-chunk fallback before `<0x..>` bytes, replaced per-span `.startswith` with single-char `s[0] == "<"` guard, and added an internal bounded miss-cache.
   - Result (CPython Stdlib, strictly capped at `V = 8,192`): `<0x..>` fallback share fell from **`29.98%` -> `17.09%`** (`-43.0%`), `tok/B` improved **`-20.8%`** (`0.5108 -> 0.4047`), and encode speed rose **`+27.7%`** (`9.62 -> 12.28 MB/s`).
3. **`DEF-NRTF-03` & `DEF-NRTF-04` (Safety & Rigorous Invariants):** Eliminated global `errors="replace"` masking when `UNK` exists (isolating `\ufffd` strictly to `UNK` slots under explicit `on_unk="replace"`), added native `encode_bytes()` / `decode_bytes()` (verified on NUL `\x00` and invalid UTF-8 binary sequences), enforced strict 256-byte fallback completeness on load, and removed duplicate dict serialization (`137,748 B -> 86,314 B` on Stdlib **`-37.3%`**, **`-97.9%`** vs `0.1.0`'s `4.16 MB`).
4. **`DEF-P7-01` (Provenance Bug Resolution):** Fixed `run_phase8_lm_bounded.py` substring bug (`arm_id.startswith("NRTF")`) so every `NRTF` checkpoint/result record carries `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`.

---

## 2. Quantified Evolution (`0.1.0` $\to$ `0.2.0` $\to$ `0.3.0`, `repeat=5`, Idle Host)

| Corpus (`bytes`) | Prototype Version | Vocab | Tokens/Byte | OOV % | `<0x..>` FB % | Byte SHA-256 RT % | Encode MB/s (Mean ± SD) | Decode MB/s (Mean ± SD) | Snapshot Bytes |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| GSM8K (`729,560`) | `0.1.0` (`orig*`, lossy) | `47,112` | `0.1845` | `5.95%` | `0.00%` | `0.0%` | `34.50 ± 1.70` | `26.67 ± 1.60` *(lossy)* | `1,165,551` |
| GSM8K (`729,560`) | `0.2.0` (`exact*`) | `8,192` | `0.5098` | `0.00%` | `8.68%` | `100.0%` | `8.17 ± 0.19` | `6.24 ± 0.10` | `128,217` |
| GSM8K (`729,560`) | **`0.3.0` (`exact*`)** | **`8,192`** | `0.5098` | **`0.00%`** | `8.69%` | **`100.0%`** | **`8.67 ± 0.25`** | **`16.41 ± 0.45`** | **`80,248`** |
| Stdlib (`1,301,038`) | `0.1.0` (`orig*`, lossy) | `142,042` | `0.1092` | `16.64%` | `0.00%` | `0.0%` | `41.48 ± 4.80` | `41.57 ± 0.73` *(lossy)* | `4,164,261` |
| Stdlib (`1,301,038`) | `0.2.0` (`exact*`) | `8,192` | `0.5108` | `0.00%` | `29.98%` | `100.0%` | `9.62 ± 0.54` | `5.61 ± 0.06` | `137,748` |
| Stdlib (`1,301,038`) | **`0.3.0` (`exact*`)** | **`8,192`** | **`0.4047`** | **`0.00%`** | **`17.09%`** | **`100.0%`** | **`12.28 ± 0.81`** | **`22.28 ± 0.27`** | **`86,314`** |
| MBPP (`119,956`) | `0.1.0` (`orig*`, lossy) | `2,433` | `0.1420` | `27.90%` | `0.00%` | `0.0%` | `53.32 ± 4.71` | `37.07 ± 2.78` *(lossy)* | `59,328` |
| MBPP (`119,956`) | `0.2.0` (`exact*`) | `953` | `0.7032` | `0.00%` | `34.49%` | `100.0%` | `7.37 ± 0.20` | `4.22 ± 0.06` | `14,588` |
| MBPP (`119,956`) | **`0.3.0` (`exact*`)** | `1,063` | **`0.6260`** | **`0.00%`** | **`24.28%`** | **`100.0%`** | **`9.22 ± 0.29`** | **`14.61 ± 0.22`** | **`11,060`** |

---

## 3. Bounded LM Integration Check (`CPython Stdlib`, `600` steps, `n=3`)

| Prototype Version | Vocab / Total Params | Corpus Epochs | Lossless Test BPB | Test BPT | Value-Known Acc | Rep. Overfit Gap |
|---|---:|---:|---:|---:|---:|---:|
| `NRTF 0.1.0` (`P6`) | `142,042` / `39.59M` | `4.414` | `NOT_COMP (lossy)` | `10.3488` | `21.69%` | `+0.7598` nats |
| `NRTF 0.2.0` (`P7`) | `8,192` / `5.32M` | `1.142` | `1.9898 ± 0.0066` | `3.9116 ± 0.0129` | `43.12% ± 0.20%` | `+0.0194` nats |
| **`NRTF 0.3.0` (`P8`)** | **`8,192` / `5.32M`** | `1.381` | **`1.8010 ± 0.0043`** | `4.4688 ± 0.0107` | `41.13% ± 0.14%` | **`+0.0464`** nats |

At an exact `5.32M` parameter footprint (`<= 8,192` vocab), `NRTF 0.3.0` reaches **`1.8010 ± 0.0043 BPB`** (`+0.0464` nats gap) compared to Phase 6 `BPE_2K` (`1.9255 BPB` at `3.75M` params and `1.619` epochs). Because `NRTF 0.3.0` has `1.57M` more embedding parameters (`5.32M` vs `3.75M`), this result is reported strictly as a **bounded capacity-unmatched empirical finding**, not general superiority over BPE.

---

## 4. Non-Canonical Designation & Unresolved Acceptance Gates
Engineering optimization in `NRTF v0.3.0` does **not** resolve canonical NRTF / AWW identity, ownership, rights clearance, or external specification parity. This package remains **`NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`**.
