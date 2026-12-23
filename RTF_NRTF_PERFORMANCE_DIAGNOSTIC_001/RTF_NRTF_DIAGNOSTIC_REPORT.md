# RTF–NRTF Performance Diagnostic Investigation

**Package:** `RTF_NRTF_PERFORMANCE_DIAGNOSTIC_001`  
**Date:** 2026-12-22  
**Mode:** Existing-evidence-first, strictly read-only diagnostic (zero tokenizer runs, zero training/inference, zero benchmarks, zero edits to historical Phase 6/7/8/10 files, zero package/code changes, zero Git operations).  
**Governing constraints preserved:** RTF and NRTF remain separate architectures; `RTF 0.2.1` remains the canonical baseline; `RTF 0.4.0`/`0.4.1` remain engineering candidates/patches; `NRTF 0.1.0*`/`0.2.0*`/`0.3.0*`/`0.3.1*` remain `NON_CANONICAL_INTERNAL_PROTOTYPE_*` (`G14 PARTIAL`, `P8-CLM-08 NOT_VALIDATED`); Phase 9 remains unauthorized; Phase 10 verdict remains `RESEARCH_EVIDENCE_AUDIT_COMPLETE_WITH_LIMITATIONS`; independent verification verdict remains `INDEPENDENT_VERIFICATION_COMPLETE_WITH_LIMITATIONS`.

> **Evidence label legend:**  
> - **`VERIFIED`**: directly supported by retained underlying records or source code inspected read-only.  
> - **`AGGREGATE-CONFIRMED`**: supported by stored aggregate metrics/summaries, not independently replayed at the raw document/token/repetition event level.  
> - **`HYPOTHESIS`**: technically plausible mechanism consistent with evidence, requiring controlled ablation/experiment to establish causation.  
> - **`NOT-VERIFIABLE`**: underlying evidence required to verify the claim/explanation is absent from the archive.  
> - **`NOT-MEASURED`**: the relevant experiment or metric does not exist.

> **Throughput unit disclosure (`DR-001`):** Phase 8 `benchmark_phase8.py` divides `tot_bytes` by `1024 * 1024` (**binary MiB/s**) despite `*_mb_s` field names, and logs `bg_cpu_pct = 12.11%–16.67%` without enforcing an idle-CPU threshold. Phase 6 remediation and Phase 7 use **decimal MB/s** (`10^6`). This report states `MiB/s` for Phase 8 values (noting decimal conversion `× 1.048576` where helpful) and **never ranks Phase 6 and Phase 8 throughput on a shared scale**.

---

## Executive Summary

| Dimension | RTF (`0.4.0` exact, canonical `0.2.1` untouched) | NRTF\* (`0.3.0*` exact, non-canonical prototype) | BPE_2K (P6 reference baseline) |
|---|---|---|---|
| **Engineering strengths** | Strict typed `[T, R, V]` semantic structure; `100%` aggregate byte-exact parity (`1,755/1,755` docs) + `13/13` adversarial probes (`0.4.0`/`0.4.1`); `0%` corpus OOV; `3.05×` decode & `1.97×` encode recovery vs `0.3.0` on CPython; `strict=True` pair-stream validation & SHA-256 snapshot integrity | Compact single-stream spans; `100%` aggregate byte-exact parity (`1,755/1,755` docs) + `13/13` adversarial probes (`0.3.0*`/`0.3.1*`); `0%` corpus OOV; bounded `V <= 8,192` vocab; smallest snapshots (`11–86 KB`); fastest lossless arm in P8 harness (`8.67–12.28 MiB/s` enc, `14.61–22.28 MiB/s` dec) | Lowest lossless `tok/B` (`0.3300–0.4118`); compact `V=2,048` (`3.75M` LM params); `0%` OOV; `100%` P6 contract round-trip (`200/179/200` docs); Rust batch path available |
| **Main weaknesses** | **2.11×–2.97×** higher `tok/B` than `BPE_2K` (`0.6975–1.2227`); **50.18%** of scored positions are `R:` role tags (halving effective `ctx=256` content capacity); **2×** fallback token cost (`9.46%–26.41%` of *all* tokens in fallback pairs in `0.4.0`); `V=38,496` CPython (`76.8%` unused on test; `75.3%` of LM params in token embeddings); `fit_peak_mb` doubled (`9.60 → 20.19 MiB`); pure-Python `tokenize_atoms_v4` is `70.2%` of encode time | **1.23×–1.52×** higher `tok/B` than `BPE_2K` (`0.4047–0.6260`); heavy byte fallback (`8.69%–24.28%` `<0x..>`) driven by `V<=8,192` cap and span-level OOVs; no prose-specific compression gains (`GSM8K 0.5098 → 0.5098` flat); **unmatched** CPython LM budget (`1.42×` BPE params); **non-canonical / unresolved rights (`G14 PARTIAL`)** | Not structurally typed (`0%` `T/R` metadata); native Rust dependency for fast batch path (`single-loop` Python encode `2.99–3.24 MB/s` in P6); no P8 joint rerun; no MBPP LM |
| **LM performance (BPB)** | **Worse than `BPE_2K` on every measured cell:** GSM8K `0.3.0`: `2.0914` (`+0.1890` vs `BPE_2K`); CPython `0.3.0`: `2.7592` (`+0.8337`); CPython `0.4.0`: `2.0193` (`+0.0937`). GSM8K `0.4.0` & MBPP: `NOT_MEASURED` | **Mixed / unmatched:** GSM8K `0.2.0*`: `1.9679` (`+0.0655` vs `BPE_2K`); CPython `0.2.0*`: `1.9898` (`+0.0643`); CPython `0.3.0*`: **`1.8010`** (`-0.1245` vs carried-forward P6 `BPE_2K`, **but** `1.42×` params, `1.381` vs `1.619` epochs, non-canonical). GSM8K `0.3.0*` & MBPP: `NOT_MEASURED` | Lowest headline GSM8K (`1.9024`; E3 `7.11M` control `1.7898`); CPython `1.9255`; MBPP: `NOT_MEASURED` |

