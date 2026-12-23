# Endpoint and Estimand Proposal (D-REQ-005)

**Date:** 2026-12-12
**Status:** PROPOSAL FOR OWNER APPROVAL — NOT APPROVED

## Problem
D gate requires primary endpoint/estimand fixed and approved (CAM-ENDPOINT UNRESOLVED_BLOCKING). No existing endpoint/estimand lock found.

## Option A (recommended, smallest defensible)

- **Primary endpoint:** token-level cross-entropy loss on a fixed, hash-manifested held-out evaluation split (report loss and perplexity = exp(loss) as derived). 
- **Measurement:** per run (tokenizer x seed), same eval split, same decode/eval procedure; record loss curve, final/best-by-rule eval loss, perplexity, tokens/sec, peak memory.
- **Estimand:** paired within-seed difference `delta_s = metric_nrtf_s - metric_rtf_s` for each seed s, under identical model/config/data/runtime/seed policy except tokenizer pipeline.
- **Aggregation:** report per-seed values and descriptive mean/median/min/max of delta; **no confirmatory hypothesis test claim at N=3**.
- **Interpretation boundary:** descriptive evidence of direction/magnitude under controlled conditions only; no causal superiority claim unless tokenizer/data/integration/config defects ruled out per protocol.

## Option B (task metric, higher burden)

- Primary endpoint = a specific downstream task accuracy/F1/etc. on a fixed benchmark.
- Requires: benchmark selection, licensing/manifest, scoring code, task-specific validity review. Higher risk of confounds.

## Option C (defer D until endpoint designed with task owner)

- Blocks D entry; appropriate if no task-agnostic loss comparison is acceptable.

## Recommendation

Option A. It is directly measurable, low integration ambiguity, and compatible with the D protocol's causal-attribution rules. Owner must approve or replace.

## Owner decision required

- [ ] Approve Option A as written
- [ ] Approve Option A with modifications (specify)
- [ ] Choose Option B (specify task/metric/dataset)
- [ ] Other (specify)
