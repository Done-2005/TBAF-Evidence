# Unresolved Issues (DRAFT)

**Training:** NOT AUTHORIZED / NOT STARTED. **Inference/Benchmarks:** NOT STARTED. **Experimental results:** NONE.

## Unresolved (blocking prereg lock)
1. **D1 Factored RTF combination rule** — owner approval needed (recommend summation). Final factor vocab/param accounting pending.
2. **D2 BPB validity for RTF arms** — no documented lossless atom->UTF-8-byte likelihood mapping found. Default recommendation: mark NOT COMPARABLE for Flat/Factored RTF.
3. **D3 RTF source-text reconstruction** — contract is NOT SUPPORTED; owner must accept contract-honest reporting (or separately preregister sidecar component).
4. **D4 Programming dataset** — no local prepared dataset; license/version/redistribution not verified in-session (web search HTTP 402). Owner selection required.
5. **D5 Mathematics dataset** — same as D4.
6. **D6 5M±1% final configs** — tentative computed; must be recomputed/locked after D1/D4/D5.
7. **D7 Preregistration lock** — blocked by D1–D6.

## Additional technical checks required before execution (post-approval)
- Verify identical atom records for Flat RTF vs Factored RTF input path.
- Verify BPE exact source-byte round-trip on held-out samples.
- Extract actual factor vocab sizes from train split.
- Implement/verify BPB denominator and scoring-mask logic.
- Confirm deterministic config hashing and manifest tooling.
- Confirm Git LFS/Release mechanism for checkpoints.

## Evidence limitations
- Dataset license facts not live-verified in this session (web search tool returned HTTP 402). All dataset recommendations are provisional pending authoritative verification.
