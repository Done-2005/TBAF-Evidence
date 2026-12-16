# Table 7. Memory, throughput and determinism

**Audit items addressed:** F09, F10, M05  
**Metric:** Peak Python allocation; encode throughput; repeat-hash determinism.  
**Sources:** performance_raw.json (d91d7f65234d); performance_raw.csv (d0b8d7db4af7)  
**Sealed run:** `tbaf-20261213T050535Z-607ee1de`  
**Method:** `scripts/tables.py` from `data/figure_data.json`; 0 new measurements.

Memory is one full-split tracemalloc peak per arm (n=1); it excludes interpreter baseline, native buffers and process RSS. Decode-only peak is **NOT MEASURED**.

Throughput = 6673 source bytes per run divided by that run's summed encode seconds; the run-level mean/SD summarise 7 runs.

Determinism is the sealed repeat-hash check (3 repeats) and the cross-process ID-hash comparison; it is not a timing-determinism claim.

| Arm | arm_id | Encode peak MB | Encode+decode peak MB | Decode-only | n | Throughput mean | Throughput SD | Throughput min | Throughput max | Sealed pooled MB/s | Repeats | All identical | Cross-process match | ID hash |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| RTF published 0.2.1 | rtf_published | 0.150345 | 0.15042 | NOT MEASURED | 1 | 1.430658 | 0.373003 | 0.855743 | 1.862822 | 1.329582 | 3 | true | true | 4abd980fc5cf1dfd |
| RTF candidate 0.2.2-rc1 | rtf_candidate | 0.212439 | 0.275102 | NOT MEASURED | 1 | 1.729576 | 0.153637 | 1.392035 | 1.818702 | 1.715809 | 3 | true | true | 495f94fa4b9ba49e |
| AWW atom candidate | aww_candidate | 0.074233 | 0.074205 | NOT MEASURED | 1 | 22.5732 | 4.213665 | 13.292829 | 24.908548 | 21.57552 | 3 | true | true | fe54420ab6023240 |
| BPE reference | bpe_reference | 0.113012 | 0.216195 | NOT MEASURED | 1 | 0.009285 | 8.420e-04 | 0.007984 | 0.010619 | 0.009219 | 3 | true | true | 4e876d8c28de56c2 |
| Character reference | char_reference | 0.119624 | 0.186834 | NOT MEASURED | 1 | 7.018005 | 1.10141 | 4.956548 | 8.082607 | 6.844103 | 3 | true | true | c2be56df436dae8b |

**Transformations:** Byte peaks are reported in MB (1e6 bytes); throughput is MB/s of source UTF-8 bytes. Per-run throughput mean and SD are computed from 7 run totals.

**Limitations:** Memory n=1 per arm; tracemalloc only; not RSS or native memory. Throughput is implementation-dependent single-host measurement.
