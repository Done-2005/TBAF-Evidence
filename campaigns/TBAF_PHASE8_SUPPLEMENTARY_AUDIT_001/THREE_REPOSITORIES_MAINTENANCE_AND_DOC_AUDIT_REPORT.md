# Three-Repository Documentation, Code & Publication Maintenance Audit Report

**Verdict:** **`THREE_REPOSITORIES_DOCUMENTATION_AND_CODE_UPDATE_COMPLETE`**  
**Scope:** Full inspection, outdated documentation remediation, clean-environment installation/API/test verification, navigation & quickstart authoring, supplementary Phase 8 evidence + chart publication, GitHub-compatible `.pt` checkpoint archival, and remote HTTPS SHA-256 verification across all three `Done-2005` repositories.

---

## 1. Repository Audit Findings & Remediations

| Repository | Prior Gaps Identified | Updates Applied (Additive / Non-Destructive) | Verified New Commit (`main`) |
|---|---|---|---|
| **`Done-2005/RTF-NRTF-Tokenizer`** | Root `README.md` only documented `RTF 0.2.1` and `NRTF 0.1.0*` (omitting `0.3.0`, `0.4.0`, `NRTF 0.2.0*`, `0.3.0*`, install instructions, byte fallback, and tests); no `INSTALL_AND_QUICKSTART.md`, `REPOSITORY_NAVIGATION.md`, or subproject `README.md`s inside `rtf_engineering/` / `experimental/v0_2_0..v0_3_0` | Updated root `README.md`; added `REPOSITORY_NAVIGATION.md`, tested `INSTALL_AND_QUICKSTART.md`, and subproject `README.md` files for `rtf_v0_3_0`, `rtf_v0_4_0`, `nrtf-aww-cleanroom-v0_2_0`, and `nrtf-aww-cleanroom-v0_3_0` while leaving `0.2.1`, `0.1.0*`, and source manifests untouched | `6499887d8a55b4be43c4fd0668d3039d4adfe7cc` |
| **`Done-2005/TBAF-Benchmarking`** | Root `README.md` stopped at `tbaf/` and `publication_figures_redesign/`, omitting `phase6_remediation_benchmark/`, `phase7_tokenizer_validation/`, `phase8_final_benchmark/`, and the 12 comparative version-evolution charts | Updated root `README.md`; added `REPOSITORY_NAVIGATION.md` and `phase8_comparative_charts/` (`CompFig01`–`CompFig12` PNG/SVG/CSV, redacted `scripts/generate_phase8_comparative_audit.py`, `PHASE8_CHART_CATALOG.md`, `MANIFEST.sha256`) | `8a03b3e18b8bd1181ea71f53182ea69ef850895a` |
| **`Done-2005/TBAF-Evidence`** | Root `README.md` stopped at Phase 4 (`F-001..F-005`), omitting `phase5/` (+ incomplete Phase 5B boundary), Phase 6 Remediation, Phase 7, Phase 8, comparative audit, and trained `.pt` checkpoints (`PHASE8_PUBLICATION_VERIFICATION.md` & finished `PHASE8_FINAL_DECISION.md` were missing remotely) | Updated root `README.md`; added `REPOSITORY_NAVIGATION.md`, `campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/` (`24` comparative/traceability/OpenCode review/closure files + `Source_Data`), and `models/` (`12` Phase 7 + `6` Phase 8 `.pt` checkpoints + `MODELS_INVENTORY_AND_LIMITATIONS.md` + `MODELS_MANIFEST.sha256`) | `c4602b4103d23f01fa1a3d5080703562813ffe0c` *(base docs/audit `37ad72038f`)* |

---

## 2. Clean-Environment Installation, API Quickstart & Test Verification

All packaging and API statements in `INSTALL_AND_QUICKSTART.md` were executed directly in a fresh Python 3.12 virtual environment (`test_venv_std`):

