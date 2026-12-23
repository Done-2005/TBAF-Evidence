# Root Cause Analysis

**Task:** `D_ENTRY_REMEDIATION_AND_TRAINING_READINESS_001`
**Date:** 2026-12-12
**Scope:** Root cause for each material finding and for each non-correction. Read-only; no training.

---

## RCA-1 — Why the reconciliation concluded RTF alignment was not established

**Observed symptom.** The prior reconciliation recorded that RTF tokens could not be mapped to source characters, so a common comparison unit was unavailable.

**Evidence.** `STAGE_D_METHODOLOGY.md` states token-level NLL/accuracy are not cross-comparable and bpb/bpc are not reported as valid because of "semantic/denominator mismatch." The `rtf_encoded.json` `roundtrip_exact_original_rate` field is `0.0`, because raw `decode` returns token strings, not source text.

**Root cause.** Two distinct issues were conflated:
1. **Raw decode ≠ source.** `decode(ids)` on RTF reconstructs a *token string* (schema tokens + values), not the source. That is expected for a structured stream and is not evidence that alignment is impossible.
2. **No schema-aware attribution was attempted.** The RTF schema (`Q : T: ENGLISH E`, `V:`-prefixed values, terminal punctuation values, `ASK … <eos>`) is deterministic and invertible. A schema-aware parser that (a) drops structural tokens, (b) emits `V:`-value tokens, and (c) attaches punctuation recovers the source exactly.

**Corrective direction.** Implement `tools/alignment_audit.py` with explicit structural/value/punctuation rules and *assert* reconstruction equality and charge-sum equality. Confirmed 360/360 for both tokenizers (IR-01). This is the root-cause fix, made additive; it does not touch the frozen artifacts.

**Residual risk.** The alignment rule is now a *preregistration candidate*. It must be independently reviewed and approved (ODR-D-003) before being used as an endpoint, and it must be re-run on any regenerated interchange.

---

## RCA-2 — Why per-token loss is misleading across tokenizers

**Observed symptom.** Stage D reported RTF per-token test loss `0.628` < NRTF `1.149`, implying RTF "better."

**Root cause.** Per-token cross-entropy is normalized by the number of *supervised tokens*, and the two tokenizers produce very different token counts for the same source (RTF ≈ 3.17× NRTF at equal sequence passes). Comparing per-token averages across different denominators confounds tokenizer fertility with model quality. This is the textbook failure mode of cross-tokenizer CE comparisons.

**Evidence.** `tools/budget_analysis.py` converts the same recorded losses into a source-normalized unit: BPC (bits per source character). NRTF `0.3697` vs RTF `0.6287` bits/char — the ordering **inverts** relative to per-token loss, on identical recorded data.

**Corrective direction.** Use BPC (source-normalized) as the cross-tokenizer unit; keep per-token CE/accuracy as within-tokenizer descriptive only. Requires endpoint approval (ODR-D-003). The transformation is arithmetic only (multiply per-token nats by supervised-token count, divide by source chars); it is not a re-training and not an effect claim.

**Residual risk.** Single-run, seed 42, different (vocab-dependent) models. The BPC values are a *computability/ordering* demonstration, not an effect estimate. A valid effect claim requires the authorized N=5 campaign.

---

## RCA-3 — Why fixed steps are not a fixed token budget

**Observed symptom.** The campaign design treats "300 steps × 1 sequence/step" as a matched budget.

**Root cause.** The training loop iterates `si = step % n_train`, one sequence per step, at the sequence's *true* length (no padding, no mask; loss mean over `nloss` valid targets). Equal step counts therefore produce equal *sequence passes* (1.1952) but unequal *supervised-token exposure* (NRTF 2412 vs RTF 7656). The budget is matched in optimizer steps, not in tokens learned from.

**Corrective direction.** Report exposure explicitly. Do **not** silently change the schedule to token-equal: that is a design change requiring an amendment. Recommended minimum: document exposure as a limitation and use BPC for cross-tokenizer comparison. A token-equal schedule may be proposed separately under amendment (ODR-D-005).

**Residual risk.** If the owner wants a token-equal budget, it must be preregistered before the campaign; a post-hoc change would invalidate comparability.

---

## RCA-4 — Why the seed interface is blocked

**Observed symptom.** Preregistered seeds 42–46 exist, but only seed 42 can be run.

**Root cause.** Both generated training programs hardcode `tf_init_params(cfg, 42)` and contain no `os.args()` plumbing. There is no preserved generator that reconstructs the program per seed (see RCA-7). The seed is therefore not parameterizable through the recorded artifacts.

**Corrective direction.** `tools/make_seedparam_patch.py` produces copies that read an optional integer seed from argv (default 42 preserved) using `os.args()` + `parse_int`. Both pass `goose check`. This is a minimal program edit that changes no architecture, optimizer, data, or preregistration. It is additive (originals untouched) and awaits independent review/approval (recorded in `RF-004`, `RF-010`).

