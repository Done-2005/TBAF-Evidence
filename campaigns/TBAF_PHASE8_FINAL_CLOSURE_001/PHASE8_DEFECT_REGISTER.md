# Phase 8 Collaborative Defect, Bottleneck, and Discrepancy Register

**Diagnostic Protocol (Stage 2, Steps A–C):**
- **Step A (Antigravity):** Read full source of `RTF v0.3.0` (`470` lines) & `NRTF v0.2.0` (`274` lines) and ran `cProfile` (`179` CPython Stdlib test documents).
- **Step B (OpenCode `opencode/big-pickle`, independent read-only session `task-1242`):** Read both tokenizers, `validate_phase7_cpu.py`, and all Phase 7 CSV/JSON evidence; output saved verbatim in `opencode_stepB_diagnosis.md`.
- **Step C Comparison:** Merged below; no findings were silently discarded.

---

## 1. Track A — RTF (`v0.3.0` -> Addressed in `v0.4.0`)

| Defect / Bottleneck ID | Source | Severity | Diagnosis & Root Cause | Phase 8 Action (`RTF v0.4.0`) |
|---|---|---|---|---|
| `DEF-RTF-01` | OpenCode + Antigravity | **High (Speed)** | `decode_source()` calls `self.decode(ids)` allocating strings, then runs pair-loop `startswith()`, `int(...,16)`, `bytes.fromhex()`, and `.encode("utf-8")` per token (`3.91 MB/s` Stdlib). | Precompute `_id_to_raw_bytes: tuple[bytes \| None, ...]` once at fit/load; implement single-pass `decode_bytes()` / `decode_source()`. |
| `DEF-RTF-02` | Antigravity `cProfile` + OpenCode | **High (Tok/B + Speed)** | `63.1%` (`462,327/1,466,002`) of CPython Stdlib tokens are `R:UTF8_BYTE + V:B_xx` because (a) unseen whitespace indents aren't chunked and (b) `STRING_LITERAL`/unseen tokens don't sub-chunk before byte fallback; `emit_pair` spends `0.588s` building `f"R:{...}"`/`f"V:{...}"` strings. | Seed common indents/newlines (`8`, `12`, `16` spaces, `\n    `, `\n        `), add greedy whitespace span decomposition, enable subword decomposition for unseen literals/words, precompute `_rv_to_ids` & `_byte_pair_ids` tuple, replace `.fullmatch()` loops. |
| `DEF-RTF-03` | OpenCode | **Medium (Bug)** | Lone surrogates (`"\ud800"`) crash `.encode("utf-8")`; arbitrary raw bytes cannot be tokenized directly without UTF-8 decode. | Add explicit `encode_bytes(bytes)` / `decode_bytes(ids) -> bytes`; enforce explicit documented UTF-8 strict handling on `encode_text` (clear `ValueError`). |
| `DEF-RTF-04` | OpenCode | **Medium (Bug)** | `max_vocab` is not enforced strictly because `R:*` roles bypass budget via `always_keep`. | Reserve minimal structural core (`SPECIALS`, `T:*`, `R:UTF8_BYTE`, `R:WHITESPACE`, `256` bytes, core WS) then cap learned roles/values strictly `<= max_vocab`. |
| `DEF-RTF-05` | OpenCode | **Low (Dead Code)** | `split_subwords` stored as `bool`, yet `encode_text` checks `split_subwords == "always"`. | Normalize `split_subwords` cleanly to `"fallback"` \| `"always"` \| `"never"` (preserving bool alias for compatibility). |
| `DEF-RTF-06` | OpenCode | **Medium (Robustness)** | `decode_source` silently drops trailing odd token or `<unk>` pair corruption; `preserve_whitespace=False` drops bare `\r/\f/\v`; `validate()` skips 256-byte & pair invariants. | Add explicit strict stream validation option, capture `\r/\f/\v` cleanly, expand `validate()` + `load()` invariants, separate `decode_source_batch` vs `decode_symbols_batch`. |

