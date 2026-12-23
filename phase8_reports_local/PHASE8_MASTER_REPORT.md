# TBAF Phase 8 — Final Engineering, Scientific Validation & Closure Master Report

**Project:** TBAF / RTF / NRTF Tokenizer Research  
**Phase Status:** **Final Planned Phase (Formal Research & Engineering Cycle Closure)**  
**Execution & Verification Pair:** Antigravity (Coordinator / Implementation / Benchmarking) + OpenCode (`opencode v2.6.0`, `opencode/big-pickle`, Independent Read-Only Diagnosis & Verification Reviewer)  
**Final Project Verdict:** **`PHASE8_COMPLETE_WITH_DOCUMENTED_LIMITATIONS`**  
**Final OpenCode Review Sign-Off:** **`PASS_WITH_BOUNDED_LIMITATIONS`**

---

## 1. Executive Summary

Phase 8 was executed as the final planned closure phase following Phase 7's mixed engineering outcome (`IMPROVED_BUT_PARTIALLY_VALIDATED` — where `RTF v0.3.0` and `NRTF v0.2.0` achieved 0% OOV and 100% raw text fidelity but suffered severe pure-Python decode slowdowns, `30%–63%` byte-fallback token inflation, edge-case gaps, and a mislabeled provenance field `DEF-P7-01`).

Through a structured two-agent workflow (Stage 1 baseline hash protection $\to$ Stage 2 parallel Antigravity `cProfile` + OpenCode diagnosis $\to$ Stage 3 independent `RTF v0.4.0` & `NRTF v0.3.0` optimization $\to$ Stage 4 regression/byte-exact testing $\to$ Stage 5 controlled CPU + bounded CPython GPU verification $\to$ Stage 6 OpenCode independent review $\to$ Stage 7 documentation $\to$ Stage 8 safe GitHub publication & HTTPS download-and-hash verification), Phase 8 resolved every engineering defect while keeping `RTF` and `NRTF` completely independent and preserving all historical evidence untouched.

---

## 2. Collaborative Dual-Agent Outcomes (`DEF-*` Resolution)

See `PHASE8_DEFECT_REGISTER.md` and `PHASE8_OPENCODE_INDEPENDENT_REVIEW.md`.
All **`12`** Stage 2 issues (`DEF-RTF-01..06`, `DEF-NRTF-01..04`, `DEF-P7-01..02`) were resolved inside Phase 8:
- **Key OpenCode Catches Resolved:** Uncovered `DEF-P7-01` (`phase7_lm_runs.json` had mislabeled 6 NRTF runs under `RTF_V0_3_0_CANDIDATE` due to `"RTF" in arm_id` substring match), apples-to-apples decode mode separation (`DEF-P7-02`), lone-surrogate & odd-stream strict checks (`DEF-RTF-03`, `DEF-RTF-06`), strict `max_vocab` cap (`DEF-RTF-04`), and UNK `errors="replace"` masking (`DEF-NRTF-03`).
- **Key Antigravity `cProfile` Catches Resolved:** Pinpointed that `63.1%` of Phase 7 RTF Stdlib tokens (`R:UTF8_BYTE + V:B_xx`) came from unchunked multi-space whitespace + un-split string literals, and `1.139s` of `NRTF 0.2.0` decode spent `90%+` time inside per-token string/isinstance/fromhex loops; resolved via precomputed byte lookup tables + greedy whitespace/subword chunking + `encode_bytes`/`decode_bytes` + compact `itos`-only snapshots.

---

## 3. Summary of Key Quantitative Improvements

| Metric (CPython Stdlib `1,301,038 B`, Idle Host, `repeat=5`) | `RTF 0.3.0` (`P7`) | **`RTF 0.4.0` (`P8`)** | Change | `NRTF 0.2.0*` (`P7`) | **`NRTF 0.3.0*` (`P8`)** | Change |
|---|---:|---:|---:|---:|---:|---:|
| Exact Byte SHA-256 Round-Trip | `100.0%` | **`100.0%`** | Held | `100.0%` | **`100.0%`** | Held |
| Held-Out OOV `<unk>` % | `0.00%` | **`0.00%`** | Held | `0.00%` | **`0.00%`** | Held |
| Byte-Fallback Token Share | `31.54%` | **`4.73%`** | **`-85.0%`** | `29.98%` | **`17.09%`** | **`-43.0%`** |
| Tokens / UTF-8 Byte | `1.1268` | **`0.6975`** | **`-38.1%`** | `0.5108` | **`0.4047`** | **`-20.8%`** |
| CPU Encode Throughput (MB/s) | `2.66` | **`5.23`** | **`+96.6%`** | `9.62` | **`12.28`** | **`+27.7%`** |
| CPU Byte-Exact Decode (MB/s) | `4.18` | **`12.73`** | **`3.05x`** | `5.61` | **`22.28`** | **`3.97x`** |
| Tokenizer Snapshot Size (Bytes) | `796,785` | **`618,806`** | **`-22.3%`** | `137,748` | **`86,314`** | **`-37.3%`** |
| CPython LM Test BPB (`600` st, `n=3`) | `2.7592` | **`2.0193`** | **`-0.740 BPB`** | `1.9898` | **`1.8010`** | **`-0.189 BPB`** |
| CPython LM `value_known_acc` | `32.87%` | **`42.27%`** | **`+9.40 pp`** | `43.12%` | `41.13%` | `-1.99 pp` |

*(GSM8K & MBPP full metrics in `PHASE8_BENCHMARK_RESULTS.csv`; figures in `figures/PNG_300DPI/P8Fig1..P8Fig3.png`.)*

---

## 4. Final Architecture Status & Remaining Limitations

1. **RTF (`v0.4.0`):** Validated engineering version preserving strict `[T, R, V]` semantics and `RTF 0.2.1` canonical source untouched. Limitations: pure-Python `[T, R, V]` pair stream still expands sequence lengths (`0.6975 tok/B` Stdlib) relative to untyped BPE (`~0.33`), and bounded CPython `600`-step LM improvement (`2.759 -> 2.019 BPB`) reflects higher epoch exposure (`0.880` vs `0.567`) and `13.08M` total params (`V=38,496`) alongside stream compaction.
2. **NRTF (`v0.3.0`, `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`):** Clean-room prototype now achieves fast lossless CPU speed (`12.28 / 22.28 MB/s` Stdlib), compact vocab (`V <= 8,192`, `86 KB` JSON), and `1.8010 BPB` on CPython Stdlib (`5.32M` params, `1.381` epochs). **Crucial Gate:** Canonical NRTF/AWW identity, ownership, rights clearance, and external promotion remain **UNRESOLVED** (`NOT_VALIDATED` for canonical acceptance).

---

## 5. Publication Inventory & Remote Verification

See `PHASE8_PUBLICATION_MANIFEST.sha256` and `PHASE8_PUBLICATION_VERIFICATION.md` for published repository locations, commit hashes, rights/exclusion notes (omitting `.pt` checkpoints, raw datasets, and local paths, and excluding mislabeled historical `phase7_lm_runs.json` raw copy in favor of annotated exclusion note), and HTTPS download-and-hash verification counts.
