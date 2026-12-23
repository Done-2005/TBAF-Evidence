# Phase 5B Decision Rationale (Delegated)

Generated: 2026-12-17T10:11:03
Authority: Owner authorized delegated technical decisions for D1-D22 (2026-12-17). This document records alternatives, selected defaults, assumptions, and limitations. It does not fabricate owner selections.

## D1-D4 Dataset/benchmark
- Selected programming corpus: CodeSearchNet Python (HuggingFace `code_search_net`, config `python`) deterministic streamed subset with manifest hashes. Alternatives: The Stack v2/dedup (gated/very large), StarCoderData (very large), codeparrot-clean (large), MBPP-only (invalid for generalization per Phase 5). Rationale: accessible, documented, code-focused, streamable under 6GB/206GB constraints.
- License/redistribution: record per-sample metadata when available; permissive allowlist for retained publishable training subset (MIT/Apache-2.0/BSD-2/3/ISC/CC0/Unlicense). Raw third-party source not redistributed; publish manifests/hashes/scripts.
- Splits: deterministic hash by repo+path (80/10/10) to reduce repo leakage; dedup by normalized-text SHA-256; contamination exclusion against MBPP/GSM8K test strings. Tokenizer fit on train only.
- MBPP: diagnostic-only (Phase 5 overfit). GSM8K main retained as math dataset (MIT, stable).

## D5-D7 Initialization/metric
- Init: explicit GPT-2-style Normal(0,0.02), residual 0.02/sqrt(2*n_layers), LayerNorm 1/0, tied weights initialized once/shared. Factored value tied to value embedding; type/role untied but explicitly initialized same distribution.
- Determinism: fixed seeds + cudnn deterministic + benchmark off; attempt `use_deterministic_algorithms(True)` with fail-loud disclosure if unsupported (no silent pass).
- BPB: BPE BPB measured. RTF BPB NOT COMPARABLE unless lossless original-byte likelihood mapping proven+tested. NRTF BPB NOT COMPARABLE by default unless separate proof. No proxy.

## D8-D12 Training/stats
- Training: Mode B for programming (best-val checkpoint, fixed cap) ; Mode A+monitoring for GSM8K (fixed 1000). Eval every 100 steps.
- Budgets: GSM8K max_steps 1000; programming max_steps 1500 cap; microbatch 8 grad_accum 4; seq 256; AdamW lr 3e-4 min 3e-5 cosine warmup 10%; wd 0.1 betas 0.9/0.95 eps 1e-8 clip 1.0.
- Seeds: n=10 confirmatory target (staged; extend to 20 only for predeclared primary cells if unresolved). N2 feasibility n=3.
- Primary endpoints: test loss/NLL and tokenizer-stream BPT (descriptive cross-tokenizer, labeled), BPE BPB only for BPE, train-test gap. MDE 0.10 BPT. Holm correction for confirmatory pairwise tests within endpoint family.

## D13-D16 Ablation/resources/publication
- Ablations: A0-A2 core + A3 init-parity factored if compute permits. No A4-A6 by default.
- Resources: RTX 3050 6GB, <=12 GPU-hours, <=15 GB artifacts. Keep best+last checkpoints.
- Publication: evidence-backed claims only; RTF/NRTF separated; no restricted data/secrets; no unsupported NRTF canonical claim.
- No RTF byte-likelihood mapping spike now.

## D17-D22 NRTF
- Candidate: clean-room prototype `nrtf-aww-cleanroom-prototype` 0.1.0 (`nrtf_aww_cleanroom`) in workspace. Original AWW/dev wheel excluded.
- Rights: local research-only; not publicly distributed as package unless cleared (G4 unresolved).
- Scope: N0+N1 now; N2 feasibility small if minimum technical checks pass; N3 blocked unless G1-G8 pass.
- Gates G1-G8 as preregistered; NRTF BPB NOT COMPARABLE by default; reconstruction per contract only.
- NRTF budget <=2 GPU-hours, <=2 GB.
