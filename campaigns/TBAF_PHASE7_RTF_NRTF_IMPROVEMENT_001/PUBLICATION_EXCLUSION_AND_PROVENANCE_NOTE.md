# Phase 7 Publication Exclusions & Provenance Notice

Per TBAF Phase 8 independent audit finding `DEF-P7-01`, the preserved local files `results/phase7_lm_runs.json` and `PHASE7_SHARED_VALIDATION_RESULTS.json` embedded ``canonical_status: "RTF_V0_3_0_CANDIDATE"` onto the `6` `NRTF_0_2_0_EXACT` entries due to an `"RTF" in arm_id` substring match.
- The local historical files remain unaltered on the research workstation.
- Those two raw JSON files, plus `.pt` model checkpoints (`runs/`) and datasets, are excluded from public upload here to avoid mislabeled NRTF canonical status in public aggregations.
- Corrected Phase 8 downstream LM provenance and clean-room package sources are published under `campaigns/TBAF_PHASE8_FINAL_CLOSURE_001/` and `RTF-NRTF-Tokenizer`.
