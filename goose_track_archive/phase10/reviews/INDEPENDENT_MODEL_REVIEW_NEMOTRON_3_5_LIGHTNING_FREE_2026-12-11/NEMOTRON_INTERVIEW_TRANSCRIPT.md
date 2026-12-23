# Nemotron Independent Reviewer Interview Transcript

- Review: INDEPENDENT_MODEL_REVIEW_NEMOTRON_3_5_LIGHTNING_FREE_2026-12-11
- Provider: openrouter (OpenRouter)
- Model: openrouter/nvidia/nemotron-3.5-lightning:free (self-reported in response; matches session model)
- Subagent session: ses_d9d2b3103ffe6G80qlt1MEbyxF
- Parent session: ses_e041f4aa2ffeX7nvE8Fnz8YZlH
- Invocation status: COMPLETED (single invocation; no retries; no fallback)
- Retrieved from local OpenCode session DB: C:\Users\Done m s\.local\share\opencode\opencode.db (read-only query)
- Message timestamps (ms epoch as stored): user created 1796954443580; assistant created 1796954443593, firstToken 1796954445614, completed 1796954536664; idle outcome succeeded
- Token/cost metadata (session record): input 8053, output 6785, reasoning 2135, cache read/write 0, cost 0
- Independence note: This was a prior independent subagent interview. The exact original question/package was preserved in the session record (prompt below) but no standalone evidence package manifest was found in the workspace outside the session DB; this limitation is recorded.

## Prompt / evidence package
See `PROMPT_SENT_TO_NEMOTRON.txt` and `METADATA.json`.

## Complete model response (verbatim)

Model ID: nvidia/nemotron-3.5-lightning:free | Provider: openrouter | Independent review: YES (self-reported)

---

### 1. Overall assessment of the RTF/NRTF research project

Based on the supplied context, the project exhibits a strong emphasis on process, documentation, and formal artifact management (SHA-256 hashes, calibration spec drafts, lock records) but lacks any authorized execution. The Phase 10 workstreams A/B/C exist, with Workstream C focused on calibration/readiness, while Workstreams D/E are NOT_STARTED. Critically, no calibration, QW, benchmark, RUN_002, pilot, training, or inference has been authorized—status is NO_NEW_FORMAL_APPROVALS; CALIBRATION_EXECUTION_NOT_AUTHORIZED. PILOT_AUTHORIZATION=NOT_GRANTED and RUN_002_AUTHORIZATION=NONE. The project appears to be in a design/artifacts phase rather than an execution phase. There is a significant gap between the documented technical decisions (CAL-001..CAL-008 reconciled technically) and their approval status (original protocol-owner register remains PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION). The calibration spec draft exists but is explicitly DRAFT, NOT APPROVED, NOT EXECUTION AUTHORIZATION. In summary: the project has substantial process infrastructure but zero authorized execution ready to build upon.

[SUPPLIED FACT] Phase 10 workstreams A/B/C exist; D/E are NOT_STARTED. Workstream C is calibration/readiness-focused.
[SUPPLIED FACT] STATUS: NO_NEW_FORMAL_APPROVALS; CALIBRATION_EXECUTION_NOT_AUTHORIZED.
[SUPPLIED FACT] PILOT_AUTHORIZATION=NOT_GRANTED; RUN_002_AUTHORIZATION=NONE.
[SUPPLIED FACT] CALIBRATION_EXECUTION_NOT_AUTHORIZED; no calibration/QW/benchmark/RUN_002/pilot/training/inference has been authorized.
[SUPPLIED FACT] CAL-001..CAL-008 reconciled technically but original protocol-owner register remains PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION.
[SUPPLIED FACT] Calibration spec draft is DRAFT, NOT APPROVED, NOT EXECUTION AUTHORIZATION.
[SUPPLIED FACT] Runtime is NOT frozen/approved (bare-metal non-immutable; no approved RUN_002 lock/image digest/wheel-origin hashes/standalone CUDA toolkit/full thermal telemetry).
[SUPPLIED FACT] Corpus technical identity verified but legal/provenance/use/redistribution/freeze-owner clearance is PENDING (NOT CLEARED).

