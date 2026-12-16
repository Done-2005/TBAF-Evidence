# Metric Validity Final Review (DRAFT)

**Status:** DRAFT. No measurements run.

## A. BPB (primary intended comparison)

Formula: `BPB = total_test_NLL_bits / original_test_UTF8_byte_count`.

| Arm | Validity | Technical basis | Decision |
|---|---|---|---|
| BPE Baseline | POTENTIALLY VALID (verify) | Byte-level BPE tokenization maps to source bytes; if scored token NLL corresponds to the exact encoded byte/text sequence and denominator is original UTF-8 bytes of held-out text, BPB is mathematically meaningful. Must document token->byte accounting and exclusion mask. | Compute BPB only after verifying mapping; else NOT MEASURED. |
| Flat RTF | NOT COMPARABLE by default | RTF atom tokenizer emits structured atom symbols (`T/R/V`) and decode contract is structured atom decode; source-text round-trip NOT SUPPORTED. Atom-sequence NLL is not demonstrably equivalent to original UTF-8 byte likelihood. No lossless byte mapping documented. | Report `BPB = NOT COMPARABLE` with reason. Do not substitute BPT. |
| Factored RTF (experimental model-side) | NOT COMPARABLE by default | Same underlying RTF atomization/contract as Flat RTF; factorized inputs do not create byte-likelihood equivalence. | Report `BPB = NOT COMPARABLE` with reason. |

**Rule:** No fabricated source-text likelihood. No contract change to make metric look better.

## B. BPT (tokenizer-stream-dependent)
- Formula: `BPT = total_test_NLL_bits / total_scored_tokens`.
- Valid for all arms as a stream metric only when labeled tokenizer-stream-dependent.
- Not a cross-tokenizer efficiency winner by itself.

## C. OOV / unknown
Per arm/dataset/split report:
- unknown_count, eligible_token_count, oov_rate = unknown_count/eligible_token_count.
- Definition of eligible token (scored tokens / observed token instances as preregistered).
- Unknown policy: BPE byte-level fallback behavior (expected near-zero unknown at byte level; verify); RTF atom unknown symbol behavior (may emit `<unk>` / policy-limited; must count explicitly).
- Fallback behavior and whether fallback exists.
- No silent replacement/drop/ignore.

## D. Round-trip / reconstruction
Two measurements, kept separate:

1. **Structured RTF atom-record reconstruction** (RTF arms): can original atom records be reconstructed exactly from encoded representation? Status EXACT/LOSSY/NOT SUPPORTED/NOT MEASURED.
2. **Original source-text UTF-8 byte reconstruction** (all arms): byte-for-byte equality. Status EXACT/LOSSY/NOT SUPPORTED/NOT MEASURED. No percentage when unsupported.

| Arm | Structured atom reconstruction | Source-text byte reconstruction (expected) |
|---|---|---|
| BPE Baseline | N/A (not atom-structured) or NOT MEASURED | EXACT expected (verify) |
| Flat RTF | Must measure (expected feasible for atom symbols) | NOT SUPPORTED by current contract |
| Factored RTF | Must measure (same underlying atom records) | NOT SUPPORTED (inherits RTF contract) |

## E. Efficiency / compute
Report tokens/UTF-8 byte, avg/max seq len, vocab/factor vocab, embedding/projection params, encode/decode latency, train wall-clock, step time, tokens/s, bytes/s, peak CUDA allocated/reserved, GPU-hours, utilization (or NOT MEASURED).

## F. Comparability matrix rule
Every row in final comparison matrix must have a value or one of: `NOT COMPARABLE`, `NOT SUPPORTED`, `NOT MEASURED` with reason. No blank cells, no invented equivalents.