---

## 2. Track B — NRTF (`v0.2.0` -> Addressed in `v0.3.0`, Strictly `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`)

| Defect / Bottleneck ID | Source | Severity | Diagnosis & Root Cause | Phase 8 Action (`NRTF v0.3.0`) |
|---|---|---|---|---|
| `DEF-NRTF-01` | Antigravity `cProfile` + OpenCode | **High (Speed)** | `decode()` takes `1.139s` on `664k` tokens due to `1.33M` `isinstance` calls + `1.13M` `.startswith` + `465k` `.encode("utf-8")` + `int(...,16)` on every token (`5.45 MB/s` Stdlib). | Precompute `_id_to_bytes: tuple[bytes, ...]` once in `_set_vocab()`; decode directly into `bytes` buffer with fast `type(i) is int` guard and zero per-token parsing. |
| `DEF-NRTF-02` | Antigravity `cProfile` + OpenCode | **High (Tok/B + Speed)** | `30.0%` (`199,201/664,512`) of Stdlib tokens fall back to single-byte `<0x..>` tokens; `_SPAN_RE` caps indent at 4 spaces and splits common 2-char operators; `_segment()` runs `startswith` on 100% of spans. | Extend `_SPAN_RE` + seeded indents (`8`/`12` spaces, `\n    `, common code ops `==`, `!=`, `<=`, `>=`, `:=`, `->`, `**`, `//`), add lossless subword chunking on OOV spans before `<0x..>`, check `sp[0] == "<"` fast path, use local lookup cache + 256-entry byte tuple. |
| `DEF-NRTF-03` | OpenCode | **Medium (Bug)** | Global `errors="replace" if UNK in ids else "strict"` masks unrelated UTF-8 corruption if a single `<unk>` exists anywhere. | Assemble token/byte segments preserving strict UTF-8 validation everywhere except explicit `UNK` slots (`U+FFFD` emitted only at `UNK` positions when `on_unk="replace"`). |
| `DEF-NRTF-04` | OpenCode | **Medium (Robustness)** | Partial `<0x..>` vocab degrades silently; lone surrogates crash; null bytes `\x00` and nested `<esc>:` collision edge cases untested; `validate()`/`load()` shallow. | Require full 256-byte table under `byte_fallback`; add `encode_bytes` / `decode_bytes`; enforce strict `validate()` & `load()` checks (contiguous IDs `0..n-1`, non-bool int IDs, `max_vocab` compliance). |

---

## 3. Benchmarking & Reporting Provenance Defects (`DEF-P7-*`)

| ID | Source | Severity | Finding | Phase 8 Action |
|---|---|---|---|---|
| `DEF-P7-01` | **OpenCode (Unique Catch)** | **Critical (Provenance)** | `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/results/phase7_lm_runs.json` mislabeled all 6 `NRTF_0_2_0_EXACT` runs with `"canonical_status": "RTF_V0_3_0_CANDIDATE"` inside JSON fields! *(Verified independently by Antigravity on disk.)* | Preserve Phase 7 file untouched; document `DEF-P7-01` explicitly, fix schema labeling in Phase 8 JSONs, and apply provenance exclusion/annotation before any GitHub Phase 7 publication. |
| `DEF-P7-02` | OpenCode | **High (Methodology)** | `validate_phase7_cpu.py` benchmarked `struct_bf` decode using `" ".join(decode(ids))` (`17.57 MB/s`) vs `exact_ws` `decode_source` (`3.91 MB/s`), hardcoded `unk_id=1`, omitted serialized JSON footprint comparison, p50/p95 latencies, and `original_bytes == reconstructed_bytes` SHA-256 verification. | Build Phase 8 benchmark harness (`benchmark_phase8.py`) checking `original_bytes == reconstructed_bytes` + SHA-256, separating symbol-decode vs raw-byte-decode cleanly, measuring tokenize/encode/decode splits, p50/p95/mean/SD, peak memory, and serialized stream byte footprint. |
