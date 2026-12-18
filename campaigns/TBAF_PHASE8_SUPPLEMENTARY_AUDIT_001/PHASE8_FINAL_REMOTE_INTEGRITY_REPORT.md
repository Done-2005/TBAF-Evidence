# Phase 8 Final Remote Integrity & Evidence Verification Report

**Audit Verdict:** **`PHASE8_EVIDENCE_COMPLETE_WITH_LIMITATIONS`**  
**Review Policy:** Read-only evidence verification + OpenCode independent audit (`PASS_WITH_BOUNDED_LIMITATIONS`) + full `raw.githubusercontent.com` HTTPS byte-for-byte SHA-256 verification. Historical protected packages, baselines, and prior phase evidence remain unmodified.

---

## 1. Published Commit Heads Verified Over HTTPS

| Repository | URL | Verified Commit SHA (`main`) | Scope Covered in Supplementary Verification |
|---|---|---|---|
| **`Done-2005/RTF-NRTF-Tokenizer`** | https://github.com/Done-2005/RTF-NRTF-Tokenizer | `6499887d8a55b4be43c4fd0668d3039d4adfe7cc` | Updated root `README.md`, `REPOSITORY_NAVIGATION.md`, `INSTALL_AND_QUICKSTART.md`, 4 subproject `README.md`s (`rtf_v0_3_0`, `rtf_v0_4_0`, `nrtf-aww-cleanroom-v0_2_0`, `nrtf-aww-cleanroom-v0_3_0`), plus intact historical `MANIFEST.sha256` files |
| **`Done-2005/TBAF-Benchmarking`** | https://github.com/Done-2005/TBAF-Benchmarking | `8a03b3e18b8bd1181ea71f53182ea69ef850895a` | Updated root `README.md`, `REPOSITORY_NAVIGATION.md`, and complete `phase8_comparative_charts/` (`CompFig01`–`CompFig12` PNG/SVG/Source_Data, `generate_phase8_comparative_audit.py`, `PHASE8_CHART_CATALOG.md`, `MANIFEST.sha256`) |
| **`Done-2005/TBAF-Evidence`** *(docs, supplementary audit & 18 `.pt` models)* | https://github.com/Done-2005/TBAF-Evidence | `c4602b4103d23f01fa1a3d5080703562813ffe0c` *(docs/audit base `37ad72038f`, Phase 8 models `3ed5dc6..5ca809e`, Phase 7 models `5ce080f..c4602b4`)* | Updated root `README.md`, `REPOSITORY_NAVIGATION.md`, `campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/` (`24` files sealed in `PHASE8_SUPPLEMENTARY_MANIFEST.sha256`), `models/` (`18` Phase 7/8 `.pt` checkpoints + `MODELS_INVENTORY_AND_LIMITATIONS.md` sealed in `MODELS_MANIFEST.sha256`) |

---

## 2. Remote HTTPS Download & SHA-256 Verification Results

1. **Initial Phase 7/8 Publication Manifests (previously archived in `PHASE8_PUBLICATION_VERIFICATION.md`):** **`97 / 97`** files across **`7 / 7`** manifests downloaded over HTTPS (`raw.githubusercontent.com`) with `0` mismatches.
2. **Supplementary Audit, Docs, Comparative Charts & Trained Model Checkpoints (`verify_remote_https_and_protected.py`):**
   - `RTF-NRTF-Tokenizer@6499887d`: **`10 / 10`** files (`7` doc/readme files + `3` existing manifests) verified byte-for-byte via HTTPS SHA-256 — **`0` mismatches**.
   - `TBAF-Benchmarking@8a03b3e1`: **`41 / 41`** files (`2` root docs + `MANIFEST.sha256` + `38` `phase8_comparative_charts/` PNG/SVG/CSV/script/catalog artifacts) verified via HTTPS SHA-256 — **`0` mismatches**.
   - `TBAF-Evidence@c4602b41`: **`47 / 47`** files (`2` root docs + `2` manifests + `24` `TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/` files + `1` `MODELS_INVENTORY_AND_LIMITATIONS.md` + `18` Phase 7/8 `.pt` checkpoints totaling `836.33 MiB`) verified via HTTPS SHA-256 — **`0` mismatches**.
   - **Combined Supplementary HTTPS Sweep Total:** **`98 / 98`** files verified byte-for-byte (`0` errors).

---

## 3. Protected Historical Baseline & Local Inventory Integrity