**Core diagnostic conclusion:** RTF's losses relative to `BPE_2K` are **structurally and mechanistically explained** by (1) emitting **two tokens `(R:<ROLE>, V:<VALUE>)` per atom**, including **two tokens per fallback byte**, which cuts effective `ctx=256` context in bytes by **2.11×–2.81×** and spends `~16.4%` of total LM bits (`0.3286 BPB` in `RTF 0.4.0` s21) on `R:` tags, and (2) an **uncapped subword/role vocabulary** (`V=38,496` on CPython, `75.3%` token-embedding params, `23.2%` test utilization, `+0.1314` nats overfit gap at `0.88` epochs). NRTF's gap to `BPE_2K` is much smaller because it emits **1 token per span** and **1 token per fallback byte** (`V<=8,192`), and its P7→P8 CPython gain (`1.9898 → 1.8010`) tracks programming-language span engineering (`_CORE_WS_SEED` + `_SUBCHUNK_RE`) plus `+21%` more corpus exposure (`1.14 → 1.38` epochs)—but **no evidence establishes tokenizer superiority over `BPE_2K`**, because cross-family LM runs are confounded by parameters, epochs, harness, and missing `GSM8K`/`MBPP` measurements.

---

## Distinction Between Three Performance Categories

1. **RTF's engineering strengths (`VERIFIED` / `AGGREGATE-CONFIRMED`):** Lossless typed `[T, R, V]` representation preserving syntactic roles, deterministic `R:UTF8_BYTE` fallback + hex-escaped whitespace (`WS_<hex>`), `strict=True` pair-stream validation (`V01`–`V05`), SHA-256 snapshot integrity, raw `bytes`/NUL support (`0.4.0`/`0.4.1`), and large pure-Python speed recovery (`3.05×` decode on CPython `0.3.0 → 0.4.0`).
2. **NRTF's observed strengths (`AGGREGATE-CONFIRMED`, strictly non-canonical):** Compact `1`-token-per-span representation, tight `V <= 8,192` cap (`86 KB` CPython snapshot), strong code-span compression on CPython (`0.4047 tok/B`, `1.23×` `BPE_2K`), and highest stored mean encode/decode throughput among P8 lossless-design arms (`8.67–12.28 MiB/s` enc, `14.61–22.28 MiB/s` dec).
3. **Actual LM performance (`VERIFIED` arithmetic from stored totals; cross-family causal comparison `NOT-VERIFIABLE`):** Neither tokenizer establishes an LM advantage over `BPE_2K`. `RTF` trails `BPE_2K` on every measured BPB cell; `NRTF 0.2.0*` trails `BPE_2K` on both GSM8K and CPython; `NRTF 0.3.0*` records a lower observed CPython BPB (`1.8010` vs `1.9255`), but under unmatched parameters (`1.42×`), fewer epochs (`1.381` vs `1.619`), different phase/harness, and without GSM8K/MBPP measurements.

---

## Investigation A — Token Efficiency

### A1. Measured Lossless Token Density (`tok/B`, lower is better)

| Dataset (test bytes) | `BYTE_260` (P6) | `BPE_2K` (P6) | `RTF 0.3.0` (P7/P8) | `RTF 0.4.0` (P8) | `NRTF 0.2.0*` (P7/P8) | `NRTF 0.3.0*` (P8) | `RTF 0.4.0 / BPE` | `NRTF 0.3.0* / BPE` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| GSM8K (`729,560`) | `1.0036` | **`0.3464`** | `0.9753` | `0.9721` | `0.5098` | `0.5098` | **`2.81×`** | **`1.47×`** |
| CPython (`1,301,038`) | `1.0003` | **`0.3300`** | `1.1268` | `0.6975` | `0.5108` | `0.4047` | **`2.11×`** | **`1.23×`** |
| MBPP (`119,956`) | `1.0043` | **`0.4118`** | `1.2585` | `1.2227` | `0.7032` | `0.6260` | **`2.97×`** | **`1.52×`** |

*Classification:* **`VERIFIED`** from raw token/byte counts (`TEST_A_REPRODUCIBILITY/TOKEN_DENSITY_RECALCULATION.csv`, 19 full-precision at `0.0` diff, 9 P8 4-dp within `4.01e-5`). Lossy arms (`RTF 0.2.1` CPython `0.2598`, `NRTF 0.1.0*` `0.1092–0.1845`, `RTF 0.4.0 struct_bf`) are **excluded** because they achieve lower token counts by dropping whitespace and/or emitting `<unk>` (`0%` byte-exact).

### A2. Why `BPE_2K` Achieves Lower Tokens per Byte
1. **Single-stream variable-length byte merges (`VERIFIED` architectural contrast):** `BPE_2K` merges arbitrary adjacent byte pairs across word, whitespace, punctuation, and identifier boundaries into 1 token with zero structural-role prefix (`0%` structural share).
2. **No per-atom role doubling (`VERIFIED`):** Every RTF atom emits **2 tokens** (`R:<ROLE>`, `V:<VALUE>`), imposing a hard `2×` floor per logical atom before any subword/byte fallback occurs (`TBAF_PHASE8_FINAL_CLOSURE_001/packages/rtf_v0_4_0/src/rtf_v4/tokenizer.py`, lines 581–590).
3. **No regex-boundary rigidity (`HYPOTHESIS` for magnitude; `VERIFIED` for mechanism):** Both `RTF` (`_TOKEN_RE_V4`, `_WS_CHUNK_RE`) and `NRTF` (`_SPAN_RE`) partition text at fixed syntactic boundaries (words, whitespace runs, digits, operators, single punctuation chars). They cannot merge common cross-boundary sequences such as `):\n    `, `self.`, `", "`, or `the ` (word + trailing space) into a single token, whereas `BPE_2K` can. *(Exact count of lost cross-boundary merges is `NOT-MEASURED`.)*

