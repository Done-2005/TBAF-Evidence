# Dataset Selection Recommendation (DRAFT)

**Status:** DRAFT. No datasets downloaded. No training.  
**Evidence limitation:** Live web search/license lookup failed in this session (HTTP 402). Candidates below are based on known public dataset identities; **license/redistribution/version must be verified from authoritative sources before owner approval and before any download**.

## Programming candidates

| Candidate | Source / version (verify) | License / redistribution (verify) | Format/UTF-8 | Size/fit risk | Pros | Risks / controls |
|---|---|---|---|---|---|---|
| CodeParrot-clean (Python subset) | HuggingFace `codeparrot/codeparrot-clean` | Must verify per-example source licenses and dataset card; redistribution may be constrained by source code licenses | Python source files; preserves formatting/indentation/comments/operators when raw code used | Large; must sample deterministically for 5M/6GB campaign | Real code formatting; good programming-domain signal | License heterogeneity; near-dup/contamination risk; need deterministic filtered subset manifest |
| BigCode The Stack (license-filtered permissive Python subset) | BigCode/The Stack release metadata | Only permissive-license-filtered subset acceptable; verify exact allowlist | Source code with formatting | Very large; subset required | Better license filtering metadata | Access/terms/process overhead; still needs dedup/contamination audit |
| MBPP (sanitized) | Google MBPP | Commonly CC-BY-4.0 (VERIFY) | Python text/code snippets; UTF-8 | Small (good for 6GB) | Reproducible, small, easy split/manifest | Narrow task distribution; not long-file codebase style; limited formatting diversity |

**Programming recommendation (draft):** Prefer a **small, license-filtered Python source subset** (CodeParrot-clean or Stack-permissive subset) for realism, *if* license verification is completed. If owner prioritizes fast reproducible pilot with low legal ambiguity, MBPP sanitized is acceptable but must be labeled narrow task-code scope.

## Mathematics candidates

| Candidate | Source / version (verify) | License / redistribution (verify) | Format/UTF-8 | Size/fit risk | Pros | Risks / controls |
|---|---|---|---|---|---|---|
| GSM8K | `openai/gsm8k` / HF mirror | Commonly MIT (VERIFY) | Plain text Q/A, UTF-8, math operators | Small; good for 6GB | Reproducible, clear splits, low overhead | Grade-school scope; limited LaTeX/symbol diversity |
| MATH | Hendrycks MATH / HF mirror | Commonly MIT (VERIFY) | Text + LaTeX notation | Medium; can be sampled | Richer notation/symbols/expressions | Harder for 5M model; LaTeX tokenization stress; contamination checks needed |
| MetaMathQA | HF `meta-math/MetaMathQA` | Mixed/upstream provenance (VERIFY carefully) | Synthetic QA text | Larger | Volume | Synthetic; licensing/provenance complexity; possible leakage |

**Mathematics recommendation (draft):** **GSM8K** as initial candidate (pending license verification) for reproducible small pilot/campaign. **MATH** as alternative when richer notation coverage is required.

## Mandatory checks before any download/use (owner-approved)
- Confirm source URL/revision/dataset card/version and capture hash.
- Confirm license allows intended research use and GitHub publication of derived manifests/metadata (not necessarily raw redistribution).
- Preserve UTF-8 bytes; do not normalize away formatting meaningful to task.
- Deterministic dedup (exact hash) and near-dup/leakage audit across train/val/test.
- Deterministic split manifests with doc IDs, UTF-8 byte counts, SHA-256.
- Fit tokenizers only on train split.
- Preserve original held-out test bytes for reconstruction/BPB denominators.
- Document reconstruction instructions and any access restrictions.

## Recommendation summary
- Programming: **license-filtered Python source subset (preferred)** or **MBPP sanitized (pilot/narrow scope)**.
- Mathematics: **GSM8K (preferred initial)** or **MATH (richer notation alternative)**.
- No dataset selected/locked. No download.