---

### 2. Copy-3 architecture technical coherence

The supplied context states the canonical tokenizer architecture is "RTF Copy-3" but explicitly notes: "treat architecture details as needing evidence from supplied docs; do not assume internals beyond what is provided." No detailed architecture internals are supplied in the context packet. Therefore, I cannot assess technical coherence from the available evidence. I would need to see the Copy-3 architecture specification, token stream design, cross-domain behavior boundaries, occurrence/provenance layers, and how the architecture addresses OOV/UNK tokens, tokenization boundaries, and frozen-spec compliance. Without these details, any assessment of strengths/weaknesses would be speculative.

[SUPPLIED FACT] Canonical tokenizer architecture stated as "RTF Copy-3"; architecture details need evidence from supplied docs.
[SUPPLIED FACT] "do not assume internals beyond what is provided" — no internals are provided in the context.

[ASSUMPTION] The Copy-3 architecture is presumed to follow the general Copy-3 paradigm (copy+replacement mechanisms, token stream handling) but this is unverified.

[OPINION/INFERENCE] Without supplied internals, I cannot determine if the architecture is coherent or what its strengths/weaknesses are.

---

### 3. Biggest tokenizer correctness and package/provenance risks

Several significant risks emerge from the supplied context:

- **Provenance/legal risk**: Corpus technical identity is verified (hashes, builder hash, deterministic synthetic/local origin), but legal/provenance/use/redistribution/freeze-owner clearance is PENDING (NOT CLEARED). The synthetic/local declaration is explicitly not legal clearance.
- **Runtime integrity risk**: Runtime is NOT frozen/approved—bare-metal non-immutable, no approved RUN_002 lock/image digest/wheel-origin hashes, no standalone CUDA toolkit, no full thermal telemetry. This means any package could drift undetected.
- **Tokenizer correctness risk**: Without frozen/runtime approval, there is no guaranteed baseline for correctness. The "read-only capture" improved runtime evidence but this is not equivalent to freezing/approval.
- **Package origin risk**: No wheel-origin hashes are approved, meaning installed packages could differ from intended builds.

[SUPPLIED FACT] Corpus technical identity verified but legal/provenance/use/redistribution/freeze-owner clearance is PENDING (NOT CLEARED).
[SUPPLIED FACT] Synthetic/local declaration is not legal clearance.
[SUPPLIED FACT] Runtime is NOT frozen/approved (bare-metal non-immutable; no approved RUN_002 lock/image digest/wheel-origin hashes/standalone CUDA toolkit/full thermal telemetry).

[OPINION/INFERENCE] The absence of frozen runtime hashes and pending legal clearance represents the most significant package/provenance risks. Without these, there is no verified baseline for correctness or distribution.

---

### 4. Benchmarking/statistical methods defensibility

The supplied context references two anchoring artifacts: the controlling benchmark lock C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5, and run002_drift.py SHA-256 abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70 (both marked unchanged). However, the context provides no details about the benchmarking methodology, statistical methods, drift detection criteria, or what C-R3.9/run002_drift concepts actually entail beyond their hash identifiers. No evidence is supplied about p-values, confidence intervals, effect sizes, test design, or validation procedures. Therefore, I cannot assess defensibility.

[SUPPLIED FACT] C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK SHA-256 9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5 (unchanged).
[SUPPLIED FACT] run002_drift.py SHA-256 abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70 (unchanged).

[OPINION/INFERENCE] The hashes alone are insufficient to judge methodological defensibility. The concepts of "controlling benchmark lock" and "drift" suggest a focus on reproducibility and stability monitoring, but without methodology details, no assessment is possible.

[MISSING EVIDENCE] Benchmark design, statistical methods, drift thresholds, power analysis, test-retest reliability, external validation—none are supplied.

---

### 5. Workstream C calibration design sufficiency

