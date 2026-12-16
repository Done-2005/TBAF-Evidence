# Table 8. Input-length scaling of encode and decode latency

**Audit items addressed:** M08  
**Metric:** Median latency and min-max range per input length, plus fitted log-log slope.  
**Sources:** performance_raw.json (d91d7f65234d)  
**Sealed run:** `tbaf-20261213T050535Z-607ee1de`  
**Method:** `scripts/tables.py` from `data/figure_data.json`; 0 new measurements.

6 fixed input lengths x 15 repeats per arm. Repeats reuse one input per length, so min-max ranges describe timing noise only.

Slopes are least-squares fits of log2(median ns) on log2(input words); the decode slope is computed here from the sealed decode medians, the encode slope is sealed. With six points this is a descriptive summary, not an inferred scaling law.

| Arm | arm_id | Words | Bytes | Tokens | n | Encode median ms | Encode min ms | Encode max ms | Decode median ms | Decode min ms | Decode max ms | Encode normalised | Encode slope | Decode slope |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| RTF published 0.2.1 | rtf_published | 8 | 38 | 20 | 15 | 0.022 | 0.0211 | 0.0283 | 0.0037 | 0.0035 | 0.0058 | 1 | 1.0609 | 1.0323 |
| RTF published 0.2.1 | rtf_published | 16 | 92 | 38 | 15 | 0.0413 | 0.0406 | 0.0435 | 0.0063 | 0.0061 | 0.0103 | 1.877273 | 1.0609 | 1.0323 |
| RTF published 0.2.1 | rtf_published | 32 | 173 | 78 | 15 | 0.0848 | 0.0819 | 0.0897 | 0.0132 | 0.0125 | 0.0149 | 3.854545 | 1.0609 | 1.0323 |
| RTF published 0.2.1 | rtf_published | 64 | 333 | 154 | 15 | 0.2137 | 0.1919 | 0.2469 | 0.0333 | 0.0287 | 0.0361 | 9.713636 | 1.0609 | 1.0323 |
| RTF published 0.2.1 | rtf_published | 128 | 688 | 306 | 15 | 0.4248 | 0.3511 | 0.5332 | 0.0637 | 0.052 | 0.0784 | 19.309091 | 1.0609 | 1.0323 |
| RTF published 0.2.1 | rtf_published | 256 | 1493 | 660 | 15 | 0.777 | 0.6078 | 0.9717 | 0.1149 | 0.0911 | 0.1679 | 35.318182 | 1.0609 | 1.0323 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | 8 | 38 | 20 | 15 | 0.0275 | 0.0262 | 0.0325 | 0.0057 | 0.0055 | 0.0062 | 1 | 0.9905 | 1.0076 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | 16 | 92 | 38 | 15 | 0.0523 | 0.0516 | 0.0568 | 0.0099 | 0.0097 | 0.0109 | 1.901818 | 0.9905 | 1.0076 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | 32 | 173 | 78 | 15 | 0.0967 | 0.0954 | 0.1177 | 0.0198 | 0.0194 | 0.0234 | 3.516364 | 0.9905 | 1.0076 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | 64 | 333 | 154 | 15 | 0.2202 | 0.1915 | 0.2385 | 0.0458 | 0.0399 | 0.0556 | 8.007273 | 0.9905 | 1.0076 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | 128 | 688 | 306 | 15 | 0.3529 | 0.3468 | 0.4211 | 0.072 | 0.0705 | 0.086 | 12.832727 | 0.9905 | 1.0076 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | 256 | 1493 | 660 | 15 | 0.9067 | 0.7322 | 1.6444 | 0.1946 | 0.1515 | 0.3085 | 32.970909 | 0.9905 | 1.0076 |
| AWW atom candidate | aww_candidate | 8 | 38 | 9 | 15 | 0.002 | 0.0018 | 0.0035 | 0.0018 | 0.0016 | 0.0022 | 1 | 0.9119 | 0.8837 |
| AWW atom candidate | aww_candidate | 16 | 92 | 17 | 15 | 0.0034 | 0.0032 | 0.0054 | 0.0028 | 0.0027 | 0.0032 | 1.7 | 0.9119 | 0.8837 |
| AWW atom candidate | aww_candidate | 32 | 173 | 33 | 15 | 0.0059 | 0.0057 | 0.0063 | 0.0049 | 0.0048 | 0.0052 | 2.95 | 0.9119 | 0.8837 |
| AWW atom candidate | aww_candidate | 64 | 333 | 65 | 15 | 0.0114 | 0.0112 | 0.0119 | 0.0094 | 0.0091 | 0.0098 | 5.7 | 0.9119 | 0.8837 |
| AWW atom candidate | aww_candidate | 128 | 688 | 129 | 15 | 0.0229 | 0.0225 | 0.0241 | 0.0183 | 0.0181 | 0.0288 | 11.45 | 0.9119 | 0.8837 |
| AWW atom candidate | aww_candidate | 256 | 1493 | 257 | 15 | 0.0466 | 0.0459 | 0.0527 | 0.0373 | 0.0363 | 0.0435 | 23.3 | 0.9119 | 0.8837 |
| BPE reference | bpe_reference | 8 | 38 | 13 | 15 | 3.1499 | 3.0397 | 4.1189 | 0.0061 | 0.005 | 0.0201 | 1 | 1.1177 | 0.9181 |
| BPE reference | bpe_reference | 16 | 92 | 33 | 15 | 8.6911 | 8.207 | 9.6836 | 0.0207 | 0.0108 | 0.0276 | 2.759167 | 1.1177 | 0.9181 |
| BPE reference | bpe_reference | 32 | 173 | 61 | 15 | 17.1873 | 16.2009 | 24.7101 | 0.0366 | 0.0237 | 0.0581 | 5.456459 | 1.1177 | 0.9181 |
| BPE reference | bpe_reference | 64 | 333 | 107 | 15 | 32.7377 | 31.2161 | 49.9867 | 0.0566 | 0.0542 | 0.0808 | 10.393251 | 1.1177 | 0.9181 |
| BPE reference | bpe_reference | 128 | 688 | 216 | 15 | 72.1985 | 68.4897 | 101.2899 | 0.1073 | 0.0884 | 0.1546 | 22.920886 | 1.1177 | 0.9181 |
| BPE reference | bpe_reference | 256 | 1493 | 438 | 15 | 176.1124 | 161.4625 | 214.1987 | 0.1792 | 0.1536 | 0.2138 | 55.910473 | 1.1177 | 0.9181 |
| Character reference | char_reference | 8 | 38 | 39 | 15 | 0.0047 | 0.0046 | 0.0051 | 0.0098 | 0.0097 | 0.0102 | 1 | 0.9794 | 0.9964 |
| Character reference | char_reference | 16 | 92 | 93 | 15 | 0.0114 | 0.0112 | 0.0116 | 0.0227 | 0.0224 | 0.023 | 2.425532 | 0.9794 | 0.9964 |
| Character reference | char_reference | 32 | 173 | 174 | 15 | 0.0339 | 0.0217 | 0.1185 | 0.0592 | 0.045 | 0.1431 | 7.212766 | 0.9794 | 0.9964 |
| Character reference | char_reference | 64 | 333 | 334 | 15 | 0.0419 | 0.0401 | 0.06 | 0.084 | 0.0815 | 0.2008 | 8.914894 | 0.9794 | 0.9964 |
| Character reference | char_reference | 128 | 688 | 689 | 15 | 0.0778 | 0.0773 | 0.0858 | 0.1629 | 0.161 | 0.1782 | 16.553191 | 0.9794 | 0.9964 |
| Character reference | char_reference | 256 | 1493 | 1494 | 15 | 0.1648 | 0.163 | 0.1781 | 0.3523 | 0.3426 | 0.5026 | 35.06383 | 0.9794 | 0.9964 |

**Transformations:** Median is the sealed p50 of 15 repeats; range is sealed min/max. Slope is a least-squares fit of log2(median ns) on log2(input words).

**Limitations:** Fixed input per length; repeats measure timing noise only.
