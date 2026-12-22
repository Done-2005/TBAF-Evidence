# Phase 10 - Existing Chart Review

**Audit:** Phase 10 Comprehensive RTF/NRTF Research Audit  
**Scope:** Review of previously published Phase 6/7/8 comparison charts. **No existing chart, SVG, source CSV or report was edited, moved, overwritten or deleted.** All findings are observational; the new Phase 10 charts are additive.  
**Decision rule:** A chart is publication-suitable for a claim only if the numeric values match its source data, units and axes are not misleading, provenance (phase, version, lossy/lossless, non-canonical NRTF) is visible, and the limitation text is sufficient when the chart is read standalone.

---

## 1. Chart inventory reviewed

Four headline charts were examined in depth, together with their PNG, SVG and source CSV:

| ID | Chart | PNG path (relative to `RTF_Comparison_Charts_and_Research_Validation\`) | Source CSV |
|---|---|---|---|
| E1 | `ToycStyle_Fig09_ResearchValidation_LM_BPB_And_TokensPerByte` | `04_Paper_Style_Toyc_Format_Charts\PNG_300DPI\ToycStyle_Fig09_ResearchValidation_LM_BPB_And_TokensPerByte.png` | `04_Paper_Style_Toyc_Format_Charts\Source_Data\ToycStyle_Fig09_ResearchValidation_LM_BPB_And_TokensPerByte.csv` |
| E2 | `ToycStyle_Fig10_RTF_vs_NRTF_Architecture_Flowchart` | `04_Paper_Style_Toyc_Format_Charts\PNG_300DPI\ToycStyle_Fig10_RTF_vs_NRTF_Architecture_Flowchart.png` | `04_Paper_Style_Toyc_Format_Charts\Source_Data\ToycStyle_Fig10_RTF_vs_NRTF_Architecture_Flowchart.csv` |
| E3 | `RemFig4_Matched_Exposure_and_Param_Budget` | `03_Phase6_Remediation_Validation_Charts\PNG_300DPI\RemFig4_Matched_Exposure_and_Param_Budget.png` | `03_Phase6_Remediation_Validation_Charts\Source_Data\RemFig4_Matched_Exposure_and_Param_Budget.csv` |
| E4 | `CompFig12_Improvement_and_Regression_Summary` | `01_RTF_NRTF_Comparison_Charts\PNG_300DPI\CompFig12_Improvement_and_Regression_Summary.png` | `01_RTF_NRTF_Comparison_Charts\Source_Data\CompFig12_Improvement_and_Regression_Summary.csv` |

Full absolute prefix for every path above:

`<workspace>\RTF_Comparison_Charts_and_Research_Validation\`

Related Phase 6/7/8 charts also checked at CSV/label level: `RemFig1`, `RemFig2`, `RemFig3`, `RemFig5`, `RemFig6` (under `03_Phase6_Remediation_Validation_Charts`), `P8Fig1`, `P8Fig2`, `P8Fig3` (under `02_Phase8_Final_Closure_Charts`), and `CompFig01`-`CompFig11` (under `01_RTF_NRTF_Comparison_Charts`).

---

## 2. E1 - `ToycStyle_Fig09_ResearchValidation_LM_BPB_And_TokensPerByte`

### 2.1 What it demonstrates

A two-panel paper-style summary:

- **Left panel:** CPython Stdlib test BPB for six LM arms: BPE_2K (P6, 3.75M) 1.9255, BYTE_260 (P6, 3.29M) 2.8794, RTF 0.3.0 (P7, 10.81M) 2.7592, RTF 0.4.0 (P8, 13.08M) 2.0193, NRTF 0.2* (P7, 5.32M) 1.9898, NRTF 0.3* (P8, 5.32M) 1.8010.
- **Right panel:** CPython Stdlib tokens/byte for six RTF/NRTF variants: RTF 0.2.1* 0.2598, RTF 0.3.0 1.1268, RTF 0.4.0 0.6975, NRTF 0.1* 0.1092, NRTF 0.2* 0.5108, NRTF 0.3* 0.4047.

### 2.2 Data and label correctness

| Check | Outcome |
|---|---|
| BPB values match raw P6/P7/P8 evidence | **Correct.** BPE 1.9255, BYTE 2.8794, RTF 0.3.0 2.7592, RTF 0.4.0 2.0193, NRTF 0.2* 1.9898, NRTF 0.3* 1.8010; SDs 0.0043/0.0037/0.0051/0.0108/0.0066/0.0043 match. |
| Tokens/byte values match evidence | **Correct.** 0.2598, 1.1268, 0.6975, 0.1092, 0.5108, 0.4047. |
| Source CSV structure | 12 rows, columns `arm_label, metric, mean_value, sd_or_zero`. Sufficient for the plotted values but thin on provenance fields. |
| Dataset label | CPython Stdlib only. The left panel's dataset is not stated in the source CSV; it must be inferred from the P7/P8 evidence. |
| Phase/version labels | Arm labels include `P6`/`P7`/`P8` and params for the BPB panel. The token panel mixes P6 lossy 0.2.1/NRTF 0.1 with P7/P8 exact versions, marked with `*` on lossy labels and explained in the subtitle, but the `*` convention is not defined in a legend. |
| Lossless/lossy separation | Both panels place lossy arms (RTF 0.2.1*, NRTF 0.1*) alongside byte-exact arms. In the left BPB panel only lossless arms appear, which is correct. In the right token panel the low lossy token counts can be visually misread as an advantage even though the subtitle says the starred variants are lossy baselines. |
| NRTF governance | `NRTF*` is used but the chart contains no explicit `NON_CANONICAL_INTERNAL_PROTOTYPE` footnote. A reader cannot tell from the chart why `*` is attached to NRTF. |

### 2.3 Limitation visibility

- The chart title/footnote flags that the LM arms have unmatched parameter budgets and describes the comparison as descriptive only. Good.
- It does **not** state the unmatched corpus exposure (0.567 to 1.619 epochs on CPython), the n=5 vs n=3 seed difference, or that P6 BYTE/BPE are carried-forward references rather than joint P8 runs.
- It does not disclose that P8 measured CPython only, nor that MBPP and GSM8K P8 BPB are absent.
- It does not carry the exact required warning now used in Phase 10 Fig02.

### 2.4 Publication suitability

**Conditionally suitable as a descriptive slide/figure, not standalone.** The numbers are right and the main "unmatched budgets / descriptive" caveat is present, but a journal reader could over-read the NRTF CPython point and the lossy token bars. Required fixes for any future reuse: explicit non-canonical NRTF footnote, explicit P6 carried-forward label, epoch/n disclosure, and the full unmatched-budget warning.

### 2.5 Does Phase 10 improve on it?

**Yes.**

- `Fig02_Master_BPB_Comparison` replaces the left panel with 6 arms x 3 datasets, hatched P6-reference bars, explicit `no LM run` cells, params/epochs/n labels, and the verbatim warning required by Phase 10.
- `Fig01_Master_Tokens_Per_Byte` replaces the right panel with lossless-only arms, separates P7 and P8 by version, states units and "lower is better", and never places lossy RTF 0.2.1/NRTF 0.1 beside lossless arms.
- Neither Phase 10 chart replaces or modifies the existing Fig09; the old chart stays intact as historical evidence.

---

## 3. E2 - `ToycStyle_Fig10_RTF_vs_NRTF_Architecture_Flowchart`

### 3.1 What it demonstrates

A qualitative two-lane flow diagram of RTF 0.4.0 and NRTF 0.3.0:

- **RTF lane:** `tokenize_atoms_v4 + T/R/V` -> `decode_bytes(strict=True)` with verified callouts 0.6975 tok/B Stdlib, 12.73 MB/s decode, 100% SHA-256.
- **NRTF lane:** `_SPAN_RE (max_vocab=8192)` -> `_id_to_bytes LUT` with verified callouts 0.4047 tok/B Stdlib, 22.28 MB/s decode, 100% SHA-256.
- Footer includes 1,755 docs, 0% OOV, 19 pytest checks, zero runtime code sharing, and a `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0` notice.

### 3.2 Data and label correctness

| Check | Outcome |
|---|---|
| Numeric callouts | **Correct.** 0.6975 and 12.73 MB/s for RTF 0.4.0; 0.4047 and 22.28 MB/s for NRTF 0.3.0 on CPython Stdlib. |
| 100% SHA-256 and 0% OOV | **Correct** for the Phase 8 tested corpora. |
| 1,755 docs | **Correct** (1,319 + 179 + 257). |
| 19 pytest checks | **Correct as historical aggregate** (9 Phase 8 + 10 Phase 7 per the Phase 8 record). It is a test-count claim, not a benchmark result. |
| Source CSV | 4 rows, `track, stage, component, verified_metric`. Adequate for the four callouts, not for the footer assertions. |
| Zero runtime code sharing | Stated in the chart footer; independently verified in Phase 8 and by the OpenCode review. It is an architecture-fact label, not a plotted value. |
| `NRTF 0.3.0*` label | Star used in the lane title; footer supplies the non-canonical prototype label. |

### 3.3 Limitation visibility

- The footer explicitly labels NRTF as non-canonical. Good.
- As a schematic it does not (and cannot) show error bars, parameter counts, epochs, fallback rates, or the P6 BPE reference. That is acceptable for a flowchart, provided it is not cited as a quantitative comparison.
- The 19-test figure and 1,755-doc figure are not in the 4-row source CSV; they are report-level facts. Minor traceability gap.

### 3.4 Publication suitability

**Suitable as a schematic**, provided the caption states that numbers are CPython Stdlib callouts from the Phase 8 harness and that NRTF is a non-canonical prototype. It should not be the sole evidence for any speed or density claim. No numeric errors were found.

### 3.5 Does Phase 10 improve on it?

**Complementary rather than replacing.** Phase 10 does not create another flow diagram. `Fig05` (losslessness/OOV), `Fig03`/`Fig04` (controlled throughput), and `Fig10` (trade-off dashboard) quantify the claims that Fig10 only callouts. Phase 10's catalog records Fig10 as a qualitative schematic and makes the non-canonical G14 boundary explicit.

---

## 4. E3 - `RemFig4_Matched_Exposure_and_Param_Budget`

### 4.1 What it demonstrates

Two panels from the Phase 6 remediation:

- **Panel A (`E2_exposure`):** value-known accuracy at original 600-step exposure vs ~2.0-epoch exposure on GSM8K: BYTE 40.16 -> 50.56, BPE 28.84 -> 27.44, RTF_FLAT 31.91 -> 33.68, NRTF_CLEANROOM 22.16 -> 20.38.
- **Panel B (`E3_param_match`):** parameter-budget view on GSM8K: BPE_2K original (3.75M, 600 steps) 28.84%/BPB 1.9024; BPE_2K_CAP_7M (7.11M, 600 steps) 31.87%/BPB 1.7898; BPE_2K_CAP_7M (7.11M, ~2.0 epochs) 29.69%/BPB 1.8749; RTF_FLAT (7.09M, 600 steps) 31.91%/BPB not comparable.

### 4.2 Data and label correctness

| Check | Outcome |
|---|---|
| Panel A values | **Correct** against P6 remediation E2: BYTE 40.158516 -> 50.557028; BPE 28.842504 -> 27.435182; RTF 31.914166 -> 33.677557; NRTF 22.164988 -> 20.381218. Exposures 1.0828 -> 1.9912, 2.4652 -> 1.9877, 1.7020 -> 1.9891, 2.8204 -> 1.9786 match. |
| Panel A BPB | BYTE 2.396420, BPE 1.965762, RTF/NRTF blank (`NOT COMPARABLE`, lossy). **Correct.** |
| Panel B 600-step values | BPE CAP 7M 31.870670 / BPB 1.789767; RTF_FLAT 31.914166 / BPB blank. **Correct.** |
| Panel B 2.0-epoch row | BPE CAP 7M 29.694219 / BPB 1.874929. **Correct.** |
| Panel B original BPE row | 3,749,376 params, 28.842504%, BPB 1.902400. **Correct numerically**, but this is the original P6 BPE reference carried into the `E3_param_match` panel. The source CSV does not mark it as a carried-forward baseline distinct from the new E3 runs. |
| CSV header clarity | Generic `metric1`, `val1`, `metric2`, `val2` columns. Values are correct but self-documenting provenance is weak. |
| Axes / units | Panel A is accuracy (%), Panel B mixes params, accuracy and BPB annotations; the axis metric is labelled on the chart, though the CSV alone is ambiguous. |

### 4.3 Limitation visibility

- The chart shows the E2 and E3 controls clearly and RTF's BPB as not comparable. Good.
- Minor provenance issues:
  1. The original P6 BPE row is grouped under `E3_param_match` without an explicit "P6 original reference" marker in the CSV.
  2. The footer records a CPU/host idle condition even though the chart is a GPU LM summary; that condition is not represented in the CSV.
  3. NRTF_CLEANROOM is labelled in the chart, but the non-canonical prototype status is not spelled out in the figure itself (it is in the Phase 6 report).
- The panel does not claim RTF superiority; the near tie (31.87 vs 31.91 on tokenization-dependent descriptive value-known accuracy, denominators 249,841/251,156 vs 201,226/411,528) is visually apparent, and RTF BPB is absent. The legacy "param match" framing should be read as total-parameter-matched only: E3 architecture is NOT matched (shared core 6,452,480 vs 3,225,088), and E2 equal-epoch context has optimizer-step/warmup/schedule differences.

### 4.4 Publication suitability

**Suitable for the Phase 6 remediation story with minor edits.** Numeric content is correct and the key controls are visible. Before standalone reuse, the E3 baseline provenance, the total-parameter-matched-only/architecture-not-matched and E2 schedule-confound caveats, the descriptive value-known denominator caveat, and the NRTF non-canonical label should be added. The chart is a good example of bounded controls done honestly once those caveats are disclosed.

### 4.5 Does Phase 10 improve on it?

**Yes, by separating rather than replacing.**

- `Fig06_Phase6_Matched_Budget_Comparison` (legacy filename stem retained) isolates the primary 600-step E3 contrast (RTF_FLAT 7.09M/600 vs BPE_2K_CAP_7M 7.11M/600) with both arms shown as **total-parameter-matched only, architecture NOT matched**, RTF BPB marked `NOT COMPARABLE (lossy)`, a descriptive value-known denominator caveat, and a second panel showing the E2 equal-epoch context with its optimizer-step/warmup/schedule confound.
- `Fig07` separately quantifies the P7 -> P8 improvement, which RemFig4 does not cover.
- RemFig4 remains untouched and is catalogued as a supporting Phase 6 remediation chart.

---

## 5. E4 - `CompFig12_Improvement_and_Regression_Summary`

### 5.1 What it demonstrates

A 12-bar signed percentage-change summary across RTF and NRTF versions:

- RTF 0.4 vs 0.3: decode +204.55%, encode +96.62%, tokens/byte reduction +38.10%, snapshot shrink +22.34%, BPB gain +26.82%.
- NRTF 0.3 vs 0.2: decode +297.15%, encode +27.65%, tokens/byte reduction +20.77%, snapshot shrink +37.34%.
- Trade-offs versus lossy baselines: RTF 0.4 decode vs 0.2.1 sym -76.73%; RTF 0.4 tokens/byte vs 0.2.1 -168.48% (expansion); NRTF 0.3 decode vs 0.1 -46.40%.

### 5.2 Data and label correctness

| Check | Outcome |
|---|---|
| All 12 percentage values | **Correct** against P7/P8 evidence. E.g. RTF decode (12.73-4.18)/4.18 = +204.55%; RTF encode (5.23-2.66)/2.66 = +96.62%; RTF tok/B (0.6975-1.126794)/1.126794 = -38.10% presented as reduction; snapshot (796785-618806)/796785 = +22.34%; BPB (2.759202-2.019259)/2.759202 = +26.82%. NRTF decode (22.28-5.61)/5.61 = +297.15%; NRTF encode (12.28-9.62)/9.62 = +27.65%; tok/B reduction 20.77%; snapshot 37.34%. |
| Direction convention | "signed_favorable" mixes improvements (positive) and trade-offs (negative). The chart labels the trade-off bars, but the sign convention requires reading the category. |
| Star labels | `NRTF*`, `Lossy Sym*`, `Lossy*` are used in the CSV/chart but `*` is not defined in the chart legend. |
| NRTF non-canonical status | **Not explicit on the chart.** `NRTF*` has no non-canonical footnote in Fig12. |
| Source CSV | 12 rows, `comparison_item, pct_delta_signed_favorable, category`. Values are sufficient for the bars; phase provenance is only in the item strings. |

### 5.3 Limitation visibility

- The chart accurately shows improvements and regressions; the lossy comparisons are labelled "Trade-off/Regress vs Lossy" or "Expansion vs Lossy". Good.
- Weaknesses:
  1. `*` is undefined on the figure.
  2. NRTF is not explicitly marked `NON_CANONICAL_INTERNAL_PROTOTYPE_*`.
  3. The decode regression negative bar is measured against a lossy symbol decode; the category label says "vs Lossy" but a hurried reader may compare the bars directly as if all were lossless.
  4. It does not state that the RTF/NRTF P8 points are CPython Stdlib values and the snapshot/encode/decode values come from the P8 repeat=5 harness while the BPB point comes from the 600-step CPython LM run.

### 5.4 Publication suitability

**Conditionally suitable.** The arithmetic is correct and the improvement/regression framing is honest. For standalone publication it needs: a `*` legend, explicit non-canonical NRTF text, and a metric-condition footnote. Without those, it can mislead a reader unfamiliar with the project.

### 5.5 Does Phase 10 improve on it?

**Yes.**

- `Fig07_Phase7_To_Phase8_Improvements` (source CSV stem uses lowercase `to`) reproduces the P7 -> P8 improvement percentages for RTF and NRTF with explicit P7/P8 versions, metric units, and condition labels; it uses the P8 controlled benchmark for both versions so the comparison is internally matched.
- `Fig07` does not mix the lossy-versus-exact trade-off into the same improvement panel; the lossy regression is documented in `Fig04` and the audit reports with not-comparable labels.
- `Fig10` shows the trade-off dashboard without any combined score.
- CompFig12 remains untouched as historical evidence.

---

## 6. Related Phase 6/7/8 charts

| Chart | What it shows | Data/label assessment | Phase 10 relation |
|---|---|---|---|
| `RemFig1_Structural_vs_Content_Accuracy.png` | P6 overall vs structural vs value-known accuracy by arm | Values correct (e.g. RTF_FLAT GSM8K overall 0.573857, structural 0.830036, vk 0.319142, share 0.499538; CPython overall 0.556738, structural 0.741328, vk 0.400952, share 0.501557). Structural share makes inflation visible. Uses raw fractions in CSV, percentages on chart. | Phase 10 `Fig09` presents the P6 structural decomposition plus the E1 V2 annotation with explicit percent units and derived share labels. P7/P8 structural numbers are reported in the narrative audit tables, not plotted in Fig09. |
| `RemFig2_Subset_Artifact_and_True_Overfit_Gap.png` | P6 subset/overfit diagnostic | Source CSV supports the remediation narrative; not re-derived in Phase 10. | Referenced as Phase 6 context only; not used for any headline claim. |
| `RemFig3_RTF_Factored_V1_vs_V2_ChainRule.png` | E1 factored V1 vs V2 content accuracy | Values consistent with P6 E1 (V2 GSM8K vk 33.397937%, structural 83.743729%; CPython vk 41.915737%, structural 75.769620%). | Phase 6 context only; E1 remains lossy and has no BPB. |
| `RemFig5_Remediated_CPU_Scaling_Idle.png` | P6 idle CPU scaling | Consistent with `remediated_cpu_scaling.csv`; separate harness from P8. | Phase 10 Fig03/04 keep P6 reference in a separate panel and never rank across harnesses. |
| `RemFig6_Remediated_CPU_Decode_Benchmark.png` | P6 decode benchmark | Consistent with P6 CPU data; lossy RTF/NRTF decode shown separately. | Same separation principle in Phase 10 Fig04. |
| `P8Fig1_CPU_Encode_Decode_Evolution.png` | P7 -> P8 speed recovery | Consistent with P8 benchmark (RTF decode 4.18 -> 12.73, NRTF 5.61 -> 22.28 on CPython). | Phase 10 Fig03/04 add exact lossless labels, SD, n_docs, repeats and source refs. |
| `P8Fig2_Efficiency_Fallback_Footprint.png` | fallback/token/snapshot efficiency | Consistent with P8 benchmark/fallback data. | Phase 10 Fig05 covers losslessness/OOV/fallback; Fig07 covers token reduction. Snapshot is catalogued as phase context, not a headline Phase 10 chart metric. |
| `P8Fig3_CPython_ByteExact_BPB_Progress.png` | CPython byte-exact BPB progress | Consistent with P8 CPython BPB 2.0193/1.8010 and P6 references. | Phase 10 Fig08 shows BPB vs parameter budget with provenance and P6-reference distinction. |
| `CompFig01`-`CompFig11` | Earlier RTF/NRTF comparison sheets (tokenization, CPU, storage, reconstruction, BPB, accuracy, fallback) | Values derive from the earlier P5-P8 evidence; the charts remain historical. They generally predate the P8 controlled harness and the Phase 10 provenance schema. | Phase 10 supersedes them for audit use; they remain untouched. `CompFig11_Byte_Fallback_Evolution` is the predecessor of Phase 10 Fig05/fallback evidence. |

No incorrect numeric value was found in the related charts sampled. Their shared weakness is the same as the four headline charts: older provenance conventions, occasional undefined `*`, and less explicit phase/condition labelling than the Phase 10 charts.

---

## 7. Cross-cutting findings

### 7.1 What the existing charts do well

1. **Numerical fidelity.** Every value checked in the four target charts and the sampled related charts matches the raw evidence or Phase 6/7/8 source CSVs.
2. **Honest framing.** Fig09 flags unmatched budgets and descriptive-only comparison; Fig10 labels NRTF non-canonical; RemFig4 shows RTF's BPB as not comparable; CompFig12 labels regressions versus lossy baselines.
3. **Good narrative structure.** The older charts tell the Phase 6 remediation and Phase 8 closure stories clearly.
4. **Preserved provenance.** Each chart has a source CSV and SVG; the Phase 8/10 effort to keep source data alongside figures is good practice.

### 7.2 Recurring weaknesses

| Weakness | Charts affected | Severity | Phase 10 remedy |
|---|---|---|---|
| Undefined `*` footnote | Fig09 (token panel), Fig12, some CompFig | Minor-moderate | Explicit `NON_CANONICAL_INTERNAL_PROTOTYPE_*` text and version labels in every Phase 10 source CSV and chart |
| NRTF non-canonical status not on figure | Fig09 right panel, Fig12 | **Major for publication** | Every NRTF label in Fig01-Fig10 includes `*` and a governance note; Fig10 has a governance column/annotation |
| P6 BYTE/BPE carried-forward status not explicit | Fig09 left panel, RemFig4 panel B | Moderate-major | Fig02 hatches P6 reference bars; params/epochs/source refs shown; master table provenance field |
| Unmatched epochs/n=5 vs n=3 not stated | Fig09, Fig02 predecessor | Moderate | Fig02 labels params, epochs, n; exact warning verbatim |
| Lossy vs lossless mixing in one panel | Fig09 token panel | Moderate | Fig01 lossless-only; Fig05 separates lossy panels |
| Generic CSV headers | RemFig4 (`metric1`, `val1`, ...) | Minor | Phase 10 source CSVs use named, unit-bearing columns |
| Footer claims not in CSV | Fig10 (19 tests, 1,755 docs), RemFig4 (host condition) | Minor | Phase 10 chart text is generated from source CSV/validation-logged values |
| No explicit warning text on older BPB charts | Fig09 and earlier BPB charts | Moderate | Fig02 carries the exact required warning in the image and validation checks it |

### 7.3 Missing-value and comparability handling

The older charts handle missing values better than most research figures: RemFig4 leaves RTF/NRTF BPB blank, and Fig09/Fig10 do not invent MBPP or P8 GSM8K numbers. The Phase 10 improvement is to make the absence explicit with `NOT_MEASURED` / `NOT_COMPARABLE_LOSSY` cells and to validate that no numeric value appears for an unmeasured condition.

---

## 8. Suitability summary

| Chart | Numeric accuracy | Label/provenance | Limitation visibility | Standalone publication suitability | Phase 10 replacement/extension |
|---|---|---|---|---|---|
| ToycStyle_Fig09 | Correct | Phase + params on BPB panel; `*` undefined; no NRTF footnote | Partial (unmatched budget noted; epochs/n/lossy mixing/NRTF not) | Descriptive use only; edit before reuse | Fig01 + Fig02 |
| ToycStyle_Fig10 | Correct | Non-canonical footer present | Adequate for a schematic | Suitable as schematic with caption | Fig03/04/05/10 quantify |
| RemFig4 | Correct | Generic CSV; E3 baseline provenance weak; NRTF label only in chart | Good on RTF BPB N/A; minor provenance gaps | Suitable with minor edits | Fig06 (plus Fig07 for P8) |
| CompFig12 | Correct | `*` undefined; NRTF non-canonical absent; metric conditions mixed | Partial (regressions labelled vs Lossy) | Conditional; needs legend + NRTF footnote | Fig07 + Fig10 |
| Related P6/P7/P8 charts | Correct in sampled values | Older provenance conventions | Variable | Historical/supporting | Phase 10 charts add explicit provenance and validation |

**Overall verdict on existing charts:** `ACCURATE_BUT_PROVENANCE_INCONSISTENT`. They are honest and numerically reliable, but several would not meet Phase 10's standalone publication standard because of undefined star labels, missing NRTF non-canonical disclosure, and incomplete unmatched-budget/epoch disclosure. Phase 10 supplies corrected, fully sourced replacements and extensions without modifying or deleting any historical chart.

---

## 9. Preservation statement

Every existing chart file, SVG, source CSV and related report under `RTF_Comparison_Charts_and_Research_Validation\01_RTF_NRTF_Comparison_Charts`, `02_Phase8_Final_Closure_Charts`, `03_Phase6_Remediation_Validation_Charts` and `04_Paper_Style_Toyc_Format_Charts` remains in place. This review created only `PHASE10_EXISTING_CHART_REVIEW.md` under the Phase 10 output directory.
