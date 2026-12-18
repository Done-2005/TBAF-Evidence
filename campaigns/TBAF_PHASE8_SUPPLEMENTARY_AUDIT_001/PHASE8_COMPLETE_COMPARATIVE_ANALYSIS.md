# Phase 8 Complete Comparative Evidence Analysis (`RTF 0.2.1/0.3.0/0.4.0` & `NRTF 0.1.0/0.2.0/0.3.0`)

**Audit Scope:** Full evidence-first comparative audit across `A` Correctness & Reconstruction, `B` Tokenization Efficiency, `C` CPU Performance, `D` Storage & Memory, `E` Language-Model Integration, and `F` Engineering Reliability — keeping Track A (`RTF`) and Track B (`NRTF`, strictly `NON_CANONICAL_INTERNAL_PROTOTYPE_*`) completely separate. Exact deltas across all metrics and corpora live in `PHASE8_RTF_VERSION_COMPARISON.csv` and `PHASE8_NRTF_VERSION_COMPARISON.csv`.

---

## 1. Track A — RTF Evolution (`0.2.1` Canonical Baseline $\to$ `0.3.0` Phase 7 $\to$ `0.4.0` Phase 8)

### A. Correctness & Reconstruction (`CompFig04`, `PHASE8_RECONSTRUCTION_RESULTS.csv`)
- **Raw-Byte Reconstruction (`original_bytes == reconstructed_bytes` + SHA-256):** `0.2.1` **FAIL (`0.0%`**, discards formatting whitespace; `rtf_char` broken per `RTF-SER-01`) $\to$ `0.3.0` **PASS (`100.0%` across `1,755/1,755` docs in `exact_ws`, yet crashes on lone surrogates & lacks `encode_bytes()`)** $\to$ **`0.4.0` PASS (`100.0%` SHA-256 across `1,755/1,755` docs, adds `encode_bytes()`/`decode_bytes(strict=...)` handling NUL `\x00`, raw invalid UTF-8 `\xff\xfe`, lone-surrogate rejection, `WS_0a` collision safety, and `\r/\f/\v` uniform preservation)**.
- **OOV Behavior (`PHASE8_OOV_RESULTS.csv`):** `0.2.1` emits `<unk>` (`0.83%` GSM8K, `3.69%` Stdlib, `5.24%` MBPP) $\to$ `0.3.0` & `0.4.0` achieve **`0.0000%` OOV** via `[T, R:UTF8_BYTE, V:B_xx]` deterministic byte fallback (bounded to defined corpora & UTF-8/raw-bytes APIs, NOT a universal vocabulary-coverage claim).

### B. Tokenization Efficiency (`CompFig01`, `CompFig11`)
- On CPython Stdlib: `0.2.1` (`0.2598 tok/B`, `V=62,759`, `12.13%` util) $\to$ `0.3.0` (`1.1268 tok/B`, `V=21,706`, `31.54%` value fallback = `63.1%` stream tokens) $\to$ **`0.4.0` (`0.6975 tok/B`, `-38.1%` vs `0.3.0`, fallback slashed `-85.0%` to `4.73%`, `V=38,496`)**.
- Why overhead remains: `0.4.0` still expands streams **`+168.5%`** vs lossy `0.2.1` (`0.6975` vs `0.2598` on Stdlib; `0.9721` vs `0.5672` on GSM8K) because typed `[T, R, V]` triples allocate `2` tokens per atom/whitespace span for exact recovery.

### C. CPU Performance (`CompFig02`, `PHASE8_BENCHMARK_RESULTS.csv`, `repeat=5`)
- **Encode Throughput:** Stdlib `0.2.1` `5.94 ± 0.11` $\to$ `0.3.0` `2.66 ± 0.18` $\to$ **`0.4.0` `5.23 ± 0.42 MB/s` (`+96.6%`)**. GSM8K (`1.73 -> 2.60 MB/s`, exceeding `0.2.1` `2.53`) and MBPP (`1.76 -> 2.84 MB/s`, exceeding `0.2.1` `2.68`) also improved cleanly.
- **Decode Throughput (Strict Mode Separation Mandatory):** `0.2.1`'s `54.71 MB/s` measures lossy symbol-list rendering (`legacy_string_or_sym_decode`, `0%` raw byte recovery). On true **raw-byte SHA-256 decode**, `0.4.0` achieves **`12.73 ± 0.13 MB/s`** vs `0.3.0` **`4.18 ± 0.37 MB/s`** (**`+204.5%` / `3.05x`**) on Stdlib (`8.87 vs 4.26 MB/s` GSM8K; `7.54 vs 3.87 MB/s` MBPP).

