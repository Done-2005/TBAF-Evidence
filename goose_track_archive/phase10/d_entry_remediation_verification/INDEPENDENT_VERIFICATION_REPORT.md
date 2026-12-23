# Independent Verification Report

**Task:** `D_REMEDIATION_INDEPENDENT_VERIFICATION_001`
**Subject:** `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/d_entry_remediation_001/`
**Date:** 2026-12-13
**Verdict:** `VERIFICATION_PARTIAL`
**Remediation verdict under review (preserved):** `REMEDIATION_PARTIAL`
**Execution authorization:** NONE. `ODR-D-010` remains `NOT_GRANTED`.

---

## 1. Purpose

Independently determine whether the five reported remediation corrections are technically valid, and whether the project can proceed to a **bounded-pilot owner decision** — without authorizing training. This is not an authorization to execute anything.

## 2. Independence and its limits (disclosed)

- I wrote a **from-scratch verifier** (`scripts/independent_verify.py`) that reads only frozen Stage D artifacts and re-derives every claim. It does not import the remediation tools.
- As a cross-check I **re-ran the four remediation tools** with outputs redirected into this verification directory (`results/crosscheck_*.json`); all exit 0 and agree with my independent numbers (see §5.7).
- I **separately re-ran `goose check`** on both patched programs and both originals, rather than trusting the captured log.
- **Limitation:** a genuinely independent second reviewer (subagent) could **not** be run because the provider free-usage limit was reached; no review output exists. I did **not** fabricate one. This reduces independence relative to a two-reviewer design and is a reason the verdict is `PARTIAL` rather than `COMPLETE`.

## 3. Boundaries observed

No training, inference, pilot, benchmark, or calibration was executed. No dataset, tokenizer, model, checkpoint, frozen spec, historical evidence, or ODR entry was modified. No Git merge or publication occurred. All writes are additive under `phase10/d_entry_remediation_verification/`.

Preservation check: every cited frozen artifact hash matches its recorded value (`FINDINGS_REGISTER.json` → `IVF-029`). The ODR register is unchanged; `ODR-D-010 = NOT_GRANTED` (`phase10/workstream_d_entry_decision_package/OWNER_DECISION_REGISTER.md:19`).

## 4. Method

1. Read the remediation tools and patched programs.
2. Re-derive C-1..C-5 with independent code.
3. Re-hash config, checkpoints, interchange, corpus, engine.
4. Reimplement the seed-42 LCG initializer to test checkpoint provenance.
5. Re-run `goose check` on patched and original programs.
6. Read the controlling governance records (ODR register, defect register, authority decision).
7. Cross-check by re-running the remediation tools.

## 5. Results

### 5.1 C-1 — alignment and BPC: CONFIRMED

- NRTF: 360/360 exact reconstructions, 360/360 span tilings, 13,191/13,191 chars.
- RTF: 360/360 exact, 360/360 tiling, 13,191/13,191 chars, zero unclassified vocabulary tokens.
- BPC: NRTF `0.36969515916733664`, RTF `0.6286543348368893` bits/char.
- Ranking inverts: per-token lower = RTF; lower BPC = NRTF.
- BPC is **constructible and defensible as a candidate unit**, not an approved endpoint (`ODR-D-003`).

Details: `ALIGNMENT_AND_BPC_VERIFICATION.md`.

### 5.2 C-2 — budget: CONFIRMED (with a framing correction)

- Equal sequence passes `1.1952191235059761`; 49 seen twice, 202 once.
- Supervised exposure `2412` (NRTF) vs `7656` (RTF) = `3.174129353233831×`.
- No padding/mask; the gap is real token density, not padding.
- **New:** the campaign's **primary** rule (`matched_source_budget`, `REQUIRED_PRIMARY`) is **satisfied** — both pipelines traverse the same 251 sequences in the same order. Only the **secondary** token budget is unequal.
- Equal-token alternatives computed but **not applied**.

Details: `TRAINING_BUDGET_VERIFICATION.md`.

