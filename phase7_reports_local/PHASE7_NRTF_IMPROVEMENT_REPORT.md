# Phase 7 Track B — NRTF Improvement Report (`NRTF v0.2.0` Non-Canonical Prototype)

**Baseline Preserved Untouched:** `NRTF_AWW_CLEANROOM_IMPLEMENTATION_001` (`0.1.0`)  
**Improved Prototype Package:** **`NRTF v0.2.0`** (`packages/nrtf_v0_2_0`, `nrtf-aww-cleanroom-v2`)  
**Canonical Designation (Maintained Strictly):** **`NON_CANONICAL_INTERNAL_PROTOTYPE_0_2_0`** *(zero canonical NRTF / AWW acceptance or equivalence claimed)*  
**Acceptance Verdict:** **`IMPROVED_BUT_PARTIALLY_VALIDATED`** *(Fixes lossy reconstruction `0% -> 100%`, OOV `16.6%/27.9% -> 0%`, unbounded `142k` vocab, severe CPython overfitting, and doubles downstream content accuracy; remains partially validated due to pure-Python regex CPU throughput regression vs 0.1.0 and open canonical G4 provenance/rights gates.)*

---

## 1. Original Weaknesses & Root Causes (`NRTF 0.1.0` Clean-Room Prototype)

1. **Lossy Raw-Text Decoding (`0.0%` exact document round-trip):** `str.split()` normalization dropped exact whitespace, punctuation boundaries, `\xa0` (NBSP), bare `\r` (CR), and `\x0c` (FF).
2. **Severe Out-of-Distribution OOV Rates:** Held-out OOV reached **`5.95%`** (GSM8K), **`16.64%`** (CPython Stdlib), and **`27.90%`** (MBPP).
3. **Unbounded Vocabulary Explosion & Severe Overfitting:** Uncapped unpruned fit created **`142,042`** tokens on CPython Stdlib (`40.50%` singletons, `8.67%` utilization), forcing **`39.59M`** model parameters (`1910 MB–4.5 GB` VRAM pressure) and **`+0.7598` nats** of generalization overfitting.
4. **Protocol Marker Collision Risk:** Raw text literally containing `<pad>`, `<unk>`, `<eos>`, or byte markers lacked escaping.

---

## 2. Implemented Engineering Changes (`NRTF v0.2.0`)

- **Exhaustive Lossless Span Partition (`_SPAN_RE`):** Captures every codepoint including runs of ASCII spaces, `\r`, `\n`, `\t`, `\xa0`, `\x0c`, identifiers, numbers, and symbols cleanly with zero character drops (`rawRT = 100.0%`).
- **Frequency-Pruned Bounded Vocabulary (`min_freq=2`, `max_vocab_size=8192`) + UTF-8 Byte Fallback (`<0x00>..<0xFF>`):** Eliminates singletons, guarantees `<= 8,192` upper bound regardless of corpus growth (`100 -> 1000` CPython docs caps cleanly at `8,192`), and guarantees **`0.00%` OOV** on unseen identifiers, mixed Unicode, NFC/NFD, and emoji.
- **Prefix Collision Guard (`<esc>:`):** Safely encodes literal occurrences of `<pad>`, `<unk>`, `<eos>`, `<0x..>`, or `<esc>:` so arbitrary adversarial text round-trips losslessly.
- **Tamper-Checked v2 JSON Persistence + Batch APIs + Explicit Type Guards:** Rejects corrupted SHA-256 digests, `None`, `bool` IDs, and invalid modes via `TokenizerError`.

---

## 3. Before-and-After Empirical Results (`PHASE7_NRTF_BASELINE_VS_IMPROVED.csv`)

### Table 1: Intrinsic & CPU Performance Across Full Held-Out Splits

