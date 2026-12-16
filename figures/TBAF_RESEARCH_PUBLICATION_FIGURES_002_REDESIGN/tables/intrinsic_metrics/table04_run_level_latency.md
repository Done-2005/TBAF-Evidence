# Table 4. Per-run latency means and standard deviations

**Audit items addressed:** M06  
**Metric:** Mean and sample SD of 38 document operations per run, milliseconds.  
**Sources:** performance_raw.csv (d0b8d7db4af7)  
**Sealed run:** `tbaf-20261213T050535Z-607ee1de`  
**Method:** `scripts/tables.py` from `data/figure_data.json`; 0 new measurements.

Each row summarises 38 document operations in one measured run. Sample SD uses n-1.

Documents are identical across runs, so variation between rows is process noise, not new data.

| Arm | arm_id | Op | run | n | mean ms | SD ms | min ms | max ms |
|---|---|---|---|---|---|---|---|---|
| RTF published 0.2.1 | rtf_published | encode | 0 | 38 | 0.094268 | 0.014137 | 0.0575 | 0.1228 |
| RTF published 0.2.1 | rtf_published | encode | 1 | 38 | 0.106876 | 0.015603 | 0.072 | 0.1435 |
| RTF published 0.2.1 | rtf_published | encode | 2 | 38 | 0.104526 | 0.040193 | 0.0618 | 0.2702 |
| RTF published 0.2.1 | rtf_published | encode | 3 | 38 | 0.11965 | 0.017634 | 0.0764 | 0.1563 |
| RTF published 0.2.1 | rtf_published | encode | 4 | 38 | 0.178647 | 0.065356 | 0.107 | 0.5436 |
| RTF published 0.2.1 | rtf_published | encode | 5 | 38 | 0.205208 | 0.060416 | 0.1177 | 0.3427 |
| RTF published 0.2.1 | rtf_published | encode | 6 | 38 | 0.115353 | 0.038896 | 0.0707 | 0.2533 |
| RTF published 0.2.1 | rtf_published | decode | 0 | 38 | 0.014679 | 0.002718 | 0.0065 | 0.0216 |
| RTF published 0.2.1 | rtf_published | decode | 1 | 38 | 0.01685 | 0.003506 | 0.0077 | 0.0261 |
| RTF published 0.2.1 | rtf_published | decode | 2 | 38 | 0.016984 | 0.008996 | 0.0068 | 0.0592 |
| RTF published 0.2.1 | rtf_published | decode | 3 | 38 | 0.019147 | 0.003972 | 0.0085 | 0.032 |
| RTF published 0.2.1 | rtf_published | decode | 4 | 38 | 0.026739 | 0.005358 | 0.0117 | 0.0454 |
| RTF published 0.2.1 | rtf_published | decode | 5 | 38 | 0.030266 | 0.007419 | 0.0124 | 0.0445 |
| RTF published 0.2.1 | rtf_published | decode | 6 | 38 | 0.017839 | 0.009377 | 0.0076 | 0.0699 |
| RTF published 0.2.1 | rtf_published | total | 0 | 38 | 0.108947 | 0.01662 | 0.064 | 0.1444 |
| RTF published 0.2.1 | rtf_published | total | 1 | 38 | 0.123726 | 0.018087 | 0.0797 | 0.1663 |
| RTF published 0.2.1 | rtf_published | total | 2 | 38 | 0.121511 | 0.045468 | 0.0702 | 0.3035 |
| RTF published 0.2.1 | rtf_published | total | 3 | 38 | 0.138797 | 0.021353 | 0.0849 | 0.185 |
| RTF published 0.2.1 | rtf_published | total | 4 | 38 | 0.205387 | 0.069723 | 0.1192 | 0.589 |
| RTF published 0.2.1 | rtf_published | total | 5 | 38 | 0.235474 | 0.067295 | 0.1333 | 0.3814 |
| RTF published 0.2.1 | rtf_published | total | 6 | 38 | 0.133192 | 0.045122 | 0.0783 | 0.2996 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | encode | 0 | 38 | 0.102387 | 0.022942 | 0.0637 | 0.1903 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | encode | 1 | 38 | 0.097071 | 0.012151 | 0.0637 | 0.1188 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | encode | 2 | 38 | 0.096555 | 0.011033 | 0.0639 | 0.1179 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | encode | 3 | 38 | 0.097513 | 0.011889 | 0.0645 | 0.1251 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | encode | 4 | 38 | 0.12615 | 0.076184 | 0.0657 | 0.4973 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | encode | 5 | 38 | 0.10005 | 0.013643 | 0.0644 | 0.1256 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | encode | 6 | 38 | 0.096692 | 0.011842 | 0.0644 | 0.1176 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | decode | 0 | 38 | 0.020513 | 0.004418 | 0.0092 | 0.0371 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | decode | 1 | 38 | 0.019729 | 0.003337 | 0.009 | 0.025 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | decode | 2 | 38 | 0.019716 | 0.003256 | 0.0091 | 0.0248 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | decode | 3 | 38 | 0.020042 | 0.003714 | 0.0089 | 0.0286 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | decode | 4 | 38 | 0.025395 | 0.015915 | 0.009 | 0.1032 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | decode | 5 | 38 | 0.020253 | 0.003674 | 0.009 | 0.027 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | decode | 6 | 38 | 0.0197 | 0.00324 | 0.0092 | 0.0246 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | total | 0 | 38 | 0.1229 | 0.026493 | 0.0757 | 0.2174 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | total | 1 | 38 | 0.1168 | 0.015369 | 0.0731 | 0.1438 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | total | 2 | 38 | 0.116271 | 0.014155 | 0.076 | 0.1427 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | total | 3 | 38 | 0.117555 | 0.015218 | 0.0734 | 0.1509 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | total | 4 | 38 | 0.151545 | 0.090272 | 0.0747 | 0.5659 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | total | 5 | 38 | 0.120303 | 0.017053 | 0.0759 | 0.1482 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | total | 6 | 38 | 0.116392 | 0.014962 | 0.0737 | 0.14 |
| AWW atom candidate | aww_candidate | encode | 0 | 38 | 0.007958 | 6.320e-04 | 0.0045 | 0.0089 |
| AWW atom candidate | aww_candidate | encode | 1 | 38 | 0.007421 | 6.900e-04 | 0.004 | 0.0095 |
| AWW atom candidate | aww_candidate | encode | 2 | 38 | 0.007137 | 5.340e-04 | 0.0041 | 0.0076 |
| AWW atom candidate | aww_candidate | encode | 3 | 38 | 0.007113 | 5.830e-04 | 0.0038 | 0.0077 |
| AWW atom candidate | aww_candidate | encode | 4 | 38 | 0.007084 | 6.000e-04 | 0.004 | 0.0087 |
| AWW atom candidate | aww_candidate | encode | 5 | 38 | 0.00705 | 5.470e-04 | 0.004 | 0.0077 |
| AWW atom candidate | aww_candidate | encode | 6 | 38 | 0.013211 | 0.028261 | 0.0051 | 0.1825 |
| AWW atom candidate | aww_candidate | decode | 0 | 38 | 0.005789 | 5.030e-04 | 0.0033 | 0.0067 |
| AWW atom candidate | aww_candidate | decode | 1 | 38 | 0.005442 | 4.130e-04 | 0.0031 | 0.0059 |
| AWW atom candidate | aww_candidate | decode | 2 | 38 | 0.005337 | 3.920e-04 | 0.0031 | 0.0057 |
| AWW atom candidate | aww_candidate | decode | 3 | 38 | 0.005497 | 0.001013 | 0.0031 | 0.0111 |
| AWW atom candidate | aww_candidate | decode | 4 | 38 | 0.005295 | 3.920e-04 | 0.003 | 0.0055 |
| AWW atom candidate | aww_candidate | decode | 5 | 38 | 0.005318 | 3.870e-04 | 0.0031 | 0.0056 |
| AWW atom candidate | aww_candidate | decode | 6 | 38 | 0.006503 | 0.004511 | 0.0034 | 0.0334 |
| AWW atom candidate | aww_candidate | total | 0 | 38 | 0.013747 | 0.001096 | 0.0078 | 0.0152 |
| AWW atom candidate | aww_candidate | total | 1 | 38 | 0.012863 | 0.001042 | 0.0071 | 0.0148 |
| AWW atom candidate | aww_candidate | total | 2 | 38 | 0.012474 | 9.100e-04 | 0.0072 | 0.0131 |
| AWW atom candidate | aww_candidate | total | 3 | 38 | 0.012611 | 0.001314 | 0.0069 | 0.018 |
| AWW atom candidate | aww_candidate | total | 4 | 38 | 0.012379 | 9.530e-04 | 0.007 | 0.014 |
| AWW atom candidate | aww_candidate | total | 5 | 38 | 0.012368 | 9.080e-04 | 0.0071 | 0.0131 |
| AWW atom candidate | aww_candidate | total | 6 | 38 | 0.019713 | 0.032759 | 0.0085 | 0.2159 |
| BPE reference | bpe_reference | encode | 0 | 38 | 20.034713 | 6.871668 | 7.7743 | 42.616 |
| BPE reference | bpe_reference | encode | 1 | 38 | 19.138013 | 5.454314 | 7.8114 | 34.2312 |
| BPE reference | bpe_reference | encode | 2 | 38 | 18.4427 | 4.28628 | 7.9397 | 35.4371 |
| BPE reference | bpe_reference | encode | 3 | 38 | 21.995642 | 6.884829 | 10.1271 | 36.4074 |
| BPE reference | bpe_reference | encode | 4 | 38 | 16.537008 | 2.490128 | 8.1722 | 24.3576 |
| BPE reference | bpe_reference | encode | 5 | 38 | 17.742582 | 4.663382 | 7.3786 | 33.5645 |
| BPE reference | bpe_reference | encode | 6 | 38 | 19.448321 | 6.329011 | 8.3033 | 36.37 |
| BPE reference | bpe_reference | decode | 0 | 38 | 0.043439 | 0.013543 | 0.0207 | 0.0895 |
| BPE reference | bpe_reference | decode | 1 | 38 | 0.040108 | 0.009751 | 0.0203 | 0.0647 |
| BPE reference | bpe_reference | decode | 2 | 38 | 0.039603 | 0.010268 | 0.0249 | 0.0848 |
| BPE reference | bpe_reference | decode | 3 | 38 | 0.048163 | 0.020814 | 0.0275 | 0.1146 |
| BPE reference | bpe_reference | decode | 4 | 38 | 0.037105 | 0.008928 | 0.0238 | 0.0702 |
| BPE reference | bpe_reference | decode | 5 | 38 | 0.039192 | 0.01403 | 0.0139 | 0.1016 |
| BPE reference | bpe_reference | decode | 6 | 38 | 0.042947 | 0.014016 | 0.0248 | 0.0847 |
| BPE reference | bpe_reference | total | 0 | 38 | 20.078153 | 6.878166 | 7.795 | 42.6802 |
| BPE reference | bpe_reference | total | 1 | 38 | 19.178121 | 5.461244 | 7.8317 | 34.2745 |
| BPE reference | bpe_reference | total | 2 | 38 | 18.482303 | 4.290302 | 7.9646 | 35.4944 |
| BPE reference | bpe_reference | total | 3 | 38 | 22.043805 | 6.897762 | 10.1588 | 36.5096 |
| BPE reference | bpe_reference | total | 4 | 38 | 16.574113 | 2.493392 | 8.196 | 24.3958 |
| BPE reference | bpe_reference | total | 5 | 38 | 17.781774 | 4.669384 | 7.3925 | 33.615 |
| BPE reference | bpe_reference | total | 6 | 38 | 19.491268 | 6.338257 | 8.3281 | 36.4547 |
| Character reference | char_reference | encode | 0 | 38 | 0.026129 | 0.003154 | 0.0138 | 0.034 |
| Character reference | char_reference | encode | 1 | 38 | 0.035429 | 0.027162 | 0.0152 | 0.1083 |
| Character reference | char_reference | encode | 2 | 38 | 0.027213 | 0.027797 | 0.0141 | 0.1929 |
| Character reference | char_reference | encode | 3 | 38 | 0.024282 | 0.003117 | 0.0129 | 0.0349 |
| Character reference | char_reference | encode | 4 | 38 | 0.021811 | 0.002036 | 0.0125 | 0.0263 |
| Character reference | char_reference | encode | 5 | 38 | 0.023016 | 0.00626 | 0.0197 | 0.0595 |
| Character reference | char_reference | encode | 6 | 38 | 0.021726 | 0.002065 | 0.0126 | 0.0265 |
| Character reference | char_reference | decode | 0 | 38 | 0.051268 | 0.006521 | 0.0263 | 0.0689 |
| Character reference | char_reference | decode | 1 | 38 | 0.064258 | 0.047241 | 0.0258 | 0.2734 |
| Character reference | char_reference | decode | 2 | 38 | 0.044413 | 0.005318 | 0.027 | 0.0551 |
| Character reference | char_reference | decode | 3 | 38 | 0.046621 | 0.005277 | 0.0247 | 0.0606 |
| Character reference | char_reference | decode | 4 | 38 | 0.042808 | 0.0042 | 0.0241 | 0.0525 |
| Character reference | char_reference | decode | 5 | 38 | 0.043111 | 0.004864 | 0.0248 | 0.056 |
| Character reference | char_reference | decode | 6 | 38 | 0.042671 | 0.004315 | 0.024 | 0.0526 |
| Character reference | char_reference | total | 0 | 38 | 0.077397 | 0.009609 | 0.0401 | 0.1029 |
| Character reference | char_reference | total | 1 | 38 | 0.099687 | 0.067682 | 0.041 | 0.3798 |
| Character reference | char_reference | total | 2 | 38 | 0.071626 | 0.029956 | 0.0411 | 0.2458 |
| Character reference | char_reference | total | 3 | 38 | 0.070903 | 0.008022 | 0.0376 | 0.0909 |
| Character reference | char_reference | total | 4 | 38 | 0.064618 | 0.006196 | 0.0366 | 0.0788 |
| Character reference | char_reference | total | 5 | 38 | 0.066126 | 0.005921 | 0.0582 | 0.0843 |
| Character reference | char_reference | total | 6 | 38 | 0.064397 | 0.006323 | 0.0366 | 0.0791 |

**Transformations:** Arithmetic mean and sample SD (n-1) over the 38 document windows of each run.

**Limitations:** Documents are identical across runs; the run factor is process noise.
