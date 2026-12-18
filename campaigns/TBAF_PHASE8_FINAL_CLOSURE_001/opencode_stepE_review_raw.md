## Scope / method (read-only independent review)

Inspected directly (no implementation edits):
- `PHASE8_DEFECT_REGISTER.md`
- `packages/rtf_v0_4_0/src/rtf_v4/tokenizer.py`
- `packages/nrtf_v0_3_0/src/nrtf_v3/tokenizer.py`
- `tests/test_rtf_v4.py`, `tests/test_nrtf_v3.py`
- `scripts/benchmark_phase8.py`, `scripts/run_phase8_lm_bounded.py`
- `PHASE8_BENCHMARK_RESULTS.csv`, `PHASE8_RECONSTRUCTION_RESULTS.csv`, `PHASE8_OOV_RESULTS.csv`
- `results/phase8_lm_bounded_runs.json`, `results/phase8_benchmark_full.json` (present)
- `figures/Source_Data/P8Fig1*.csv`, `P8Fig2*.csv`, `P8Fig3*.csv`

Commands executed (verification only):
- `pytest -q tests` in `TBAF_PHASE8_FINAL_CLOSURE_001` → **9 passed in 0.21s**
- Cross-import scan: `Select-String` for `rtf_v* / nrtf_v* / relational_token_framework / nrtf_aww_cleanroom / TRV` across `packages\*\src\*\*.py` → **no matches** (zero cross-imports)
- Phase 7/8 provenance spot-check from JSON on disk (see DEF-P7-01)
- Small runtime sanity checks (RTF/NRTF round-trip, raw bytes, surrogate rejection, UNK strict/replace, NRTF canonical constant)

---

## A) Strict separation + DEF-P7-01 provenance

**PASS (separation / labeling in Phase 8 artifacts).**
- Package contents are only `rtf_v0_4_0` and `nrtf_v0_3_0` (no other impl packages). Source scan found **no cross-imports** between RTF/NRTF or to old package namespaces.
- RTF v0.4 is self-contained (`tokenizer.py` defines its own tokenizer; no NRTF/RTF-old imports). NRTF v0.3 is self-contained and explicitly branded `CANONICAL_STATUS = "NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0"` (module + snapshot + load-time check).
- Phase 8 LM JSON labels are correct (independently verified): `RTF_0_4_0_EXACT` runs n=3 => `canonical_status='RTF_V0_4_0_CANDIDATE'`; `NRTF_0_3_0_EXACT` runs n=3 => `canonical_status='NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0'`.
- **DEF-P7-01 confirmed fixed in Phase 8 outputs, but historical artifact remains mislabeled (as documented).** On-disk Phase 7 `...\TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001\results\phase7_lm_runs.json` still contains 6 NRTF runs all labeled `canonical_status='RTF_V0_3_0_CANDIDATE'`. Phase 8 register documents this; Phase 8 harness uses explicit `arm_id.startswith("NRTF")` mapping. This is acceptable only because Phase 7 file is treated as preserved evidence and Phase 8 excludes/annotates the defect.

---

## B) Defect status (evidence-based)

