"""Single source of truth for figure/table identity, captions and provenance text."""

SOURCES = {
    "perf_json": {
        "path": "evidence/performance/performance_raw.json",
        "sha256": "d91d7f65234d7f96811c7dbc1f4f89665dc48120cd401fcef15e97c7cb80bd11",
        "role": "sealed latency, throughput, memory, scaling, environment",
    },
    "perf_csv": {
        "path": "evidence/performance/performance_raw.csv",
        "sha256": "d0b8d7db4af7cf6d6fd4548e5306d67be89f8a4f25010ce4eaba083c74379b8c",
        "role": "per-operation samples (1330 document rows, 450 scaling rows)",
    },
    "intrinsic_json": {
        "path": "evidence/intrinsic/tokenizer_quality.json",
        "sha256": "52a560ccf36fb33788328416502316ca05a51efbc8b851ac36290b6af585082b",
        "role": "sealed intrinsic metrics, composition, OOV, round-trip status",
    },
    "robustness_json": {
        "path": "evidence/robustness/robustness.json",
        "sha256": "3f49c3fed21651e4a4d98338779c65fe76142222d60e327210fce8ad23657b4b",
        "role": "sealed probe outcomes and findings",
    },
    "identity_json": {
        "path": "evidence/tokenizer_identity/tokenizer_identity.json",
        "sha256": "3c57b0fcd8f7f6ecdb47948d8893f5d0afe5df61792e465f85e9a3e7481724f7",
        "role": "sealed arm identity, artifact hashes, capabilities",
    },
    "chart_manifest": {
        "path": "evidence/charts/chart_manifest.json",
        "sha256": "9bda83a5bdb4c99f2665c219a8e896e9a2e014c370dd39b15e92f5c1507b4842",
        "role": "historical chart inventory used for deficiency mapping",
    },
}

GLOBAL_NOTE = ("Descriptive benchmark of five fixed tokenizer identities on one test split; "
               "no aggregate score, no ranking and no winner is implied.")

COMMON_TRANSFORMATIONS = [
    "Sealed nanosecond values are divided by 1e6 and reported in milliseconds.",
    "Per-run means are arithmetic means of the 38 fixed document windows measured in that run.",
    "Run-level dispersion is the sample standard deviation (n-1) across the 7 measured run means.",
    "Percentiles are copied from the sealed nearest-rank computation and independently reproduced from the raw CSV.",
]

COMMON_LIMITATIONS = [
    "Timing is host-dependent and was measured on a single Windows 11 host; absolute values are not transferable performance claims.",
    "Encode/decode microbenchmarks are CPU-side single-process measurements; CUDA presence does not govern them.",
    "The 38 documents are identical in all 7 runs, so the 266 pooled operations are not 266 independent observations.",
    "No confidence intervals for population parameters and no significance tests are claimed.",
]

