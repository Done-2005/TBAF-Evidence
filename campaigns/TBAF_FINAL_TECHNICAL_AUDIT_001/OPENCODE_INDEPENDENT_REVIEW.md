# OpenCode Independent Technical Review

- **Reviewer Tool:** `opencode-cli.exe` (`-m opencode/big-pickle`)
- **Exit Code:** `0`
- **Elapsed Time:** `395.97s`

---

## Scope / method
- Independent inspection only (no trust in summaries): read source/tests/READMEs/pyproject/manifests, diffs, audit reports, chart CSVs+script, and raw Phase 6/7/8 JSONs; reran pytest in fresh shell contexts with per-package `PYTHONPATH`.
- Evidence base (workspace): `<user_home>\.gemini\antigravity\brain\9796ec6b-91c6-4960-b26f-e5cabd90673c\scratch\gh_rtf_tokenizer` (no `.git` repo). Comparison/audit artifacts: `<workspace>\...`

## Exact files inspected (source/tests/config/manifests)
- RTF 0.4.0: `rtf_engineering/rtf_v0_4_0/src/rtf_v4/tokenizer.py`, `src/rtf_v4/__init__.py`, `tests/test_rtf_v4.py`, `pyproject.toml`, `README.md` (also noted `build/`, `__pycache__`, `.pytest_cache`, egg-info present; **no `MANIFEST.sha256`**).
- RTF 0.4.1: `rtf_engineering/rtf_v0_4_1/src/rtf_v4/tokenizer.py`, `src/rtf_v4/__init__.py`, `tests/test_rtf_v4.py`, `tests/test_rtf_v4_patch041.py`, `pyproject.toml`, `README.md`.
- NRTF 0.3.0*: `experimental/nrtf-aww-cleanroom-v0_3_0/src/nrtf_v3/tokenizer.py`, `src/nrtf_v3/__init__.py`, `tests/test_nrtf_v3.py`, `pyproject.toml`, `README.md`, `MANIFEST.sha256`.
- NRTF 0.3.1*: `experimental/nrtf-aww-cleanroom-v0_3_1/src/nrtf_v3/tokenizer.py`, `src/nrtf_v3/__init__.py`, `tests/test_nrtf_v3.py`, `tests/test_nrtf_v3_patch031.py`, `pyproject.toml`, `README.md`, `MANIFEST.sha256`.
- Charts/audit: `RTF_Comparison_Charts_and_Research_Validation/04_Paper_Style_Toyc_Format_Charts/scripts/generate_toyc_style_charts.py`, all 10 `Source_Data/*.csv`, `PNG_300DPI/`+`SVG/` file listings (10+10 files present).
- Audit reports (all read): `TBAF_FINAL_TECHNICAL_AUDIT_001/FINAL_RTF_NRTF_TECHNICAL_AUDIT.md`, `TOKENIZER_DEFECT_REGISTER.csv`, `TOKENIZER_DEFECT_REMEDIATION_REPORT.md`, `BYTE_RECONSTRUCTION_AND_INTEGRITY_REPORT.md`, `PERFORMANCE_AND_RESOURCE_AUDIT.md`, `PAPER_STYLE_CHART_VALIDATION_REPORT.md`, `SCIENTIFIC_CLAIM_REASSESSMENT.md`, `REGRESSION_TEST_REPORT.md`.
- Raw JSONs cross-checked: `TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001/results/remediated_cpu_scaling.json`, `.../remediated_statistical_summary.json`, `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/results/phase7_lm_runs.json`, `TBAF_PHASE8_FINAL_CLOSURE_001/results/phase8_benchmark_full.json`, `.../phase8_lm_bounded_runs.json`.

