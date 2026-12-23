# Issue Reproduction Records

**Task:** `D_ENTRY_REMEDIATION_AND_TRAINING_READINESS_001`
**Date:** 2026-12-12
**Nature:** Read-only reproduction, analysis, and typecheck. No training, inference, pilot, or benchmark was run.

Each record below states: the exact command, inputs (with hashes), observed output, and the pass/fail disposition. All commands are reproducible from the repository root. All tools are additive; none modify frozen evidence.

---

## IR-01 — RTF token→source alignment and BPC constructibility

**Claim under test:** The D-entry reconciliation recorded that the RTF token stream could not be attributed to source characters ("RTF alignment not established"). We test whether alignment is in fact constructible.

**Command**
```
py -3 NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/d_entry_remediation_001/tools/alignment_audit.py \
  --stage-d NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d \
  --out     NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/d_entry_remediation_001/results/alignment_audit_result.json
```

**Inputs (verified hashes)**
- Corpus `datasets/corpus.json` → `869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc`
- `interchange/nrtf_encoded.json` → `c5b197e451fdfd57bf67ed777df34c93985539b43a9f869d5a30f675b13bf4c1`
- `interchange/rtf_encoded.json` → `2a6d30a7b4bbb5325d93381f90cbb7a6736ef57404b61822341926b2620cf2b1`

**Observed**
- NRTF: `documents_aligned_exactly=360/360`, `total_tokens=3301`, `total_source_chars=13191`, `total_charged_chars=13191`, `charges_equal_source_chars=true`.
- RTF: `documents_aligned_exactly=360/360`, `total_tokens=9646`, `total_source_chars=13191`, `total_charged_chars=13191`, `charges_equal_source_chars=true`.
- `bpc_constructible=true`; `common_denominator_source_chars_equal=true`.
- Exit code `0`.

**Disposition:** PASS. Alignment is exactly constructible for both tokenizers; the reconciliation statement is corrected (see `RF-001`).

**Reproduction notes / pitfalls encountered and resolved during development**
1. The RTF header uses a *structural* `:` token; treating `:` as punctuation emitted a spurious leading colon. Fix: exclude `:` from punctuation; it is only structural.
2. RTF emits terminal punctuation as a `V:` **value** (e.g. `V: .`). Prepending a value space produced `cup .`. Fix: value tokens in the punctuation set attach with no space.

Both are recorded so an independent reviewer can confirm the reconstruction rule is the schema's, not a curve-fit.

---

## IR-02 — Supervised-token exposure and BPC inversion

**Claim under test:** The fixed 300-step budget is a fixed *token* budget, and per-token loss is a usable cross-tokenizer comparison.

**Command**
```
py -3 .../tools/budget_analysis.py \
  --stage-d .../phase9/stage_d \
  --steps 300 \
  --out     .../results/budget_analysis_result.json
```

**Inputs (verified hashes)**
- `datasets/nrtf_train.json` → `bddd9812799a9877555962d0b6472f71458e3f27d0f230c71e3b407e90c7663a`
- `datasets/rtf_train.json` → `aa6778cb7d63a3bfecf60ed5f8599a2482f452a9608f2ad17fc3119d960b49c9`
- `reports/STAGE_D_RESULTS.json` → `e54060c3…` (per-token test loss / test split)

**Observed**
- Both: `n_sequences=251`, `steps=300`, `sequence_passes=1.1952191235059761`, `sequences_seen_twice=49`, `sequences_seen_once=202`.
- Supervised exposure: NRTF `2412`, RTF `7656`; ratio `3.174129353233831`.
- BPC single-run: NRTF `0.36969515916733664`, RTF `0.6286543348368893` bits/source-char (test source chars = 2103 for both).
- Per-token test loss: NRTF `1.1490413426078459`, RTF `0.6280892442707812` nats/token.
- `per_token_lower_loss_pipeline=rtf`; `lower_bpc_pipeline=nrtf`.
- Exit code `0`.

**Disposition:** PASS. Equal sequence passes ≠ equal token exposure; per-token and source-normalized rankings invert on real recorded data (see `RF-002`, `RF-003`).

---

## IR-03 — Model / configuration / checkpoint identity

**Claim under test:** The recorded model config, parameter count, and checkpoints are internally consistent and match the Goose source layout.

**Command**
```
py -3 .../tools/model_identity_verification.py \
  --stage-d .../phase9/stage_d \
  --config  .../phase9/stage_d_completion/configs/model_benchmark_config.json \
  --out     .../results/model_identity_result.json
```

