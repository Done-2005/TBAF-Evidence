# Phase 8 Regression & Acceptance Test Report

## 1. Automated Suite (`pytest`)
- **Command:** `py -3 -m pytest -v TBAF_PHASE8_FINAL_CLOSURE_001/tests`
- **Outcome:** **`9 passed in 0.30s`** (`0` failed, `0` skipped: `5` in `test_rtf_v4.py` + `4` in `test_nrtf_v3.py`).

## 2. Defect & Edge-Case Coverage Matrix

| Test Scope | Track A (`RTF 0.4.0`) | Track B (`NRTF 0.3.0*`) | Verification Method |
|---|---|---|---|
| Full Held-Out Byte & SHA-256 Parity (`GSM8K 1,319`, `Stdlib 179`, `MBPP 257`) | **100.0% (`1,755 / 1,755`)** | **100.0% (`1,755 / 1,755`)** | `benchmark_phase8.py` `original_bytes == reconstructed_bytes` + SHA-256 |
| Held-Out Zero OOV (Byte Fallback) | **0.00% (`0` `<unk>`)** | **0.00% (`0` `<unk>`)** | `PHASE8_OOV_RESULTS.csv` |
| Raw `bytes` + NUL `\x00` + Non-UTF-8 (`\xff\xfe\x80`) | **PASS** | **PASS** | `test_raw_bytes_and_lone_surrogate_policy`, `test_raw_bytes_surrogates_and_targeted_unk` |
| Lone Surrogate Rejection (`"\ud800"`) | **PASS** (`ValueError`) | **PASS** (`TokenizerError`) | Explicit `pytest.raises` |
| Collision Guards (`WS_0a`/`B_41` in RTF; `<0x41>`/`<esc>:` in NRTF) | **PASS** | **PASS** | `test_byte_exact_and_collision_edges`, `test_oov_escaped_marker_and_partial_byte_vocab_rejection` |
| Strict `max_vocab` & Incomplete 256-Byte Rejection | **PASS** | **PASS** | `test_max_vocab_hard_cap_and_subword_policies`, `_set_vocab` 256-byte guard |
| `RTF-SER-01` (`char` persistence), Tamper Rejection & Cold `subprocess` | **PASS** | **PASS** | `test_strict_stream_validation_and_char_ser_01`, `test_persistence_fresh_process_and_guards` |
| Odd-Pair / Bool / OOR Guard & Targeted `on_unk` | **PASS** | **PASS** | Strict `decode_bytes(strict=True)` & slot-localized UNK test |