| ID | Status | Evidence (code/tests/results) | Notes |
|---|---|---|---|
| DEF-RTF-01 | **Accepted/Resolved** | `RTFTokenizerV4._rebuild_fast_tables()` precomputes `_id_to_literal_bytes/_ws_bytes/_byte_val/_id_to_kind`; `decode_bytes()` is single-pass byte-buffer assembly (no per-token `decode()->startswith/int/fromhex/encode` chain). Tests pass; runtime sanity byte-exact. Benchmark (raw-byte mode): CPython decode `12.73 MB/s` (v0.4 exact) vs `4.18 MB/s` (v0.3 exact), +204% (also GSM8K 8.87 vs 4.26, MBPP 7.54 vs 3.87). | Faster than v0.3 raw-byte decode; still much slower than legacy v0.2.1 symbol-string decode (54.71 MB/s) but that v0.2.1 path is not byte-exact/lossless (apples/oranges; harness labels modes). |
| DEF-RTF-02 | **Accepted/Resolved (materially)** | `_rv_to_pair_ids`/`_byte_pair_ids`/cached resolution (`_resolve_pair_tuple`), `_WS_CHUNK_RE` greedy WS chunking, seeded common indents/newlines, subword/literal fallback (`_expand_atom_pairs`, `_SUBWORD_RE`, `_LITERAL_PIECE_RE`), fast classify (`_fast_classify`), no per-emit f-string pair construction. Results: CPython tok/B `0.6975` vs `1.1268` (-38.1%), fallback `4.73%` vs `31.54%`; OOV 0%. Encode `5.23` vs `2.66 MB/s` (+96.6% on CPython; +50% GSM8K, +61% MBPP). | “Slashed” fallback explosion on CPython substantially; not eliminated. WS/struct handling improved via seeding+chunking; preserves exactness. |
| DEF-RTF-03 | **Accepted/Resolved** | `encode_bytes()` added (raw bytes incl. NUL/invalid UTF-8 via byte fallback path); `encode_text()` explicitly rejects lone surrogates (`ValueError` "invalid UTF-8 lone surrogate"). Tests: raw bytes round-trip incl `\x00\xff...`; surrogate raises. Runtime sanity confirmed. | Correct for stated scope. Non-UTF-8 `encode_bytes` requires `byte_fallback=True` (enforced). |
| DEF-RTF-04 | **Accepted/Resolved** | `fit_texts()` reserves structural/byte core (`SPECIALS`, `T:*`, `R:UTF8_BYTE`, 256 bytes, core WS, core roles) then caps learned candidates by `max_vocab`; raises if `max_vocab` too small. `validate()` checks `V03_MAX_VOCAB`. Test enforces `vocab_size <= 340` and rejects too-small max. | Strict cap is enforced by construction + validation. |
| DEF-RTF-05 | **Accepted/Resolved** | `split_subwords` normalized to `"fallback"|"always"|"never"` with bool alias (`True->fallback`, `False->never`); stored as string; used consistently. | Simple/clean fix. |
| DEF-RTF-06 | **Accepted/Resolved** | `decode_bytes(..., strict=True)` validates odd R/V stream, type/range, pair structure; `strict=False` remains permissive. `\r/\f/\v` included in seeded WS and WS regex/classification path; tests include them. `validate()` adds contiguity/max_vocab/TRV/256-byte checks; `load()` verifies SHA-256, duplicate/consistency, rebuilds tables, revalidates. `decode_source_batch` vs `decode_symbols_batch` separated. | Good hardening. Non-strict mode still silently tolerates malformed streams (by design) — callers must opt into `strict`. |
| DEF-NRTF-01 | **Accepted/Resolved** | `_set_vocab()` precomputes `_id_to_bytes` tuple and `_byte_ids`; `decode_bytes()`/`decode()` use direct table lookup + `type(idx) is int` guard; no per-token `startswith/int(...,16)/encode` parse path. Benchmark (raw-byte decode): CPython `22.28 MB/s` vs `5.61 MB/s` (v0.2.0), +297% (GSM8K 16.41 vs 6.24, MBPP 14.61 vs 4.22). | Major gain confirmed. |
| DEF-NRTF-02 | **Accepted/Resolved (materially)** | `_SPAN_RE` extended (8/12/16-space indents, newline+indent forms, multi-char ops `== != <= >= := -> ** //`); `_CORE_WS_SEED` extended; `_resolve_miss()` does lossless subchunk decomposition before byte fallback + bounded cache; fast `<` prefix check. Results: CPython tok/B `0.4047` vs `0.5108` (-20.8%), fallback `17.09%` vs `29.98%`; OOV 0%. Encode `12.28` vs `9.62 MB/s`. | Fallback reduced notably; still 17.09% on CPython (not “eliminated”). |
| DEF-NRTF-03 | **Accepted/Resolved** | `decode()` validates UTF-8 strictly across buffered segments; on UNK with `skip_special=False`: `strict` raises, `replace` emits U+FFFD only at UNK position (buffer flushed/validated around it). No global `errors='replace'` mask. Test confirms targeted behavior. | Semantics match defect intent. Default `skip_special=True` silently drops UNK (documented by API behavior) — not corruption-masking, but can hide unknowns unless caller checks. |
| DEF-NRTF-04 | **Accepted/Resolved** | `encode_bytes()`/`decode_bytes()` added; strict UTF-8 surrogate check on `encode()`; load/`_set_vocab()` enforce contiguous IDs, special-token positions, 256-byte table when byte fallback policy, max vocab; duplicate-token rejection on load. Tests cover NUL/raw bytes, surrogate, partial-byte-vocab rejection, persistence tamper. | Solid. |
| DEF-P7-01 | **Accepted/Resolved for Phase 8; historical P7 artifact still defective** | Phase 8 code sets canonical label explicitly (`NRTF` prefix => `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`, else RTF candidate). Phase 8 JSON shows correct labels. Phase 7 JSON (preserved) still mislabeled for all 6 NRTF runs. Register documents it. | Closure-safe only with the documented provenance exclusion/annotation for P7 artifact. |
| DEF-P7-02 | **Accepted/Resolved** | `benchmark_phase8.py`: compares `original_bytes == reconstructed_bytes` and SHA-256 per doc; separates raw-byte decode (`decode_bytes`/raw path) vs legacy symbol/string decode; warmup+5 repeats; mean/sd/median/p95; peak memory (`tracemalloc`); tok/byte, OOV%, fallback%, vocab/utilization, snapshot JSON bytes, encoded stream u32/u16 sizes; host telemetry. Outputs CSV/JSON written. | Methodological fix is real. Minor caveat: benchmark uses hardcoded absolute workspace paths (reproducible in this workspace, less portable). |