Workstream C is calibration/readiness-focused. A bounded calibration execution spec draft exists (BOUNDED_CALIBRATION_EXECUTION_SPEC_DRAFT.md, SHA-256 4561a3edfe2b37f3e5bc7482f870f4b518cced7d20944fa36dc3378fd653f570) but is explicitly DRAFT, NOT APPROVED, NOT EXECUTION AUTHORIZATION. The reconciliation of CAL-001..CAL-008 was technical (addendum), not formal approval. Bounded live PDH/GPU/scheduler smokes passed, but these are "bounded smokes only, not calibration/QW/benchmark authorization." The spec includes values like: standard 3 runs × 120 samples × 1.0s (360); 2×60 = REDUCED_CONFIDENCE only, never standard PASS; 0 missing clock timestamps; timing gap if abs(tick_delta_s)>0.100s with at most 1 gap/run allowed only if abs(tick_delta_s)<=0.250s and cause recorded; p95 abs tick_delta <=0.100s; max abs tick_delta <=0.250s; overhead p95<=200ms max<=500ms; CAL-008 invalidation rules; max_tick_delta_s=0.100s is calibration-scope only, conditional on formal approval (does not amend C-R3.9 lock).

Concerns: The spec is not approved; "REDUCED_CONFIDENCE only, never standard PASS" for the 2×60 variant; max_tick_delta_s=0.100s is calibration-scope only and conditional on formal approval; the bounded smokes do not constitute calibration authorization. Overlooked items might include: real-world thermal variation not captured in smokes, long-term drift beyond smoke duration, corner-case clock sync failures, and the gap between bounded smokes and actual execution authorization.

[SUPPLIED FACT] Workstream C is calibration/readiness-focused.
[SUPPLIED FACT] Bounded calibration execution spec draft exists (DRAFT, NOT APPROVED, NOT EXECUTION AUTHORIZATION).
[SUPPLIED FACT] CAL-001..CAL-008 reconciled technically but original protocol-owner register remains PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION.
[SUPPLIED FACT] Bounded live PDH/GPU/scheduler smokes passed (evidence package workstream_c_pdh_path_correction manifest d147d9a2b924dc5c215f057e10ede3ebe50ee8663eeb09cb1795377d915ba503). These are bounded smokes only, not calibration/QW/benchmark authorization.
[SUPPLIED FACT] Spec values: 3×120×1.0s (360); 2×60 = REDUCED_CONFIDENCE only, never standard PASS; 0 missing clock timestamps; timing gap if abs(tick_delta_s)>0.100s with at most 1 gap/run allowed only if abs(tick_delta_s)<=0.250s and cause recorded; p95 abs tick_delta <=0.100s; max abs tick_delta <=0.250s; overhead p95<=200ms max<=500ms; CAL-008 invalidation rules; max_tick_delta_s=0.100s is calibration-scope only, conditional on formal approval (does not amend C-R3.9 lock).

[OPINION/INFERENCE] The calibration design has structure but is far from execution authorization. The "REDUCED_CONFIDENCE only, never standard PASS" designation for the 2×60 variant is a meaningful constraint. The conditional nature of max_tick_delta_s=0.100s (calibration-scope only, pending formal approval) suggests the design remains provisional. The bounded smokes passing is positive but does not authorize calibration execution.

[MISSING EVIDENCE] Real-world thermal/load variation evidence, long-duration drift data, corner-case validation, formal approval pathway, legal clearance for calibration execution.

---

### 6. Over-investment in documentation/process vs. actual research progress

The supplied context overwhelmingly documents process, hashes, spec drafts, and approval statuses—but zero items have authorization for execution. The project maintains an elaborate system of SHA-256 locks, calibration spec drafts, protocol-owner registers, and formal approval records, yet every execution-related item (pilot, RUN_002, calibration, QW, benchmark, training, inference) is explicitly NOT authorized or NOT GRANTED. The ratio appears heavily skewed toward process documentation at the expense of actual research progress. However, this may reflect a deliberate phase-gate approach where documentation precedes execution, or it may represent documentation for documentation's sake. The context does not clarify whether the extensive documentation is enabling progress or obstructing it.