## Exact tests independently rerun (pytest -v, PYTHONPATH set per package `src/`)
| Package | Command context | Result |
|---|---|---|
| `rtf_engineering/rtf_v0_4_0` | `PYTHONPATH=.../rtf_v0_4_0/src; python -m pytest -v` | **5 passed in 0.13s** (`test_rtf_v4.py`: 5 passed) |
| `rtf_engineering/rtf_v0_4_1` | `PYTHONPATH=.../rtf_v0_4_1/src; python -m pytest -v` | **6 passed in 0.13s** (`test_rtf_v4.py`: 5 passed + `test_rtf_v4_patch041.py::test_version_and_patch_fixes` PASSED) |
| `experimental/nrtf-aww-cleanroom-v0_3_0` | `PYTHONPATH=.../nrtf-aww-cleanroom-v0_3_0/src; python -m pytest -v` | **4 passed in 0.14s** (`test_nrtf_v3.py`: 4 passed) |
| `experimental/nrtf-aww-cleanroom-v0_3_1` | `PYTHONPATH=.../nrtf-aww-cleanroom-v0_3_1/src; python -m pytest -v` | **7 passed in 0.24s** (`test_nrtf_v3.py`: 4 passed + `test_nrtf_v3_patch031.py`: 3 passed) |

## Defect reproduction / fix verification (independent, ad-hoc)
**RTF 0.4.0 (reproduced):**
- `byte_fallback=False` + `strict=True` decode OOV: **CRASH** `ValueError: Malformed RTF pair at offset 1: (28, 1)` (confirmed).
- `decode_bytes(b"\x00\x01", strict=False)`: **accepted** (returned `b''`) — bad container accepted (confirmed).
- `kind='char'` strict rejects UNK: **NOT enforced** (returned `b'a'`, UNK dropped silently) (confirmed).
- `domains=['math']` only-math tags: **NOT respected** (`T:MATH True, T:PYTHON True`, all 5 domain tags present) (confirmed).

**RTF 0.4.1 (fixed, same probes):**
- byte_fallback=False strict OOV: returns `b'<unk>'` (and split-subwords case returns `b'<unk><unk><unk>'` as tested by patch test) — **OK**.
- `decode_bytes(bytes_input)`: **TypeError** `ids must be a sequence of ints` — **OK**.
- char strict UNK: **ValueError** `Malformed char stream: UNK token cannot reconstruct raw bytes under strict=True`; unexpected EOS w/ `stop_at_eos=False` also rejected — **OK**.
- `domains=['math']`: (`T:MATH True, T:PYTHON False`, only `['MATH']`) and raw-byte encode/decode round-trip `b"\xff\xfe\x00hello"` preserved — **OK**.
- char `max_vocab<3`: **ValueError** — **OK**. Snapshot remains `format_version=4`, no `stoi`, `package_version=0.4.1`, loads/decodes OK.

**NRTF 0.3.0* (reproduced):**
- `max_vocab_size=260` (and 259/279) exact_byte_fallback fit: **CRASH** `TokenizerError: vocab size 280 exceeds max_vocab_size=260` (confirmed).
- `decode_bytes(bytearray(...))`: accepted (returned `b''`) — container guard gap (confirmed).
- corrupt hex `<0xzz>` in `_set_vocab`: raw **ValueError** (`invalid literal for int()...`) (confirmed; not TokenizerError).
- `legacy_ws_nfc` decode `on_unk='strict', skip_special=False`: **returned `<unk>`** (ignored strict) (confirmed).
- Canonical status: `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`.

**NRTF 0.3.1* (fixed, same probes):**
- `max_vocab_size` 259/260/270/279/280 fit: **259/260/270/279/280** (pass) — **OK**.
- `decode_bytes(bytearray(...))`: **TokenizerError** — **OK**.
- corrupt hex `<0xzz>`: **TokenizerError** `invalid hex byte token` — **OK**.
- legacy_ws_nfc strict UNK: **TokenizerError** — **OK**.
- `CANONICAL_STATUS=NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_1`; `__version__=0.3.1`; loads a simulated `0.3.0`-status snapshot (integrity recomputed) successfully (compatibility) — **OK**.