### A3. Which Categories Drive Token Expansion & Dataset Concentration
- **RTF double-counts fallback bytes (`VERIFIED` from `benchmark_phase8.py` line 311 & `PHASE8_OOV_RESULTS.csv`):** The reported `fallback_token_count` counts only `V:B_xx` tokens, **not** their paired `R:UTF8_BYTE` tokens. True token share consumed by byte-fallback pairs is **`2 × fallback_pct`**:
  - `RTF 0.3.0` CPython: `462,327` `V:B_xx` (`31.54%`) → **`924,654` tokens (`63.07%` of all `1,466,002` tokens!)**
  - `RTF 0.4.0` CPython: `42,923` `V:B_xx` (`4.73%`) → **`85,846` tokens (`9.46%` of `907,422`)**
  - `RTF 0.4.0` MBPP: `19,370` `V:B_xx` (`13.21%`) → **`38,740` tokens (`26.41%` of `146,672`)**
  - `RTF 0.4.0` GSM8K: `26,451` `V:B_xx` (`3.73%`) → **`52,902` tokens (`7.46%` of `709,176`)**
- **Whitespace & string-literal fragmentation (`AGGREGATE-CONFIRMED` for CPython `0.3.0 → 0.4.0`):** Adding `_WS_CHUNK_RE` (multi-level indents `4/8/12/16` spaces and `\n`+indent) and `_LITERAL_PIECE_RE` slashed CPython fallback by `-85.0%` (`31.54% → 4.73%`) and `tok/B` by `-38.1%` (`1.1268 → 0.6975`).
- **Dataset-specific concentration (`VERIFIED`):**
  - **CPython Stdlib** benefited most from `P7 → P8` code/indent rules (`RTF`: `-38.1% tok/B`; `NRTF`: `-20.8% tok/B`).
  - **MBPP** has the **worst `tok/B`** for every exact tokenizer (`RTF 0.4.0`: `1.2227`, **worse than byte-level `1.0043`**; `NRTF 0.3.0*`: `0.6260`) because its tiny training split (`120` docs / `58,551` B vs `257` test docs / `119,956` B) under `min_freq=2` yields tiny vocabularies (`1,171` RTF / `1,063` NRTF) and high fallback (`13.21%` / `24.28%`).
  - **GSM8K** showed **almost zero `P7 → P8` change** (`RTF`: `0.9753 → 0.9721`, `-0.3%`; `NRTF`: `0.5098 → 0.5098`, `0.0%`), proving the P8 span optimizations targeted Python indentation/operators/snake-camel identifiers that barely occur in math word problems! Even with only `3.73%` `V:B_xx` fallback on GSM8K, `RTF 0.4.0` still sits at `0.9721 tok/B`—proving its GSM8K overhead is dominated by **structural `R:` doubling + separate whitespace tokens**, NOT byte fallback!
- **Different weaknesses between RTF and NRTF:**
  - **RTF** pays a fixed **2× per-atom role tax** on *all* datasets (so even low-fallback GSM8K is `0.9721 tok/B`, `2.81×` `BPE_2K`).
  - **NRTF** avoids the role tax (`1` token/span) and stays near `BPE_2K` on code with enough training data (`1.23×` on CPython), **but** suffers high single-byte `<0x..>` fallback (`8.69%–24.28%`) from its `V <= 8,192` cap and `min_freq=2` span-level OOVs.
- **Missing measurements (`NOT-MEASURED`):** Per-category token counts (whitespace vs identifier vs operator vs punctuation vs string literal vs digits vs fallback) inside the encoded streams are **not archived** (no encoded stream files exist; `DISCREPANCY_REGISTER.csv` `DR-009`).

---

## Investigation B — Structural Overhead (RTF)

### B1. Exact Structural Share & Decomposition (`VERIFIED` from LM run JSONs)

| Dataset | Arm (Phase, seed/agg) | Scored Tokens | `STRUCTURAL_T` Share | `STRUCTURAL_R` Share | `VALUE_KNOWN` Share | `STRUCTURAL_R` Acc | `VALUE_KNOWN` Acc | Overall Top-1 | Inflation Gap (`Overall − Value`) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| GSM8K | `RTF_FLAT 0.2.1` (P6, n=5) | `411,528` | `0.00%` | **`49.95%`** | `48.90%` | `83.00%` | `31.91%` | `57.39%` | **`+25.47 pp`** |
| CPython | `RTF_FLAT 0.2.1` (P6, n=5) | `336,608` | `0.00%` | **`50.16%`** | `46.12%` | `74.13%` | `40.10%` | `55.67%` | **`+15.58 pp`** |
| GSM8K | `RTF 0.3.0` (P7 LM, n=3) | `708,120` | `0.00%` | **`50.06%`** | `49.75%` | `87.17%` | `53.01%` | `70.19%` | **`+17.19 pp`** |
| CPython | `RTF 0.3.0` (P7 LM, n=3) | `1,547,892` | `0.00%` | **`50.19%`** | `49.80%` | `90.59%` | `32.87%` | `61.83%` | **`+28.96 pp`** |
| CPython | `RTF 0.4.0` (P8 LM, s20261221) | `903,790` | `0.00%` | **`50.18%`** | `49.80%` | `80.14%` | `42.56%` | `61.41%` | **`+18.85 pp`** |

