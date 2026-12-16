# TBAF Research-Paper Figure Completion Report

**Package:** `TBAF_RESEARCH_PAPER_FIGURE_COMPLETION_001/`
**Accepted benchmark run:** `tbaf-20261213T050535Z-607ee1de`
**Accepted TBAF manifest SHA-256:** `f8bd30f306a58eee58126d90d41a44094b34311b8b39ca3880e661b5cb070802`
**Source audit:** `../TBAF_RESEARCH_PAPER_FIGURE_AUDIT_001/RESEARCH_PAPER_FIGURE_MATRIX.json`
**Verdict:** `RESEARCH_FIGURES_COMPLETE`

## 1. Scope and preservation

This package re-plots **existing sealed measurements only**. No benchmark, tokenizer, model, training or
inference code was executed; no packages were installed; no source evidence was rewritten.

- The frozen tree `../TBAF/` was opened read-only. Its 105-entry manifest and all 13 historical SVGs,
  benchmark CSV/JSON files, identity documents and the accepted report remain byte-identical.
- All new artifacts live in this sibling directory. The original charts are retained as historical
  evidence; the new `figures/*.svg` files are corrected/supplementary paper figures, not replacements
  on disk.
- The sealed run is a single-host, single-split descriptive benchmark. Absolute timings, throughput and
  memory are host-dependent and are **not** transferable performance claims.

## 2. Inputs verified before generation

| Source file | SHA-256 | Used for |
|---|---|---|
| `evidence/performance/performance_raw.json` | `d91d7f65234d7f96811c7dbc1f4f89665dc48120cd401fcef15e97c7cb80bd11` | percentiles, memory, scaling, environment, determinism, throughput totals |
| `evidence/performance/performance_raw.csv` | `d0b8d7db4af7cf6d6fd4548e5306d67be89f8a4f25010ce4eaba083c74379b8c` | per-document and per-run recomputation, 7-run dispersion |
| `evidence/intrinsic/tokenizer_quality.json` | `52a560ccf36fb33788328416502316ca05a51efbc8b851ac36290b6af585082b` | fertility, bytes/token, UNK, OOV, vocab composition, round trip, F1 metrics |
| `evidence/robustness/robustness.json` | `3f49c3fed21651e4a4d98338779c65fe76142222d60e327210fce8ad23657b4b` | probe outcomes, findings, cross-process check |
| `evidence/tokenizer_identity/tokenizer_identity.json` | `3c57b0fcd8f7f6ecdb47948d8893f5d0afe5df61792e465f85e9a3e7481724f7` | arm identity, capabilities, artifact hashes |
| `evidence/charts/chart_manifest.json` | `9bda83a5bdb4c99f2665c219a8e896e9a2e014c370dd39b15e92f5c1507b4842` | historical chart inventory |

Generation pipeline (all scripts in `scripts/`):

1. `extract.py` reads the sealed files, checks 348 invariants, and writes `data/figure_data.json`.
2. `render.py` draws 11 figures with a dependency-free deterministic SVG toolkit (`svgkit.py`);
   `matplotlib` and `cairosvg` are not installed. Every figure carries title, units, arm labels, sample
   counts, basis/host disclosure, captions, source-file SHAs and a no-winner footer.
3. `tables.py` writes nine Markdown tables and nine machine-readable CSV counterparts.
4. `check_layout.py` audits every SVG for out-of-bounds text/rectangles and text overlaps. Result:
   **0 problems across 11 figures**.
5. `build.py` assembles `FIGURE_DATA_PROVENANCE.json`, `FIGURE_COMPLETION_MATRIX.json` and
   `MANIFEST.sha256`.
6. `verify.py` independently re-checks sources, outputs, statistics and the frozen baseline, and writes
   `FINAL_VERIFICATION.json`.

One derived-data defect was found and corrected in our own extraction code: `window_shape` initially
used a single arm's window counts for both arms. It now reports the sealed configuration for every
run and arm: **37 × 32-word windows + 1 × 16-word tail = 38 windows / 1200 words / 6673 source bytes**.
No source file was changed to make this correction.

## 3. Resolution of audit findings F01–F13

