# TOKENIZER_COMPARABILITY_POLICY_V1
Generated: 2026-12-04T08:17:27.989574+05:30
Status: DESIGN_ONLY_NOT_AUTHORIZED

## 1. Principle
NRTF and RTF are compared as separate tokenizer pipelines under controlled conditions. Do **not** force artificial semantic equivalence.

## 2. Known contract differences
| Dimension | NRTF clean-room | RTF frozen canonical |
|---|---|---|
| Package/wheel | nrtf-aww-cleanroom-prototype==0.1.0 / ce475cd3... | relational_token_framework==0.2.2rc1 / e1ffdb9... |
| Decode/roundtrip contract | Normalized text roundtrip contract as implemented/tested | Token-string decode contract; raw-text roundtrip not equivalent to NRTF |
| Empty/whitespace behavior | Observed in Suite 1 cycle 2; contract-aware | Observed in Suite 1 cycle 2 (e.g. empty/space may return 8 token IDs); contract-aware |
| Vocabulary | Dataset-derived; report actual | Dataset-derived; report actual |
| Unknown/unsupported inputs | Per contract; explicit errors where applicable | Per contract; explicit errors where applicable |

## 3. Comparison rules
- **Primary**: matched source bytes/chars/docs/splits. 
- **Secondary**: matched token budget, reported with tokenizer-specific token counts and truncation/padding effects.
- Raw token-level accuracy/loss across tokenizers: **NOT COMPARABLE** by default.
- Normalized bpb/bpc: only if mathematically valid given tokenization and data boundaries; otherwise UNAVAILABLE.
- Report sequence length, truncation, padding, special tokens, and effective source coverage per tokenizer.

## 4. Unresolved incompatibilities
- Exact special-token/boundary handling in Goose .goose input format: UNRESOLVED.
- Whether RTF token-string decode outputs can be fed to identical Goose training path without semantic distortion: UNRESOLVED; must be validated in design review.
- Any metric requiring identical token semantics: NOT COMPARABLE unless explicitly justified.

## 5. Required reporting
For each tokenizer: vocab size, encode/decode contract, token counts per split, avg tokens/doc, truncation rate, padding rate, source bytes/chars processed, and any contract-driven exclusions.