**Observed**
- Config SHA-256 `93f1f710dba5774fca4e9f8aca932c6b7c8c84c6e90b801f25d86042b3d620ac` — match.
- Parameter layout total `4245` (tok 592 + pos 768 + LN/attn/FFN/head) — matches both checkpoints `n=4245` and `params.length=4245`.
- Checkpoint SHA-256: NRTF `3abbcadbe406716ba475fb950fdf8937e486bd8cbe86a19f0f91af20e6499513`; RTF `352c24e6179214ad632f7256cef7232389fea2444cc096b89f2cdb8fc5486fa9` — both match sidecars.
- `has_optimizer_momentum=false`, `has_step_counter=false`, `has_rng_state=false`, `resumable=false` for both.
- `hardcoded_init_seed_42=true`; `uses_os_args=false` for both.
- `all_checks_pass=true`; exit code `0`.

**Disposition:** PASS. Identity verified; seed hardcode and non-resumability confirmed (see `RF-004`, `RF-005`, `RF-009`).

---

## IR-04 — Interchange artifact verification and authority gap

**Claim under test:** The recorded interchange files match both the interchange manifest and the controlling campaign config; authority/equivalence records exist.

**Command**
```
py -3 .../tools/verify_interchange.py \
  --stage-d .../phase9/stage_d \
  --campaign-config .../phase9/stage_d_completion/cycle3/campaign_design/CAMPAIGN_CONFIG_V1.json \
  --out .../results/interchange_verification.json
```

**Observed**
- `INTERCHANGE_MANIFEST.json` → `ddb09b2767adfca778b11b36adc2efefc4807490b6df3a1d8a756d07091c35c0`.
- NRTF `c5b197e4…` and RTF `2a6d30a7…` match both the manifest and the campaign config.
- Corpus `869cb633…` matches the manifest.
- `all_hashes_match=true`; `approval_record_present=false`; `semantic_equivalence_record_present=false`; `ir_c2_011=NOT_VERIFIED`.
- Exit code `0`.

**Disposition:** PASS (artifact scope confirmed) with a governance gap (authority/equivalence absent → `RF-008`, `ODR-D-007/008`, `IR-C2-011`).

---

## IR-05 — Seed hardcode reproduction and correction typecheck

**Claim under test:** Multi-seed runs are blocked because seed 42 is hardcoded; a minimal argv-based seed interface is valid on the real program.

**Commands**
```
py -3 .../tools/make_seedparam_patch.py --stage-d .../phase9/stage_d --outdir .../patched
"<goose.exe>" check .../patched/train_nrtf.seedparam.goose
"<goose.exe>" check .../patched/train_rtf.seedparam.goose
```
`goose.exe` = `.../phase9/continuation/compiler/install/goose-v2026.5-windows-x64/goose.exe`
SHA-256 `7461BE2D7417BFAC6C6FE7ABB05A14BE5EDACA3322E4D8C2DC8B57424F13DC01`, version `goose v2026.5 (runtime e5a0f153665a)`.

**Observed**
- Original seed anchors present: `tf_init_params(cfg, 42)` at `train_nrtf/train.goose:5126` and `train_rtf/train.goose:11471`.
- Patch generator emitted both files; original hashes preserved:
  - `train_nrtf/train.goose` → `3e82f126a7af2351db82aad4343e57a5c31912f02a31e9ac5dd5e8748765dca3`
  - `train_rtf/train.goose` → `d2760c5dd71633205a7c8042987b6758b828207b709beb3bb86a0b57d4b262ce`
- Patched hashes: NRTF `02ac9aac52d011a5d3007d3dd0753f76a736d2ac08cc1652304500944bd10a79`; RTF `2cebd64d72f5e9a001eca2c9b140b7c9f194b942b327e29ac959661573976868`.
- `goose check` exit `0` for both (only pre-existing "redundant `as f64`" warnings). Log: `results/goose_check_seedparam.log`.

**Disposition:** PASS. Seed plumbing is valid without architecture/spec change (see `RF-004`, `RF-010`). `goose check` parse/typechecks and runs nothing; no training occurred.

---

## IR-06 — Regression test suite

**Command**
```
cd NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/d_entry_remediation_001
py -3 -m unittest -v tests.test_remediation
```
**Observed:** 3 tests, all `ok`, `Ran 3 tests ... OK`, exit `0`.
**Disposition:** PASS. See `CORRECTION_AND_REGRESSION_RESULTS.md`.

---

## Non-reproductions (explicitly NOT performed)

The following were deliberately **not** executed and are recorded as such to prevent any inference that they occurred:

- No Goose `run` of any training program (only `goose check`, which does not execute).
- No model training, inference, evaluation, pilot, or benchmark.
- No campaign (N=5 or otherwise).
- No modification of any frozen spec, tokenizer, dataset, checkpoint, model architecture, or preregistered seed.
- No Git merge, push, or publish.