| Item | Defect recorded in the audit | Resolution in this package |
|---|---|---|
| F01 | Total vocabulary only; composition absent (M02). | `fig03` shows total declared size and a stacked composition panel; `table06` lists every category and exact count. Axis unit is "declared vocabulary entries" (also resolves P12). |
| F02 | Fertility includes EOS/special IDs. | `fig02` panel A states that all emitted IDs, including specials, are counted and shows 1 SD across the 38 documents. `table05` repeats the unit and density. |
| F03 | No defect recorded. | Retained in `fig02` panel B (UTF-8 bytes per emitted token) with an explicit note that no per-document dispersion was measured. |
| F04 | Source-word OOV absent (M03). | `fig04` panel B adds AWW OOV: 279/618 unknown types (45.1%), 311/1200 unknown occurrences (25.9%), 126 alphabetic and 153 mixed-script unknown types. Other arms are labelled `NOT APPLICABLE`, not zero. |
| F05 | Y axis reached 115%; RTF round trip labelled `NOT MEASURED` although the sealed status is `NOT SUPPORTED`. | `fig05` panel A caps the axis at 100%, draws a hatched `NOT SUPPORTED` slot with **no bar**, and never substitutes 0%. All four non-value states are distinguished in `fig01`. |
| F06 | Preservation axis reached 115%. | `fig05` panel B uses a 0–100% axis for word-multiset F1, character-multiset F1 and character-sequence similarity. The dagger marks RTF values derived from the sealed value-only surface basis. |
| F07 | Linear latency axis dominated by BPE; n/pooling rule and run dispersion missing. | `fig06` panel A: log axis 0.004–70 ms, pooled p50/p95/p99 with explicit `n = 266 = 38 × 7, not 266 independent runs`. Panel B: all seven run means as individual dots, mean of run means ± 1 SD across runs, and max/min fold per arm. `table03`/`table04` supply pooled and run-level numbers. |
| F08 | Same defects for decode. | `fig07`: log axis 0.0025–0.2 ms, identical pooling disclosure and run-level panel; caption warns that decode outputs differ by arm, so this is an operation cost, not an equal-output comparison. |
| F09 | Linear throughput axis hid BPE; no per-run dispersion; implementation dependence not explicit. | `fig08`: log axis 0.004–60 MB/s, seven per-run dots, mean ± 1 SD, named values, and an explicit statement that the per-run arithmetic mean exceeds the pooled total-bytes/total-time (harmonic) value. Host/implementation dependence is disclosed in the subtitle, caption and `table07`. |
| F10 | Encode-only peak; no n=1 disclosure; RSS conflation. | `fig10`: encode and encode+decode peaks side by side on a linear 0–0.30 MB axis, `n = 1`, decode-only peak `NOT MEASURED`, tracemalloc explicitly not process RSS/native/GPU memory. The AWW combined peak (74,205 B) is marginally below its encode peak (74,233 B): disclosed as allocator reuse, not a negative decode cost; `*` marks any combined peak within 0.002 MB of encode. |
| F11 | Linear scaling axis, repeated identical input, no bands. | `fig09`: two log-log panels with explicit ticks at 8, 16, 32, 64, 128, 256 words; sealed min–max bands; panel B normalised to each arm's 8-word median with descriptive fitted slopes. Caption states that the 15 repeats reuse one input per length and that six points do not establish a scaling law. |
| F12 | Clipped `MEASURED_BY_CONSTRUCTION` label. | `fig01` prints full status strings, including `MEASURED_BY_CONSTRUCTION`, and defines it as a value that is 1.0 by construction (BPE byte coverage), not a corpus estimate. |
| F13 | Finding counts instead of probe outcomes; duplicate/non-integer ticks. | `fig11` shows probe-level outcomes for 13 adversarial inputs, 9 malformed states and 9 invalid-ID probes per arm, followed by the four sealed findings. Count columns use integer ticks only; findings are observations, not severity scores. |