## Original packages / manifests untouched (verified)
- `diff` (src-level, tokenizer.py): RTF 0.4.0->0.4.1 = 72 diff lines; NRTF 0.3.0->0.3.1 = 53 diff lines (only expected patch changes shown: version/status, guards, domain/max_vocab/seed-cap/validate-on-load fixes). `__init__.py` unchanged in both tracks.
- RTF 0.4.0 source/tests/pyproject/README SHA-256 (current): `tokenizer.py 8a4fb1d3…`, `__init__.py e661681a…`, `tests/test_rtf_v4.py 0d1d45ab…`, `pyproject.toml e902d5b4…`, `README.md 75ef13c5…`.
- NRTF 0.3.0 source/tests/pyproject/README/MANIFEST SHA-256 (current): `tokenizer.py 1962cf51…`, `__init__.py 43e97680…`, `tests/test_nrtf_v3.py 6b7e0b28…`, `pyproject.toml 8e08277d…`, `README.md 2d8aaa3e…`, `MANIFEST.sha256 160c343e…`. 
- NRTF 0.3.0 `MANIFEST.sha256` self-check: **4/4 entries OK** (matches the 4 listed files exactly). NRTF 0.3.1 contains an identical MANIFEST copy (same 4 old entries) — does **not** cover patch-added test/updated files (packaging hygiene note; see caveats). RTF 0.4.0/0.4.1 have no `MANIFEST.sha256`.
- No cross-imports: grep for `nrtf` in `rtf_v0_4_1/src` = none; grep for `rtf_v4|relational_token_framework` in `nrtf-aww-cleanroom-v0_3_1/src` = none.

## Charts / CSV / script validation (Fig01, Fig05, Fig07, Fig09 independently recomputed)
- Artifacts present: 10 PNGs + 10 SVGs + 10 CSVs + `generate_toyc_style_charts.py` (30,825 B). CSV row counts: Fig01=48, Fig02=40, Fig03=9, Fig04=9, Fig05=8, Fig06=40, Fig07=6, Fig08=32, Fig09=12, Fig10=4 (total 208).
- **Fig01 (AllArms MeanEncodePerDoc Stdlib, from `remediated_cpu_scaling.json`)** — spot checks match exactly:
  - RTF_FLAT bs=1: encode_mean_ms=1.08205 -> per_doc_s=0.00108205, 3.716 MB/s, bytes=4021. CSV matches.
  - RTF_FLAT bs=500: 806.35749ms -> 0.001612715 s/doc, 4.512 MB/s. Matches.
  - BPE_2K_BATCH bs=100: 62.0568ms -> 0.000620568 s/doc, 11.757 MB/s. Matches.
  - NRTF_CLEANROOM bs=25: 3.38799ms -> 0.00013552 s/doc, 55.998 MB/s. Matches.
  - BPE_2K bs=500: 1122.29876ms -> 0.002244598 s/doc, 3.241 MB/s. Matches.
- **Fig05 (Batch amortization, BPE_2K_BATCH, from remediated_cpu_scaling.json)** — matches exactly:
  - bs=1: s/KiB=0.000345453, 2.964 MB/s. bs=5: 0.000130959, 7.819. bs=25: 8.8342e-05, 11.591. bs=500: 0.000102346, 10.005. (CSV identical.)
- **Fig07 (Speedup vs Phase 7 baselines, from `phase8_benchmark_full.json`)** — recomputed ratios match CSV:
  - GSM8K RTF enc 2.60/1.73=1.503, dec 8.87/4.26=2.082; NRTF enc 8.67/8.17=1.061, dec 16.41/6.24=2.63.
  - CPython Stdlib RTF enc 5.23/2.66=1.966, dec 12.73/4.18=3.045; NRTF enc 12.28/9.62=1.277, dec 22.28/5.61=3.971.
  - MBPP RTF enc 2.84/1.76=1.614, dec 7.54/3.87=1.948; NRTF enc 9.22/7.37=1.251, dec 14.61/4.22=3.462. (All match CSV.)
