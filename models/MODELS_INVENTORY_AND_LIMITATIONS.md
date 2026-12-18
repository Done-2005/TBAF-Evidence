# Trained Model Checkpoints Inventory & GitHub Size Limitations

This directory archives trained PyTorch (`checkpoint_best.pt`) weights authorized for public publication that fit within GitHub's `100.0 MiB` non-LFS single-file limit.

## Summary
- **Phase 8 (`phase8_cpython_stdlib/`):** `6` checkpoints (`347.85 MiB` total, max `87.57 MiB`) — **ALL UPLOADED**.
- **Phase 7 (`phase7_lm_checkpoints/`):** `12` checkpoints (`488.48 MiB` total, max `70.25 MiB`) — **ALL UPLOADED**. *(Note: the 6 `P7_*__NRTF_0_2_0_EXACT_*` checkpoints originate from the non-canonical prototype and retain Phase 7 `DEF-P7-01` metadata provenance caveats; see `campaigns/TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/PUBLICATION_EXCLUSION_AND_PROVENANCE_NOTE.md`.)*
- **Phase 6 Remediation (`24` checkpoints, `1,235.80 MiB` total):** **EXCLUDED FROM STANDARD GIT PUSH** because **`6` of `24` checkpoints exceed GitHub's hard `100.0 MiB` single-file limit** (`135.05 MiB` `RTF_FACTORED_V2` on CPython Stdlib and `104.40 MiB` `NRTF_CLEANROOM` on GSM8K). Full training logs, losses, and hashes remain preserved inside `campaigns/TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001/`.

## Phase 8 Checkpoints (`models/phase8_cpython_stdlib/`)
| Run Directory | Size (MiB) | SHA-256 |
|---|---:|---|
| `P8_cpython_stdlib__NRTF_0_3_0_EXACT__s20261221` | `28.38` | `520d210d612003dd593b1712a41834e0f5b25d9b70e39905870f3915b7429443` |
| `P8_cpython_stdlib__NRTF_0_3_0_EXACT__s20261222` | `28.38` | `fd5774cc6ff99e12449d3921a5438bfea5ed92c2a8871cefe55733c06e39438c` |
| `P8_cpython_stdlib__NRTF_0_3_0_EXACT__s20261223` | `28.38` | `dd50643e3b54771cfce4cdf1497fcc2d505cd5cf3a80bb3f2a3b481acb5bb761` |
| `P8_cpython_stdlib__RTF_0_4_0_EXACT__s20261221` | `87.57` | `fbfd762c0a6365bf266fe32ab49ec4562a64c4ba2b8f80c5eb41c8e434157249` |
| `P8_cpython_stdlib__RTF_0_4_0_EXACT__s20261222` | `87.57` | `59084f5d684415d04284f0efe1a6e6a2ee1c5eac5e6a35182fec57dd7f6d0c61` |
| `P8_cpython_stdlib__RTF_0_4_0_EXACT__s20261223` | `87.57` | `b4290e7d9f4224be38fe98c121bb63432df3343e2a798f41b51ee04adf771000` |

