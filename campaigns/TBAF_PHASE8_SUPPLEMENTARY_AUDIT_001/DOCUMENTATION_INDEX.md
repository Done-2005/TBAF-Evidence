# Three-Repository Documentation & Evidence Index (`Done-2005`)

**Verified Remote Branch Heads (`main`):**
- **`Done-2005/RTF-NRTF-Tokenizer`:** `6499887d8a55b4be43c4fd0668d3039d4adfe7cc` ([repository](https://github.com/Done-2005/RTF-NRTF-Tokenizer))
- **`Done-2005/TBAF-Benchmarking`:** `8a03b3e18b8bd1181ea71f53182ea69ef850895a` ([repository](https://github.com/Done-2005/TBAF-Benchmarking))
- **`Done-2005/TBAF-Evidence`:** `c4602b4103d23f01fa1a3d5080703562813ffe0c` *(base docs/audit + 18 trained Phase 7/8 `.pt` checkpoints; final report commit appended cleanly on `main`)* ([repository](https://github.com/Done-2005/TBAF-Evidence))

---

## 1. Repository Root & Navigation Guides

| Repository | File | Purpose |
|---|---|---|
| `RTF-NRTF-Tokenizer` | `README.md` | Track A (RTF) vs Track B (non-canonical NRTF) overview, versions `0.2.1/0.3.0/0.4.0` & `0.1.0*/0.2.0*/0.3.0*`, quick install & test table |
| `RTF-NRTF-Tokenizer` | `REPOSITORY_NAVIGATION.md` | Cross-repository responsibility boundary matrix |
| `RTF-NRTF-Tokenizer` | `INSTALL_AND_QUICKSTART.md` | Tested Python >=3.10 venv install instructions, API usage (`encode_text`, `encode_bytes`, `decode_bytes`, `save/load`), `max_vocab_size >= 259` caveat, `pytest` commands |
| `RTF-NRTF-Tokenizer` | `PHASE7_PHASE8_VERSION_GOVERNANCE.md` | Canonical vs engineering vs non-canonical rules |
| `TBAF-Evidence` | `README.md` | Phase-by-phase index (Phase 4E–4I, Phase 5 planning / Phase 5B incomplete note, Phase 6 remediation, Phase 7, Phase 8, supplementary audit, `models/`), manifest verification |
| `TBAF-Evidence` | `REPOSITORY_NAVIGATION.md` | Cross-repository responsibility boundary matrix |
| `TBAF-Evidence` | `models/MODELS_INVENTORY_AND_LIMITATIONS.md` | SHA-256 catalog of `18` uploaded Phase 7/8 `.pt` checkpoints + explanation of `6` excluded Phase 6 checkpoints (`104.40–135.05 MiB` > `100 MiB` limit) |
| `TBAF-Benchmarking` | `README.md` | Benchmark suites (`tbaf/`, Phase 6 Rem, Phase 7, Phase 8, `phase8_comparative_charts/`), dataset splits, metric semantics & reproduction commands |
| `TBAF-Benchmarking` | `REPOSITORY_NAVIGATION.md` | Cross-repository responsibility boundary matrix |

---

## 2. Subproject Package Guides (`RTF-NRTF-Tokenizer`)

- Canonical Baseline (`RTF 0.2.1`, preserved unmodified): `rtf_published/relational-token-framework/README.md`
- Phase 7 Engineering (`RTF 0.3.0`): `rtf_engineering/rtf_v0_3_0/README.md` (`pytest`: `5 passed`)
- Phase 8 Engineering Release Candidate (`RTF 0.4.0`): `rtf_engineering/rtf_v0_4_0/README.md` (`pytest`: `5 passed`)
- Historical Baseline (`NRTF 0.1.0*`, preserved unmodified): `experimental/nrtf-aww-cleanroom-prototype/README.md`
- Phase 7 Non-Canonical Prototype (`NRTF 0.2.0*`): `experimental/nrtf-aww-cleanroom-v0_2_0/README.md` (`pytest`: `5 passed`)
- Phase 8 Non-Canonical Prototype (`NRTF 0.3.0*`): `experimental/nrtf-aww-cleanroom-v0_3_0/README.md` (`pytest`: `4 passed`)

---

## 3. Phase 8 Supplementary Evidence & Comparative Audit Index

- **Comparative Analysis Report:** `TBAF-Evidence/campaigns/TBAF_PHASE8_SUPPLEMENTARY_AUDIT_001/PHASE8_COMPLETE_COMPARATIVE_ANALYSIS.md`
- **Track A & B Comparison Tables:** `PHASE8_RTF_VERSION_COMPARISON.csv` (36 rows), `PHASE8_NRTF_VERSION_COMPARISON.csv` (36 rows)
- **Claim Traceability & Registers:** `PHASE8_CLAIM_EVIDENCE_TRACEABILITY.csv` (`TRC-01`..`TRC-08`), `PHASE8_STRENGTHS_WEAKNESSES_REGISTER.csv`, `PHASE8_REGRESSION_AND_LIMITATIONS_REGISTER.csv`
- **Independent OpenCode Audit:** `PHASE8_SUPPLEMENTARY_OPENCODE_REVIEW.md` (`PASS_WITH_BOUNDED_LIMITATIONS`)
- **Publication & Remote Integrity Audits:** `PHASE8_PUBLICATION_COMPLETENESS_AUDIT.md`, `PHASE8_PUBLICATION_VERIFICATION.md`, `PHASE8_FINAL_DECISION.md`, `PHASE8_FINAL_REMOTE_INTEGRITY_REPORT.md`
- **Three-Repo Maintenance Report:** `THREE_REPOSITORIES_MAINTENANCE_AND_DOC_AUDIT_REPORT.md`
- **12 Comparative Charts (`CompFig01`–`CompFig12`):** `TBAF-Benchmarking/phase8_comparative_charts/` (`PNG_300DPI/`, `SVG/`, `Source_Data/`, `PHASE8_CHART_CATALOG.md`, `scripts/generate_phase8_comparative_audit.py`)