1. **Standard PEP 517 `pip install --no-deps` Results (Exit Code `0` for all 5 packages):**
   - `relational-token-framework` (`0.2.1`) — PASS (`rc=0`)
   - `relational-token-framework-v3` (`0.3.0`) — PASS (`rc=0`)
   - `relational-token-framework-v4` (`0.4.0`) — PASS (`rc=0`)
   - `nrtf-aww-cleanroom-v2` (`0.2.0`) — PASS (`rc=0`)
   - `nrtf-aww-cleanroom-v3` (`0.3.0`) — PASS (`rc=0`)
   - *(Installation caveat discovered and documented: passing `--no-build-isolation` inside a fresh Python 3.12 `venv` without `setuptools` raises `BackendUnavailable: Cannot import 'setuptools.build_meta'`; standard `pip install --no-deps <path>` or `pip install setuptools` first succeeds cleanly.)*
2. **Verified Live API Quickstarts (`quickstart_smoke.py`, `rc=0`):**
   - `rtf 0.2.1` imported cleanly; `rtf_v3` `0.3.0` (`62` tokens, save/load round-trip); `rtf_v4` `0.4.0` (`62` tokens, `decode_bytes(ids, strict=True)` with `\x00` + Unicode, save/load, `validate()` PASS); `nrtf_v2` `0.2.0` (`33` tokens); `nrtf_v3` `0.3.0` (`31` tokens, `decode_bytes()`, save/load, `validate()` PASS, `CANONICAL_STATUS == "NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0"`).
   - *(API constraints discovered via live execution and documented accurately: both `validate()` methods return a `list` of invariant dicts, not a `dict`; NRTF `AwwTokenizerConfigV2`/`V3` enforce `max_vocab_size >= 259`.)*
3. **Pytest Suite Verification:**
   - `rtf_v0_3_0/tests`: **`5 passed in 0.22s`** (`rc=0`)
   - `rtf_v0_4_0/tests`: **`5 passed in 0.17s`** (`rc=0`)
   - `nrtf-aww-cleanroom-v0_2_0/tests`: **`5 passed in 0.21s`** (`rc=0`)
   - `nrtf-aww-cleanroom-v0_3_0/tests`: **`4 passed in 0.15s`** (`rc=0`)
   - `TBAF-Benchmarking/tbaf/tests` *(Phase 4 legacy harness)*: **`93 passed, 18 failed, 2 skipped, 24 errors in 16.15s`** (`rc=1`) — failures/errors trace transparently to excluded external `RTF_NRTF_OPTIMIZER_POC` wheels (`wheel not found`) and locked binary/config `HashMismatchError` fixtures when run standalone outside the original local workspace. Documented openly in `TBAF-Benchmarking/README.md`.

---

## 3. Trained Model Checkpoints Publication & Size-Limit Handling

- **Uploaded (`TBAF-Evidence/models/`):**
  - `models/phase8_cpython_stdlib/`: **`6 / 6`** checkpoints (`347.85 MiB`, max `87.57 MiB`).
  - `models/phase7_lm_checkpoints/`: **`12 / 12`** checkpoints (`488.48 MiB`, max `70.25 MiB`; preserves Phase 7 `DEF-P7-01` caveat).
- **Excluded Intentionally (`Phase 6 Remediation`):** `6` of the `24` `.pt` files (`3` × `135.05 MiB` `R_E1_cpython_stdlib__RTF_FACTORED_V2` + `3` × `104.40 MiB` `R_E2_gsm8k_main__NRTF_CLEANROOM`) exceed GitHub's hard `100.0 MiB` single-file non-LFS limit; documented cleanly in `models/MODELS_INVENTORY_AND_LIMITATIONS.md` so no silent partial campaign loss occurs.

---

## 4. Verification Summary

- **No Tokenizer Code Modified:** Zero changes to canonical `RTF 0.2.1`, `NRTF 0.1.0*`, or Phase 7/8 `src/` implementations (`0` existing manifest mismatches).
- **Path & Secret Safety:** `0` unredacted `Done m s`, `C:\Users`, or `RTF-V5` strings in any committed text/script file; `.pt` checkpoints verified to contain only `['model_state', 'arm', 'dataset', 'seed']`.
- **Remote HTTPS SHA-256 Verification:** **`98 / 98`** supplementary files across all three repositories matched byte-for-byte over `raw.githubusercontent.com` (`0` mismatches), with empty git diffs across all protected historical directories and **`33,775 / 33,775`** unaltered local protected files.
