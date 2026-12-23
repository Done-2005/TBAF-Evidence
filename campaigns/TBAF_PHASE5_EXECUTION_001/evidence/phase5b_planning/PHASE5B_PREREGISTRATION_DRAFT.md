# Phase 5B Preregistration Draft

Generated: 2026-12-17 (planning pass)  
Status: **DRAFT FOR OWNER REVIEW. NO EXECUTION AUTHORIZED.**

## 1. Research questions
- **RQ1:** Under a valid training regime, how do BPE, Flat RTF, and Factored RTF compare on programming and mathematics language modeling when metrics are valid and comparability constraints are enforced?
- **RQ2:** Does Factored RTF differ from Flat RTF after controlling initialization, parameter accounting, and objective reporting?
- **RQ3 (gate):** Can RTF provide a valid original-byte likelihood/BPB mapping? If not, BPB remains NOT COMPARABLE.

## 2. Hypotheses (preliminary; owner confirms)
- **H1 (descriptive):** Token/byte efficiency differs by representation (tokens/byte, sequence length) on the tested datasets.
- **H2 (null/guard):** No byte-comparable RTF-vs-BPE superiority claim is made unless a valid BPB mapping exists.
- **H3 (ablation):** Any Factored-vs-Flat difference is treated as confounded unless it survives explicit init/param/objective controls.

## 3. Arms
- **A0 BPE Baseline** (byte-level; BPB measurable).
- **A1 Flat RTF** (published RTF 0.2.1 atom stream).
- **A2 Factored RTF** (experimental model-side; same atomization as A1).

Optional ablations A3–A6 per `FACTORED_RTF_ABLATION_DESIGN.md` (owner decision).

## 4. Datasets
- **Math:** GSM8K main (MIT), verified provenance/split (retain unless owner changes).
- **Programming:** one large license-clear Python corpus selected/verified by owner (default candidate to verify: BigCode Stack v2/dedup Python subset, permissive-license allowlist). MBPP sanitized retained as diagnostic-only, not primary superiority benchmark.

## 5. Protocols
- Explicit initialization + tie assertions (`INITIALIZATION_CONTROL_PROTOCOL.md`).
- Training/generalization + overfitting rules (`TRAINING_AND_GENERALIZATION_PROTOCOL.md`).
- Byte metric gate (`BYTE_LEVEL_METRIC_FEASIBILITY.md`): RTF BPB NOT COMPARABLE unless proof passes.
- Statistical plan (`STATISTICAL_POWER_ANALYSIS.md`): target n=20/cell (or staged 10→20), pre-registered primary endpoints, Holm correction for confirmatory pairwise tests.

## 6. Model/parameter rules
- Report trainable/non-embedding/embedding params per arm.
- Keep within preregistered tolerance (default +/-1%) or document unavoidable vocabulary-driven deviation.
- Any width/depth change for parameter matching must be preregistered.

## 7. Metrics

**Primary (confirmatory, only where valid):** BPE BPB (BPE only); validation/test NLL in declared unit; preregistered downstream metric if added.

**Descriptive:** tokenizer-stream BPT (non-byte-comparable cross-arm), tokens/byte, OOV (arm-specific proxy), structured round-trip, source round-trip by contract, runtime/memory.

**Forbidden:** RTF BPB unless proven; RTF source-text reconstruction claim; superiority claim from MBPP overfit regime; confirmatory claim from underpowered n.

## 8. Integrity / reproducibility
- Immutable run matrix; per-run config/log/result/checkpoint hash.
- No silent reruns; failure taxonomy.
- Independent recomputation of aggregates.
- Environment pinning and determinism log.
- Versioned figure traceability repair (no overwrite).

## 9. Stop/invalidity conditions
- Test leakage or selection leakage -> run/campaign invalid.
- RTF BPB mapping unproven -> NOT COMPARABLE.
- Baseline overfit above preregistered threshold -> regime invalid for superiority claim.
- Missing init/tie assertions or missing logs -> run invalid.

## 10. Owner decisions required before execution
See `OPEN_OWNER_DECISIONS.md`.