---

## C) Verification of requested metrics (from produced CSV/JSON)

**Reconstruction / OOV (Phase 8 exact arms):** all exact byte-fallback arms show `exact_byte_sha256_hits == docs_tested` and `100%` for both byte and str on all 3 corpora (GSM8K 1319, CPython 179, MBPP 257). OOV is `0.0%` for all exact v0.3/v0.4 RTF and v0.2/v0.3 NRTF rows. Legacy/non-exact baselines show expected non-zero OOV / 0% exactness.

**CPU speedup (selected, CPython stdlib, mean MB/s, raw-byte decode where applicable):**
- RTF v0.4.0 exact vs v0.3.0 exact: encode `5.23` vs `2.66` (+96.6%), decode `12.73` vs `4.18` (+204.5%).
- NRTF v0.3.0 vs v0.2.0: encode `12.28` vs `9.62` (+27.7%), decode `22.28` vs `5.61` (+297.1%).
- Decode-mode caveat is correctly labeled in CSV/JSON (`raw_byte_decode` vs `legacy_string_or_sym_decode`).

**Disk/snapshot & footprint (CPython, from CSV):**
- RTF snapshot JSON: `796,785` (v0.3.0 exact) -> `618,806` (v0.4.0 exact) (**-22.3%**); encoded u32 stream `5,864,008` -> `3,629,688` (**-38.1%**), aligned with tok/B drop `1.1268 -> 0.6975`.
- NRTF snapshot JSON: `137,748` (v0.2.0) -> `86,314` (v0.3.0) (**-37.3%**); encoded u32 stream `2,658,048` -> `2,105,980` (**-20.8%**), tok/B `0.5108 -> 0.4047`.
- (Also large reductions vs older originals where applicable; e.g. RTF 0.2.1 snapshot was 6.77MB on CPython but not byte-exact.)

