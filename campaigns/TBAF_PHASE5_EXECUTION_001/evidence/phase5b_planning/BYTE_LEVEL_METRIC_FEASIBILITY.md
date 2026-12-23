# Byte-Level Metric Feasibility (Phase 5B Planning)

Generated: 2026-12-17 (planning pass)  
Status: **PLANNING ONLY. No implementation.**

## 1. Current verified state (Phase 5)

Sources: `TBAF_PHASE5_EXECUTION_001/scripts/run_phase5.py`, Phase 5 audit/results.

- **BPE arm:** byte-level BPE over UTF-8 bytes (`BPEArm`). BPB = `total_nll_bits / test_utf8_bytes` (`run_phase5.py:472-477`). Status MEASURED. BPE source round-trip exact on sampled 200 docs.
- **Flat RTF:** atom token stream from `RTFTokenizer(kind='atoms')` (`:86-118`). Source-text round-trip NOT SUPPORTED by contract (`:107`). BPB set to `None`, status `NOT COMPARABLE` (`:478-479`).
- **Factored RTF:** same atomization; factorized (type,role,value) IDs; joint NLL = CE(type)+CE(role)+CE(value) per position (`:251-266`). BPB NOT COMPARABLE. Source-text round-trip NOT SUPPORTED.
- RTF BPT is tokenizer-stream dependent (atom/factor positions), not bytes.

## 2. What a valid byte-level comparison requires

For valid BPB across tokenizers, the model must define a probability distribution over the original UTF-8 byte sequence (or an exactly equivalent lossless mapping):

`BPB = -(1/N_bytes) * log2 P(x_1..x_{N_bytes})`, over the same original held-out bytes.

Requirements:
1. **Lossless mapping** from modeled token/factor sequence to original UTF-8 byte sequence, or exact likelihood marginalization.
2. **No ambiguity/double-counting:** every byte's probability mass counted once.
3. **Same evaluation target:** original held-out UTF-8 bytes.
4. **Unknown handling is lossless:** any `<unk>`/lossy atomization breaks exact byte likelihood unless a byte-fallback distribution is modeled and accounted.
5. **Contract consistency:** does not contradict frozen RTF contract (source-text reconstruction NOT SUPPORTED) unless a versioned contract change is explicitly authorized.

## 3. Feasibility assessment

### BPE — feasible/valid now
Byte/merge tokenization over UTF-8 bytes with byte-identical decode gives a defensible byte-level BPB.

### Flat RTF — NOT currently feasible as original-byte BPB
- Source-text round-trip is NOT SUPPORTED by RTF contract (atom decode is structured/atom-symbol, not original UTF-8 bytes).
- Atomization is semantic/structural, not proven to be a reversible byte encoding of original UTF-8 text under the current contract.
- Unknown atoms observed in Phase 5 (MBPP 3,701/70,361 = 5.26% OOV atom positions; GSM8K 3,423/412,467 = 0.83%) — any mapping would be lossy unless unknowns are modeled at byte level.
- A valid mapping would require either (a) proof that atom stream losslessly encodes original bytes with deterministic decoder, or (b) a probabilistic model marginalizing over byte realizations. Neither is implemented/proven.

### Factored RTF — NOT currently feasible as original-byte BPB
- Joint factor NLL is over factor tuples, not bytes.
- Would require defining `P(bytes)` from factor predictions including value-string/atom-to-byte semantics.
- Same source-text non-reconstruction and OOV issues as Flat RTF.

## 4. Options

| Option | Description | Validity | Cost/risk |
|---|---|---|---|
| **O1. Keep BPB NOT COMPARABLE (RECOMMENDED now)** | BPE BPB measured; RTF BPB N/A; BPT labeled tokenizer-stream-dependent | High integrity | No cross-tokenizer byte claim |
| O2. Prove lossless byte mapping for RTF | Formal proof + implementation + tests that mapping is lossless and likelihood-correct | Potentially valid if proven | High; may conflict with frozen contract; needs contract/version decision |
| O3. Byte-fallback hybrid model | Model bytes when atomization unknown/lossy | New objective/model | High; not current RTF identity |
| O4. Char/normalized proxy | Per-char/normalized metric | Misleading | Not recommended |
| O5. Within-unit comparison only | BPE BPB for BPE; tokens/byte & BPT descriptive | Valid/limited | No RTF byte superiority claim |

## 5. Recommendation

- **Retain `BPB = NOT COMPARABLE` for RTF/Factored RTF** unless/until a lossless original-byte likelihood mapping is formally demonstrated and tested against the frozen RTF contract.
- Do **not** invent a proxy BPB.
- Primary Phase 5B reporting (if executed): (a) BPE BPB where valid; (b) tokenizer-stream BPT labeled descriptive/non-byte-comparable; (c) tokens/byte efficiency (descriptive); (d) OOV and round-trip by contract; (e) optional downstream task metric only if preregistered.
- If owner wants byte comparability, authorize a separate **RTF byte-likelihood mapping feasibility spike** with pass/fail criteria before any benchmark claim.

## 6. Pass/fail criteria for any future mapping proposal

Pass only if all are true:
- Deterministic encoder/decoder or exact likelihood marginalization is specified.
- For every test string in a declared corpus, `decode(encode(x)) == x` bytes OR likelihood sums correctly over byte sequences.
- OOV/unknown handling is lossless.
- Frozen RTF contract impact is assessed (versioned contract change only if explicitly authorized).
- Independent tests reproduce the result.
- BPB denominator uses original UTF-8 bytes.