### D. Storage & Memory (`CompFig03`)
- **Tokenizer Snapshot Size (disk JSON):** Removing duplicate `stoi` mapping shrank `0.4.0` vs `0.3.0` by `-59.9%` on GSM8K (`360,641 -> 144,766 B`), `-22.3%` on Stdlib (`796,785 -> 618,806 B`, **`-90.9%`** vs `0.2.1`'s `6.77 MB`), and `-43.3%` on MBPP (`25,604 -> 14,525 B`).
- **Encoded `uint32` Stream:** Dropped `-38.1%` on Stdlib (`5.86 -> 3.63 MB`).
- **Memory (`tracemalloc` regression disclosed honestly):** Precomputed byte/pair caches increased `0.4.0` Stdlib `fit_peak_mb` (`9.60 -> 20.19 MiB`) and `encode_peak_mb` (`12.09 -> 13.78 MiB`).

### E. Language-Model Integration (`CompFig09`, `CompFig10`)
- **Available Runs:** Phase 6 (`0.2.1` `RTF_FLAT`, lossy `BPB = NOT_COMPARABLE`), Phase 7 (`0.3.0` on GSM8K `2.0914 BPB` & Stdlib `2.7592 BPB`, `n=3`), and Phase 8 bounded Stdlib (`0.4.0` **`2.0193 ± 0.0108 BPB`**, `value_known_acc = 42.27% ± 0.29%`, `n=3`). Phase 8 GSM8K & MBPP `0.4.0` LM are **NOT MEASURED**.
- **Fairness Assessment:** The `-0.740 BPB` Stdlib drop from `0.3.0` (`2.7592`) to `0.4.0` (`2.0193`) mixes tighter tokenization with higher 600-step epoch exposure (`0.880` vs `0.567`) and larger embedding capacity (`13.08M` vs `10.81M`), and `0.4.0` remains descriptive vs `BPE_2K` (`1.9255 BPB`, `3.75M` params, `1.62` ep). **General BPE superiority is NOT supported.**

---

## 2. Track B — NRTF Evolution (`0.1.0*` $\to$ `0.2.0*` $\to$ `0.3.0*`, **`NON_CANONICAL_INTERNAL_PROTOTYPE_*`**)

### A. Correctness & Reconstruction (`CompFig08`)
- `0.1.0*` **FAIL (`0.0%` raw byte parity, drops whitespace/NBSP/CR/FF; `5.95%–27.90%` OOV)** $\to$ `0.2.0*` **PASS (`100.0%` SHA-256 parity across `1,755/1,755`, `0.00%` OOV, yet masked global UTF-8 errors when UNK present)** $\to$ **`0.3.0*` PASS (`100.0%` parity, `0.00%` OOV, localizes `\ufffd` strictly to UNK slots, adds `encode_bytes()`/`decode_bytes()`, checks NUL `\x00` & partial-256-byte rejection)**.

### B–D. Efficiency, CPU Speed & Storage (`CompFig05`–`CompFig07`)
- Bounded at `V <= 8,192` (`142,042 -> 8,192` Stdlib, util `8.67% -> 62.82%`), `0.3.0*` cut Stdlib `tok/B` **`-20.8%`** (`0.5108 -> 0.4047`), `<0x..>` fallback **`29.98% -> 17.09%`** (`-43.0%`), snapshot disk footprint **`137,748 -> 86,314 B`** (`-37.3%`, `-97.9%` vs `0.1.0*`'s `4.16 MB`), and boosted Stdlib raw-byte decode **`3.97x`** (`5.61 -> 22.28 MB/s`) and encode **`+27.7%`** (`9.62 -> 12.28 MB/s`) — while remaining slower & more expanded than lossy `0.1.0*` (`41.48/41.57 MB/s`, `0.1092 tok/B`).

### E. Language-Model Integration (`CompFig09`, `CompFig10`)
- Phase 8 bounded CPython Stdlib (`0.3.0*`, `V=8,192`, `5.32M` params, `1.381` ep, `n=3`, fixed `DEF-P7-01` `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0` status): **`1.8010 ± 0.0043 BPB`** (`-0.189 BPB` vs `0.2.0*`'s `1.9898`, gap `+0.0464` nats vs `0.1.0*`'s `+0.7598`), while `value_known_acc` regressed slightly **`43.12% -> 41.13%`** due to finer sub-chunk spans. GSM8K & MBPP `0.3.0*` LM are **NOT MEASURED**.
- **Governance Block:** Regardless of technical metrics, **`NRTF v0.3.0` is NOT canonical**; ownership, rights, and acceptance gates remain unresolved.

---

## 3. Direct Closure Questions (1–10 Summary)

1. **What improved:** Byte-exact raw decode (`3.05x` RTF, `3.97x` NRTF* Stdlib), encode (`+96.6%` RTF, `+27.7%` NRTF* Stdlib), Stdlib `tok/B` (`-38.1%` RTF, `-20.8%` NRTF*), fallback share (`-85%` RTF, `-43%` NRTF*), snapshot disk footprint (`-22%` to `-60%`), safety (`\x00`, raw bytes, surrogates, `max_vocab`, targeted UNK, `DEF-P7-01` fixed), and CPython 600-step LM `BPB` (`2.759->2.019` RTF, `1.990->1.801` NRTF*).
2. **What did not improve:** GSM8K `tok/B` stayed nearly flat (`0.975->0.972` RTF, `0.510->0.510` NRTF*); pure-Python `[T,R,V]` still cannot match native Rust/C speed cleanly; canonical NRTF rights/identity gates stayed open.
3. **What regressed:** Peak fit memory rose on RTF (`9.60->20.19 MiB` Stdlib) and slightly on NRTF* (`7.16->8.59 MiB`); `RTF 0.4.0` Stdlib vocab grew vs `0.3.0` (`21.7k->38.5k` when uncapped); `NRTF 0.3.0*` Stdlib `value_known_acc` shifted `43.12% -> 41.13%`; exact lossless variants remain slower/longer than lossy `0.2.1`/`0.1.0*`.
4. **Architecture better per task:** RTF (`0.4.0`) enforces explicit typed `[T,R,V]` semantic roles (`100%` structural round-trip + byte parity); NRTF* (`0.3.0`) achieves tighter compact vocab (`V=8,192`), `2x` faster encode/decode (`12.28 / 22.28 MB/s`), lower `tok/B` (`0.405`), and lower Stdlib `BPB` (`1.801`) — strictly non-canonical.
5. **Genuinely fair comparisons:** Within-track idle CPU encode/decode/OOV/byte-parity/storage comparisons across identical `1,755` docs; Phase 6 `E2` matched-epoch & `E3` matched-param controls.
6. **Descriptive only:** Phase 7/8 `600`-step LM comparisons across unequal `params` (`3.75M–13.08M`), unequal `epochs` (`0.55–1.62`), and distinct vocabularies (`value_known_acc` cross-tokenizer).
7. **Missing / Not Measured:** Phase 8 LM runs on GSM8K & MBPP; Phase 8 capacity-matched `BPE_2K` control against `RTF 0.4.0` & `NRTF 0.3.0*`; RTF Cython/Rust acceleration.
8. **Insufficient evidence:** Any claim of universal zero-OOV outside byte fallback, general BPE superiority, or canonical NRTF acceptance.
9. **Safely claimed:** Reproducible byte-exact SHA-256 reconstruction, zero OOV on tested corpora, measured CPU & snapshot improvements over Phase 7, and bounded CPython LM BPB gains (`DEF-P7-01` fixed).
10. **Cannot yet be claimed:** Cross-corpus LM superiority over BPE, native production throughput on RTF, or canonical NRTF/AWW acceptance.
