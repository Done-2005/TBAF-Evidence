# Table 1. Hardware, software and measurement environment

**Audit items addressed:** M01  
**Metric:** Host and software context recorded with the accepted benchmark.  
**Sources:** performance_raw.json (d91d7f65234d); tokenizer_identity.json (3c57b0fcd8f7)  
**Sealed run:** `tbaf-20261213T050535Z-607ee1de`  
**Method:** `scripts/tables.py` from `data/figure_data.json`; 0 new measurements.

Host observations are point-in-time and are not a benchmarked hardware specification. Absolute times are host-dependent and are not transferable performance claims.

`matplotlib` is not installed in the recorded package set, so the completion package uses a dependency-free deterministic SVG toolkit.

| Item | Value |
|---|---|
| Benchmark run id | tbaf-20261213T050535Z-607ee1de |
| Accepted verdict | TBAF_IMPLEMENTATION_COMPLETE |
| TBAF manifest SHA-256 | f8bd30f306a58eee58126d90d41a44094b34311b8b39ca3880e661b5cb070802 |
| Environment captured at | 2026-12-13T05:07:48+00:00 |
| Operating system | Windows 11 (10.0.26300) |
| Platform string | Windows-11-10.0.26300-SP0 |
| Processor | Intel64 Family 6 Model 186 Stepping 2, GenuineIntel |
| Logical cores | 12 |
| Installed RAM | 15.71 GiB (16869146624 bytes) |
| GPU | NVIDIA GeForce RTX 3050 6GB Laptop GPU |
| CUDA available | true |
| Torch version | 2.13.0+cu130 |
| deterministic_algorithms | false |
| Python | CPython 3.12.10 |
| numpy | 2.5.3 |
| pyarrow | 26.0.1 |
| matplotlib | not installed |
| Timer | time.perf_counter_ns |
| Measured runs per arm | 7 |
| Warm-up runs excluded | 2 |
| Minimum runs required | 5 |
| Documents per run | 38 |
| Windows per run | 37 x 32-word + 1 x 16-word tail (1200 words) |
| Percentile method | nearest-rank on sorted per-operation samples; p95/p99 use ceil(n*p)-1 index |
| Garbage collection | left enabled during timed measurements; gc.collect() only around the memory probe |
| Threading | single process; library thread counts not forced |
| Measurement unit | one fixed-window document |
| Timing scope | Encode/decode microbenchmarks are CPU-side single-process timing measurements. GPU/CUDA presence is recorded host context and does not govern these timings. |

**Transformations:** Byte memory is converted to GiB; package list is copied verbatim.

**Limitations:** Point-in-time host observation, not a benchmarked hardware specification. Single host; no cross-machine replication.
