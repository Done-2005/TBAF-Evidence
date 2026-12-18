# Phase 8 OpenCode Independent Review Report (Steps B, C, E, F)

**Reviewing Agent:** OpenCode CLI (`opencode v2.6.0`, model `opencode/big-pickle`, read-only independent session)  
**Primary Coordinator:** Antigravity  
**Verbatim Raw Outputs Preserved On Disk:**
- Step B Initial Diagnosis: `opencode_stepB_diagnosis.md` (`19,474` bytes, `task-1242`)
- Step E Independent Verification Review: `opencode_stepE_review_raw.md` (`13,493` bytes, `task-1325`)

---

## 1. Independent Verification Summary

OpenCode directly inspected `PHASE8_DEFECT_REGISTER.md`, both Phase 8 package sources (`rtf_v4/tokenizer.py`, `nrtf_v3/tokenizer.py`), tests (`test_rtf_v4.py`, `test_nrtf_v3.py`), benchmark/LM scripts (`benchmark_phase8.py`, `run_phase8_lm_bounded.py`), all CSVs/JSONs, and `P8Fig1`–`P8Fig3` CSV source files without editing any implementation file.

Commands executed independently by OpenCode:
1. `pytest -q tests` in `TBAF_PHASE8_FINAL_CLOSURE_001` $\to$ **`9 passed in 0.21s`**.
2. Cross-import regex scan across `packages\*\src\*\*.py` $\to$ **zero matches** (confirmed strict isolation between RTF and NRTF and no legacy package imports).
3. Direct JSON provenance check confirming `RTF_0_4_0_EXACT` (`3` runs) = `RTF_V0_4_0_CANDIDATE` and `NRTF_0_3_0_EXACT` (`3` runs) = `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0` (`DEF-P7-01` fixed cleanly in Phase 8).
4. Independent runtime sanity checks on byte-exact round-trip, raw bytes, surrogate error, targeted UNK behavior, and NRTF canonical constant.

---

## 2. Step F Final Agreement on All Defects (`DEF-*`)

| ID | OpenCode Determination | Final Discrepancy / Disposition Status |
|---|---|---|
| `DEF-RTF-01` | **Accepted / Resolved** | Fixed via `_id_to_literal_bytes`/`_ws_bytes`/`_byte_val` + `_r_byte_id`/`_r_ws_id` disambiguation (`12.73 MB/s` vs `4.18 MB/s` Stdlib). Agreed slower than `0.2.1` legacy symbol join (`54.71 MB/s`) which is lossy. |
| `DEF-RTF-02` | **Accepted / Resolved (materially)** | CPython fallback dropped `31.54% -> 4.73%` and `tok/B` `1.1268 -> 0.6975` (`-38.1%`); encode `+96.6%` (`2.66 -> 5.23 MB/s`). Agreed fallback is slashed materially, not eliminated (`4.73%`). |
| `DEF-RTF-03` | **Accepted / Resolved** | `encode_bytes()`/`decode_bytes()` + strict lone-surrogate `ValueError` verified. |
| `DEF-RTF-04` | **Accepted / Resolved** | Hard `max_vocab` enforcement + `V03_MAX_VOCAB` check verified (`<= 340` test passes). |
| `DEF-RTF-05` | **Accepted / Resolved** | `split_subwords` unified to `"fallback" | "always" | "never"`. |
| `DEF-RTF-06` | **Accepted / Resolved** | `strict=True` odd-stream validation, `\r/\f/\v` capture, expanded `validate()`/`load()`, separate `decode_source_batch` vs `decode_symbols_batch`. Opt-in `strict=True` caveat noted honestly. |
| `DEF-NRTF-01` | **Accepted / Resolved** | Precomputed `_id_to_bytes` + `type(idx) is int` boosted Stdlib decode `3.97x` (`5.61 -> 22.28 MB/s`). |
| `DEF-NRTF-02` | **Accepted / Resolved (materially)** | Extended `_SPAN_RE`/`_CORE_WS_SEED` + `_SUBCHUNK_RE` + fast `<` check cut Stdlib `tok/B` `0.5108 -> 0.4047` (`-20.8%`), `<0x..>` `29.98% -> 17.09%`, encode `+27.7%`. Still `17.09%` byte fallback by `8,192` vocab bound. |
| `DEF-NRTF-03` | **Accepted / Resolved** | Global UNK `errors="replace"` removed; U+FFFD isolated strictly to explicit UNK positions under `skip_special=False, on_unk="replace"`. |
| `DEF-NRTF-04` | **Accepted / Resolved** | Partial 256-byte vocab rejection, NUL `\x00`/raw bytes, surrogate check, contiguous IDs verified. |
| `DEF-P7-01` | **Accepted / Resolved in Phase 8** | Historical Phase 7 `phase7_lm_runs.json` remains preserved on disk (with NRTF mislabeled) and **must be excluded/annotated** in publication packages (agreed & enforced in Stage 8!). |
| `DEF-P7-02` | **Accepted / Resolved** | `benchmark_phase8.py` separates raw-byte vs symbol decode, checks `original_bytes == reconstructed_bytes` + SHA-256, records snapshots & stream byte sizes cleanly. |

---

## 3. OpenCode Caveats Incorporated Into Final Reports (No Disagreements Suppressed)

1. Bounded CPython LM improvements (`RTF 0.4.0`: `2.759 -> 2.019 BPB`; `NRTF 0.3.0*`: `1.990 -> 1.801 BPB`) occur at fixed `600` optimizer steps alongside changed epoch exposure (`0.567 -> 0.880` RTF; `1.142 -> 1.381` NRTF) and changed vocab/param capacity (`10.81M -> 13.08M` RTF); therefore Phase 8 claims strictly bounded CPython 600-step behavior without claiming BPE superiority or capacity-matched equivalence.
2. Decode comparisons explicitly separate `raw_byte_decode` (`RTF 0.3.0/0.4.0`, `NRTF 0.2.0/0.3.0`) from `legacy_string_or_sym_decode` (`RTF 0.2.1`, `NRTF 0.1.0`).
3. `RTF` `strict=True` and `NRTF` `skip_special=False` remain explicit caller-controlled API options rather than silent breaking changes.
4. `NRTF v0.3.0` retains **`NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`**; identity, ownership, rights, and canonical promotion gates remain **UNRESOLVED**.

**OpenCode Final Sign-Off Verdict:** **`PASS_WITH_BOUNDED_LIMITATIONS`**
