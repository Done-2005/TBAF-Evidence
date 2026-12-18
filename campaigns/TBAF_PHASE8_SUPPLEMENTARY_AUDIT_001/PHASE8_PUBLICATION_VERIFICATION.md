# Phase 8 GitHub Publication & HTTPS Download Verification Report

**Verification Status:** **COMPLETE (`97/97` manifest files + `7/7` manifest files verified over HTTPS via SHA-256; zero historical regressions)**  
**Git Safety Protocol Verified:** No force-push, no history rewrite, zero deletions/modifications to historical releases (`git diff` across `rtf_published` & `experimental/nrtf-aww-cleanroom-prototype` is empty), zero `.pt` checkpoints, zero raw datasets, and zero unredacted local paths.

---

## 1. Published Repositories, Destinations, & Commit IDs

| Repository | URL | Commit ID (`main`) | Subdirectories Published | Manifest Entries Verified (HTTPS) |
|---|---|---|---|---:|
| **`Done-2005/RTF-NRTF-Tokenizer`** | https://github.com/Done-2005/RTF-NRTF-Tokenizer | `0b02aa6767c852efc75487b318878a23291e4ca5` | `rtf_engineering/rtf_v0_3_0/`, `rtf_engineering/rtf_v0_4_0/`, `experimental/nrtf-aww-cleanroom-v0_2_0/`, `experimental/nrtf-aww-cleanroom-v0_3_0/`, `PHASE7_PHASE8_VERSION_GOVERNANCE.md` | `8 + 4 + 4 = 16 / 16` |
| **`Done-2005/TBAF-Evidence`** | https://github.com/Done-2005/TBAF-Evidence | `2664abccbc9fa70963e5344e084c3572b10e9306` | `campaigns/TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/`, `campaigns/TBAF_PHASE8_FINAL_CLOSURE_001/` | `14 + 40 = 54 / 54` |
| **`Done-2005/TBAF-Benchmarking`** | https://github.com/Done-2005/TBAF-Benchmarking | `50b29311c63708e7735c9a0ba8841224ce0744d3` | `phase7_tokenizer_validation/`, `phase8_final_benchmark/` | `6 + 21 = 27 / 27` |

*(Plus prior Phase 6 Scientific Remediation verified in `Done-2005/TBAF-Evidence@866cc15318dfd8767ae4726d364295d940d70829` [`85/85`] and `Done-2005/TBAF-Benchmarking@482cc1f2ad331856c94fa6e48a2b2e5266b952b0` [`31/31`].)*

---

## 2. Manifest Digests Verified Over HTTPS (`raw.githubusercontent.com`)

1. `RTF-NRTF-Tokenizer/rtf_engineering/MANIFEST.sha256` (`8580966bbedcf7d9...`) — **`8/8`** PASS
2. `RTF-NRTF-Tokenizer/experimental/nrtf-aww-cleanroom-v0_2_0/MANIFEST.sha256` (`8d02aefc27cfed94...`) — **`4/4`** PASS
3. `RTF-NRTF-Tokenizer/experimental/nrtf-aww-cleanroom-v0_3_0/MANIFEST.sha256` (`160c343e8df79fa0...`) — **`4/4`** PASS
4. `TBAF-Evidence/campaigns/TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001/MANIFEST.sha256` (`3bdf2fa4c88be069...`) — **`14/14`** PASS
5. `TBAF-Evidence/campaigns/TBAF_PHASE8_FINAL_CLOSURE_001/PHASE8_PUBLICATION_MANIFEST.sha256` (`6a934c27ff9e9b8a...`) — **`40/40`** PASS
6. `TBAF-Benchmarking/phase7_tokenizer_validation/MANIFEST.sha256` (`c60f44017151aaf7...`) — **`6/6`** PASS
7. `TBAF-Benchmarking/phase8_final_benchmark/MANIFEST.sha256` (`7ad760dbc7f6751a...`) — **`21/21`** PASS

**Total Phase 7/8 Files Downloaded via HTTPS & Verified Byte-for-Byte:** **`97 / 97`** (`0` mismatches; `HISTORICAL_PROTECTED_REPOS_DIFF=EMPTY`).

---

## 3. Rights, Privacy & Provenance Exclusions

- **Model Checkpoints (`.pt`) & Datasets:** Excluded from GitHub repositories per archival policy; all checkpoint SHA-256 digests are preserved inside machine-readable JSON run logs.
- **Local Absolute Path Redaction:** All local paths were redacted to `<workspace>` / `<user_home>` prior to commit (`0` residual matches scanned across all staged files), and publication manifests were regenerated over the exact LF-normalized committed blobs.
- **Phase 7 Mislabeled LM Provenance (`DEF-P7-01`):** Preserved unaltered locally, **excluded** raw `phase7_lm_runs.json` / `PHASE7_SHARED_VALIDATION_RESULTS.json` from public Phase 7 upload and documented cleanly in `PUBLICATION_EXCLUSION_AND_PROVENANCE_NOTE.md`.
- **NRTF Non-Canonical Governance:** Both `v0.2.0` and `v0.3.0` clean-room packages live strictly inside `experimental/` and explicitly carry `NON_CANONICAL_INTERNAL_PROTOTYPE_*`.
