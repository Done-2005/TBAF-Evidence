# Reproducibility Limitations & Verification Scope (`TBAF-Evidence`)

This archive is **well-documented and hash-verified for inspection and arithmetic auditing**, but it is **NOT a fully self-contained raw-replay package**. Papers, reviews, and citations must keep these boundaries visible.

---

## 1. Directly Verifiable from Public Artifacts

- **Manifest & file integrity:** Core TBAF/RTF SHA-256 manifests verify intact (`0` unexpected missing/diff; CRLF/LF differences reflect Windows checkout; `6` `packages/` entries in `PHASE7_MANIFEST.sha256` live in Repo A).
- **Protected historical evidence:** `812 / 812` files unchanged across Phase 10 independent verification (`FINAL_DECISION.md`).
- **Token-cache / split boundary checks:** `72 / 72` boundary checks verified (`TEST_B_EXACT_RECONSTRUCTION/BOUNDARY_INTEGRITY_RESULTS.csv`).
- **Phase 6 remediation throughput formulas:** `192 / 192` exact arithmetic verification (`max abs diff = 0.0`).
- **Phase 7 & Phase 8 model checkpoints:** `18` `.pt` checkpoints (`836.33 MiB`) uploaded with SHA-256 manifest in [`models/`](models/).
- **Adversarial robustness cases:** `13 / 13` tested cases preserved in [`campaigns/TBAF_FINAL_TECHNICAL_AUDIT_001/`](campaigns/TBAF_FINAL_TECHNICAL_AUDIT_001/).
- **Controlled Rust & Python benchmark packages:** Frozen summaries, manifests, and diagnostic records verified (`14/14`, `17/17`, `7/7` exact SHA-256).

## 2. Verifiable Arithmetically Only (Derived Summaries)

- **BPB comparisons (`14` measured rows from `50` raw runs):** Recalculated from retained per-run summaries (`BPB_PER_RUN_RECALCULATION.csv`), **not** re-scored from token-level logits.
- **Density ratios & master comparison tables (`28` rows):** Derived from retained split denominators and run records.
- **Aggregate reconstruction summaries (`28` / `48` summaries):** Derived arithmetic only; do **not** prove direct byte-for-byte replay.
- **Stored throughput units:** Master columns mix binary `MiB/s` (P8) and decimal `MB/s` (P6 remediation / P7); never rank cross-harness values as identical units.

## 3. Unavailable or Local-Only Artifacts (Cannot Replay Directly)

| Missing / Local-Only Artifact | Impact | Status Label |
|---|---|---|
| **Direct decoded byte streams & per-document hash pairs** (`58` byte cases, `23,376` doc hash rows) | Prevents direct byte-for-byte reconstruction replay | `PARTIAL` |
| **Per-token LM logits** | Prevents independent token-level BPB re-scoring | `NOT_VERIFIED` (direct replay) |
| **P7 / P8 raw repetition-level timing arrays** | Aggregate means only; dispersion/variance not independently recomputable | `PARTIAL` |
| **P6 repetition-level raw timing variance** | SD/median/IQR not independently recomputable | `PARTIAL` |
| **`119` unpublished local model checkpoints** (`6,244.41 MiB`: P5=30, P5B=15, P6=50, P6R=24) | Many exceed GitHub's `100 MiB` non-LFS limit; requires separate storage/rights decision | `PARTIAL` (local only) |
| **Raw/prepared third-party corpora & `cache/*.pkl`** | Only dataset manifests/hashes published (Repo C) | Excluded |
| **Unmeasured LM cells** (`MBPP` LM, `P8` GSM8K LM, `P8` joint BYTE/BPE) | Must remain marked `NOT_MEASURED` | `NOT_MEASURED` |
| **Matched-parameter-budget, matched-architecture, equal-exposure LM run** | Prevents causal RTF/NRTF-vs-BPE superiority claims | `NOT_VERIFIED` |
| **AI chat-history exports (`G_CHAT_HISTORY_EXPORTS`)** | `0` export files exist locally | Missing |

## 4. What the Evidence Currently Supports

- **Supported within stated scope:** Engineering & methodological research paper covering lossless structural tokenization, structural-tag inflation, density trade-offs, remediation controls, diagnostics, and honest negative BPB results.
- **Requires explicit qualification:** Exact reconstruction parity (`PARTIAL`) and throughput progression (`PASS_WITH_LIMITATIONS`).
- **Not established / prohibited:** General superiority of RTF or NRTF over BPE; canonical/production status for NRTF (`G14 PARTIAL`, `P8-CLM-08 NOT_VALIDATED`); any Phase 9 TBAF or Phase 11 claim.