- **GitHub Remote Protected Diffs (`git diff --name-only <prev_head>..<new_head>`):**
  - `RTF-NRTF-Tokenizer` (`rtf_published`, `experimental/nrtf-aww-cleanroom-prototype`, `rtf_engineering/rtf_v0_3_0/src`, `rtf_engineering/rtf_v0_4_0/src`): **`''` (EMPTY / 0 changes)**.
  - `TBAF-Benchmarking` (`tbaf`, `publication_figures_redesign`, `phase6_remediation_benchmark`, `phase7_tokenizer_validation`, `phase8_final_benchmark`): **`''` (EMPTY / 0 changes)**.
  - `TBAF-Evidence` (`phase5`, `figures`, `campaigns/TBAF_PHASE4*`, `TBAF_PHASE6_SCIENTIFIC_REMEDIATION_001`, `TBAF_PHASE7_RTF_NRTF_IMPROVEMENT_001`, `TBAF_PHASE8_FINAL_CLOSURE_001`): **`''` (EMPTY / 0 changes)**.
- **Local Protected Workspace Inventory (`baseline_protected_inventory.json`):** **`33,775 / 33,775`** non-`.venv` protected files verified via SHA-256 (`bad = 0`).

---

## 4. OpenCode Independent Supplementary Review & Disagreements Log

- OpenCode (`opencode-cli.exe -m opencode/big-pickle`, `rc=0`, `305.77s`) independently audited `PHASE8_COMPLETE_COMPARATIVE_ANALYSIS.md`, both 36-row comparison CSVs, all registers, `PHASE8_CLAIM_EVIDENCE_TRACEABILITY.csv`, `PHASE8_CHART_CATALOG.md`, `PHASE8_PUBLICATION_COMPLETENESS_AUDIT.md`, `CompFig01`–`CompFig12` CSVs, and `generate_phase8_comparative_audit.py` (`0` numeric mismatches across 12+ spot-checked rows).
- **Verdict:** `PASS_WITH_BOUNDED_LIMITATIONS`.
- **Recorded Caveats / Disagreements Preserved Transparently (`PHASE8_SUPPLEMENTARY_OPENCODE_REVIEW.md`):**
  1. `CompFig12` hardcodes 12 summary deltas in `items12` (verified mathematically equal to raw CSVs today, but poses a future maintenance risk if refreshed without editing `items12`).
  2. `CompFig12` axis label uses `negative = bad/expansion` and `RTF 0.4 ... vs 0.2.1 Lossy*` without repeating "Stdlib" in one bar label (clear in CSV/caption).
  3. NRTF prototype tags vary cosmetically between `0.1.0_NON_CANON` / `0.2.0_NON_CANON` and `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`.
  4. Prose occasionally rounds decimal `MB`/`KB` alongside `MiB` `tracemalloc` units.
  5. OpenCode's terminal capture printed `A` for `±` due to Windows-1252 shell piping; direct UTF-8 byte scan confirms `0` `\ufffd`/mojibake bytes inside the actual UTF-8 `.csv`/`.md` files.

---

## 5. Documented Exclusions & Unresolved Limitations

- **Trained Checkpoints Over GitHub `100 MiB` Limit:** `18` checkpoints (`12` Phase 7 = `488.48 MiB`; `6` Phase 8 = `347.85 MiB`) are published under `TBAF-Evidence/models/`. `6` of the `24` Phase 6 Remediation `.pt` files (`135.05 MiB` `RTF_FACTORED_V2` on CPython Stdlib and `104.40 MiB` `NRTF_CLEANROOM` on GSM8K) exceed GitHub's non-LFS hard `100 MiB` limit and remain excluded from standard Git push.
- **Unmeasured Experimental Cells & Unfair Cross-Arm Budgets:** Phase 8 GSM8K and MBPP GPU LM runs remain `NOT MEASURED`; Phase 8 CPython Stdlib LM comparisons differ in parameter counts (`3.75M`–`13.08M`) and epochs (`0.567`–`1.619`), forbidding general BPE superiority claims (`TRC-06`: `NOT_SUPPORTED_BY_AVAILABLE_EVIDENCE`).
- **NRTF Canonical Governance Block:** `NRTF v0.3.0` retains `NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`; canonical acceptance (`TRC-07`) remains `NOT_SUPPORTED_BY_AVAILABLE_EVIDENCE`.
- **No Phase 9:** Research cycle is formally closed (`PHASE8_EVIDENCE_COMPLETE_WITH_LIMITATIONS`).
