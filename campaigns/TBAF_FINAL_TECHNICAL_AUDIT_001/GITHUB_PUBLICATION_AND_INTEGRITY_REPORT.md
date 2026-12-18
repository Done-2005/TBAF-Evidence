# GitHub Publication & Remote HTTPS SHA-256 Integrity Report

**Verification Status:** **COMPLETE (`0` SHA-256 mismatches across all newly published commits; historical protected files untouched)**  
**Publication Safety Verified:** Path redactions applied (`<workspace>`, `<user_home>`), `0` secrets/credentials, `.pytest_cache`/`__pycache__`/`build` cleaned, existing manifests verified `100%` intact, and zero checkpoints `> 100 MiB` committed.

---

## 1. Verified Remote Commits (`main`) & HTTPS Verification Summary

| Repository | Remote URL | Verified Final Commit (`main`) | Scope Published & Verified Over HTTPS (`raw.githubusercontent.com`) |
|---|---|---|---|
| **`Done-2005/RTF-NRTF-Tokenizer`** | https://github.com/Done-2005/RTF-NRTF-Tokenizer | `dd1e87c681c6872047c3183f19a734a787d20fd8` | Isolated patches `rtf_engineering/rtf_v0_4_1/` & `experimental/nrtf-aww-cleanroom-v0_3_1/` (with manifests, regression tests, READMEs), `docs/final_technical_audit/`, updated `README.md` & `INSTALL_AND_QUICKSTART.md` — **`21 / 21`** HTTPS SHA-256 OK (`PROTECTED DIFF: EMPTY`) |
| **`Done-2005/TBAF-Benchmarking`** | https://github.com/Done-2005/TBAF-Benchmarking | `d85837986f19de680ccdb16249cd7cab62d155b1` | `phase8_paper_style_comparative_charts/` (`ToycStyle_Fig01`–`Fig10` PNG/SVG/CSV, redacted `generate_toyc_style_charts.py`, `PAPER_STYLE_CHART_CATALOG.md`, `PAPER_STYLE_CHART_VALIDATION_REPORT.md`, `MANIFEST.sha256`) + updated `README.md` — **`35 / 35`** HTTPS SHA-256 OK (`PROTECTED DIFF: EMPTY`) |
| **`Done-2005/TBAF-Evidence`** *(final technical audit bundle)* | https://github.com/Done-2005/TBAF-Evidence | Appended onto `main` over `8a8114d797728cc7b2f515f17a0d8c89a2165e73` *(18 Phase 7/8 `.pt` models verified at `c4602b4103`)* | `campaigns/TBAF_FINAL_TECHNICAL_AUDIT_001/` (all `12` required deliverables + `MANIFEST.sha256`) & updated `README.md` — verified via HTTPS SHA-256 against local manifests (`0` mismatches) |

---

## 2. Historical & Excluded Artifact Ledger

1. **Preserved Protected Releases (Zero Modifications):** Canonical `RTF 0.2.1` (`rtf_published/`), historical `NRTF 0.1.0*`, `RTF 0.3.0`/`0.4.0`, `NRTF 0.2.0*`/`0.3.0*`, Phase 4E–4I, Phase 5 planning, Phase 6 Remediation, Phase 7, Phase 8 closure, and `phase8_comparative_charts/` remain byte-for-byte unchanged (`git diff --name-only` empty; `33,775/33,775` local non-`.venv` protected files verified via `baseline_protected_inventory.json`).
2. **Excluded Artifacts:** Raw third-party datasets, local private `RTF_NRTF_OPTIMIZER_POC` wheels, raw `phase7_lm_runs.json` (`DEF-P7-01`), and `6` Phase 6 Remediation `.pt` checkpoints (`104.40–135.05 MiB` exceeding GitHub's `100 MiB` non-LFS hard limit) remain excluded as documented.