**Bounded CPython LM BPB (6 runs total, 3 seeds/arm, CPython stdlib only, 600 steps):**
- RTF v0.4.0 EXACT: test BPB mean `2.0193` (seeds 2.00712, 2.02780, 2.02286), SD ~0.0108; `value_known_acc` mean ~`42.27%`; epochs mean `0.880`; params `13,080,064`; peak alloc ~1193 MB; status COMPLETED/MEASURED_BYTE_EXACT_100PCT.
- NRTF v0.3.0 EXACT (NON-CANONICAL): test BPB mean `1.8010` (1.79638, 1.80174, 1.80492), SD ~0.0043; `value_known_acc` mean ~`41.13%`; epochs mean `1.381`; params `5,322,240`; peak alloc ~336.6 MB.
- P8 fig also shows P6/P7 reference points: BYTE_260 2.8794, BPE_2K 1.9255, RTF 0.3.0 2.7592, NRTF 0.2.0* 1.9898. (Reference values are reported in figure/source CSV; not re-run here.)

---

## D) Remaining caveats / unresolved edge cases / claim boundaries

1. **Bounded LM evidence is not apples-to-apples across all arms.** Same step budget (600) but different effective corpus exposure (epochs: RTF0.3 0.567 vs RTF0.4 0.880; NRTF0.2 1.142 vs NRTF0.3 1.381) because tokenization density changed. Also **model capacity differs** (RTF0.4 vocab 38,496 => 13.08M params vs RTF0.3 21,706/10.81M in P7 fig). So BPB improvement for RTF0.4 is confounded by both more epochs seen and larger embedding/head capacity. NRTF comparison is cleaner on params (same 5.32M, vocab 8192) but still differs in epochs/tokens-seen.
2. **No BPE rerun in Phase 8; no GSM8K/MBPP LM reruns.** Claims must stay bounded to “CPython stdlib only, 6 runs, 600-step budget, this harness”.
3. **NRTF remains NON-CANONICAL (`NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`)** in code, snapshot, load validation, benchmark labels, and LM JSON. It has no rights/ownership/promotion gate cleared by this evidence; it is an internal prototype only.
4. **Decode speed claims must specify mode.** v0.2.1 legacy symbol decode is very fast but not byte-exact/lossless; v0.4 exact raw-byte decode is much faster than v0.3 exact but not comparable to legacy symbol-only path.
5. **RTF strict decode is opt-in.** `decode_bytes(strict=False)` can silently skip malformed/out-of-range structures; strict mode catches them (and tests cover). This is a usage/API boundary, not a silent default-hardening guarantee.
6. **NRTF UNK default behavior can hide issues.** `decode()` default `skip_special=True` drops UNK; corruption/unknown visibility depends on caller choosing `skip_special=False`/`on_unk`. The DEF-NRTF-03 targeted replacement is fixed, but only in that explicit path.
7. **Test coverage is small but targeted (9 tests total).** It covers the named defects/edges sampled (byte-exact incl. NUL/WS/control, surrogate rejection, raw bytes, max_vocab cap, strict stream oddity, snapshot integrity/fresh-process load, collision markers, partial-byte-vocab rejection). It does not constitute broad fuzz/property proof across all corpora/inputs.
8. **Benchmark harness portability/reproducibility caveat.** Scripts use hardcoded absolute Windows paths and rely on local P6/P7/P8 layout; results JSON records host telemetry but independent rerun requires same environment/layout.
9. **P7 mislabeled LM JSON still exists on disk** (by design preserved). Any publication/aggregation must exclude or annotate it to avoid provenance contamination.

## E) Final independent sign-off

**PASS_WITH_BOUNDED_LIMITATIONS**

Rationale: the inspected Phase 8 code/tests/results support the claimed defect fixes (DEF-RTF-01..06, DEF-NRTF-01..04, DEF-P7-02) and show byte-exact SHA-256 reconstruction + zero OOV for the exact/fallback arms on the tested corpora, with measured raw-byte decode/footprint improvements and correctly labeled Phase 8 LM provenance (DEF-P7-01 fixed in P8). Closure should be bounded by the explicit limits above: CPython-only 6-run LM budget, epoch/capacity confounds vs P6/P7 reference points, NRTF remaining strictly non-canonical/prototype (no ownership/rights gate), strict-decode opt-in semantics, and preserved-but-mislabeled Phase 7 LM artifact requiring exclusion/annotation. No implementation files were modified during this review.