*Why `STRUCTURAL_T` is `0.00%`:* `T:<DOMAIN>` is emitted exactly once as index `0` of each document (`rtf_v4/tokenizer.py`, line 585). Under `inp, tgt = xb[:, :-1], xb[:, 1:]`, token `0` of every 256-token chunk is never a prediction target (`VERIFIED`).

*Most frequent structural role categories (`VERIFIED` from code; exact corpus counts `NOT-MEASURED`):*
- `R:WHITESPACE` (between nearly every pair of code/prose tokens when `preserve_whitespace=True`)
- `R:UTF8_BYTE` (`42,923` occurrences = `4.73%` of CPython `0.4.0` tokens; `462,327` = `31.54%` of CPython `0.3.0` tokens!)
- `R:VARIABLE_BINDING` / `R:WORD` / `R:SUBWORD_CONT` / `R:DELIMITER` / `R:STRING_LITERAL` / `R:INTEGER_LITERAL` (assigned by `_fast_classify`, `rtf_v4/tokenizer.py` lines 151–169).
- **Exact per-role frequency histograms are `NOT-MEASURED`** because raw encoded streams were not retained.

### B2. NLL / Bits-per-Byte Cost of Structural `R:` Tokens (CPython, seed `20261221`)

| Model | `STRUCTURAL_R` Count | `R:` NLL (nats/tok) | `R:` BPB Contribution | `%` of Total BPB | `VALUE_KNOWN` Count | `V:` NLL (nats/tok) | `V:` BPB Contribution | `%` of Total BPB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `RTF 0.3.0` (P7 LM) | `776,845` | `0.3266` | `0.2813` | **`10.2%`** | `770,868` | `2.8913` | `2.4715` | `89.7%` |
| `RTF 0.4.0` (P8 LM) | `453,532` | `0.6533` | **`0.3286`** | **`16.4%`** | `450,079` | `3.3648` | `1.6793` | `83.6%` |

*(Note: summing rounded category products for `RTF 0.4.0` s20261221 yields `1,811,955` nats vs stored `overall_nll_nats = 1,810,043`, a `0.106%` reduction difference—disclosed cleanly; `NRTF 0.3.0*` matches to `0.00` nats.)*

**Key diagnostic insight (`VERIFIED`):**
- In `RTF 0.4.0`, **`0.3286 BPB` (`16.4%` of total BPB)** goes purely toward predicting `R:` structural tags—**more than 3.5× the entire `0.0937 BPB` gap between `RTF 0.4.0` (`2.0193`) and `BPE_2K` (`1.9255`)!**
- However, **do not naively assume deleting `R:` tags saves `0.3286 BPB`** (`HYPOTHESIS`): `R:` tags carry disambiguation (e.g., `R:WHITESPACE` + `V:WS_20` vs identifier `V:WS_20`, keyword vs variable roles) and reduce uncertainty over the *following* `V:` token! Still, in a flat LM, emitting `R:` explicitly forces **50% of all transformer sequence positions** to be spent on `R:` rather than content bytes—shrinking effective `ctx=256` context from `776` B (`BPE_2K`) to `367` B (`RTF 0.4.0` CPython) / `263` B (GSM8K).
- **Why `RTF 0.3.0` had *higher* `STRUCTURAL_R` accuracy (`90.75%`) than `0.4.0` (`80.14%`) despite *much worse* BPB (`2.7592` vs `2.0193`):** Fallback pairs (`R:UTF8_BYTE, V:B_xx`) were `63.1%` of `0.3.0` exact tokens, creating trivially predictable `R:UTF8_BYTE` repetition. Eliminating fallback bloat made `R:` transitions *less* trivially repetitive (`80.14%` acc, `0.6533` nats/tok) while slashing total `VALUE_KNOWN` bits by **`−32.1%`** (`3.215M → 2.185M` bits)!
- **Accuracy distortion (`VERIFIED`):** Overall top-1 accuracy must **never** be treated as equivalent to content accuracy across RTF vs BPE/BYTE/NRTF (`+15.6` to `+29.0 pp` structural inflation). Even `value_known_acc` is tokenization-dependent with non-comparable denominators (`RTF 0.4.0` `450,079` vs `NRTF 0.3.0*` `524,163` vs `BPE_2K` `427,448` vs `BYTE_260` `1,296,026`).

---

## Investigation C — Vocabulary & Fallback Behaviour

### C1. Vocabulary Size, Utilization, Singletons & Fallback (`VERIFIED` / `AGGREGATE-CONFIRMED`)