- **Fig09 (LM BPB & tokens/byte, from P6 stat + P7/P8 LM JSONs + P8 benchmark)** — recomputed means/SDs (ddof=1) match CSV:
  - P6 BPE_2K (stdlib) mean=1.9255436 sd=0.0043471 -> CSV 1.9255/0.0043.
  - P6 BYTE_260 mean=2.8793873 sd=0.0036681 -> CSV 2.8794/0.0037. (Matches raw summary; script recomputes from JSON — see caveat.)
  - P7 RTF_0_3_0_EXACT 2.7592017 sd=0.0050754 (n=3). P7 NRTF_0_2_0_EXACT 1.9898033 sd=0.0065629.
  - P8 RTF_0_4_0_EXACT 2.0192586 sd=0.0107987. P8 NRTF_0_3_0_EXACT 1.8010124 sd=0.0043149. All match CSV.
  - tokens/byte (stdlib): RTF 0.2.1 orig 0.2598 (legacy lossy), RTF 0.3.0 1.1268, RTF 0.4.0 0.6975, NRTF 0.1.0* 0.1092 (legacy lossy), NRTF 0.2.0* 0.5108, NRTF 0.3.0* 0.4047 — all match `phase8_benchmark_full.json`.
- Fig10 flowchart numeric annotations in script/CSV match verified values (0.6975/12.73/0.4047/22.28, 100% SHA-256, 1,755 docs).

## Defects / disagreements / unverified claims
- **Factual data/defect disagreements: NONE** found in inspected code, reproduced defects, rerun tests, or recomputed Fig01/Fig05/Fig07/Fig09 values vs raw JSONs/CSVs.
- **Minor notes (not factual chart/data errors):** (1) `generate_toyc_style_charts.py` contains a dead hardcoded `lm_items` block (BYTE_260=2.1370) that is immediately overwritten by recomputed values; final plotted/CSV values are correct (2.8794). (2) `nrtf-aww-cleanroom-v0_3_1/MANIFEST.sha256` is an unchanged copy of 0.3.0’s 4-entry manifest (does not cover the 0.3.1 patch test/updated metadata files); RTF 0.4.0/0.4.1 have no manifest. (3) Original 0.4.0/0.3.0 “untouched” verified by direct content hashing/inspection and 0.3.0 manifest match; no pre-audit baseline hash ledger was provided for 0.4.0.

## Honest bounded caveats (verified/consistent with evidence)
- NRTF remains explicitly non-canonical (`NON_CANONICAL_INTERNAL_PROTOTYPE_*`); 0.3.1 accepts 0.3.0-status snapshots by design (compat) but status is still non-canonical.
- RTF 0.4.0/0.4.1 decode/encode gains and 100% byte-exact claims are bounded to the tested suite/adversarial cases; pure-Python hot path and `fit_peak_mb` memory increase (0.4.0 vs 0.3.0, per audit/perf report) remain real trade-offs.
- LM BPB comparisons are confounded (unmatched params/epochs; Phase 8 GSM8K/MBPP LM not measured) — correctly disclosed in Fig09/report; no general BPE superiority / production-native-speed claim supported.
- I did not rerun the full Phase 6/7/8 benchmark/LM training pipelines or the `audit_fuzz_tokenizers.py` / fresh-venv install scripts end-to-end (I did rerun all package pytests and reproduced the specific reported defects/fixes and recomputed chart numbers from raw JSONs). Performance/memory/byte-reconstruction corpus-scale numbers cited in reports are consistent with the raw JSONs/CSVs inspected but not re-benchmarked here.

**Final independent verdict: PASS_WITH_BOUNDED_LIMITATIONS** (reported defect fixes, regression tests, cross-import separation, manifest/snapshot handling as stated, and Fig01/Fig05/Fig07/Fig09 chart values all verified against source/raw data; no factual data defects found, with the bounded caveats above).