Presentation issues P01–P12 are addressed as follows: P01 log/small-multiple scales in figures 6–9;
P02 100% caps in figure 5; P03 consistent `NOT SUPPORTED` in figures 1 and 5; P04 full label in
figure 1; P05 integer-only counts in figure 11; P06 numbered titles and captions on every figure and
table; P07 split recorded in each figure's provenance and subtitle (the historical manifest is immutable);
P08 `n = 1` on figure 10; P09 per-run dots, SD and range in figures 6–8 and tables 3–4; P10 throughput
formula and pooled/mean distinction on figure 8; P11 environment table T01; P12 "vocabulary entries"
unit on figure 3.

## 4. Missing items M01–M10

| Item | Requested | Status | Delivered |
|---|---|---|---|
| M01 | Hardware/software/environment table | **COMPLETED** | `tables/table01_environment.md` + `.csv` |
| M02 | Vocabulary composition by category | **COMPLETED** | `figures/fig03_vocabulary_composition.svg`, `tables/table06_vocabulary_composition.*` |
| M03 | Source-word OOV rate and type rate | **COMPLETED** | `figures/fig04_unk_and_oov.svg` (AWW measured; others `NOT APPLICABLE`) |
| M04 | Word F1, character F1 and character sequence similarity | **COMPLETED** | `figures/fig05_preservation.svg`, `tables/table05_intrinsic_summary.*` |
| M05 | Memory: encode, decode and combined peaks | **COMPLETED WITH DISCLOSED GAP** | `figures/fig10_memory.svg`, `tables/table07_memory_throughput.*`. Encode and encode+decode peaks are plotted; **decode-only peak was never measured in the sealed run**, so it is labelled `NOT MEASURED` and no value was invented. |
| M06 | Latency by run with mean, SD/range, log scale | **COMPLETED** | `figures/fig06_encode_latency.svg`, `figures/fig07_decode_latency.svg`, `tables/table03_latency_summary.*`, `tables/table04_run_level_latency.*` |
| M07 | Encode/decode latency small multiples or log scale | **COMPLETED** | Log-scale panels in figures 6 and 7 (separate figures per direction) |
| M08 | Input-length scaling with min–max bands on log-log axes | **COMPLETED** | `figures/fig09_length_scaling.svg`, `tables/table08_scaling.*` |
| M09 | Robustness probe matrix | **COMPLETED** | `figures/fig11_robustness.svg`, `tables/table09_robustness.*` |
| M10 | Tokenizer identity table | **COMPLETED** | `tables/table02_tokenizer_identity.*` |

No requested item was left unproduced where the sealed evidence supports a value. The single
unmeasurable component (decode-only memory) is recorded as `NOT MEASURED`, not estimated.

## 5. Statistical presentation

- **Pooling rule.** 38 fixed documents × 7 measured runs = **266 pooled operations per arm and
  operation**. These are repeated measurements of the same documents, **not 266 independent runs**.
  Every latency figure and table states this explicitly.
- **Replicate units.** Seven run means per arm and direction are the replicate units used for
  between-run dispersion: mean of run means, sample SD (n−1), observed min/max, max/min fold and a
  descriptive 95% normal-approximation half-width in `table03`. Individual run means, SD, min and
  max appear in `table04` and as dots in figures 6–8.
- **Percentiles.** Nearest-rank on sorted samples with index `ceil(n·p) − 1`; p50, p95, p99, mean
  and sample SD were independently reproduced from the CSV for all 10 arm/direction pairs by the
  prior audit and again by `verify.py`.
- **Observed between-run variation (encode, fold = max run mean / min run mean):** RTF published
  2.18×, RTF candidate 1.31×, AWW 1.87×, BPE 1.33×, character 1.63×. Decode folds are
  2.06× / 1.29× / 1.23× / 1.30× / 1.51×. These are shown rather than hidden.
- **Throughput.** Per run = 6673 source bytes ÷ summed encode seconds in that run; mean ± sample SD
  over the 7 runs. The sealed pooled value uses all bytes ÷ all time and is therefore lower than the
  arithmetic mean of per-run rates; both are labelled.
- **Memory.** One full-split tracemalloc peak per arm (n = 1). No error bars are possible and none
  are drawn.
- **Scaling.** Six input lengths × 15 repeats per arm. The same fixed input is reused at each length,
  so min–max bands describe timing noise only. Slopes are descriptive log₂–log₂ least-squares fits,
  not inferred scaling laws.
