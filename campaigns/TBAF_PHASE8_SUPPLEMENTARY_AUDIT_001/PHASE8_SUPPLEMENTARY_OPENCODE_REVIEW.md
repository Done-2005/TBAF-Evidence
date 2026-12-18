# OpenCode Independent Review — Phase 8 Supplementary Evidence Audit

- **Tool:** `opencode-cli.exe` (`-m opencode/big-pickle`)
- **Exit Code:** `0`
- **Elapsed Time:** `305.77s`

---

## Scope / Files Inspected (direct)

**Audit package (all read):**
- `supplementary_evidence_audit/PHASE8_COMPLETE_COMPARATIVE_ANALYSIS.md`
- `supplementary_evidence_audit/PHASE8_RTF_VERSION_COMPARISON.csv` (36 rows)
- `supplementary_evidence_audit/PHASE8_NRTF_VERSION_COMPARISON.csv` (36 rows)
- `supplementary_evidence_audit/PHASE8_CLAIM_EVIDENCE_TRACEABILITY.csv` (8 claims)
- `supplementary_evidence_audit/PHASE8_STRENGTHS_WEAKNESSES_REGISTER.csv`
- `supplementary_evidence_audit/PHASE8_REGRESSION_AND_LIMITATIONS_REGISTER.csv`
- `supplementary_evidence_audit/PHASE8_CHART_CATALOG.md`
- `supplementary_evidence_audit/PHASE8_PUBLICATION_COMPLETENESS_AUDIT.md`
- `supplementary_evidence_audit/scripts/generate_phase8_comparative_audit.py`

**Source-of-truth data (all read/cross-checked):**
- `PHASE8_BENCHMARK_RESULTS.csv` (21 rows), `PHASE8_RECONSTRUCTION_RESULTS.csv` (21), `PHASE8_OOV_RESULTS.csv` (21)
- `results/phase8_benchmark_full.json`, `results/phase8_lm_bounded_runs.json`
- Cross-check refs: `TBAF_PHASE7.../results/phase7_lm_runs.json`, `TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001/results/remediated_statistical_summary.json`
- Chart artifacts confirmed present: `figures/PNG_300DPI` (12), `figures/SVG` (12), `figures/Source_Data` (12 CSVs; CompFig01-08 = 9 rows each, CompFig09 = 10, CompFig10 = 14, CompFig11 = 12, CompFig12 = 12). Spot-checked CompFig02/06/09/12 source CSVs against raw.

**Spot-check method:** 12 comparison-CSV rows (RTF+NRTF, all 3 corpora, mix of tok/B, enc/dec, fallback, exact_byte, OOV, vocab util, snapshot, u32 stream) recomputed against raw benchmark/reconstruction/OOV CSVs; % deltas re-derived. **Result: 0 numeric mismatches**. Independently recomputed key reported percentages and LM means/SDs from raw JSON.

---

## Structured Checklist (per audit area)