[SUPPLIED FACT] Extensive documentation of locks, specs, hashes, approval registers, and statuses.
[SUPPLIED FACT] Zero execution items authorized (PILOT_AUTHORIZATION=NOT_GRANTED, RUN_002_AUTHORIZATION=NONE, CALIBRATION_EXECUTION_NOT_AUTHORIZED, Workstream D/E NOT_STARTED).
[SUPPLIED FACT] NO_NEW_FORMAL_APPROVALS status.

[OPINION/INFERENCE] The evidence strongly suggests over-investment in documentation/process relative to authorized research progress. The project appears to be in a prolonged pre-execution phase with elaborate but non-authorized artifacts. However, this assessment may reflect the snapshot provided; the documentation could be necessary preparatory work.

---

### 7. Unresolved blockers: critical vs. administrative

**Genuinely critical blockers** (prevent any authorized execution):

- **No formal approvals entered**: STATUS NO_NEW_FORMAL_APPROVALS; CALIBRATION_EXECUTION_NOT_AUTHORIZED. Without approvals, no execution can proceed.
- **Legal/provenance clearance PENDING**: Corpus legal/provenance/use/redistribution/freeze-owner clearance is PENDING (NOT CLEARED). This is a prerequisite for lawful operation.
- **Runtime not frozen/approved**: Bare-metal non-immutable; no approved RUN_002 lock/image digest/wheel-origin hashes/standalone CUDA toolkit/full thermal telemetry. Any execution would lack a verified baseline.
- **PILOT_AUTHORIZATION=NOT_GRANTED**: Pilot execution cannot proceed.
- **RUN_002_AUTHORIZATION=NONE**: Core benchmark/run authorization missing.

**Administrative blockers** (process/organizational, not fundamentally technical):

- **Formal approval records exist but lack authentic human/legal signatures**: Records prepared but no authentic human/legal approvals entered.
- **Calibration spec draft exists but not approved**: Draft is DRAFT, NOT APPROVED, NOT EXECUTION AUTHORIZATION.
- **Workstream D/E NOT_STARTED**: These workstreams cannot begin without prior completion/authorization of A/C.

[SUPPLIED FACT] STATUS: NO_NEW_FORMAL_APPROVALS; CALIBRATION_EXECUTION_NOT_AUTHORIZED.
[SUPPLIED FACT] PILOT_AUTHORIZATION=NOT_GRANTED; RUN_002_AUTHORIZATION=NONE.
[SUPPLIED FACT] Legal/provenance/use/redistribution/freeze-owner clearance is PENDING (NOT CLEARED).
[SUPPLIED FACT] Runtime is NOT frozen/approved (bare-metal non-immutable; no approved RUN_002 lock/image digest/wheel-origin hashes/standalone CUDA toolkit/full thermal telemetry).
[SUPPLIED FACT] No authentic human/legal approvals entered; records prepared but not authenticated.
[SUPPLIED FACT] Calibration spec draft is DRAFT, NOT APPROVED, NOT EXECUTION AUTHORIZATION.
[SUPPLIED FACT] Workstream D/E remain NOT_STARTED.

---

### 8. Engineering/research approach changes

If I were to redesign the approach based on the supplied context:

1. **Secure execution authorization before deepening documentation**: The project should resolve the approval gap (NO_NEW_FORMAL_APPROVALS) before investing further in spec drafts and hashes that cannot be operationalized. The current cycle of drafting → reconciling → not approving → drafting again is wasteful.

2. **Formalize the approval pathway**: The protocol-owner register being PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION suggests a broken approval process. A clear gate from proposal → technical reconciliation → formal human/legal approval → execution authorization is needed.

3. **Freeze the runtime early**: The runtime being non-immutable with no approved hashes is a fundamental risk. A runtime freeze with full thermal telemetry, wheel-origin hashes, and CUDA toolkit specification should precede or accompany calibration work.

4. **Address legal/provenance clearance in parallel**: The PENDING legal/provenance clearance is a showstopper that should not be left as an afterthought. This needs active resolution, not just declaration.

5. **Distinguish bounded smokes from authorized calibration**: The workstream C smokes should be clearly labeled as such—not conflated with authorized calibration. The spec should explicitly state what execution requires beyond the smokes.

