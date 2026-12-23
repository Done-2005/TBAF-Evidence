# Next Actions (minimal, engineering-first)

1. **Stop documentation loop.** Do not reopen Spec A/B, R39-IR-002, or remediation findings. (Done.)
2. **Owner/legal (release/corpus track, can run in parallel):** issue explicit corpus authorship/provenance confirmation, license/permission determination, research-use/redistribution/publication decision, and freeze/change-control owner assignment. Use existing technical evidence (`CORPUS_ORIGIN_ASSESSMENT.md`).
3. **Owner (calibration track, only if calibration is desired):** approve Spec B by exact hash (`4561...`) + CAL-001..008 + runtime freeze acceptance + budget/bindings; then issue explicit bounded calibration authorization. No calibration before that.
4. **Owner (RUN_002/pilot track, only if RUN_002 is desired):** satisfy OD-05/quiet-window/instrumentation-calibration/budget/final bindings/runtime freeze/legal freeze prerequisites, then explicit PILOT/RUN_002 authorization. Not required for Workstream D gate per current D lock.
5. **Shortest route to Workstream D (real-model validation):** prepare one D-gate decision package from existing evidence: confirm A VERIFIED + B/C reviewed or waive C-for-D; fix endpoint/estimand, model identity, full training config, N/seeds, hardware/runtime/determinism policy; approve RTF interchange authority for exact artifact set; resolve/scope semantic equivalence; disposition campaign/config blockers. Then request **separate explicit human D execution authorization**.
6. **Engineering (authorized now, local/read-only):** only static integrity/indexing checks of existing artifacts; no execution, no code/data/spec mutation, no publish.

**No execution readiness or authorization is claimed.**