FIGURES = {
    "fig01_capability_matrix": {
        "file": "figures/fig01_capability_matrix.svg",
        "number": 1,
        "title": "Capability and missing-value matrix by tokenizer identity",
        "addresses": ["F12"],
        "sources": ["intrinsic_json", "identity_json", "robustness_json"],
        "metric": "Declared and measured capability states per arm on the test split.",
        "transformations": [
            "Cell text combines the sealed status with the sealed value where one exists.",
            "MEASURED_BY_CONSTRUCTION is printed in full; no cell label is abbreviated or clipped.",
        ],
        "limitations": [
            "A capability cell reports the adapter contract, not an implementation quality judgement.",
            "NOT SUPPORTED, NOT MEASURED and NOT APPLICABLE are distinct states and are not zero.",
        ],
        "sample": "38 test documents per arm; capability states from the sealed identity and intrinsic documents.",
        "caption": [
            "NOT SUPPORTED = the adapter declares no such contract (RTF source-text round trip). "
            "NOT MEASURED = the contract exists or is relevant but no value was produced. "
            "NOT APPLICABLE = the metric is undefined for that tokenizer class, not zero.",
            "Cells show MEASURED values where the sealed evidence provides them. MEASURED_BY_CONSTRUCTION means "
            "the value is 1.0 by construction (BPE byte coverage), not a corpus estimate; every status is printed in full.",
        ],
    },
    "fig02_fertility": {
        "file": "figures/fig02_fertility.svg",
        "number": 2,
        "title": "Token fertility and information density on the test split",
        "addresses": ["F02", "F03"],
        "sources": ["intrinsic_json"],
        "metric": "Tokens per 100 source words (all emitted IDs, including specials) and UTF-8 bytes per token.",
        "transformations": [
            "Panel A error bars are 1 sample SD of the per-document tokens-per-100-words values (38 documents).",
            "Both panels plot sealed ratios without reweighting or rounding before plotting.",
        ],
        "limitations": [
            "Token counts include EOS and other special IDs; they are not pure lexical-subword counts.",
            "Per-document dispersion exists only for tokens per 100 words, so panel B has no error bars.",
        ],
        "sample": "38 test documents, 1200 source words and 6673 source bytes per arm.",
        "caption": [
            "Panel A: tokens per 100 source words; whiskers are 1 SD across the 38 documents. "
            "Panel B: UTF-8 source bytes per emitted token. Token counts include EOS/special IDs.",
            "Fertility is a tokenizer-intrinsic measurement. It is not a model-quality or compression claim.",
        ],
    },
    "fig03_vocabulary_composition": {
        "file": "figures/fig03_vocabulary_composition.svg",
        "number": 3,
        "title": "Vocabulary size and category composition",
        "addresses": ["F01", "M02"],
        "sources": ["intrinsic_json"],
        "metric": "Declared vocabulary entries, split by sealed category.",
        "transformations": [
            "Category counts are copied from the sealed vocab_composition.categories object; the total is their sum.",
            "Segments narrower than the in-bar label threshold are not labelled inside the bar; exact counts are in table 06.",
        ],
        "limitations": [
            "Category semantics are tokenizer-specific: a 'value' atom is not a BPE merge or a whole word.",
            "Stacking shows size composition, not a quality ordering.",
        ],
        "sample": "Declared vocabulary per arm (no corpus resampling).",
        "caption": [
            "RTF vocabularies are dominated by typed value atoms (2406) plus small row-role and type tag sets. "
            "AWW is almost entirely whole-word atoms; BPE is bytes plus merges; the character arm is 58 characters.",
            "Total entry counts differ by arm (61 to 3205). Every segment is listed in table 06; in-bar labels are drawn only where the segment is wide enough.",
        ],
    },
    "fig04_unk_and_oov": {
        "file": "figures/fig04_unk_and_oov.svg",
        "number": 4,
        "title": "Unknown-token rate and source-word out-of-vocabulary behaviour",
        "addresses": ["F04", "M03"],
        "sources": ["intrinsic_json"],
        "metric": "Emitted UNK ID share of all tokens; for AWW only, the share of source word types and occurrences unseen at fit time.",
        "transformations": [
            "Rates are multiplied by 100 and plotted in percent.",
            "AWW unknown types are split into the sealed alphabetic and mixed categories.",
        ],
        "limitations": [
            "UNK rate and source-word OOV are different metrics and are not interchangeable.",
            "Source-word OOV is undefined (NOT APPLICABLE) for RTF, BPE and character arms and is shown as such, not as zero.",
        ],
        "sample": "38 test documents, 1200 source words; AWW lexical OOV over 618 unique source types.",
        "caption": [
            "Panel A: emitted UNK IDs as a share of emitted tokens (BPE is exactly 0; the character arm is 0.015%). "
            "Panel B: AWW source-word OOV only - 279 of 618 types (45.1%) and 311 of 1200 occurrences (25.9%).",
            "N/A means the metric is undefined for that tokenizer class. It is not a zero rate and must not be read as one.",
        ],
    },
    "fig05_preservation": {
        "file": "figures/fig05_preservation.svg",
        "number": 5,
        "title": "Round-trip and surface preservation",
        "addresses": ["F05", "F06", "M04"],
        "sources": ["intrinsic_json"],
        "metric": "Exact source-text round trip; word multiset F1; character multiset F1; character sequence similarity.",
        "transformations": [
            "Rates and F1 scores are multiplied by 100 and plotted on a 0-100% axis; no axis exceeds 100%.",
            "RTF exact round trip is drawn as a hatched NOT SUPPORTED slot with no bar, never as zero.",
            "RTF word/character metrics use the sealed derived value-only surface basis, not the declared contract.",
        ],
        "limitations": [
            "RTF decode returns typed atom symbols, so exact source-text round trip is not a declared capability.",
            "Word-form preservation for compositional tokenizers is not the same construct as for word-atom vocabularies.",
        ],
        "sample": "38 test documents per arm.",
        "caption": [
            "Panel A: documents reconstructed exactly (%), axis capped at 100%. RTF is NOT SUPPORTED, not 0%. "
            "Panel B: word multiset F1, character multiset F1 and character sequence similarity (%).",
            "RTF character metrics are derived from value-only surface text with structural atoms omitted; "
            "they are not the declared RTF decode contract. The dagger (†) marks those derived RTF rows.",
        ],
    },
    "fig06_encode_latency": {
        "file": "figures/fig06_encode_latency.svg",
        "number": 6,
        "title": "Encode latency: pooled percentiles and run-to-run variation",
        "addresses": ["F07", "M06", "M07"],
        "sources": ["perf_json", "perf_csv"],
        "metric": "Encode latency per fixed-window test document (37 x 32-word windows plus one 16-word tail window), milliseconds, log scale.",
        "transformations": [
            "Panel A: p50 dot and p50-p99 whisker with a p95 tick, copied from sealed percentiles over 266 pooled operations.",
            "Panel B: one dot per measured run (run mean of 38 documents); bar is mean of the 7 run means with +/-1 SD across runs.",
            "Logarithmic y axes prevent the BPE arm from compressing the other four arms.",
        ],
        "limitations": [
            "266 pooled operations are 38 documents x 7 runs and are not independent.",
            "Run repeats reuse the same documents, so between-run spread is process noise, not corpus sampling.",
            "Single-host CPU timing.",
        ],
        "sample": "38 documents x 7 measured runs = 266 pooled operations; 7 run means per arm.",
        "caption": [
            "Panel A: pooled p50 (dot), p95 (tick) and p99 (whisker end) over 266 operations; n=266 = 38 documents x 7 runs. "
            "Panel B: per-run means (dots), mean of run means with +/-1 SD across the 7 runs. Log y axis.",
            "Between-run drift reaches 2.18x for RTF published but is not visible in the pooled percentiles alone. "
            "BPE is 100-1000x slower than the other arms; the log axis keeps every arm readable.",
        ],
    },
    "fig07_decode_latency": {
        "file": "figures/fig07_decode_latency.svg",
        "number": 7,
        "title": "Decode latency: pooled percentiles and run-to-run variation",
        "addresses": ["F08", "M06", "M07"],
        "sources": ["perf_json", "perf_csv"],
        "metric": "Decode latency per fixed-window test document (37 x 32-word windows plus one 16-word tail window), milliseconds, log scale.",
        "transformations": [
            "Panel A: p50 dot and p50-p99 whisker with a p95 tick from sealed percentiles over 266 pooled operations.",
            "Panel B: one dot per measured run (run mean of 38 documents); bar is mean of run means with +/-1 SD across runs.",
        ],
        "limitations": [
            "Decode output differs structurally by tokenizer; RTF returns atom symbols, so decode time is not a text-reconstruction cost.",
            "Same non-independence caveat as encode: 38 documents x 7 runs.",
        ],
        "sample": "38 documents x 7 measured runs = 266 pooled operations; 7 run means per arm.",
        "caption": [
            "Panel A: pooled p50/p95/p99 over 266 operations (38 documents x 7 runs). Panel B: per-run means with "
            "mean of run means and +/-1 SD across runs. Log y axis.",
            "Decode semantics differ by arm: BPE and character arms reconstruct text; AWW returns normalised text; "
            "RTF returns typed atom symbols. Read this as an operation cost, not as equal-output comparison.",
        ],
    },
    "fig08_encode_throughput": {
        "file": "figures/fig08_encode_throughput.svg",
        "number": 8,
        "title": "Encode throughput by run",
        "addresses": ["F09"],
        "sources": ["perf_json", "perf_csv"],
        "metric": "Source UTF-8 bytes encoded per second, reported as MB/s, log scale.",
        "transformations": [
            "Per-run throughput = sum of the 38 source-byte counts divided by the sum of the 38 encode times in that run.",
            "Bar is mean of the 7 run throughputs with +/-1 SD across runs; pooled sealed value is annotated for comparison.",
        ],
        "limitations": [
            "Throughput is implementation-dependent (different packages, languages and code paths), not a tokenizer property.",
            "Derived from the same 38 fixed documents in every run.",
        ],
        "sample": "38 documents x 7 runs; 6673 source bytes per run.",
        "caption": [
            "Per-run encode throughput (MB/s, log scale). Bars are the mean of the 7 run throughputs: "
            "AWW 22.6, char 7.02, RTF candidate 1.73, RTF published 1.43, BPE 0.00928 MB/s.",
            "The sealed pooled value (all bytes / all encode seconds) is lower because it is a harmonic rather "
            "than arithmetic mean: 21.6 / 6.84 / 1.72 / 1.33 / 0.0092 MB/s in the same arm order. "
            "This is an implementation measurement on one host, not a tokenizer-quality metric; the log axis "
            "is deliberate because the linear historical chart made the BPE bar invisible.",
        ],
    },
    "fig09_length_scaling": {
        "file": "figures/fig09_length_scaling.svg",
        "number": 9,
        "title": "Encode latency versus input length",
        "addresses": ["F11", "M08"],
        "sources": ["perf_json", "perf_csv"],
        "metric": "Median encode latency for fixed inputs of 8, 16, 32, 64, 128 and 256 words, milliseconds, log-log.",
        "transformations": [
            "Central value is the sealed median of 15 repeats per length; band spans the sealed minimum and maximum.",
            "Panel B divides each arm's median by its own 8-word median so curves start at 1.0.",
            "Slopes are least-squares fits of log2(median ns) on log2(input words).",
        ],
        "limitations": [
            "The 15 repeats reuse one fixed input per length, so the band measures timing noise, not input variability.",
            "Six points span five doublings; this supports a descriptive curve, not a scaling law.",
            "The 8-word input is 38 bytes, so short-input overhead dominates the first point.",
        ],
        "sample": "6 input lengths x 15 repeats per arm; identical source bytes per length across arms.",
        "caption": [
            "Panel A: median encode latency with min-max band across 15 repeats per length (log-log). "
            "Panel B: each arm normalised to its own 8-word median; fitted log-log slopes are shown.",
            "Repeats reuse one fixed input per length, so bands show timing noise only. Six points give a descriptive "
            "curve, not an inferred scaling law.",
        ],
    },
    "fig10_memory": {
        "file": "figures/fig10_memory.svg",
        "number": 10,
        "title": "Peak Python allocation during encode and encode+decode",
        "addresses": ["F10", "M05"],
        "sources": ["perf_json"],
        "metric": "tracemalloc peak Python allocation, MB, linear scale.",
        "transformations": [
            "Byte peaks are divided by 1e6 and plotted in MB on a linear axis from 0 to 0.30 MB.",
            "Encode and encode+decode peaks are shown together; a decode-only peak was not measured.",
        ],
        "limitations": [
            "One full-split measurement per arm (n=1); no dispersion is available.",
            "tracemalloc covers Python allocations only; it excludes interpreter baseline, native buffers and process RSS.",
            "AWW encode+decode peak is slightly below its encode peak (74205 vs 74233 bytes) because the allocator reused memory; "
            "this is a tracemalloc artefact, not a negative decode cost.",
        ],
        "sample": "One full-split measurement per arm (n=1); 38 documents per measurement.",
        "caption": [
            "Peak Python allocation (MB, linear scale) for encode and for encode+decode. n=1 per arm: no error bars exist. "
            "This is not process RSS and not native/GPU memory; those are NOT MEASURED.",
            "AWW encode+decode is below encode (0.074205 vs 0.074233 MB: 74205 vs 74233 bytes) because "
            "tracemalloc peaks are not additive; the published arm rises only from 0.150345 to 0.150420 MB.",
        ],
    },
    "fig11_robustness": {
        "file": "figures/fig11_robustness.svg",
        "number": 11,
        "title": "Robustness probe outcomes and integrity checks",
        "addresses": ["F13", "M09"],
        "sources": ["robustness_json"],
        "metric": "Encode/decode outcome per probe; malformed-state acceptance; invalid-ID handling; determinism.",
        "transformations": [
            "Probe outcomes are mapped to ok / error / unexpected-acceptance cells from the sealed probe records.",
            "Finding text is copied from the sealed findings list; counts are not used as a severity or quality score.",
        ],
        "limitations": [
            "These are six probe families per arm, not a fuzz campaign or a security assessment.",
            "Accepted invalid IDs are recorded as observations; the decode contract does not require an exception.",
            "RTF round-trip status remains NOT SUPPORTED for every adversarial input.",
        ],
        "sample": "6 probe families, 13 adversarial inputs, 9 malformed states and 9 invalid-ID probes per arm.",
        "caption": [
            "Panel A: encode outcome for 13 adversarial inputs (ok / error). Panel B: malformed-state acceptance; "
            "ACCEPTED* marks unexpected acceptance. Panel C: invalid-ID handling, determinism and sealed findings.",
            "A finding count is not a severity score. Four findings are preserved exactly as sealed: two unexpected "
            "acceptances by RTF published, one unexpected acceptance by the character arm and one BPE encode error.",
        ],
    },
}