| Audit area | Verdict | Evidence / notes |
|---|---|---|
| 1. RTF comparison CSV numeric accuracy (`PHASE8_RTF_VERSION_COMPARISON.csv` vs raw CSVs/JSON) | **PASS** | 12+ spot-checked rows match raw exactly (incl. cpython_stdlib tok/B 0.2598/1.1268/0.6975; enc 5.94/2.66/5.23; dec 54.71/4.18/12.73; fallback 0/31.54/4.73; gsm8k exact_byte 0/100/100; mbpp snapshot 41465/25604/14525; gsm8k u32 1655144/2846056/2836704). Recomputed deltas match: dec +204.55%, enc +96.62%, tok/B -38.10%, fallback -85.00%, snapshot -22.34%, vocab 62759->38496 (-38.66% vs orig / +77.35% vs 0.3.0). |
| 2. NRTF comparison CSV numeric accuracy (`PHASE8_NRTF_VERSION_COMPARISON.csv` vs raw) | **PASS** | Spot checks match: cpython_stdlib dec 41.57/5.61/22.28 (+297.15% vs prev, -46.40% vs orig), tok/B 0.1092/0.5108/0.4047 (-20.77%), fallback 0/29.98/17.09 (-43.00%), snapshot 4164261/137748/86314 (-37.34%); mbpp OOV 27.8962/0/0; gsm8k vocab util 20.26/51.5/51.49. |
| 3. RTF/NRTF track separation & NRTF non-canonical labeling | **PASS** | Separate comparison CSVs (`architecture=RTF` vs `NRTF_NON_CANONICAL`), separate chart blocks (CompFig01-04 RTF, 05-08 NRTF*), separate analysis sections. Raw/version fields mark NRTF as `0.1.0_NON_CANON`, `0.2.0_NON_CANON`, `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`; analysis/register/traceability repeatedly state "NON_CANONICAL_INTERNAL_PROTOTYPE_*" / "NOT canonical" / rights gates unresolved (TRC-07 NOT_SUPPORTED). No canonical-acceptance claim found. |
| 4. Decode-mode separation (lossy legacy symbol vs raw-byte SHA-256) | **PASS** | `decode_bench_mode` in raw benchmark distinguishes `legacy_string_or_sym_decode` (0.2.1/0.1.0) vs `raw_byte_decode` (0.3.0/0.4.0/0.2.0*/0.3.0*). Comparison CSVs carry explicit caveat ("legacy_string_or_sym_decode (v0) vs raw_byte_decode (v1/v2)"). Analysis/CompFig02/06/TRC-01/SW-RTF-05/REG-01 all explicitly flag 0.2.1 54.71 MB/s as lossy/non-comparable. |
| 5. LM run honesty (GSM8K/MBPP NOT MEASURED; confounds disclosed) | **PASS** | `phase8_lm_bounded_runs.json`: 6 runs total, `cpython_stdlib` only, arms `RTF_0_4_0_EXACT`/`NRTF_0_3_0_EXACT` (n=3 each). No GSM8K/MBPP P8 LM runs. TRC-08 = `NOT_SUPPORTED_BY_AVAILABLE_EVIDENCE` ("GSM8K & MBPP Phase 8 LM performance is NOT MEASURED"). Catalog/CompFig09 notes "GSM8K & MBPP 0.4.0/0.3.0* LM are NOT MEASURED". Confounds correctly stated: RTF 0.4.0 mean BPB 2.0193 (sd 0.0108) vs P7 0.3.0 2.7592; epochs 0.880 vs 0.567; params 13,080,064 vs 10,810,112 (all verified from raw). NRTF 0.3.0* 1.8010 BPB, 1.381 ep, 5,322,240 params vs 0.2.0* 1.9898, 1.142 ep, 5,322,240 params. TRC-05 = `SUPPORTED_WITH_CONFOUNDS`. |
| 6. Charts (CompFig01–CompFig12) backed by real source CSVs/script; no fabricated points | **PASS (with bounded caveat)** | All 12 PNG+SVG+Source_Data CSVs present. Source CSV values match raw (e.g., CompFig02 decode/encode/SD/mode match benchmark rows; CompFig06 matches NRTF rows; CompFig09 LM means/SD/epochs/params match P6/P7/P8 raw). Generator script reads `phase8_benchmark_full.json`, `PHASE8_*` CSVs, P6 `remediated_statistical_summary.json`, P7/P8 LM JSONs. No fabricated data points detected. |
| 7. Claim traceability honesty (`PHASE8_CLAIM_EVIDENCE_TRACEABILITY.csv`) | **PASS** | TRC-01..04 `SUPPORTED` with concrete refs/numbers that match raw. TRC-05 `SUPPORTED_WITH_CONFOUNDS` and explicitly names epoch/param confounds. TRC-06/07/08 `NOT_SUPPORTED_BY_AVAILABLE_EVIDENCE` (no general BPE superiority / no canonical NRTF acceptance / no GSM8K+MBPP P8 LM) — appropriate and consistent with evidence. |
| 8. Arithmetic / consistency / overstated-claim scan | **PASS (minor caveats only)** | Core arithmetic verified correct. No overstated "general BPE superiority", no canonical NRTF claim, no fabricated GSM8K/MBPP LM numbers. Limitations/regressions are disclosed (memory up, tok/B still above lossy/BPE, decode slower than lossy, vocab growth, value_known_acc dip for NRTF*). |

---

## Explicit Disagreements / Findings Register

**Factual/numeric errors:** `NONE` found in the audited comparison CSVs, traceability claims, chart source data, or headline analysis numbers.

