# Phase 5 Dataset Selection (DRAFT — NO DOWNLOAD / NO TRAINING)

**Training status:** TRAINING NOT AUTHORIZED. TRAINING NOT STARTED. NO EXPERIMENTAL RESULTS GENERATED.

## Requirement
Two independent datasets:
- **A. Programming** (source code; preserve formatting/indentation/comments/operators)
- **B. Mathematics** (mathematical notation/symbols/expressions/formatting)

All three tokenizer arms must use identical underlying train/validation/test documents within each dataset.

## Current workspace status
- No prepared programming or mathematics LM source-text dataset with train/val/test manifests was found.
- `RTF_SELF_FEEDER_V1*` is **not suitable** (RTF DB cell-event JSONL records, not raw source-text LM corpus).
- TinyShakespeare subset exists but is English drama only (not programming, not math).

## Candidate datasets to investigate (owner review required before download/use)

### Programming candidates
| Candidate | Source | License (verify) | Pros | Risks / checks |
|---|---|---|---|---|
| CodeParrot / codeparrot-clean (Python subset) | HuggingFace `codeparrot/codeparrot-clean` | verify per split/source; code licenses vary | Python source formatting preserved | license/redistribution heterogeneity; dedup/contamination; size may be large |
| The Stack (license-filtered small subset) | BigCode | permissive-license-filtered options exist; verify exact subset | real code, multi-license metadata | access/license terms; must filter to redistributable licenses; dedup needed |
| MBPP sanitized/code | Google/MBPP | CC-BY-4.0 (verify) | small, clean Python problems/solutions | small; task format differs from long source files; may be too easy/narrow |

### Mathematics candidates
| Candidate | Source | License (verify) | Pros | Risks / checks |
|---|---|---|---|---|
| GSM8K | OpenAI / HuggingFace `gsm8k` | MIT (verify) | small, clear train/test, reproducible | grade-school math; limited notation complexity |
| MATH | Hendrycks et al. | MIT (verify) | richer math notation | harder; formatting/LaTeX; contamination checks needed |
| MetaMathQA | HuggingFace | verify upstream licenses | larger math reasoning | synthetic; licensing/provenance more complex |

## Mandatory verification per selected dataset
- original source + version/revision
- license and publication/redistribution permissions
- content type and formatting preservation
- dataset size and raw UTF-8 byte counts
- deduplication and contamination/leakage checks
- deterministic train/validation/test split plan and hashes
- reproducibility instructions (how another researcher obtains/reconstructs exact dataset)
- confirm test docs not used for tokenizer fitting or training

## Recommendation (draft, pending owner approval)
- **Programming:** small permissively-licensed Python source subset with preserved formatting (prefer CodeParrot-clean Python or a license-filtered Stack subset) — select after license/size verification.
- **Mathematics:** GSM8K (MIT, small, reproducible) as initial math dataset if owner accepts scope; preserves problem/solution text and operators, but limited LaTeX complexity. If richer notation required, evaluate MATH.
- Final selection requires owner review. No download before review.

## Split plan (to lock after selection)
- Deterministic split by stable document ID/hash.
- Record per split: doc count, UTF-8 bytes, chars, line endings, SHA-256 manifest.
- Save original held-out test text bytes for reconstruction/BPB denominators.
- Same underlying docs for BPE/Flat RTF/Factored RTF.