- **Intrinsic metrics.** Fertility includes special IDs; token density has a document-level SD;
  round trip is measured only where a source-text contract exists; preservation scores use the sealed
  derived value-only RTF surface basis.

## 6. Figure and table inventory

| Figure | Title | Audit items |
|---|---|---|
| `fig01_capability_matrix.svg` | Capability and missing-value matrix by tokenizer identity | F12 |
| `fig02_fertility.svg` | Token fertility and information density on the test split | F02, F03 |
| `fig03_vocabulary_composition.svg` | Vocabulary size and category composition | F01, M02 |
| `fig04_unk_and_oov.svg` | Unknown-token rate and source-word out-of-vocabulary behaviour | F04, M03 |
| `fig05_preservation.svg` | Round-trip and surface preservation | F05, F06, M04 |
| `fig06_encode_latency.svg` | Encode latency: pooled percentiles and run-to-run variation | F07, M06, M07 |
| `fig07_decode_latency.svg` | Decode latency: pooled percentiles and run-to-run variation | F08, M06, M07 |
| `fig08_encode_throughput.svg` | Encode throughput by run | F09 |
| `fig09_length_scaling.svg` | Encode latency versus input length | F11, M08 |
| `fig10_memory.svg` | Peak Python allocation during encode and encode+decode | F10, M05 |
| `fig11_robustness.svg` | Robustness probe outcomes and integrity checks | F13, M09 |

Tables T01 environment (M01), T02 identity (M10), T03 latency summary (F07/F08/M06), T04 per-run
latency (M06), T05 intrinsic summary (F02/F03/F04), T06 vocabulary composition (M02), T07
memory/throughput/determinism (F09/F10/M05), T08 scaling (M08), T09 robustness (M09/F13). Each table
exists as both `.md` and `.csv`.

## 7. Evidence integrity and verification

`FIGURE_DATA_PROVENANCE.json` records, for every figure and table: source filename and SHA-256
(recomputed against the live frozen tree), generation script, output SHA-256 and byte count, metric
definition, transformations/aggregations, limitations, sample definition and source references.
`MANIFEST.sha256` lists every file in the completion package except itself and
`FINAL_VERIFICATION.json`. `FINAL_VERIFICATION.json` records independent checks of:

1. source SHA-256 values and the immutable 105-entry TBAF manifest;
2. every packaged file hash against `MANIFEST.sha256`, with no unlisted files;
3. recomputation of pooled percentiles, sample SD and run-level statistics from the sealed CSV;
4. recomputation of throughput, memory conversion and scaling slopes from the sealed JSON/CSV;
5. SVG layout bounds/overlaps and required disclosure strings;
6. absence of aggregate scores, rankings or winner language in outputs.

## 8. Limitations

- Single host, single split, seven runs; no cross-machine replication and no population inference.
- Decode outputs are not equivalent across arms: RTF returns typed atoms, AWW normalised text, and
  BPE/character arms text. Latency comparisons are operation costs, not equal-output comparisons.
- RTF preservation scores are derived from the sealed value-only surface text with structural atoms
  omitted; they are not the declared RTF decode contract.
- `NOT SUPPORTED`, `NOT MEASURED` and `NOT APPLICABLE` are distinct sealed states; none is plotted as
  zero. Decode-only memory is the concrete example of an unmeasured value.
- Robustness results are fixed probe outcomes, not a fuzz campaign, severity scale or security
  assessment.
- Figures, tables and derived data are byte-deterministic. The provenance/matrix JSON contains a real
  generation timestamp, so those two documents and the manifest are not byte-reproducible across
  rebuilds; their content is audited by `verify.py`.

## 9. Verdict

`RESEARCH_FIGURES_COMPLETE`

All F01–F13 audit findings are addressed in the new package, all ten M01–M10 items are delivered from
sealed evidence (M05 with its explicitly disclosed decode-only-memory gap), all 11 figures pass the
layout audit with zero problems, and no aggregate tokenizer score or winner was introduced. The
accepted TBAF baseline was not modified.