6. **Limit documentation to what enables execution**: Every spec, hash, and record should be traceable to enabling some authorized execution. If a documentation element cannot trace to an authorized step, its value is questionable.

[OPINION/INFERENCE] The current approach creates a documentation-heavy but execution-starved environment. The cycle of technical reconciliation without formal approval, and draft specs without execution authorization, appears circular.

---

### 9. Next three project milestones (realistic, evidence-gated)

Given the constraints (NO_NEW_FORMAL_APPROVALS, CALIBRATION_EXECUTION_NOT_AUTHORIZED, pending legal clearance, runtime not frozen), realistic milestones must be evidence-gated and incremental:

**Milestone 1**: Obtain formal human/legal approvals for calibration execution. Evidence: signed approval records entering the protocol-owner register, changing STATUS from NO_NEW_FORMAL_APPROVALS to include approved calibration execution. This gates all subsequent execution.

**Milestone 2**: Resolve legal/provenance clearance for the corpus/workload. Evidence: completed freeze-owner clearance, validated use/redistribution permissions, documented legal clearance (not just synthetic/local declaration). This gates corpus-dependent work.

**Milestone 3**: Freeze and hash the runtime environment with approved digests (RUN_002 lock/image digest, wheel-origin hashes, CUDA toolkit specification, thermal telemetry baseline). Evidence: approved SHA-256 hashes for all runtime components, updating the C-R3.9-CONTROLLING-BENCHMARK-PLAN-LOCK or creating a successor with execution authorization.

Each milestone must be evidence-gated—the next cannot begin until the prior's evidence is documented and verified. These are not arbitrary checkpoints but necessary prerequisites given the current blocker profile.

[OPINION/INFERENCE] Given the current blocker profile, these three milestones address the most critical path: approvals → legal clearance → runtime integrity. Without them, further work risks being purely theoretical.

---

### 10. Evidence that would convince me RTF offers a meaningful technical contribution (not just complexity)

The following evidence would be required to demonstrate a meaningful technical contribution:

- **Validated tokenizer correctness**: Measured, reproducible tokenization results across diverse inputs with documented error rates, compared against baselines or competing architectures. Must go beyond "deterministic synthetic/local origin" declaration.

- **Runtime freeze and verification**: Approved, immutable runtime with full thermal telemetry, wheel-origin hashes, standalone CUDA toolkit specification, and RUN_002 lock/image digest hashes. Demonstration that the runtime is frozen and verifiable.

- **Authorized benchmark execution**: RUN_002 or equivalent benchmark executed under formal authorization, with results that are externally verifiable and not just internally consistent.

- **Calibration execution under authorization**: Actual calibration runs performed under formal approval, with results that demonstrate the CAL-001..CAL-008 decisions hold in practice, not just in technical reconciliation.

- **Package provenance chain**: End-to-end verified package provenance from builder hash to installed wheel, with legal clearance for use/redistribution. Not just technical hash verification.

- **Cross-workstream integration evidence**: Workstream D/E moving from NOT_STARTED to active execution with measurable progress, demonstrating that the Phase 10 structure enables rather than obstructs progress.

- **Peer-reviewable technical artifacts**: Any technical artifact (tokenizer, benchmark, calibration method) that has undergone external peer review or at least transparent public examination, rather than being confined to internal documentation.

The absence of any of these would mean the project is documenting complexity without delivering measurable technical contribution. The project must move from "here is a draft spec" to "here is an executed, verified, authorized result."

[OPINION/INFERENCE] Without executed and authorized artifacts, the project risks being a "paper architecture" — substantial documentation of a design that has not been validated through execution.

---

### 11. Strongest arguments against continuing the current research direction

1. **Execution authorization vacuum**: The project has zero authorized execution across all dimensions (pilot, RUN_002, calibration, QW, benchmark, training, inference). Continuing to document and reconcile without resolving the authorization gap produces artifacts that cannot be operated upon. This is a fundamental flaw: a research project that cannot execute is not a research project in any meaningful sense.