| Dataset | Arm | Vocab Size | Test Util % | Train Singleton % (P7 CSV) | OOV % | `V`/Span Fallback % | Effective RTF Pair Fallback % |
|---|---|---:|---:|---:|---:|---:|---:|
| GSM8K | `BYTE_260` (P6) | `260` | — (`NOT-MEASURED`) | — | `0.00%` | `0%` | N/A |
| GSM8K | `BPE_2K` (P6) | `2,048` | — (`NOT-MEASURED`) | — | `0.00%` | `0%` | N/A |
| GSM8K | `RTF 0.2.1` (lossy) | `15,107` | `34.46%` | `20.55%` | `0.83%` | `0%` | `0%` |
| GSM8K | `RTF 0.3.0` (`exact_ws`) | `12,002` | `41.41%` | `17.97%` | `0.00%` | `4.03%` | **`8.05%`** |
| GSM8K | `RTF 0.4.0` (`exact_ws`) | `12,050` | `41.18%` | — (`NOT-MEASURED`) | `0.00%` | `3.73%` | **`7.46%`** |
| GSM8K | `NRTF 0.1.0*` (lossy) | `47,112` | `20.26%` | `40.91%` | `5.95%` | `0%` | N/A |
| GSM8K | `NRTF 0.2.0*` (exact) | `8,192` | `51.50%` | `14.34%` | `0.00%` | `8.68%` | N/A |
| GSM8K | `NRTF 0.3.0*` (exact) | `8,192` | `51.49%` | — (`NOT-MEASURED`) | `0.00%` | `8.69%` | N/A |
| CPython | `RTF 0.2.1` (lossy) | `62,759` | **`12.13%`** | `31.29%` | `3.69%` | `0%` | `0%` |
| CPython | `RTF 0.3.0` (`exact_ws`) | `21,706` | `30.28%` | `23.58%` | `0.00%` | `31.54%` | **`63.07%`** |
| CPython | `RTF 0.4.0` (`exact_ws`) | **`38,496`** | **`23.20%`** | — (`NOT-MEASURED`) | `0.00%` | `4.73%` | **`9.46%`** |
| CPython | `NRTF 0.1.0*` (lossy) | `142,042` | **`8.67%`** | `40.50%` | `16.64%` | `0%` | N/A |
| CPython | `NRTF 0.2.0*` (exact) | `8,192` | `60.52%` | `13.51%` | `0.00%` | `29.98%` | N/A |
| CPython | `NRTF 0.3.0*` (exact) | **`8,192`** | **`62.82%`** | — (`NOT-MEASURED`) | `0.00%` | **`17.09%`** | N/A |
| MBPP | `RTF 0.4.0` (`exact_ws`) | `1,171` | `50.81%` | `5.26%` *(0.3.0)* | `0.00%` | `13.21%` | **`26.41%`** |
| MBPP | `NRTF 0.3.0*` (exact) | `1,063` | `48.45%` | `7.36%` *(0.2.0*)* | `0.00%` | **`24.28%`** | N/A |

### C2. Diagnostic Findings on Vocab & Fallback
- **RTF 0.4.0 CPython vocabulary bloat (`VERIFIED`):** Setting `split_subwords="fallback"` with **no `max_vocab` cap** (`run_phase8_lm_bounded.py` line 41) + counting *both* whole atoms and decomposed sub-chunks (`rtf_v4/tokenizer.py` lines 437–447) swelled CPython vocabulary from `21,706` (`0.3.0`) to **`38,496` (`0.4.0`)** (`+77.4%`), dropping test utilization from `30.28% → 23.20%` (**`76.8%` of vocabulary unused on test!**) and pushing **`75.3%` of LM parameters into token embeddings** (`9,854,976` of `13,080,064`). This also doubled `fit_peak_mb` (`9.603 → 20.187 MiB`, `+110.2%`).
- **NRTF's `V=8,192` cap vs. fallback trade-off (`VERIFIED` mechanism; `AGGREGATE-CONFIRMED` counts):** On CPython and GSM8K, `NRTF` hits its hard `8,192` ceiling, yielding high utilization (`51.5%–62.8%`) and compact embeddings (`2.10M` token-emb params), **but** forces `8.69%` (GSM8K), `17.09%` (CPython), and `24.28%` (MBPP) `<0x..>` byte fallback.
- **MBPP data-starvation failure (`VERIFIED`):** Only `120` train documents (`58,551` B) exist for MBPP, so `min_freq=2` drops the majority of unique tokens—leaving `1,171` (RTF) and `1,063` (NRTF) vocab entries and causing `24.28%` `<0x..>` fallback (NRTF) and `1.2227 tok/B` (RTF, worse than raw bytes!).
- **Missing token-frequency distributions (`NOT-MEASURED`):** Full Zipf/rank-frequency histograms and top-k frequent/rare token lists are **not retained** in the archive; only scalar `vocab_utilization_pct`, `singleton_pct`, and `renyi_efficiency_2_5` (Phase 7 only) exist.
- **Does `NRTF 0.3.0*`'s programming-language representation relate to its lower CPython BPB? (`HYPOTHESIS`, strongly consistent with within-NRTF P7→P8 shift, NOT proven vs `BPE_2K`):**
  - Between `NRTF 0.2.0*` (P7) and `NRTF 0.3.0*` (P8), the **only** algorithmic changes affecting tokenization were seeding multi-level Python indents (`8/12/16` spaces, `\n+indent`), multi-char Python operators (`==`, `!=`, `<=`, `>=`, `:=`, `->`, `**`, `//`), and lossless camel/snake sub-chunk fallback (`_SUBCHUNK_RE`) — keeping `V=8,192` and `total_params=5,322,240` **identical**.
  - On **GSM8K** (math prose, minimal indentation/operators/snake_case), `tok/B` stayed **`0.5098 → 0.5098`** and fallback stayed **`8.68% → 8.69%`**.
  - On **CPython Stdlib**, fallback plunged **`29.98% → 17.09%` (`−43.0%`)**, `tok/B` dropped **`0.5108 → 0.4047` (`−20.8%`)**, effective context grew **`501 → 633` B (`+26.2%`)**, epochs grew **`1.142 → 1.381` (`+21.0%`)**, and BPB improved **`1.9898 → 1.8010` (`−0.1888 BPB`)**.
  - **Crucial caveat:** We cannot separate the causal share of (a) Python span/indent tokens, (b) `+21%` more corpus epochs, or (c) `1.42×` larger model params vs `BPE_2K` without a matched-budget ablation.

---

## Investigation D — Language-Model Performance (BPB)

### D1. Complete Measured & Missing Comparison Matrix

