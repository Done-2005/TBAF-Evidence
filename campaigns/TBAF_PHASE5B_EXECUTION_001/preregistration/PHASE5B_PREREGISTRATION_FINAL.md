# PHASE 5B PREREGISTRATION (FINAL)

Generated: 2026-12-17T10:11:03
Campaign: PHASE5B_EXECUTION_001
Status: FROZEN FOR EXECUTION
Owner authorization: Owner authorized Phase 5B and delegated technical decisions D1-D22 (2026-12-17). This preregistration records delegated technical defaults/evidence-based selections; it does not fabricate owner-made technical choices.

## 1. Scope
Includes both RTF and NRTF tracks, separately identified. Phase 5 preserved untouched.

## 2. Arms
- A0 BPE baseline (byte-level, BPB measurable)
- A1 Flat RTF (published RTF 0.2.1 atom stream; no package modification)
- A2 Factored RTF (experimental model-side; same atomization as A1)
- A3 Factored RTF init-parity ablation (optional)
- N0 NRTF validation gate package
- N1 NRTF feasibility characterization (non-canonical)
- N2 NRTF prototype LM feasibility (non-canonical, conditional; n=3 feasibility only)
- N3 NRTF comparative (BLOCKED unless G1-G8 pass)

## 3. Datasets
- Math primary: GSM8K main (MIT). Train/val/test = train split deterministic 90/10 carve (seed 20261221) + official test. Tokenizer fit on train only.
- Programming primary: CodeSearchNet Python deterministic streamed subset (HF `code_search_net`, python). Deterministic hash split by repo+path (80/10/10), dedup by normalized text SHA-256, permissive-license allowlist for retained publishable subset, contamination exclusion vs MBPP/GSM8K test. Tokenizer fit on train only.
- MBPP sanitized: diagnostic-only (no superiority claim).

## 4. Initialization
Explicit GPT-2-style: Normal(0,0.02) embeddings/linears; residual projections 0.02/sqrt(2*n_layers); LayerNorm 1/0. Tied weights shared and initialized once. BPE/Flat: lm_head tied to tok_emb. Factored: value_head tied to value_emb; type/role heads untied but explicitly initialized. Pre-train tie/data_ptr assertions and init stats logged. No silent second init.

## 5. Determinism
Seeds fixed (python/random/numpy/torch/cuda). cudnn.deterministic=True, benchmark=False. Attempt torch.use_deterministic_algorithms(True) with fail-loud disclosure if unsupported.

## 6. Training/eval
Mode B for programming (best-val checkpoint, max_steps 1500 cap, eval every 100). Mode A+monitoring for GSM8K (max_steps 1000, eval every 100). AdamW lr 3e-4 min 3e-5 cosine, warmup 10%, wd 0.1, betas (0.9,0.95), grad_clip 1.0, microbatch 8 grad_accum 4, seq 256. Test used once for final evaluation.

## 7. Metrics
Primary (where valid): BPE BPB (BPE only), test/train NLL (nats/token), overfit gap. Descriptive: tokenizer-stream BPT (cross-tokenizer non-byte-comparable), tokens/byte, OOV, round-trip per contract, runtime/memory. Forbidden: RTF BPB unless proven lossless byte-likelihood mapping; NRTF BPB by default NOT COMPARABLE; RTF source-text reconstruction; NRTF canonical/superiority claims without G1-G8.

## 8. Statistics
Core confirmatory target n=10 seeds/cell (staged to 20 only for predeclared primary cells if unresolved). N2 feasibility n=3. Per-seed raw values + mean/SD/95% CI. Holm correction for confirmatory pairwise tests within endpoint family. MDE 0.10 BPT. No optional stopping.

## 9. NRTF gates
N3 comparative blocked unless G1-G8 pass (canonical spec, stable identity/version, reproducible packaging, rights clearance, correctness, OOV/reconstruction, external-corpus validation, reproducible benchmark). N0/N1 authorized. N2 authorized conditionally (non-canonical feasibility).

## 10. Integrity
Immutable run matrix/config hashes, per-run logs/results/checkpoints/hashes, failure/retry ledger, independent aggregate recomputation, final audit.

## 11. Publication
Evidence-backed only. RTF/NRTF separated. No restricted datasets/secrets/rights-uncleared packages. Large checkpoints via LFS/Releases if used; actual download+SHA256 verification required.

## 12. Deviations
Any deviation logged with reason, previous/new setting, timestamp, impact.