2. **Legal/provenance limbo**: The corpus legal/provenance/use/redistribution/freeze-owner clearance is PENDING (NOT CLEARED), and the synthetic/local declaration is explicitly not legal clearance. Continuing work that depends on this corpus without resolved legal clearance creates liability and potential invalidation of all results. This is not merely administrative—it goes to the lawfulness of the research.

3. **Runtime unverifiability**: The runtime is NOT frozen/approved, bare-metal non-immutable, with no approved hashes for RUN_002 lock/image, wheel origins, CUDA toolkit, or thermal telemetry. Any results obtained under such a runtime are inherently unverifiable. Without a frozen runtime, there is no stable baseline against which to measure progress, correctness, or drift.

4. **Circular documentation process**: The cycle of CAL-001..CAL-008 technical reconciliation without formal approval, draft specs that remain DRAFT/NOT APPROVED/NOT EXECUTION AUTHORIZATION, and bounded smokes that are not calibration authorization creates a self-reinforcing documentation loop that never produces executable research. This resembles documentation for documentation's sake rather than research progression.

5. **Workstream imbalance**: Workstreams D/E are NOT_STARTED while A-C remain in perpetual pre-approval state. This suggests the project structure may be bottlenecked or that the phase-gate design is not progressing toward execution. Continuing the current trajectory entrenches this imbalance.

[OPINION/INFERENCE] These arguments are drawn from the supplied context's explicit blocker statuses. They are strong because they are not speculative—the context directly states the authorization/legal/runtime gaps.

---

### 12. Would I recommend continuing? Why or why not

As an independent technical reviewer, I would **not recommend continuing the current research direction** in its present form. The reasons are decisive based on the supplied context:

**The project has become a documentation exercise rather than a research program.** The ratio of documented process to authorized execution is profoundly skewed. Every execution-related item is explicitly blocked (NOT_GRANTED, NOT AUTHORIZED, NOT CLEARED, NOT STARTED). The calibration spec is a draft, the runtime is not frozen/approved, legal clearance is pending, and no formal approvals have entered the record. Continuing to draft, hash, and reconcile without resolving these gatekeeping issues produces artifacts that cannot be operationalized.

**However, I would recommend a structured pause** to resolve the critical blockers before any further work:

1. **Secure formal approvals** (human/legal) to change STATUS from NO_NEW_FORMAL_APPROVALS.
2. **Resolve legal/provenance clearance** for the corpus—this is a prerequisite for any lawful work.
3. **Freeze the runtime** with approved hashes and full telemetry before any calibration or benchmark execution.
4. **Redefine the phase-gate pathway** from proposal → technical reconciliation → formal approval → execution authorization, ensuring each gate is traversed rather than circumvented.

If these blockers were resolved, I would then reassess whether the technical contributions (Copy-3 architecture, benchmark design, calibration methodology) warrant continuation. But without them, further work in the current direction is, in my view, a misallocation of resources.

The strongest case for continuation would require: (a) formal approvals entered, (b) legal clearance obtained, (c) runtime frozen/verified, (d) at least one authorized execution cycle completed (calibration or benchmark). None of these obtain today.

[RECOMMENDATION] Pause and resolve critical blockers (approvals, legal clearance, runtime freeze) before any further documentation/reconciliation work. Reassess after blockers are addressed.

---

### Summary Sections

**(a) Strongest criticisms:**

1. The project has zero authorized execution across all dimensions (pilot, RUN_002, calibration, QW, benchmark, training, inference) while maintaining an elaborate documentation apparatus—creating a research program that documents but does not investigate.

2. The legal/provenance clearance for the corpus is PENDING (NOT CLEARED), with the synthetic/local declaration explicitly not constituting legal clearance. This is a fundamental risk that could invalidate all corpus-dependent results.

3. The runtime is NOT frozen/approved—bare-metal non-immutable, no approved hashes for RUN_002 lock/image, wheel origins, CUDA toolkit, or thermal telemetry. Any results obtained lack a verifiable baseline.

4. The CAL-001..CAL-008 technical reconciliation was accomplished without formal approval (register remains PROPOSALS_ONLY_NOT_APPROVED_NOT_EXECUTION_AUTHORIZATION), and the calibration spec draft remains DRAFT/NOT APPROVED/NOT EXECUTION AUTHORIZATION. This creates a perpetual pre-execution state.

