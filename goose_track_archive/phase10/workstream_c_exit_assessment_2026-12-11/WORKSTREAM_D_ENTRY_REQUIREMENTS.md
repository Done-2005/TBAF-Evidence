# Workstream D Entry Requirements (Shortest Route)

**Status:** Decision-oriented read-only assessment. No execution authorization granted/implied.

## Controlling records (used)
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/planning/WORKSTREAM_DEPENDENCY_MAP.md` (`68c3d27d79a82749e94f3e2b12417f0a7c50b069054fe25463c0b03cab0f2227`)
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/planning/REAL_MODEL_VALIDATION_PROTOCOL.md` (`94ad3d873c6f457776cb9ea468442c38840727fce9d46a06fd41937f7fa0c540`)
- `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/planning/pre_execution_locks/REAL_MODEL_VALIDATION_GATE_LOCK.json` (`8980041eae6269d3cb28bfec46b2e43011c4de2eb71719f9e540fc7168d7e657`)
- C-R3.9 controlling/superseding remediation records (documentary). 

## Separation of requirements

### A) Calibration (bounded live calibration) — NOT required by D gate, but has its own blockers
Required before any bounded live calibration execution (all still unresolved as formal/authorized):
- CAL-SPEC approval by exact hash (Spec B selected technical baseline pending formal approval: `4561a3ed...`, 16259 B).
- CAL-001..CAL-008 formal decisions.
- Runtime freeze/accepted-risk decision.
- Calibration budget + prelaunch bindings (scope-limited as needed).
- Corpus legal/provenance/freeze decisions where required by approval package.
- Explicit bounded calibration authorization (currently NOT_AUTHORIZED).
- Measurement preconditions only when authorized: instrumentation calibration capture, etc.

### B) RUN_002 / pilot — separate path, NOT required by D gate
Required before RUN_002/pilot (controlling C-R3.9/preflight records): OD-05 numeric values (`probe_interval_n`,`r_max`,`wall_time_cap_s` still UNSET), quiet-window/background-load evidence, instrumentation calibration evidence, pilot variance/resource budget, runtime freeze acceptance, corpus/workload license+manifest freeze/clearance as applicable, final prelaunch bindings/controlling lock complete, separate explicit PILOT/RUN_002 authorization (NOT_GRANTED/NONE). R39-IR-002 is already closed-bounded with disclosed residual limitation (do not reopen).

### C) Bounded real-model validation (Workstream D) — actual gate
Per `REAL_MODEL_VALIDATION_GATE_LOCK.json` / protocol / dependency map, hard gates before D execution:
1. Workstream A VERIFIED for both tokenizers.
2. Workstream B evidence reviewed.
3. Workstream C evidence reviewed **or explicit waiver recorded**.
4. All campaign/config blockers dispositioned.
5. Primary endpoint/estimand fixed and approved.
6. Hardware/runtime/determinism policy fixed and recorded.
7. RTF interchange authority approved for exact artifact set.
8. Semantic equivalence (historical vs regenerated interchange) resolved or explicitly scoped out.
9. Separate explicit human authorization for D execution with fixed N/seeds/model/config.

**Important:** Calibration, QW, OD-05, RUN_002, and pilot are not listed as D prerequisites by the D gate lock. They remain blocked/unauthorized on their own tracks.

### D) Final release — separate, stricter on legal/publication
- A-C evidence packaged; D only if training claims are made.
- Legal/license/redistribution/publication decisions required before any external publication/release claims.
- No publish/push/claim without explicit authorization.

## Shortest route to Workstream D (engineering-first)

1. **Owner decision (single gate review):** confirm A is VERIFIED and B/C evidence reviewed (or record explicit C waiver limited to D). This is an evidence-review decision, not new experimentation.
2. **Owner/technical decision package for D (minimal):** fix primary endpoint/estimand; fix model identity + full training config + seed list/N + hardware/runtime/determinism policy; approve RTF interchange authority for exact artifact set; resolve/scope semantic equivalence. (Can be compiled from existing artifacts; requires owner approval.)
3. **Disposition campaign/config blockers** referenced by D gate/risk register (documentary disposition record, evidence-backed).
4. **Separate explicit human authorization for D execution** naming the fixed config/seeds/model/artifacts/stop criteria/reviewer. No execution before this.

## Independently executable engineering work (no authorization boundary violation)

Can proceed now (read-only/local, no execution/calibration/QW/OD-05/benchmark/RUN_002/pilot/training/inference/publication):
- Verify hashes/manifests for A/B/C/D-gate input artifacts (static integrity checks).
- Assemble an exact D-gate input index (paths+SHA-256) from existing evidence (additive record only) to reduce owner review friction.
- Confirm local presence/readability of tokenizer packages, corpus, and stage_d interchange artifacts referenced by A/B evidence (no mutation, no training).
- Identify missing D-specific fields (endpoint/estimand, model/config/seeds/N, interchange authority target hash) as a checklist for owner decision.

Must NOT proceed without explicit authorization: any calibration/QW/OD-05/RUN_002/pilot/benchmark/training/inference, dataset/model/code mutation, package rebuild, dependency/env changes, Git publish/push.

## Bottom line

**Workstream D is not execution-ready.** The shortest compliant route is a D-specific owner review/authorization decision over existing A/B/C evidence plus fixed D execution parameters; it does **not** require completing RUN_002 calibration/quiet-window/OD-05 first unless the owner chooses to make them prerequisites.