**Bounded caveats (non-blocking, but real):**
1. **CompFig12 uses hardcoded summary constants (maintainability risk, not a current numeric error).** `generate_phase8_comparative_audit.py` computes charts 1–11 from loaded data but hardcodes the 12 summary deltas in `items12`. All 12 hardcoded values were re-derived and match raw (e.g., 204.55, 96.62, 38.10, 22.34, 26.82, -76.73, -168.48, 297.15, 27.65, 20.77, 37.34, -46.40). Risk: future data refresh could desync this chart unless regenerated manually.
2. **Minor semantic/label looseness in CompFig12.** Column `pct_delta_signed_favorable` and "negative = bad/expansion" convention is explained in-axis but mildly ambiguous; "RTF 0.4 ... vs 0.2.1 Lossy*" is Stdlib-specific (correct values) but the label omits "Stdlib" in text (the CSV row names do include "Stdlib" for most). Not misleading in context.
3. **NRTF version-string format inconsistency (cosmetic).** Raw uses `0.1.0_NON_CANON` / `0.2.0_NON_CANON` but `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0` for v0.3.0; meaning is clear and consistently non-canonical, but format is inconsistent.
4. **Small rounding/unit looseness in prose.** Analysis states "6.77 MB -> 619 KB" for snapshot (raw 6,766,786 B / 618,806 B; decimal MB/KB rounding is defensible but mixed with elsewhere "MiB" usage). Not a data error.
5. **Encoding artifact in text.** `A�` appears where `±` was intended in TRC-01/catalog text (e.g., "4.18 A� 0.37 MB/s"); numeric values themselves are correct.
6. **Unverified peripheral publication note (out of core numeric scope).** `PHASE8_PUBLICATION_COMPLETENESS_AUDIT.md` claims "6 of the 24 Phase 6 Remediation .pt files..." exceed GitHub limits; not validated here because .pt inventory was not in scope, but it does not affect comparative metric correctness.
7. **Structural-overhead context is appropriately bounded but easy to overread.** The package correctly avoids a general BPE-superiority claim (TRC-06 NOT_SUPPORTED); readers should heed that P8 LM evidence is CPython-stdlib-only, 600-step, confounded by epoch/param differences (explicitly disclosed).

---

## Overall Independent Review Verdict

**PASS_WITH_BOUNDED_LIMITATIONS**

The audited Phase 8 supplementary comparative package is numerically consistent with the cited raw CSV/JSON sources (0 mismatches in 12+ spot-checked rows; key percentages/LM means independently reproduced), keeps RTF and NRTF tracks strictly separated, preserves the NRTF non-canonical designation, clearly separates incompatible decode modes, marks GSM8K/MBPP P8 LM as NOT MEASURED, discloses the RTF 0.4.0 vs 0.3.0 LM confounds (epochs/params), and backs CompFig01–CompFig12 with real source CSVs/script output. Remaining issues are bounded to cosmetic/maintainability/prose-precision caveats (notably hardcoded CompFig12 values and minor label/encoding roughness), not evidence fabrication or arithmetic error.

---

## Process Diagnostics (stderr excerpt)
```
ams 3291648
cpython_stdlib BPE_2K bpb 1.9255435879637248 +/- 0.0043471280486616784 vk 26.113726114053637 ep 1.6194645006859094 params 3749376
cpython_stdlib RTF_FLAT bpb None +/- None vk 40.095204967663804 ep 1.8556125095593978 params 19291648
cpython_stdlib NRTF_CLEANROOM bpb None +/- None vk 21.690365764571972 ep 4.414345291103797 params 39587840
[0m$ [0m@'
# confirm NRTF 0.1.0 stdlib enc/dec numbers cited in text
$csv = Import-Csv "<workspace>\TBAF_PHASE8_FINAL_CLOSURE_001\PHASE8_BENCHMARK_RESULTS.csv"
$csv | Where-Object { $_.dataset -eq 'cpython_stdlib' -and $_.arm -in @('NRTF_0_1_0_proto','NRTF_0_2_0_proto','NRTF_0_3_0_proto','RTF_0_2_1_orig') } | Select-Object arm,enc_mean_mb_s,dec_mean_mb_s,decode_bench_mode,tokens_per_byte,snapshot_json_bytes | Format-Table -AutoSize
'@ | powershell -NoProfile -Command -
arm              enc_mean_mb_s dec_mean_mb_s decode_bench_mode           tokens_per_byte snapshot_json_bytes
---              ------------- ------------- -----------------           --------------- -------------------
RTF_0_2_1_orig   5.94          54.71         legacy_string_or_sym_decode 0.2598          6766786            
NRTF_0_1_0_proto 41.48         41.57         legacy_string_or_sym_decode 0.1092          4164261            
NRTF_0_2_0_proto 9.62          5.61          raw_byte_decode             0.5108          137748             
NRTF_0_3_0_proto 12.28         22.28         raw_byte_decode             0.4047          86314
> build · big-pickle
```