5. The phase-gate structure appears to entrench a documentation-heavy, execution-starved cycle rather than progressing toward authorized research work.

**(b) Strongest recommendations:**

1. **Pause all non-critical documentation and reconciliation work** until formal human/legal approvals are entered for calibration execution, changing STATUS from NO_NEW_FORMAL_APPROVALS.

2. **Resolve legal/provenance clearance** for the corpus/workload as a separate, parallel track—not as an afterthought. This requires actual legal review and clearance, not just technical hash verification.

3. **Freeze and hash the runtime environment** with approved digests (RUN_002 lock/image, wheel-origin hashes, standalone CUDA toolkit specification, full thermal telemetry baseline) before any calibration or benchmark execution proceeds.

4. **Restructure the approval pathway** to ensure a clear, traversable gate from technical proposal → formal human/legal approval → execution authorization, rather than the current cycle of technical reconciliation without approval entry.

5. **Clearly distinguish bounded smokes from authorized execution** in all communications and documentation—workstream C smokes are smokes, not calibration authorization.

**(c) Top 3 risks:**

1. **Authorization vacuum risk**: Continuing research without formal approvals means all work is effectively theoretical and potentially unactionable. The project risks becoming a documentation exercise with no operationalizable results.

2. **Legal/provenance invalidation risk**: Working with the corpus without resolved legal clearance could render all results non-actionable, redistributable, or usable in broader contexts. The PENDING status is not a minor administrative item.

3. **Runtime unverifiability risk**: Without a frozen, hashed runtime, there is no stable baseline. Any correctness measurements, benchmark results, or calibration data cannot be verified against a known good state, undermining reproducibility and comparability.

**(d) Top 3 opportunities:**

1. **Resolving the approval gateway**: If formal approvals are secured, the existing documentation infrastructure (SHA-256 hashes, calibration specs, protocol registers) could rapidly enable actual execution rather than requiring rebuild.

2. **Runtime freeze as a foundation**: Freezing the runtime with full hashes and telemetry would provide the verified baseline needed for meaningful calibration, benchmarking, and comparability—addressing the single largest technical blocker.

3. **Legal clearance enabling broader impact**: Resolving the corpus provenance/legal clearance would allow the project's results to move beyond internal documentation into broader research, comparison, or application contexts.

**(e) Recommended next 3 milestones:**

1. **Obtain formal human/legal approvals** for calibration execution (evidence: approved entries in protocol-owner register, STATUS change from NO_NEW_FORMAL_APPROVALS).

2. **Complete legal/provenance clearance** for the corpus/workload (evidence: documented freeze-owner clearance, validated use/redistribution permissions).

3. **Freeze and hash the runtime environment** with approved digests for all critical components (evidence: approved SHA-256 hashes for RUN_002 lock/image, wheel origins, CUDA toolkit, thermal telemetry baseline).

**(f) Confidence/limitations of my review:**

- **Confidence level**: Moderate to high on blocker identification (approvals, legal clearance, runtime status are explicitly stated in the context). Lower on technical assessments (Copy-3 architecture internals not supplied; benchmarking methods not detailed).

- **Limitations**: This review is based solely on the supplied context packet. I have not examined the actual code, architecture documents, benchmark scripts, or legal files. Many claims about what "would need" to change are inferences from the blocker statuses rather than analysis of the underlying technical work. The review does not constitute formal approval, execution authorization, or legal clearance—it is an advisory review only as required by the task. The supplied context is a snapshot; conditions may have changed outside this packet.

- **Key uncertainty**: Whether the current phase-gate design is intentional (deliberate pre-execution documentation phase) or indicative of a stuck process. The context cannot disambiguate this without additional information about the project's intended workflow.

- **Review scope limitation**: I was instructed to distinguish between technical acceptance and formal approval/execution authorization, and to not recommend executing any item without required approvals. This constraint necessarily limits the actionable recommendations to "pause and resolve blockers" rather than "continue with X, Y, Z."