| Dataset | Variant (`Non-Canonical*`) | Vocab Size | Tokens/Byte | OOV Rate | Raw Exact Round-Trip | Vocab Utilization | Singletons | Rényi Eff. ($\alpha=2.5$) | Encode (MB/s) | Decode (MB/s) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| GSM8K (`1,319`) | `NRTF_0_1_0_orig_proto` | `47,112` | `0.1845` | `5.95%` | `0.0%` | `20.26%` | `40.91%` | **`0.3954`** | `29.55` | `20.60` |
| GSM8K (`1,319`) | **`NRTF_0_2_0_exact_proto`** | **`8,192`** | `0.5098` | **`0.00%`** | **`100.0%`** | **`51.50%`** | **`14.34%`** | `0.2050` | `6.75` | `5.03` |
| CPython (`179`) | `NRTF_0_1_0_orig_proto` | `142,042` | `0.1092` | `16.64%` | `0.0%` | `8.67%` | `40.50%` | `0.2475` | `36.00` | `30.32` |
| CPython (`179`) | **`NRTF_0_2_0_exact_proto`** | **`8,192`** | `0.5108` | **`0.00%`** | **`100.0%`** | **`60.52%`** | **`13.51%`** | **`0.3120`** | `8.16` | `5.45` |
| MBPP (`257`) | `NRTF_0_1_0_orig_proto` | `2,433` | `0.1420` | `27.90%` | `0.0%` | `27.87%` | `27.73%` | `0.2702` | `36.13` | `36.31` |
| MBPP (`257`) | **`NRTF_0_2_0_exact_proto`** | **`953`** | `0.7032` | **`0.00%`** | **`100.0%`** | **`48.48%`** | **`7.36%`** | **`0.4219`** | `7.03` | `4.02` |

---

## 4. Downstream Language-Model Integration (`NRTF_0_2_0_EXACT`, `600` steps, `n=3` seeds)

Fixing representation lossiness and capping vocab size at `8,192` transformed downstream NRTF language-model behavior AND enabled **`MEASURED_BYTE_EXACT_100PCT` Test BPB**:

| Dataset | Prototype Version | Vocab | Total Params | Corpus Epochs | Test BPT | **Lossless Test BPB** | Value-Known Acc | Rep. Overfit Gap |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| GSM8K | `NRTF 0.1.0` (`P6`) | `47,112` | `15,285,760` | `2.820` | `8.2411` | `NOT_COMP (lossy)` | `22.16%` | `+0.3480` nats |
| GSM8K | **`NRTF 0.2.0`** (`P7`) | **`8,192`** | **`5,322,240`** | `1.931` | **`3.8819 ± 0.0211`** | **`1.9679 ± 0.0107`** | **`50.25% ± 0.26%`** | **`+0.0321`** nats |
| Stdlib | `NRTF 0.1.0` (`P6`) | `142,042` | `39,587,840` | `4.414` | `10.3488` | `NOT_COMP (lossy)` | `21.69%` | `+0.7598` nats |
| Stdlib | **`NRTF 0.2.0`** (`P7`) | **`8,192`** | **`5,322,240`** | `1.142` | **`3.9116 ± 0.0129`** | **`1.9898 ± 0.0066`** | **`43.12% ± 0.20%`** | **`+0.0194`** nats |

**Root Cause Confirmation:** Phase 6's poor NRTF Top-1 accuracy (`~18–22%`) and catastrophic overfitting (`+0.76` nats on Stdlib) stemmed directly from extreme singleton explosion (`142k` vocab -> `39.59M` embedding params) combined with `16.64%` unrecoverable `<unk>` corruption. Bounded byte-fallback (`V <= 8,192`) reduced Stdlib overfitting by **`39x`** and achieved **`1.9898 BPB`** (competitive with `BPE_2K`'s `1.9255 BPB` on identical architecture!).

---

## 5. Canonical Status & Next Version (`v0.3.0`)

- **Canonical Gate:** **`NON_CANONICAL_INTERNAL_PROTOTYPE_0_2_0`** remains unchanged; canonical acceptance requires independent provenance, AWW/NRTF specification reconciliation, and rights clearance outside engineering refactoring.
- **Recommended `v0.3.0` Optimization:** Port `_SPAN_RE` and `<0x..>` fallback encoding/decoding to Rust (`PyO3`) or Cython to recover `>30 MB/s` throughput without losing byte exactness.