*Shared LM core (`GPTSmall`, tied input/output embeddings): `d_model=256, n_layers=4, n_heads=4, ffn=1024, ctx=256, dropout=0.1` (`3,225,088` core+pos params), `AdamW(lr=3e-4, betas=(0.9,0.95), wd=0.1)`, 600 steps (unless E2/E3), cosine decay with `10%` warmup. Exception: E3 `BPE_2K_CAP_7M` widens core to `6,452,480` (`d_model=320, n_layers=5, n_heads=8, ffn=1344`).*  
*Scoring protocol (`VERIFIED`): per-doc 256-token non-overlapping chunks, `<2`-token chunks dropped, first token of every chunk unscored (`0.396%–0.607%` excluded across 14 measured rows), all raw test bytes in denominator (`GSM8K 729,560`, `CPython 1,301,038`).*

| Dataset | Arm (Phase) | `V` | Total Params (`% tok_emb`) | Epochs | Steps / `n` | Eff. Ctx (B/256 tok) | BPB Mean ± SD | `overfit_gap` (nats) | `excl%` | Status |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| GSM8K | `BYTE_260` (P6) | `260` | `3.29M` (`2.0%`) | `1.083` | `600 / 5` | `255` | `2.9213 ± 0.0225` | — | `0.480%` | `AGGREGATE-CONFIRMED` |
| GSM8K | `BPE_2K` (P6) | `2,048` | `3.75M` (`14.0%`) | `2.465` | `600 / 5` | `739` | **`1.9024 ± 0.0035`** | — | `0.607%` | `AGGREGATE-CONFIRMED` |
| GSM8K | `BPE_2K_CAP_7M` (E3) | `2,048` | `7.11M` (`7.4%`)* | `2.463` | `600 / 3` | `739` | **`1.7898 ± 0.0060`** | — | `0.607%` | `AGGREGATE-CONFIRMED` |
| GSM8K | `RTF 0.3.0` (P7 LM-fit†) | `11,996` | `6.30M` (`48.8%`) | `1.153` | `600 / 3` | `~262` | `2.0914 ± 0.0082` | `+0.025` (s21) | `0.483%` | `AGGREGATE-CONFIRMED` |
| GSM8K | `RTF 0.4.0` (P8) | `12,050` | — | — | — | `263` | **`NOT_MEASURED`** | — | — | `NOT-MEASURED` |
| GSM8K | `NRTF 0.2.0*` (P7) | `8,192` | `5.32M` (`39.4%`) | `1.931` | `600 / 3` | `502` | `1.9679 ± 0.0107` | — | `0.556%` | `AGGREGATE-CONFIRMED` |
| GSM8K | `NRTF 0.3.0*` (P8) | `8,192` | — | — | — | `502` | **`NOT_MEASURED`** | — | — | `NOT-MEASURED` |
| CPython | `BYTE_260` (P6) | `260` | `3.29M` (`2.0%`) | `0.552` | `600 / 5` | `256` | `2.8794 ± 0.0037` | `+0.0090` | `0.399%` | `AGGREGATE-CONFIRMED` |
| CPython | `BPE_2K` (P6) | `2,048` | `3.75M` (`14.0%`) | `1.619` | `600 / 5` | `776` | `1.9255 ± 0.0043` | — | `0.411%` | `AGGREGATE-CONFIRMED` |
| CPython | `RTF 0.3.0` (P7 LM-fit†) | `29,629` | `10.81M` (`70.2%`) | `0.567` | `600 / 3` | `214` | `2.7592 ± 0.0051` | `−0.0138` | `0.396%` | `AGGREGATE-CONFIRMED` |
| CPython | `RTF 0.4.0` (P8) | `38,496` | `13.08M` (`75.3%`) | `0.880` | `600 / 3` | `367` | `2.0193 ± 0.0108` | **`+0.1314`** | `0.400%` | `AGGREGATE-CONFIRMED` |
| CPython | `NRTF 0.2.0*` (P7) | `8,192` | `5.32M` (`39.4%`) | `1.142` | `600 / 3` | `501` | `1.9898 ± 0.0066` | `+0.0194` | `0.404%` | `AGGREGATE-CONFIRMED` |
| CPython | `NRTF 0.3.0*` (P8) | `8,192` | `5.32M` (`39.4%`) | `1.381` | `600 / 3` | `633` | **`1.8010 ± 0.0043`** | `+0.0464` | `0.409%` | `AGGREGATE-CONFIRMED` |
| MBPP | All 6 arms | — | — | — | — | — | **`NOT_MEASURED`** | — | — | `NOT-MEASURED` |

*\*E3 widens transformer core (`6,452,480` vs `3,225,088`). †P7 RTF LM fit used `split_subwords=False` (`11,996 / 29,629` vocab), distinct from intrinsic/P8 `exact_ws` (`split_subwords=True`, `12,002 / 21,706`).*  
*Note: Per-run BPB arithmetic (`overall_nll_bits / raw_test_bytes`) is `VERIFIED` for all 50 measured runs, while token-level LM forward scoring itself is `NOT-VERIFIABLE` (no archived logits).*

