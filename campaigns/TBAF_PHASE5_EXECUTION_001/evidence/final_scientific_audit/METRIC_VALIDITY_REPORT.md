# Metric Validity Report

Generated: 2026-12-17T09:39:33
Scope: read-only audit of metric definitions/implementations and reported outputs.

## Evidence
- Code: `scripts/run_phase5.py:239-266` (eval), `:311-364` (efficiency/OOV), `:297-309` (roundtrip), `:471-483` (BPB), `:491-508` (result).
- Aggregation: `scripts/analyze_phase5.py:54-110`.
- Figures: `scripts/make_figures.py` and generated chart package.
- Results: `results/all_runs_raw.json`, `aggregate_stats.json`, `pairwise_vs_bpe.json`, per-run `result.json`.

## Metrics

### M-001 BPT (bits per token) â€” CORRECTLY COMPUTED, NOT BYTE-COMPARABLE
- **Definition in code:** `bpt = total_nll_nats / ln(2) / scored_tokens` (`run_phase5.py:247-248,265-266`).
- **Scored tokens:** non-PAD target positions (`:246`, `:258-260`).
- **Loss basis:** next-token cross-entropy sum over token stream (`:245-246`); Factored uses joint NLL = CE(type)+CE(role)+CE(value) over same positions (`:261-264`) and divides by value positions (`:265-266`).
- **Audit result:** arithmetic/definition consistent. But units are "bits per tokenizer stream token-position". BPE bytes-as-tokens, Flat RTF atom tokens, Factored joint-factor positions are different tokenizations/denominators.
- **Conclusion:** valid as within-arm/tokenizer-stream diagnostic; **NOT valid as cross-tokenizer model-quality/byte-efficiency superiority metric**.

### M-002 BPB (bits per byte) â€” CORRECTLY HANDLED / RESTRICTED
- **Code:** BPE only: `bpb = test_metrics['nll_bits'] / test_utf8_bytes` (`:472-477`), status MEASURED. RTF/Factored: `bpb=None; bpb_status='NOT COMPARABLE'` (`:478-479`). Same for val (`:480-483`).
- **Byte denominators:** test/val UTF-8 bytes match dataset manifests exactly (MBPP 119956/19039; GSM8K 729560/392784).
- **Conclusion:** BPE BPB is measured and defensible for byte-level BPE. RTF BPB correctly withheld; no invalid RTF BPB values emitted.

### M-003 OOV â€” PROXY, ARM-SPECIFIC
- **Code:** BPE returns `unknown_count=0,oov_rate=0.0` by construction (`:339-343`). Flat RTF counts `<unk>`/unmapped atom symbols over atom positions (`:344-352`). Factored counts unknown factor/atom rows (`:354-364`).
- **Conclusion:** Useful descriptive proxy. Not a normalized cross-architecture fairness metric. RTF OOV denominator is atom/factor positions, not source bytes.

### M-004 Tokens/byte â€” MEASURED (descriptive)
- **Code:** `tokens_per_utf8_byte = total_tokens / total_utf8_bytes` (`:324-326`) on held-out docs; EOS appended by every arm encode (`:77,102,121`).
- **Conclusion:** Supported as descriptive tokenization-efficiency metric; must be interpreted with EOS/atomization contract in mind.

### M-005 Round-trip â€” CORRECTLY SPLIT BY CONTRACT
- **Code:** BPE source exact `decode(encode(text))==text` (`:82-84`). Flat/Factored source `NOT SUPPORTED` (`:107,133`). Structured compares atom-symbol sequences (`:108-118,134-146`).
- **Results:** BPE source exact 200/200 on sampled test docs for sampled runs; RTF source NOT SUPPORTED 200/200; RTF structured EXACT 200/200.
- **Conclusion:** Correct separation. No BPE source-text success may be relabeled as RTF source-text reconstruction.

### M-006 Training/validation/test loss â€” MEASURED
- **Code:** train loss = CE/nats per step (`:443-456`); eval uses NLL sum / scored tokens (`:239-266`).
- **Conclusion:** Correctly computed. Val/test are reported metrics only (no model selection). Per-step validation curves not logged.

### M-007 Pairwise differences / effect size / CI â€” COMPUTED BUT LOW-N
- **Code:** `analyze_phase5.py:56-77` Hedges g with small-sample J; `:56-65` bootstrap percentile CI, 10000 resamples, seed 20261221; pairwise mean diff (`:99-109`).
- **Audit:** formulas are standard implementations. But n=5 seeds per arm/dataset is very small; bootstrap CIs/effect sizes are unstable/descriptive, not robust inferential proof.
- **Conclusion:** Report as descriptive with small-n caveat; do not use as strong statistical claim.

### M-008 Comparability restrictions â€” PRESERVED
- RTF BPB: NOT COMPARABLE in all RTF/Factored results (`bpb=null`, status NOT COMPARABLE).
- RTF source-text reconstruction: NOT SUPPORTED in all RTF/Factored results.
- Factored labeled experimental model-side representation in configs/reports/figures.
- BPT treated as tokenizer-stream dependent.

## Metric validity verdict
No arithmetic corruption detected in checked aggregate recomputations (means/pairwise diffs match). The major risks are **interpretation risks**, not simple addition errors: cross-tokenizer BPT misuse, invalid MBPP baseline, small-n inference, and arm-specific OOV semantics.
