# PHASE A/B - Evidence Inventory and Benchmark Gap Analysis
- Generated: 2026-12-04T07:38:14.654906+05:30
- Workspace: `NRTF_GOOSE_MODEL_RESEARCH_001/`
- Existing Stage D evidence (preserved): `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d/`
- Completion evidence root: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/`
- Prior verdict preserved: `PHASE9_STAGE_D_PARTIAL` (SHA-256 `9bee0b47b6fa4b40d389d8d30ca0914800ea43ccba01fb5370513afbb5049ac4`)

## A. Evidence inventory
### Protected artifacts (pre-benchmark verification)
- AWW original wheel: OK `4195c8685e1e59fb70d21671db5a2b96fd80c7ed1a8bea417df257acea501e84`
- RTF 0.2.2-rc1 wheel: OK `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64`
- RTF 0.2.2-rc1 sdist: OK `93b9096605f5a3d372037804d4ddba43ee81ac9ba7cca69665a5e8dd80a65815`
- NRTF clean-room wheel: OK `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17`
- RTF 0.2.1 wheel found: OK `143e77ba1f5c1991e39afd3abf900a04b0bfae8d311f1cd80b5152d33cc79945`
- Copy-3 spec `064de3f7...`: unavailable at expected path in prior scan; not modified.
- F2 receipt `3e43d52f...`: unavailable at expected path in prior scan; not modified.

### Stage D artifacts inspected
- Reports: `STAGE_D_REPORT.md`, `STAGE_D_FINAL_VERDICT.json`, `STAGE_D_RESULTS.json`, `D1_TOKENIZER_CONFORMANCE.md`, `STAGE_D_CONFIG.json`, `STAGE_D_SUMMARY.md`, `STAGE_D_METHODOLOGY.md`, `STAGE_D_DEFECT_REGISTER.md`, `STAGE_D_LIMITATIONS.md`, `STAGE_D_REPRODUCTION.md`.
- Data/interchange: `datasets/corpus.json` (`869cb633...`, 360 docs, 251/54/55), `datasets/*_{train,val,test}.json`, `interchange/nrtf_encoded.json` (`c5b197e4...`), `interchange/rtf_encoded.json` (`2a6d30a7...`), `interchange/INTERCHANGE_MANIFEST.json`.
- Tokenizer evidence: `adapters/nrtf_encode.py`, `adapters/rtf_encode.py`, `logs/d1_nrtf_conformance.json` (15/15 pass), `logs/d1_rtf_probe.json`, `logs/*_import_probe.json`, `logs/*_api.json`, isolated envs under `stage_d/envs/`.
- Goose/model evidence: `logs/train_{nrtf,rtf}/{train.goose,stdout.txt,stderr.txt,result.json}`, `logs/infer_{nrtf,rtf}/*`, `checkpoints/*_ckpt.json`, `inference/reload_inference.json`, `source_snapshots/stage_c_src/*`, Goose exe `.../goose-v2026.5-windows-x64/goose.exe` (`7461be2d...`).
- Charts/manifests: `plots/*.png` (12), `manifests/STAGE_D_MANIFEST.sha256`.
- Stage D non-venv digest: `e7f28e4b4c44eefe73c96f04f6e7bffb3eca344cd9378fdc9148c151351dac5a` (82 files).

### Preserved historical observations
- NRTF clean-room wheel: `nrtf-aww-cleanroom-prototype==0.1.0`, SHA-256 `ce475cd3...`.
- RTF frozen wheel: `relational-token-framework==0.2.2rc1`, SHA-256 `e1ffdb9b...` (dist metadata 0.2.2rc1, `rtf.__version__` reports 0.1.7; provenance caveat).
- Stage D one-seed (42), 300-step, same-family Goose training: NRTF test loss/acc `1.149041/0.469083`; RTF `0.628089/0.744345`. Not final scientific conclusions.

## B. Benchmark gap analysis
### Suite 1 - Tokenizer correctness and robustness: INCOMPLETE
- Missing: systematic functional matrix, Unicode/NFC-NFD/combining/non-Latin/emoji/mixed-language/unusual sequences, OOV/vocab stability/distribution/failure behavior, determinism/serialization/corrupted input/invalid IDs/boundary/long-input, property-based/randomized/adversarial/stress tests, and case-level pass/fail/skip/failure ledger.
- Existing: NRTF 15/15 pass; RTF probe identified structured encode_text limitation and adapter substitution.

### Suite 2 - Tokenizer efficiency and representation: INCOMPLETE
- Missing: warm-up/repetitions, p50/p90/p95/p99 latency, docs/chars/bytes per second, cold/warm separation, peak RSS/memory growth/CPU/process overhead where measurable, serialization/storage sizes, scaling tiers and degradation analysis, timing-boundary methodology.
- Existing: single-run encode/decode seconds, tokens/seq-length/fertility/bytes-per-token on 360-doc synthetic corpus.

### Suite 3 - Downstream model behavior: INCOMPLETE
- Missing: >=5 independent training runs per tokenizer or justified constraint, per-run/mean/std/median/min/max/CI, convergence/gradient norm/clip/failure telemetry, generalization/held-out/OOV/longer-sequence/structure/domain-shift as applicable, matched model-token vs matched source-text/byte budgets, generation applicability assessment, full architecture/config disclosure per run.
- Existing: one seed 42 run per pipeline, same family config, train/val/test token-level metrics, fresh-process reload inference.

### Reproducibility/statistics/integrity: INCOMPLETE
- Missing: experiment registry, statistical summary with assumption checks, defect register for completion run, protected-hash post verification, chart provenance, independent evidence review, final completion verdict class.

## C. Dataset adequacy decision
- Preserve `stage_d_synth_research_corpus_v1` and all Stage D splits/interchange; no silent replacement.
- Adequate for: controlled synthetic pipeline comparison, deterministic tokenizer checks, bounded Goose training behavior on existing task.
- Not adequate for: natural-language representativeness, domain-shift claims, semantic generation quality claims, broad multilingual coverage claims.
- External-data gap: no approved natural-language/domain-shift dataset present. I will not download external or restricted data without approval. I will add versioned locally generated/crafted stress inputs for robustness/efficiency scaling; they will be labeled synthetic/derived and kept separate from the original corpus.

## D. Phase C design constraints carried forward
- Two independent pipelines: actual NRTF wheel -> token IDs -> Goose training; actual frozen RTF wheel -> token IDs -> Goose training.
- Goose performs model forward/loss/backward/optimizer/training/eval/inference. Python orchestrates only.
- No modification to protected RTF/NRTF packages, frozen specs/receipts, Stage D evidence.
- No PyPI/GitHub/public release/canonical architecture change.
- No GPU/multithreading/autograd/native compilation claims unless actually demonstrated.
- Token-level cross-tokenizer metrics reported separately; normalized bpb/bpc only if mathematically valid; otherwise explicitly unavailable.