### D2. Why RTF's Measured BPB Is Worse Than `BPE_2K` (4 Converging Factors)
1. **Structural `R:` tax (`VERIFIED`):** `RTF 0.4.0` spends `50.18%` of token positions and `~16.4%` of total BPB (`0.3286 BPB`) predicting `R:` role tags.
2. **Half-width effective byte context (`VERIFIED`):** Fixed `ctx=256` tokens exposes `RTF 0.4.0` to only `367` bytes (CPython) / `263` bytes (GSM8K) vs `BPE_2K`'s `776` / `739` bytes (**`2.11×–2.81×` shorter memory horizon**).
3. **Under-training under fixed 600 steps (`VERIFIED`):** Higher `tok/B` causes 600 fixed-token steps to cover far fewer corpus epochs: `RTF 0.4.0` CPython saw **`0.880` epochs** (vs `BPE_2K` **`1.619`**); `RTF 0.3.0` CPython saw only **`0.567` epochs** (`overfit_gap = −0.0138` nats); `RTF 0.3.0` GSM8K saw **`1.153` epochs** (vs `BPE_2K` **`2.465`**).
4. **Vocab sparsity & overfitting (`AGGREGATE-CONFIRMED` / `HYPOTHESIS`):** Despite seeing *only* `0.88` epochs, `RTF 0.4.0` CPython (`V=38,496`) already exhibits a **`+0.1314` nats overfit gap** (**`2.83×` larger** than `NRTF 0.3.0*`'s `+0.0464` nats at `1.38` epochs!), consistent with `76.8%` unused test vocab and `75.3%` embedding parameters. Also **training compute cost** is much higher (`388 s`, `1,193.5 MiB` VRAM vs `NRTF 0.3.0*`'s `176 s`, `336.6 MiB` VRAM).

### D3. Why `NRTF 0.3.0*` Has Lower Observed CPython BPB (`1.8010`) — Without Establishing Advantage
- **Observed delta vs carried-forward `BPE_2K`:** `−0.1245 BPB` (`1.8010` vs `1.9255`), **but**:
  - `NRTF 0.3.0*` has **`1.42×` total params** (`5.32M` vs `3.75M`) and **`4.0×` token-embedding params** (`2.10M` vs `0.52M`). *(Contrast E3: boosting `BPE_2K` core params `3.23M → 6.45M` on GSM8K lowered BPB by `−0.1126 BPB` from `1.9024 → 1.7898`!)*
  - `NRTF 0.3.0*` saw **`0.24` fewer epochs** (`1.381` vs `1.619`) and had **shorter byte context** (`633` vs `776` B)—meaning its `1.8010` result is *not* simply "more epochs" or "longer context" than `BPE_2K`! It *is* a genuine hypothesis-generating signal (`HYPOTHESIS`) that Python-aware whole-word/indent/operator spans (`V=8,192`) may predict Python source tightly—**yet** it cannot rule out parameter capacity (`+1.57M` embedding params), P6-vs-P8 harness drift, or dataset specificity (since `NRTF 0.3.0*` GSM8K & MBPP are `NOT_MEASURED` and `NRTF 0.2.0*` trailed `BPE_2K` on *both* GSM8K and CPython).

---

## Investigation E — Throughput (Phase 8 Controlled Harness, `MiB/s`)

### E1. Within-P8 Lossless Throughput (`MiB/s` = `bytes / 1024² / dt`, `repeat=5`, `bg_cpu = 12.11%–16.67%`)

| Dataset (`bytes`) | `RTF 0.3.0` enc / dec | `RTF 0.4.0` enc / dec | `NRTF 0.2.0*` enc / dec | `NRTF 0.3.0*` enc / dec | `NRTF 0.3.0* / RTF 0.4.0` Speedup (enc / dec) | `RTF / NRTF` Token Ratio |
|---|---:|---:|---:|---:|---:|---:|
| GSM8K (`729,560`) | `1.73 / 4.26` | `2.60 / 8.87` | `8.17 / 6.24` | **`8.67 / 16.41`** | **`3.33× / 1.85×`** | `1.91×` |
| CPython (`1,301,038`) | `2.66 / 4.18` | `5.23 / 12.73` | `9.62 / 5.61` | **`12.28 / 22.28`** | **`2.35× / 1.75×`** | `1.72×` |
| MBPP (`119,956`) | `1.76 / 3.87` | `2.84 / 7.54` | `7.37 / 4.22` | **`9.22 / 14.61`** | **`3.25× / 1.94×`** | `1.95×` |

*(For decimal `MB/s` reference only: multiply `MiB/s` by `1.048576`, e.g., `NRTF 0.3.0*` CPython `12.88 / 23.36 MB/s`, `RTF 0.4.0` `5.48 / 13.35 MB/s`. Phase 6 remediation `BYTE_260` / `BPE_2K` are **NOT** ranked against Phase 8.)*

### E2. Why `NRTF 0.3.0*` Leads P8 Lossless Throughput (`VERIFIED` from `cProfile` + Source Code)
1. **~1.72×–2.00× fewer tokens processed per byte (`VERIFIED`):** Every `RTF` atom emits 2 tokens (`R`, `V`), whereas `NRTF` emits 1 token per span. On the `47,770 B` `cProfile` buffer (`PERFORMANCE_AND_RESOURCE_AUDIT.md`), `RTF 0.4.0` emitted **`38,422` tokens** vs `NRTF 0.3.0*`'s **`19,201` tokens** (`2.00×`).
2. **Encode path overhead (`VERIFIED` by `cProfile`):**
   - `RTF 0.4.0` (`0.325 s`): `tokenize_atoms_v4` consumes **`0.228 s` (`70.2%`)** (`re.Match.span()` `0.040 s`, `group(0)` `0.024 s`, `_fast_classify` `0.046 s`), plus `_resolve_pair_tuple` **`0.055 s` (`16.9%`)** doing dual `_r_to_id`/`_v_to_id` lookups and tuple caching.
   - `NRTF 0.3.0*` (`0.091 s`, **`3.57×` faster**): single `_SPAN_RE.findall(text)` (`0.015 s`), inline `t2i_get(sp)` (`0.017 s`), single-char `s[0] == "<"` guard—zero classification, zero pair resolution!
3. **Decode path overhead (`VERIFIED` by `cProfile`):**
   - `RTF 0.4.0` (`0.141 s`): iterates `2×` more tokens **and** executes a `prev_r` role-disambiguation state machine selecting among `_id_to_literal_bytes`, `_id_to_ws_bytes`, and `_id_to_byte_val` plus `_id_to_kind`.
   - `NRTF 0.3.0*` (`0.054 s`, **`2.61×` faster**): single immutable `_id_to_bytes: tuple[bytes, ...]` indexed directly with no `prev_r` state.