### 5.3 C-3 — model and checkpoints: CONFIRMED

- Layout sums to **4,245**; matches both checkpoints' `n` and `params` length.
- Config `93f1f710…`; checkpoints `3abbcadb…` / `352c24e6…`; sidecars match.
- **New:** checkpoints are **post-training**. Reimplementing the seed-42 LCG init: NRTF 3,589/4,245 params moved, RTF 3,925/4,245 moved; `bk` moved 0 (softmax invariance).
- Missing optimizer velocity `v` and step counter; **not resumable** for training; reproducible inference is possible.
- **Defect found:** `tools/model_identity_verification.py:67-72` reads `cfg.get("model")` / `cfg.get("vocab_size")`, which do not exist; it silently used defaults. Numbers happen to be right; the tool did not actually read the config architecture.

Details: `MODEL_AND_CHECKPOINT_VERIFICATION.md`.

### 5.4 C-4 — interchange: hashes CONFIRMED, authority OPEN

- `nrtf c5b197e4…`, `rtf 2a6d30a7…`; both match `INTERCHANGE_MANIFEST.json` (`ddb09b27…`) and `CAMPAIGN_CONFIG_V1.json`.
- Both encode 360 docs, vocab 37.
- **Open:** the historical RTF file is classified `HISTORICAL_UNPROVENANCED_QUARANTINED`; the authority decision is `PROPOSED_REQUIRES_APPROVAL`; the campaign config still points at the quarantined file. Semantic equivalence to the Cycle 2 revalidated file (`0c166bd2…`) is `NOT_VERIFIED` (`IR-C2-011`).

Details: `INTERCHANGE_VERIFICATION.md`.

### 5.5 C-5 — seed patch: structural CONFIRMED, runtime NOT TESTED

- Exactly 7 changed lines per file; reverses to the original byte-for-byte.
- Default seed 42 preserved; `args()[0]` is the program path, so `a[1]` is the first user arg (docs: `command_line.md:57,74-75,82`; `stdlib.md:431,1160`).
- No post-init RNG/dropout/shuffle/time anywhere.
- `goose check`: exit 0, 6 warnings — **same 6 warnings as the originals** (warning parity confirmed).
- **Not tested:** seed-42 runtime equivalence; `-- 42` vs default; `-- 43` distinctness/repeatability. Requires an authorized run.
- **I/O risk:** the added `SEED_USED=` line changes stdout; the Stage D harness is not preserved. Malformed args silently fall back to 42.

Details: `SEED_PATCH_VERIFICATION.md`.

### 5.6 Engine — identity CONFIRMED, determinism UNPROVEN

- `goose.exe` SHA-256 `7461BE2D7417BFAC6C6FE7ABB05A14BE5EDACA3322E4D8C2DC8B57424F13DC01`; 8,796,672 bytes; `goose v2026.5 (runtime e5a0f153665a)`.
- Provenance: upstream zip digest `2dbf6697…` verified at acquisition.
- No documented determinism guarantee. Program has no RNG/threads/time, so *same-machine* repeatability is likely, but `exp/log/sqrt` libm behavior and TinyCC codegen are unmeasured.
- `goose check` success is **not** evidence of determinism.

Details: `GOOSE_IDENTITY_AND_DETERMINISM_REVIEW.md`.

### 5.7 Cross-check against the remediation tools

Re-ran `alignment_audit.py`, `budget_analysis.py`, `model_identity_verification.py`, `verify_interchange.py` with outputs to `results/crosscheck_*.json`. All exit 0. Agreement:

| Tool | Their result | My independent result | Agree |
|---|---|---|---|
| alignment | 360/360 aligned, 13191/13191 charged, `bpc_constructible=true` | 360/360 exact + tiling, 13191 | ✅ |
| budget | exposure 2412/7656, ratio 3.1741, passes equal | same | ✅ |
| model | total 4245, hashes `3abbcadb…`/`352c24e6…` | same | ✅ |
| interchange | `all_hashes_match=true` | same | ✅ |

