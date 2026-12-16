# Phase 5 Metric Validity (DRAFT)

**Training status:** TRAINING NOT AUTHORIZED. TRAINING NOT STARTED. NO EXPERIMENTAL RESULTS GENERATED.

## 1. Primary metric: BPB (Bits Per Byte) — validity rules

Requested formula:

`BPB = total_test_negative_log_likelihood_in_bits / original_test_UTF8_byte_count`

### Required conditions for a valid BPB comparison
1. **Identical original held-out text** per dataset split across all arms.
2. **Identical UTF-8 byte-count convention** (bytes of original held-out UTF-8 text; document boundary handling explicitly defined).
3. **Padding/unscored positions excluded** from NLL; scoring mask documented.
4. **Explicit likelihood definition**: what sequence is scored, how tokenization affects sequence probability, whether decomposition is comparable to bytes.
5. **No fabricated source-text likelihood**.
6. **No substitution of BPT for BPB**.

### Arm-by-arm validity assessment (draft)

| Arm | BPB status (draft) | Reason / condition |
|---|---|---|
| BPE Baseline | **POTENTIALLY VALID (must verify)** | Byte-level BPE can represent source bytes; if NLL is computed over the tokenized byte-derived sequence that deterministically maps to original UTF-8 bytes and denominator is original UTF-8 bytes, BPB can be valid. Must document exact mapping. |
| Flat RTF | **NOT COMPARABLE by default (blocking)** | RTF atoms tokenizer decodes to structured atom symbols, not original source text; source-text round-trip is NOT SUPPORTED. A model likelihood over atom IDs does not automatically equal likelihood over original UTF-8 bytes. BPB only valid if a documented, deterministic, lossless mapping from scored atom sequence to original UTF-8 bytes is proven; otherwise mark NOT COMPARABLE. |
| Factored RTF (experimental model-side) | **NOT COMPARABLE by default (blocking)** | Same underlying RTF atomization/contract as Flat RTF. Factorized model-side inputs change model parameterization but do not create source-text byte likelihood unless the same lossless byte mapping exists. |

### Decision rule
- If BPB is not scientifically comparable for an arm: mark **`BPB = NOT COMPARABLE`** and explain why.
- Do not alter tokenizer's original contract merely to produce an attractive metric.
- Keep BPT as separate tokenizer-stream-dependent metric.

## 2. BPT (Bits Per Token)

`BPT = total_test_NLL_bits / total_scored_tokens`

- Report separately for all arms.
- Label as **tokenizer-stream-dependent**.
- Never use BPT alone to declare superiority.

## 3. OOV / Unknown

Report per arm/dataset/split:
- unknown token count
- eligible token count
- OOV percentage
- unknown-token definition/policy
- fallback behavior (byte/char/none)
- whether unseen content is preserved, mapped to UNK, or rejected

No silent replacement/drop/ignore.

## 4. Round-trip / reconstruction (two separate measurements)

### A. Structured RTF reconstruction
- Question: can original structured RTF atom records be reconstructed exactly?
- Applies directly to Flat RTF / Factored RTF underlying atom records.
- Report: EXACT / LOSSY / NOT SUPPORTED / NOT MEASURED (and counts where measured).

### B. Source-text reconstruction
- Question: can original held-out UTF-8 bytes be reconstructed exactly (byte-for-byte, including whitespace/punctuation/symbols/formatting)?
- Report one of: `EXACT`, `LOSSY`, `NOT SUPPORTED`, `NOT MEASURED`.
- Do **not** report a percentage when operation is unsupported.

| Arm | Expected source-text status (must verify) |
|---|---|
| BPE Baseline | EXACT expected if implementation/verifier passes (verify). |
| Flat RTF | NOT SUPPORTED by current contract unless a documented deterministic source-text preservation mechanism exists without changing canonical tokenizer contract. |
| Factored RTF (experimental model-side) | Same as Flat RTF (same underlying tokenizer). |

If a wrapper/sidecar is necessary for RTF source-text preservation: identify as a **separate experimental component**, measure its storage overhead, and do not attribute its performance to the original tokenizer.

## 5. Tokenizer efficiency metrics

Per arm/dataset: vocab size, tokens per UTF-8 byte, average sequence length, max sequence length, embedding parameters, encode/decode latency. Report measurement method and hardware.

## 6. Compute/performance metrics

Per run: training time, step time, tokens/s, original bytes/s, peak allocated GPU memory, peak reserved GPU memory, GPU-hours. Unavailable = NOT MEASURED.

## 7. Statistical reporting

Per dataset/arm: all individual seed results, mean, sample std, 95% CI (method documented), pairwise comparison vs BPE, effect size where appropriate. Programming and mathematics separate. No single-metric winner claim.