4. **What cannot be established (`NOT-VERIFIABLE`):** Exact repetition-level variance/SD/median/p95 (`42` P8 op rows lack raw timing arrays), effect of background CPU (`12.11%–16.67%`, no enforced threshold), and any cross-harness or cross-language ranking vs Rust `BPE_2K` (different harness, slice, unit, and implementation language). *(Note: `PHASE8_PERFORMANCE_ANALYSIS.md` line 12 casually compares `NRTF 0.3.0*` P8 vs `BPE_2K` P6 Rust batch; that cross-harness comparison is **invalid** and rejected here.)*

---

## Final Research Question

> **What specific design characteristics make RTF and NRTF useful, what characteristics make them less competitive than BPE in particular measurements, and which of these weaknesses appear technically addressable without abandoning either tokenizer's existing architecture?**

### 1. What Makes Them Useful
- **RTF (`0.4.0`/`0.4.1`):** Explicit, auditable `[T, R, V]` semantic tagging (domain, syntactic role, value) combined with deterministic `100%` byte-exactness (`WS_<hex>` + `R:UTF8_BYTE`), `strict=True` pair-stream structural validation, zero-OOV safety, and compact `v4` snapshots (`14.5–618.8 KB`). Useful where **explicit syntactic/role typing and exact round-trip auditability** matter—not as a drop-in minimal-token-count LM tokenizer.
- **NRTF\* (`0.3.0*`/`0.3.1*`, non-canonical prototype):** Simple, dependency-free single-stream span tokenization with bounded vocabulary (`V <= 8,192`), `100%` byte-exactness via reserved `<0x00>..<0xFF>` slots and collision escaping, tiny snapshots (`11–86 KB`), fast pure-Python LUT decode (`22.28 MiB/s` on CPython), and promising (though unmatched) CPython code BPB (`1.8010`).

### 2. What Makes Them Less Competitive Than `BPE_2K`
- **RTF vs `BPE_2K`:** (a) **Fixed 2-token `(R, V)` pair overhead** (`50.18%` `R:` share → `2.11×–2.97×` `tok/B`, `2.11×–2.81×` shorter `ctx=256` byte horizon, `~16.4%` of LM BPB spent on `R:` tags, `2×` fallback token cost); (b) **uncapped `V=38,496` CPython vocab** (`76.8%` unused on test, `75.3%` embedding params, `+0.1314` nats overfit gap at `0.88` ep, `388 s` / `1.19 GiB` VRAM, `+110.2%` `fit_peak_mb`); (c) **pure-Python regex/classify loop** (`70.2%` encode hotspot).
- **NRTF\* vs `BPE_2K`:** (a) **Fixed regex span boundaries** (cannot merge common cross-boundary sequences); (b) **`V <= 8,192` + `min_freq=2` span fallback** (`8.69%–24.28%` `<0x..>` byte tokens, `1.23×–1.52×` `tok/B`, weak on small `MBPP` train split); (c) **governance blocker** (`NON_CANONICAL_INTERNAL_PROTOTYPE_*`, `G14 PARTIAL`).

### 3. Weaknesses Technically Addressable *Without* Abandoning Either Architecture
| Weakness | System | Addressable Without Architecture Change? | Concrete Non-Architectural Approach (Future Work — Requires Separate Authorization) |
|---|---|---|---|
| CPython vocab bloat (`38,496`), `75.3%` embedding share, `+110%` `fit_peak_mb` | RTF | **Yes** | Tune existing `max_vocab` / `min_freq` / `split_subwords="always"` parameters (already built into `RTFTokenizerV4`) to prune rare whole atoms and measure BPB/utilization trade-off. |
| Pure-Python encode hotspot (`tokenize_atoms_v4` `70.2%`) & decode loop | RTF & NRTF\* | **Yes** | Optional Cython/Rust acceleration of the *exact same* lexing/LUT algorithms (zero change to `[T, R, V]` or span semantics or token outputs). |
| Fallback rate on unseen/small corpora (`MBPP` `24.28%`, `CPython` `17.09%`) | NRTF\* | **Yes** | Tune `max_vocab_size`, `min_freq=1` on tiny corpora, or domain-agnostic whitespace/subword seeding while keeping single-stream span + `<0x..>` architecture. |
| `RTF` `R:` token-position doubling (`50.18%` share, `2×` fallback cost) | RTF | **Partially / No** | **Not removable in flat `[T, R, V]`** without changing the sequence format. Can be *mitigated on the model side* (e.g., factored heads/chain-rule masking like Track E1, or longer `ctx` window) while keeping the RTF tokenizer unchanged—whereas fusing `(R, V)` into a single joint token **would** be an architectural change and is **not** justified unless matched-budget LM experiments prove the `R:` cost outweighs the benefit of typed roles. |
| Canonical rights / ownership (`G14 PARTIAL`) | NRTF\* | **Not technical** | Requires external governance/legal clearance, not engineering changes. |

---

## Companion Deliverables in This Directory

1. `RTF_NRTF_DIAGNOSTIC_REPORT.md` *(this report)*
2. `RTF_PERFORMANCE_STRENGTHS_AND_WEAKNESSES.csv`
3. `NRTF_PERFORMANCE_STRENGTHS_AND_WEAKNESSES.csv`
4. `BPE_COMPARISON_DIAGNOSTIC.csv`
5. `ROOT_CAUSE_AND_HYPOTHESIS_REGISTER.csv`
6. `EVIDENCE_GAPS_AND_FUTURE_TESTS.md`