**Residual risk.** `goose check` proves parse/typecheck, not runtime equivalence. Runtime equivalence for seed=42 must be confirmed by an authorized run comparing to the recorded checkpoint hash before the patched program is relied on for seeds 43–46.

---

## RCA-5 — Why checkpoints are not resumable

**Observed symptom.** A failed run cannot continue; only final weights exist.

**Root cause.** The checkpoint emitter writes only the flat model parameter vector between `CKPT_BEGIN`/`CKPT_END`; it omits SGD momentum `v[]`, the step counter, and RNG state. Confirmed by checkpoint keys (`format,pipeline,vocab,seq,d_model,n_heads,d_ff,n,params,generated`) and `resumable=false` (IR-03).

**Corrective direction.**
- For a **bounded pilot**: define failure recovery as deterministic restart from the seed (runs are cheap, seconds). This is acceptable because the pipeline is deterministic given seed + data.
- For a **campaign**: extend the emitter to include `v[]`, step, and RNG state through the same stdout boundary. This is a design change requiring approval (ODR-D-006), not applied here.

**Residual risk.** Restart-from-seed reproduces only if the engine is deterministic and the data/harness inputs are byte-identical; this must be verified under authorization.

---

## RCA-6 — Why engine identity was recorded as absent

**Observed symptom.** The campaign config amendment recorded "no Goose executable found."

**Root cause.** The executable lives outside the presumed search location: `phase9/continuation/compiler/install/goose-v2026.5-windows-x64/goose.exe` (SHA-256 `7461BE2D…`, version `goose v2026.5 (runtime e5a0f153665a)`). The amendment searched a narrower path set. There is a real constraint — no C compiler in the environment, so `goose run` uses the built-in TinyCC and `goose build` is unavailable — but the *executable identity* is resolvable.

**Corrective direction.** Record the engine-identity object (path, SHA-256, version, and the exact run program hash) and approve it under ODR-D-009. This is an owner approval act; the evidence now exists to pin it.

**Residual risk.** An approval record is not a determinism proof. Empirical Goose-level determinism still requires an authorized run.

---

## RCA-7 — Why reproduction depends on an unpreserved generator

**Observed symptom.** The runnable `.goose` program exists and is hashed, but the transformation corpus→program is not independently reproducible from preserved scripts.

**Root cause.** `STAGE_D_REPRODUCTION.md` step 5 says "assemble and run Goose training scripts," and `STAGE_D_METHODOLOGY.md` describes a harness that assembles/runs/parses, but the generator itself is not in the evidence tree. The data is inlined into the program as `tr_tok/tr_len/...` functions. What is preserved is the *output* program, not the *generator*.

**Corrective direction.** Owner decision (ODR-D-004): either (a) preserve the generator, or (b) adopt the recorded runnable program + the seed-parameterized patch as the canonical, hashed run artifacts and explicitly state that regeneration is not claimed. Option (b) is sufficient for a bounded pilot; (a) is preferable for a campaign.

**Residual risk.** Without a generator, a change to corpus or split cannot be re-derived into a matching program; any such change requires rebuilding the run artifact and re-hashing.

---

## RCA-8 — Why the harness boundary is an open risk

**Observed symptom.** Goose has no general file I/O (STD-002); data ingestion and checkpoint persistence cross a Goose→stdout→Python boundary.

**Root cause.** The engine communicates via stdout (`CKPT_BEGIN…CKPT_END`, log lines); Python parses it. The interface is functional but informal.

**Corrective direction.** Formalize the boundary as a controlled interface: pre/post hashes on the exact sequence fed to Goose, a single deterministic parser, and a recorded parser version. This is part of the pilot authorization package (ODR-D-006). It is not a training change.

**Residual risk.** An informal boundary permits silent input drift. Hashing the bytes fed to Goose (not only files on disk) is required to close this.

---

## Summary table

| ID | Root cause (one line) | Corrected here? | Needs approval? |
|---|---|---|---|
| RCA-1 | Raw decode conflated with alignment; schema-aware parse is invertible | Yes (audit tool) | Yes (endpoint) |
| RCA-2 | Per-token CE uses tokenizer-dependent denominator | Demonstrated (BPC) | Yes (endpoint) |
| RCA-3 | Fixed steps ≠ fixed tokens under true-length training | Quantified | Yes (design) |
| RCA-4 | Seed 42 hardcoded; no argv; generator unpreserved | Yes (patch, typechecked) | Review |
| RCA-5 | Checkpoint omits optimizer/step/RNG state | No (design change) | Yes |
| RCA-6 | Engine executable outside searched path; no C compiler | No (record only) | Yes (identity) |
| RCA-7 | Generator not preserved in evidence tree | No (owner choice) | Yes |
| RCA-8 | Goose↔Python stdout boundary informal | No (formalize) | Yes |