## Phase 7 Checkpoints (`models/phase7_lm_checkpoints/`)
| Run Directory | Size (MiB) | SHA-256 |
|---|---:|---|
| `P7_cpython_stdlib__NRTF_0_2_0_EXACT__s20261221` | `28.38` | `6a670df20e27fff7a2892a013e593843d4e91624fd8da1220a30389cd4c0f01a` |
| `P7_cpython_stdlib__NRTF_0_2_0_EXACT__s20261222` | `28.38` | `432f9800aea5f3ffbe97a60174845cfe9f4585cb5ab2c8aa1e1ba9498a561541` |
| `P7_cpython_stdlib__NRTF_0_2_0_EXACT__s20261223` | `28.38` | `d14c88a5aad76759851cd24211510a749d6b36585164661dcbd72d57880b7d94` |
| `P7_cpython_stdlib__RTF_0_3_0_EXACT__s20261221` | `70.25` | `5b22c3b5e61db4a0bb9e85d3f52b9b4055eace5d809b55e2338faaad608fe498` |
| `P7_cpython_stdlib__RTF_0_3_0_EXACT__s20261222` | `70.25` | `d27e5194bad9c28b5640bb29d32666137889de4e80cb75e9d42ea618d74e1790` |
| `P7_cpython_stdlib__RTF_0_3_0_EXACT__s20261223` | `70.25` | `c944d45b944e09e23d7fb58c25e8f78b9e97492097852028061f060f2149bfcb` |
| `P7_gsm8k_main__NRTF_0_2_0_EXACT__s20261221` | `28.38` | `eed809d0875752522e5458539bee6a1916d40f678627b6188937e84613a59dc6` |
| `P7_gsm8k_main__NRTF_0_2_0_EXACT__s20261222` | `28.38` | `d2b3e25173214e3f9c1b02a76c43248a614e65da905621089f902cde9b9f9c66` |
| `P7_gsm8k_main__NRTF_0_2_0_EXACT__s20261223` | `28.38` | `0582ffac4a4132fec5cb9eb859fad6a7003e2f21dd1562f43e676d3b2afc3b61` |
| `P7_gsm8k_main__RTF_0_3_0_EXACT__s20261221` | `35.81` | `5c28e0b6871bb3cf1ef7470b2707c343ba425ee0b3b663d59432bd4bd1fd3766` |
| `P7_gsm8k_main__RTF_0_3_0_EXACT__s20261222` | `35.81` | `18258991bedd7a0cc241a22fd93a2d4510d1da0cd01ef9d43338ebbc2e96f457` |
| `P7_gsm8k_main__RTF_0_3_0_EXACT__s20261223` | `35.81` | `a42a92c51d9a5ca909987a297db028ffc1987f5fea540c8cb3609bfc73909241` |

## Excluded Phase 6 Remediation Checkpoints (`>= 100 MiB` GitHub Limit)
| Run Directory | Size (MiB) | Local SHA-256 | Reason |
|---|---:|---|---|
| `R_E1_cpython_stdlib__RTF_FACTORED_V2__s20261221` | `135.05` | `b925cabc318064f58871c613be79fe453a10c61064f786e1135dfe9ae169eca3` | Exceeds GitHub 100 MiB non-LFS hard limit |
| `R_E1_cpython_stdlib__RTF_FACTORED_V2__s20261222` | `135.05` | `7f799465ac76a6c33441556c3d0546ea7d757fcafb558957e83d84e496cb03a1` | Exceeds GitHub 100 MiB non-LFS hard limit |
| `R_E1_cpython_stdlib__RTF_FACTORED_V2__s20261223` | `135.05` | `6bf5199a3886f58824d9ff9228de40f55c2b0e0ab3da9308b618350e3f16d0fb` | Exceeds GitHub 100 MiB non-LFS hard limit |
| `R_E2_gsm8k_main__NRTF_CLEANROOM__ep2__s20261221` | `104.40` | `4addab6fef4cb117bb56e99e1787196bb72855e914229bb4f9c449e9d0eb0a26` | Exceeds GitHub 100 MiB non-LFS hard limit |
| `R_E2_gsm8k_main__NRTF_CLEANROOM__ep2__s20261222` | `104.40` | `ee8faac4e8777b03c6f8fd132d6195e95251ceeb0170a1dee5ae6fe625247598` | Exceeds GitHub 100 MiB non-LFS hard limit |
| `R_E2_gsm8k_main__NRTF_CLEANROOM__ep2__s20261223` | `104.40` | `c2777f3b928b88851ecd2ff8155fd98a0c0f85d0b7f6619bf39e288447fcfa35` | Exceeds GitHub 100 MiB non-LFS hard limit |