So the disagreement is not in the numbers; it is in the **interpretation and the residual governance/verification gaps**.

## 6. New findings beyond the remediation

1. **Checkpoints are provably post-training** (the remediation asserted it; I demonstrated it).
2. **Source budget is matched** at 300 steps; the 3.17× is a secondary token-metric limitation, not a primary fairness failure.
3. **Tool defect** in `model_identity_verification.py` (config keys wrong; defaults used).
4. **Warning parity**: the patch adds zero new `goose check` warnings.
5. **Authority mismatch**: the campaign config cites the file the authority record quarantines.
6. **Bind of failure**: the binding resume gaps are optimizer velocity and step, not RNG state.

## 7. Passed / failed / uncertain

**Reproduced and passed (19 CONFIRMED findings):**
alignment, char accounting, BPC + inversion, sequence passes, exposure ratio, 4,245 params, config/checkpoint hashes, post-training, non-resumability, no post-init RNG, interchange hashes/schema, seed diff/reverse, default-42 preservation, args indexing, no hidden random state, `goose check` parity, engine identity/provenance, preservation.

**Failed:** nothing. No remediation claim was contradicted by independent evidence.

**Confirmed with limitation / conditional (3):** RTF alignment grammar is corpus-scoped; BPC is a unit not an endpoint; campaign token budget is unequal (source budget matched).

**Open / not tested (6):** RTF authority (`ODR-D-007`), semantic equivalence (`ODR-D-008`), seed runtime equivalence, harness I/O contract, malformed-argument fallback, Goose determinism.

**Defect (1):** `model_identity_verification.py` config-key defect (non-material).

## 8. Why `VERIFICATION_PARTIAL`

The five corrections' engineering substance is **independently reproduced and valid**. But the task's own acceptance bar for C-5 states that "`goose check` is not sufficient (runtime equivalence still required)" and that "the seed patch remains unaccepted until its verification requirements are satisfied." That runtime test cannot be performed without executing training, which is forbidden here. Likewise, determinism cannot be established statically, and the external independent reviewer was unavailable.

Therefore the honest verdict is:

- **`VERIFICATION_COMPLETE` would overclaim** (runtime equivalence and determinism are unverified; no second reviewer).
- **`VERIFICATION_FAILED` would be wrong** (nothing failed; every material number reproduced).
- **`VERIFICATION_PARTIAL`** correctly reports full reproduction of the engineering claims with named, boundary-limited residuals.

This is a verification verdict, not a remediation verdict. `REMEDIATION_PARTIAL` is unchanged.

## 9. Artifacts in this directory

| File | Purpose |
|---|---|
| `INDEPENDENT_VERIFICATION_REPORT.md` | This report |
| `ALIGNMENT_AND_BPC_VERIFICATION.md` | C-1 |
| `TRAINING_BUDGET_VERIFICATION.md` | C-2 |
| `MODEL_AND_CHECKPOINT_VERIFICATION.md` | C-3 |
| `INTERCHANGE_VERIFICATION.md` | C-4 |
| `SEED_PATCH_VERIFICATION.md` | C-5 |
| `GOOSE_IDENTITY_AND_DETERMINISM_REVIEW.md` | Engine |
| `FINDINGS_REGISTER.json` | Structured findings (30) |
| `PILOT_READINESS_REASSESSMENT.md` | Conditions A/B/C/D |
| `OWNER_DECISION_BRIEF.md` | Recommendation only |
| `MANIFEST.sha256` | Hashes of this directory |
| `scripts/independent_verify.py` | Independent verifier |
| `results/*.json` | Independent + cross-check outputs |

## 10. Closing statement

No training, inference, pilot, benchmark, or calibration was executed. No owner decision was approved. No execution authorization was granted or implied. The ODR register is unchanged. The owner decision brief is a recommendation, and the gate remains closed until the owner records the conditions in `PILOT_READINESS_REASSESSMENT.md` §4 and separately decides `ODR-D-010`.
