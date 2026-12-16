# Phase 5 Open Issues / Blocking Decisions (DRAFT)

**Training status:** TRAINING NOT AUTHORIZED. TRAINING NOT STARTED. NO EXPERIMENTAL RESULTS GENERATED.

## Blocking (must resolve before prereg lock/training)

1. **Factored RTF combination rule (owner approval):** sum vs concat+projection for type/role/value embeddings; confirm factor decomposition granularity and parameter accounting.
2. **BPB validity for RTF arms:** determine whether a mathematically valid, documented mapping from RTF atom likelihood to original UTF-8 bytes exists. If not, BPB must be `NOT COMPARABLE` for Flat RTF and Factored RTF.
3. **RTF source-text reconstruction:** current contract is NOT SUPPORTED. Decide whether to (a) report NOT SUPPORTED, or (b) add a separate experimental wrapper/sidecar with measured storage overhead (not attributed to original tokenizer). No silent wrapper.
4. **Programming dataset selection:** owner-approved dataset/license/version/split.
5. **Mathematics dataset selection:** owner-approved dataset/license/version/split.
6. **Per-arm 5M±1% locked configs:** recompute after dataset vocab/factor vocab known.
7. **Final locked preregistration:** lock config + SHA-256 only after 1–6 resolved.

## Non-blocking but required before execution
- Implement BPB byte-denominator accounting and scoring-mask checks.
- Implement structured-RTF and source-text reconstruction evaluators.
- Implement 3-arm parity runner/config/schema.
- Confirm NVML/GPU utilization availability (else NOT MEASURED).
- Confirm Git LFS/Release plan for checkpoints.
