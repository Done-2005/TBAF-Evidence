# Programming Dataset Recommendation (Phase 5B Planning)

Generated: 2026-12-17 (planning pass)  
Status: **PLANNING ONLY. No datasets downloaded/prepared. No execution.**

## 1. Phase 5 evidence (verified)

Sources: `TBAF_PHASE5_EXECUTION_001/datasets_prepared/mbpp/*_manifest.json`, `TBAF_PHASE5_EXECUTION_001/docs/DATASET_PROVENANCE.md`, Phase 5 audit.

| Split | Docs | UTF-8 bytes | Notes |
|---|---:|---:|---|
| MBPP sanitized train | 120 | 58,551 | Used for tokenizer fit + training |
| MBPP sanitized validation | 43 | 19,039 | Held out |
| MBPP sanitized test | 257 | 119,956 | Held out |

Observed (Phase 5 audit): MBPP BPE severely overfit in all 5 seeds (train 0.046–0.055 vs test 36.70–39.73 nats/token; BPT 52.95–57.31). Flat/Factored RTF also had large gaps (4.0–5.7). **Conclusion:** MBPP is invalid as a comparative LM generalization benchmark in this regime.

MBPP facts (public source: Google Research MBPP README, `github.com/google-research/google-research/tree/master/mbpp`, fetched 2026-12-16): ~1,000 crowd-sourced Python programming problems; `sanitized-mbpp.json` hand-verified subset; recommended split task IDs 11-510 test (500), 1-10 few-shot prompt, 511-600 validation, 601-974 train; CC-BY-4.0. Phase 5 used the downloaded sanitized snapshot and this split convention (recorded in dataset provenance/manifest hashes).

## 2. Candidate approaches

### A. Retain MBPP as diagnostic only (RECOMMENDED as secondary)
- **Use:** tokenizer sanity / overfitting-stress diagnostic / small-domain smoke test.
- **Do not use for:** model-quality superiority/generalization claims.
- **Pros:** already verified, CC-BY-4.0, deterministic, tiny, local manifests/hashes exist.
- **Cons:** too small for training (120 docs / 58.6 KB train).

### B. HumanEval — NOT suitable for training (diagnostic only at most)
- Public source (openai/human-eval README): 164 handwritten programming problems; evaluation emphasizes functional correctness; MIT license.
- **Use:** optional functional-eval reference only. Far too small for LM training.

### C. Large Python source-text corpus (RECOMMENDED primary direction)
Phase 5B needs a programming corpus large enough that fixed/stopped training does not memorize the train split.

**Minimum planning targets (engineering proposal; owner to finalize):**
- Train: >= 50,000 documents OR >= 50 MB UTF-8 Python source text after filtering/dedup/normalization (preferred >= 200 MB).
- Validation: >= 5,000 docs / >= 5 MB, disjoint.
- Test: >= 5,000 docs / >= 5 MB, disjoint, held out.
- Same domain/language (Python) for all arms; tokenizer/BPE fit on TRAIN ONLY.

## 3. Candidate datasets to evaluate (license/provenance verification REQUIRED before any download)

| Candidate | What it is | Potential value | Key risks / verification needed |
|---|---|---|---|
| **The Stack v2 / The Stack dedup (BigCode) — Python subset** | Large source-code corpus with license metadata | Realistic Python distribution; scale; supports license filtering | Verify exact version/snapshot, access terms, per-file license allowlist, dedup, PII policy, storage/download size; subset deterministically; do not redistribute disallowed files |
| **StarCoderData Python subset (BigCode)** | Python subset used in StarCoder data pipeline | Common code-LM corpus | Same license/provenance filtering; large; confirm terms for derived artifacts/manifests |
| **codeparrot-clean / CodeParrot** | Python code corpus (smaller than Stack) | Easier to handle | Verify provenance, dedup, contamination, license clarity, maintenance/snapshot identity |
| **CodeSearchNet (Python)** | Code + docstrings from repos | Moderate size, structured | Mixed repo licenses; older snapshot; docstring-heavy domain; leakage/contamination controls needed |
| **MBPP+ / EvalPlus** | Extended tests around MBPP/HumanEval | Better eval coverage | Not a large LM training corpus; EvalPlus code license differs from data terms; verify |

**Evidence limitation:** live web search was unavailable during this planning pass (HTTP 402). The candidate table above mixes verified public facts (MBPP/HumanEval official repos) with common-practice/literature knowledge about large code corpora; **all candidate properties must be verified against official dataset cards, licenses, and access terms before any download or use.** No candidate is approved for download.

## 4. Recommendation (supported by Phase 5 evidence + engineering constraints)

1. **Retain MBPP sanitized as diagnostic-only** (not comparative training benchmark). Preserve existing provenance/manifests.
2. **Select one primary large Python corpus** for Phase 5B LM training. Mandatory selection criteria:
   - License-clear for research use and for publishing derived aggregate statistics/manifests (prefer per-file permissive allowlist: MIT, Apache-2.0, BSD-2/3, ISC, CC0/Unlicense; owner confirms).
   - Deterministic file-level split by content hash / repo+path hash (no random leakage; no same-repo leakage across splits unless explicitly justified).
   - Train split >= 50 MB UTF-8 Python text after normalization (or owner-approved equivalent).
   - Contamination controls: exclude known benchmark test items where feasible (MBPP/HumanEval/GSM8K test strings) by exact/normalized hash match; record method and residual risk.
   - Stable snapshot/version + SHA-256 manifest of raw/filtered/split artifacts.
3. **Default candidate to verify first (owner approval required):** BigCode Stack v2/dedup Python subset with permissive-license allowlist and deterministic downsample. Rationale: large, real Python, license metadata/filtering. Must verify exact revision, access terms, and subset size before download.
4. **Fallback:** smaller permissively-licensed Python corpus with documented provenance, only if it still meets minimum train-size and split/isolation requirements.

## 5. Split/provenance protocol (design)

- Fit tokenizers/BPE on TRAIN ONLY.
- Validation used only for scheduled eval / preregistered best-checkpoint selection.
- Test used once for final reporting after selection frozen.
- Record: source URL, dataset revision/commit, download date, license/filter policy, normalization, dedup rules, contamination-exclusion rules, per-doc UTF-8 bytes, SHA-256 manifests, split script hash.
- Store raw bytes/manifests locally; publish only artifacts allowed by license.

## 6. Owner decisions required

- Approve primary programming dataset candidate and exact snapshot/version.
- Approve license allowlist and redistribution constraints.
- Approve subset size, dedup/filter rules, contamination-exclusion policy.
- Confirm MBPP remains diagnostic-only.