TABLES = {
    "table01_environment": {
        "md": "tables/table01_environment.md",
        "csv": "tables/table01_environment.csv",
        "number": 1,
        "title": "Hardware, software and measurement environment",
        "addresses": ["M01"],
        "sources": ["perf_json", "identity_json"],
        "metric": "Host and software context recorded with the accepted benchmark.",
        "transformations": ["Byte memory is converted to GiB; package list is copied verbatim."],
        "limitations": [
            "Point-in-time host observation, not a benchmarked hardware specification.",
            "Single host; no cross-machine replication.",
        ],
    },
    "table02_identity": {
        "md": "tables/table02_tokenizer_identity.md",
        "csv": "tables/table02_tokenizer_identity.csv",
        "number": 2,
        "title": "Tokenizer arm identity and artifact hashes",
        "addresses": ["M10"],
        "sources": ["identity_json"],
        "metric": "Arm role, adapter, version, vocabulary size and sealed hash chain.",
        "transformations": ["None; values are copied from the sealed identity document."],
        "limitations": ["Artifact hashes attest identity, not tokenizer quality."],
    },
    "table03_latency_summary": {
        "md": "tables/table03_latency_summary.md",
        "csv": "tables/table03_latency_summary.csv",
        "number": 3,
        "title": "Latency summary: pooled percentiles and run-level dispersion",
        "addresses": ["F07", "F08", "M06"],
        "sources": ["perf_json", "perf_csv"],
        "metric": "Encode, decode and total latency in milliseconds.",
        "transformations": [
            "Pooled columns are sealed values; run-level mean/SD/min/max are computed from the 7 run means.",
            "CI is a normal-approximation 95% interval for the mean of run means, descriptive only.",
        ],
        "limitations": [
            "Pooled n=266 = 38 documents x 7 runs; effective independent document units = 38.",
            "No significance tests; no population inference.",
        ],
    },
    "table04_run_level_latency": {
        "md": "tables/table04_run_level_latency.md",
        "csv": "tables/table04_run_level_latency.csv",
        "number": 4,
        "title": "Per-run latency means and standard deviations",
        "addresses": ["M06"],
        "sources": ["perf_csv"],
        "metric": "Mean and sample SD of 38 document operations per run, milliseconds.",
        "transformations": ["Arithmetic mean and sample SD (n-1) over the 38 document windows of each run."],
        "limitations": ["Documents are identical across runs; the run factor is process noise."],
    },
    "table05_intrinsic_summary": {
        "md": "tables/table05_intrinsic_summary.md",
        "csv": "tables/table05_intrinsic_summary.csv",
        "number": 5,
        "title": "Intrinsic metrics on the test split",
        "addresses": ["F02", "F03", "F04"],
        "sources": ["intrinsic_json"],
        "metric": "Fertility, bytes/token, UNK rate, round trip, word and character preservation.",
        "transformations": [
            "Rates are reported as fractions in the CSV and as percentages in the PDF-facing table.",
            "NOT SUPPORTED / NOT APPLICABLE cells keep their status text and no numeric zero is substituted.",
        ],
        "limitations": [
            "RTF word and character metrics use derived value-only surface text, not the declared decode contract.",
            "Metrics are tokenizer-intrinsic and do not measure downstream model behaviour.",
        ],
    },
    "table06_vocabulary_composition": {
        "md": "tables/table06_vocabulary_composition.md",
        "csv": "tables/table06_vocabulary_composition.csv",
        "number": 6,
        "title": "Vocabulary composition by category",
        "addresses": ["M02"],
        "sources": ["intrinsic_json"],
        "metric": "Declared vocabulary entries by sealed category.",
        "transformations": ["Long-format rows: arm, category, count, share of arm total."],
        "limitations": ["Category semantics are tokenizer-specific and not cross-comparable one-to-one."],
    },
    "table07_memory_throughput": {
        "md": "tables/table07_memory_throughput.md",
        "csv": "tables/table07_memory_throughput.csv",
        "number": 7,
        "title": "Memory, throughput and determinism",
        "addresses": ["F09", "F10", "M05"],
        "sources": ["perf_json", "perf_csv"],
        "metric": "Peak Python allocation; encode throughput; repeat-hash determinism.",
        "transformations": [
            "Byte peaks are reported in MB (1e6 bytes); throughput is MB/s of source UTF-8 bytes.",
            "Per-run throughput mean and SD are computed from 7 run totals.",
        ],
        "limitations": [
            "Memory n=1 per arm; tracemalloc only; not RSS or native memory.",
            "Throughput is implementation-dependent single-host measurement.",
        ],
    },
    "table08_scaling": {
        "md": "tables/table08_scaling.md",
        "csv": "tables/table08_scaling.csv",
        "number": 8,
        "title": "Input-length scaling of encode and decode latency",
        "addresses": ["M08"],
        "sources": ["perf_json"],
        "metric": "Median latency and min-max range per input length, plus fitted log-log slope.",
        "transformations": [
            "Median is the sealed p50 of 15 repeats; range is sealed min/max.",
            "Slope is a least-squares fit of log2(median ns) on log2(input words).",
        ],
        "limitations": ["Fixed input per length; repeats measure timing noise only."],
    },
    "table09_robustness": {
        "md": "tables/table09_robustness.md",
        "csv": "tables/table09_robustness.csv",
        "number": 9,
        "title": "Robustness probe outcomes and findings",
        "addresses": ["M09", "F13"],
        "sources": ["robustness_json"],
        "metric": "Probe outcome per arm; sealed findings list.",
        "transformations": ["Long-format rows: arm, probe family, probe, outcome, unexpected_acceptance."],
        "limitations": ["Six probe families; not a fuzz campaign and not a security assessment."],
    },
}
