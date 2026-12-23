# Evidence Limitations — Comparative Review (Nemotron vs DeepSeek)

## Scope
This comparative review is a **document-analysis synthesis** of two independent advisory model reviews. It is **not** a controlled model benchmark, not independent experimental validation, not formal approval, and not execution authorization.

## Source recovery / integrity
- **DeepSeek package (workspace):** `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/reviews/INDEPENDENT_MODEL_REVIEW_DEEPSEEK_V4_1_FLASH_FREE_2026-12-11/`
  - Files present: `PROMPT_SENT_TO_DEEPSEEK.txt`, `METADATA.json`, `DEEPSEEK_INTERVIEW_TRANSCRIPT.md`, `MANIFEST.sha256`.
  - Manifest verification: **PASS** (all 3 SHA-256 entries matched on 2026-12-11).
- **Nemotron package (recovered):** `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/reviews/INDEPENDENT_MODEL_REVIEW_NEMOTRON_3_5_LIGHTNING_FREE_2026-12-11/`
  - Original Nemotron standalone workspace package/manifest was **not found** during this task.
  - Transcript/prompt/metadata were recovered read-only from local OpenCode DB (`C:\Users\Done m s\.local\share\opencode\opencode.db`, session `ses_d9d2b3103ffe6G80qlt1MEbyxF`, completed, succeeded). No reconstruction from summaries.
  - A manifest was created for the recovered package during this comparative task; recovered-file hash verification: **PASS** for the recovered files. This confirms integrity of recovered files, **not** equivalence to any original missing standalone package.

## Material limitations affecting comparison

1. **Different evidence exposure (major).**
   - Nemotron received an inline context packet (supplied facts + 12 questions) in the subagent prompt.
   - DeepSeek received a larger workspace-verified evidence package including compact extracts/content from C-R3.9 controlling lock, consolidated decision register, formal approval status register, final technical decision review, remaining approvals/blockers, and selected hashes.
   - Consequence: disagreements on benchmark/method specificity are partly input-driven.

2. **Different question wording (major).**
   - Same count (12) but wording/focus differs (e.g., Nemotron Q9 asked for next 3 milestones; DeepSeek Q9 asked for evidence that would most improve confidence. Nemotron Q4 referenced run002_drift concepts as described; DeepSeek Q4 asked generally about benchmarking defensibility. Nemotron required [SUPPLIED FACT]/[ASSUMPTION]/[OPINION/INFERENCE] and specific end sections; DeepSeek required [VE]/[DS]/[ME]/[AS]/[REC] and evidence limitations).

3. **Nemotron original package/question provenance limitation.**
   - The exact original Nemotron interview question/package as a standalone artifact could not be recovered from workspace evidence folders. The prompt is preserved in the session DB and treated as authoritative recovered source; this is still a provenance limitation.

4. **DeepSeek disclosed limitations (from its own response).**
   - Could not inspect Copy-3 architecture spec/source code/implementation fidelity.
   - No calibration/QW/OD-05/benchmark/RUN_002/pilot/training/inference outputs.
   - No raw corpora/tokenizer vocab/OOV-UNK data/dataset manifests.
   - No full lock text beyond supplied extract/status; no full A5/A6.2/A10 texts.
   - Nemotron transcript/evidence package not seen.
   - `FINAL_DECISION_REVIEW_PACKET.json` / `FORMAL_APPROVAL_PACKAGE.json` not located by those exact names for independent hash recomputation.
   - No novelty/literature review.

5. **Nemotron limitations (from prompt/response context).**
   - No architecture spec/module boundaries/data-flow/interface contracts etc. supplied (Q2).
   - No benchmark spec/formulas/acceptance thresholds/statistical plan supplied in its packet (Q4).
   - No code/runtime outputs/manifests beyond supplied hashes/facts.

6. **No independent experimental validation.**
   - Neither review executed or observed calibration/benchmark runs. All technical conclusions are advisory judgments based on supplied documents/context.

7. **Model-side uncertainty.**
   - Nemotron identity is self-reported in response and matches session metadata; DeepSeek identity recorded from OpenCode catalog/subagent invocation metadata (response did not include a self-ID line).
   - Both are model-generated analyses; agreement does not imply correctness.

## Handling rules used in this comparison
- No missing transcript was reconstructed.
- No original review package was modified.
- Claims were compared against cited transcript sections.
- Evidence exposure differences were treated as a primary confound.
- Recommendations were not treated as approvals/authorization.
