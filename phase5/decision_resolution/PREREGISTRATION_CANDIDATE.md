# Phase 5 Preregistration Candidate (DRAFT)

**PREREGISTRATION: DRAFT / AWAITING OWNER APPROVAL**  
**TRAINING: NOT AUTHORIZED**  
**TRAINING: NOT STARTED**  
**INFERENCE: NOT STARTED**  
**BENCHMARKS: NOT STARTED**  
**EXPERIMENTAL RESULTS: NONE**

This document is a preregistration candidate only. It MUST NOT be treated as locked until all owner decisions (D1–D7) are approved and a locked config SHA-256 is issued.

## 1. Study identity
- Project: RTF / TBAF Phase 5
- Prior planning package: `TBAF-Evidence/phase5/planning/` commit `ffc684cc2b66610883cf465de17c61a116ba033d`
- This package: `TBAF-Evidence/phase5/decision_resolution/` (draft decision/prereg candidate)

## 2. Arms (identities fixed; Arm C design pending approval)
- **Arm A — BPE Baseline:** byte-level BPE reference, `tokenizer_adapters/vendor/bpe_tokenizer.py`, v1.0.0, SHA-256 `f454c166d60b15fe2909008d60886dd4674de6749428a26fbbe4b0de7b42e0ca`.
- **Arm B — Flat RTF:** existing published RTF 0.2.1, `rtf.RTFTokenizer(kind='atoms')`, flat `[T,R,V]` atom-ID stream, one vocab/one embedding space, wheel SHA-256 `143e77ba1f5c1991e39afd3abf900a04b0bfae8d311f1cd80b5152d33cc79945`.
- **Arm C — Factored RTF — Experimental Model-Side Representation:** same underlying RTF atomization/atom records as Arm B; model-side Type/Role/Value factor embeddings; combination rule **TBD by owner (recommended summation)**. NOT an existing released tokenizer/product. No canonical RTF code change.

## 3. Datasets (pending owner approval)
- Programming: TBD (recommended: license-filtered Python source subset preferred; MBPP narrow-scope pilot alternative) — no download.
- Mathematics: TBD (recommended: GSM8K initial candidate; MATH alternative) — no download.
- Identical underlying train/val/test docs per dataset across all 3 arms. Train-only tokenizer fitting. Held-out test bytes preserved.

## 4. Model budget
- Target 5,000,000 trainable parameters ±1% (4,950,000–5,050,000).
- Tentative: BPE 5,013,376 (d=320,l=4,ffn=1024,ctx=256,vocab2048); Flat RTF 4,982,528 (d=224,l=8,ffn=768,ctx=256,vocab2430). Factored RTF TBD after D1/factor vocabs.
- All factor embeddings/projections included.

## 5. Metrics
- **BPB:** primary intended; **NOT COMPARABLE for Flat RTF/Factored RTF by default** unless lossless byte-likelihood mapping demonstrated. BPE BPB only with documented mapping.
- **BPT:** tokenizer-stream-dependent, reported for all.
- **OOV/unknown:** counts/rates/policy/fallback/denominators reported for all.
- **Reconstruction:** structured atom reconstruction (RTF) and source-text UTF-8 byte reconstruction (all) reported separately as EXACT/LOSSY/NOT SUPPORTED/NOT MEASURED. No % for unsupported.
- **Efficiency/compute:** tokens/byte, seq lengths, vocab/factor vocab, embedding/projection params, latency, wall-clock, step time, tokens/s, bytes/s, peak alloc/reserved VRAM, GPU-hours.

## 6. Campaign
- 3 arms × 2 datasets × 5 seeds = 30 runs.
- Seeds: `[20261221,20261222,20261223,20261224,20261225]` (proposed).
- Same 5-seed schedule across arms per dataset.

## 7. Statistics
- Per-seed values, mean, sample std, 95% CI (bootstrap primary + t sensitivity), pairwise diff vs BPE, Hedges' g (small-n caveat).
- Missing-run/exclusion rules documented; no silent substitution.

## 8. Evidence/publication
- New versioned evidence only; preserve frozen/history. No force-push.
- Model checkpoints/configs/cards/hashes/manifests required after approved execution.
- Charts: 20 planned figures in existing Downloads workspace; SVG + 300-DPI PNG + source data; no fake charts.

## 9. Lock conditions (all required before lock)
D1–D6 owner-approved; datasets/licenses verified; factor vocabs measured; final per-arm configs hashed; BPB comparability rule accepted; prereg config SHA-256 published.

## 10. Hold
No training, no inference, no benchmarks, no dataset download, no package install, no GPU workload, no checkpoint, no canonical RTF code change, no frozen evidence modification.
