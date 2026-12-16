# Table 3. Latency summary: pooled percentiles and run-level dispersion

**Audit items addressed:** F07, F08, M06  
**Metric:** Encode, decode and total latency in milliseconds.  
**Sources:** performance_raw.json (d91d7f65234d); performance_raw.csv (d0b8d7db4af7)  
**Sealed run:** `tbaf-20261213T050535Z-607ee1de`  
**Method:** `scripts/tables.py` from `data/figure_data.json`; 0 new measurements.

**n = 266 pooled operations = 38 documents x 7 runs, not 266 independent runs.** The 38 documents are the same in every run; run-level columns treat the 7 run means as the replicate units. The 95% interval is a descriptive normal approximation, not a population inference.

| Arm | arm_id | Op | pooled n | pooled mean | pooled SD | p50 | p95 | p99 | pooled min | pooled max | runs | run-mean mean | run-mean SD | run min | run max | CI95 half-width | max/min |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| RTF published 0.2.1 | rtf_published | encode | 266 | 0.132076 | 0.056508 | 0.1133 | 0.2502 | 0.3078 | 0.0575 | 0.5436 | 7 | 0.132075 | 0.042377 | 0.094268 | 0.205208 | 0.031393 | 2.177 |
| RTF published 0.2.1 | rtf_published | decode | 266 | 0.020358 | 0.008323 | 0.0175 | 0.0371 | 0.0454 | 0.0065 | 0.0699 | 7 | 0.020358 | 0.005811 | 0.014679 | 0.030266 | 0.004305 | 2.062 |
| RTF published 0.2.1 | rtf_published | total | 266 | 0.152433 | 0.063474 | 0.1314 | 0.287 | 0.3523 | 0.064 | 0.589 | 7 | 0.152433 | 0.048179 | 0.108947 | 0.235474 | 0.035692 | 2.161 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | encode | 266 | 0.102345 | 0.032947 | 0.0999 | 0.1218 | 0.2306 | 0.0637 | 0.4973 | 7 | 0.102345 | 0.010713 | 0.096555 | 0.12615 | 0.007936 | 1.307 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | decode | 266 | 0.020764 | 0.007076 | 0.0205 | 0.0261 | 0.0405 | 0.0089 | 0.1032 | 7 | 0.020764 | 0.002065 | 0.0197 | 0.025395 | 0.00153 | 1.289 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | total | 266 | 0.123109 | 0.03926 | 0.1203 | 0.1462 | 0.2711 | 0.0731 | 0.5659 | 7 | 0.123109 | 0.012774 | 0.116271 | 0.151545 | 0.009463 | 1.303 |
| AWW atom candidate | aww_candidate | encode | 266 | 0.008139 | 0.01078 | 0.0073 | 0.0087 | 0.0131 | 0.0038 | 0.1825 | 7 | 0.008139 | 0.002259 | 0.00705 | 0.013211 | 0.001674 | 1.874 |
| AWW atom candidate | aww_candidate | decode | 266 | 0.005597 | 0.001808 | 0.0054 | 0.0062 | 0.0073 | 0.003 | 0.0334 | 7 | 0.005597 | 4.337e-04 | 0.005295 | 0.006503 | 3.213e-04 | 1.228 |
| AWW atom candidate | aww_candidate | total | 266 | 0.013736 | 0.012527 | 0.0127 | 0.0148 | 0.0188 | 0.0069 | 0.2159 | 7 | 0.013736 | 0.002679 | 0.012368 | 0.019713 | 0.001985 | 1.594 |
| BPE reference | bpe_reference | encode | 266 | 19.048426 | 5.660009 | 17.2241 | 31.6622 | 36.37 | 7.3786 | 42.616 | 7 | 19.048426 | 1.74194 | 16.537008 | 21.995642 | 1.290448 | 1.33 |
| BPE reference | bpe_reference | decode | 266 | 0.041508 | 0.013844 | 0.0376 | 0.0654 | 0.1022 | 0.0139 | 0.1146 | 7 | 0.041508 | 0.003661 | 0.037105 | 0.048163 | 0.002712 | 1.298 |
| BPE reference | bpe_reference | total | 266 | 19.089934 | 5.667942 | 17.2568 | 31.7068 | 36.4547 | 7.3925 | 42.6802 | 7 | 19.089934 | 1.7455 | 16.574113 | 22.043805 | 1.293085 | 1.33 |
| Character reference | char_reference | encode | 266 | 0.025658 | 0.015491 | 0.0228 | 0.0349 | 0.1079 | 0.0125 | 0.1929 | 7 | 0.025658 | 0.004783 | 0.021726 | 0.035429 | 0.003543 | 1.631 |
| Character reference | char_reference | decode | 266 | 0.047879 | 0.019663 | 0.0447 | 0.0606 | 0.108 | 0.024 | 0.2734 | 7 | 0.047879 | 0.007841 | 0.042671 | 0.064258 | 0.005809 | 1.506 |
| Character reference | char_reference | total | 266 | 0.073536 | 0.030587 | 0.0677 | 0.0912 | 0.2458 | 0.0366 | 0.3798 | 7 | 0.073536 | 0.012432 | 0.064397 | 0.099687 | 0.00921 | 1.548 |

**Transformations:** Pooled columns are sealed values; run-level mean/SD/min/max are computed from the 7 run means. CI is a normal-approximation 95% interval for the mean of run means, descriptive only.

**Limitations:** Pooled n=266 = 38 documents x 7 runs; effective independent document units = 38. No significance tests; no population inference.
