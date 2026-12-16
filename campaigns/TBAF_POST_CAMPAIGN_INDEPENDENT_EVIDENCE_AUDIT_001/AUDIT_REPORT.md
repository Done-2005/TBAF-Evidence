# AUDIT_REPORT — TBAF Post-Campaign Independent Evidence Audit

- Package: `TBAF_POST_CAMPAIGN_INDEPENDENT_EVIDENCE_AUDIT_001`
- Date (UTC): 2026-12-15
- Scope: Read-only independent audit of Phase 4H campaign evidence (no training/inference reruns, no modifications, no dependency installs, no Git/publication).
- Primary verdict: **AUDIT_PASSED_WITH_DISCLOSED_LIMITATIONS**

## 1. Evidence integrity (Audit A) — PASS
- Package manifests verified:
  - `TBAF_PHASE4G_PREREGISTRATION_LOCK_001`: 5/5 BAD=0 (manifest sha256 `930b8ac8...`)
  - `TBAF_PHASE4H_CAMPAIGN_EXECUTION_001`: 52/52 BAD=0 (manifest sha256 `8fd371bf...`)
  - `TBAF_PHASE4I_FIT_PROTOCOL_ALIGNMENT_001`: 7/7 BAD=0 (manifest sha256 `d7893845...`)
  - `TBAF_B4H01_RTF_VOCABULARY_FORENSICS_001`: 9/9 BAD=0 (manifest sha256 `aff1fe4b...`)
- Run directories: 12 expected / 12 found, no extra/missing dirs.
- Per run: `run.log`, `run_result.json`, `final_checkpoint.pt` present (12/12).
- Run inventory/ledger/results/orchestrator counts consistent (12/12/12; all COMPLETED; verdict CAMPAIGN_COMPLETE).
- Cumulative GPU-hours consistent across ledger/orchestrator/resource accounting: `2.0996485152249726`.
- Execution env recorded: torch 2.13.0+cu126, CUDA available, NVIDIA GeForce RTX 3050 6GB Laptop GPU.
- GPU snapshots present pre/post. Pre/post snapshots show same GPU identity; post snapshot captured idle state (0% util, 7 MB used) after completion.

## 2. Checkpoint verification (Audit B) — PASS WITH DISCLOSED LIMITATION
- All 12 checkpoints exist, SHA-256 match recorded values, loadable via CPU `torch.load(map_location='cpu')` (no inference/eval executed).
- All checkpoints: step 2441, seed matches run, arm matches run, config SHA-256 matches (`1c1c2308...`), optimizer state present.
- Vocab/architecture checks: `tok_emb.weight` shape matches recorded vocab for every run; `pos_emb.weight` is [256,256] (context 256) for every run.
- **F-001 (MAJOR, disclosed):** Recorded `n_params` = trainable parameter count (matches hand computation from architecture: e.g. rtf 5,426,688) but checkpoint state_dict also contains non-parameter `causal_mask` buffer (256x256 = 65,536 elements). State-dict element total = recorded + 65,536 for all 12 runs. This is an accounting/name ambiguity, not a model/config mismatch.

## 3. Metric reconciliation (Audit C) — PASS (exact match)
- Independently recomputed per-run metrics from raw `run_result.json` files (12/12): **0 mismatches** for status/config/artifact/vocab/n_params/loss/val bpt/test bpt/gpu-hours/wall/peak/nan/overflow.
- Independently recomputed per-arm aggregates (mean/min/max/population std, n=3): **0 mismatches** vs `AGGREGATED_DESCRIPTIVE_RESULTS.json`.
- Resource recomputation: sum GPU-hours = 2.0852745486111113; cumulative = 0.014373966613861502 + 2.0852745486111113 = 2.0996485152249726. **0 mismatches**.

## 4. Protocol compliance (Audit D) — PASS
- 4 primary arms only: rtf_published, aww_candidate, bpe_reference, char_reference. No rtf_candidate primary run.
- 3 seeds only: 20261213, 20261214, 20261215. 12 runs total; exact expected set match.
- Config SHA-256 matches on all 12 runs: `1c1c2308b10a5b9bd837d9b69488ab1c45a02fffb4c7a6fafd867a4c232a3ce8`.
- Canonical tokenizer fit protocol recorded in all runs: 32-word docs, 300 docs, SHA-256 `feae52eeeb94d9192977137c387d4cd3b36411d855f15c330a04b2e6b21059ff`.
- Locked model windowing recorded in all runs: 36-word, train 267 / val 34 / test 34; windows file SHA-256 `f95d9dd97a9034de4488d68a449cd097c01a06f1f160067d88843c5b3ca98ad6`.
- Final-checkpoint-only evaluation evidenced (single final checkpoint per run; no selection field). No silent retries. No unregistered arms.
- All 12 run logs show aligned runner used: `TBAF_PHASE4I_FIT_PROTOCOL_ALIGNMENT_001/run_campaign_aligned.py`.
- Phase 4I correction applied without changing locked prereg/identities/dataset/config (manifests verified).

## 5. Resource accounting (Audit E) — PASS
- Used before campaign: 0.014373966613861502 GPU-h.
- Sum of 12 run GPU-hours: 2.0852745486111113 GPU-h.
- Cumulative: 2.0996485152249726 GPU-h. Remaining: 1.9003514847750274 GPU-h.
- Ceiling 4.0 not exceeded; 3.8 stop threshold not reached. No budget reset.
- Pre/post GPU snapshots present and consistent with RTX 3050 6GB Laptop GPU.

## 6. Scientific interpretation (Audit F) — PASS WITH DISCLOSED LIMITATIONS
- n=3 per arm reported; per-run and aggregates distinguished; population std correctly computed.
- No p-values/significance tests; no tokenizer winner; no model-superiority/source-text compression/source-text likelihood-equivalence claims.
- **F-004 (OBSERVATION):** bits-per-token is per-tokenizer-token-stream (not source-text-normalized). Campaign prohibits wrong claims, but paper tables must carry an explicit caveat.
- **F-005 (OBSERVATION):** determinism evidence is narrow (Phase 4E char_reference, 1 seed, 100 steps, 2 fresh processes) as preregistered.
- Single-domain corpus and small-seed limitations must remain explicit in paper/report.
- F-001/F-002 should be disclosed in paper/report package.

## 7. Historical preservation (Audit G) — PASS
- Phase 4G lock, B4H-01 forensics, Phase 4I alignment all preserved with manifests verified.
- Phase 4H blocked-preflight artifacts (`PREFLIGHT_TOKENIZER_SMOKE.json`, original preflight) remain present alongside executed campaign evidence.
- B4H-01 blocker resolved by documented Option A alignment; blocker status updated in place (traceable). No historical failure records deleted.
- Original wheels/datasets/windows/config/prereg unchanged (hash-verified).

## Findings summary
- Critical: 0
- Major: 1 (F-001 n_params naming/buffer accounting ambiguity; disclosed)
- Minor: 2 (F-002 packaging traceability nuance; F-003 BPE-hash note already handled)
- Observations: 2 (F-004 bpt comparability caveat; F-005 narrow determinism scope)

## Final verdict
**AUDIT_PASSED_WITH_DISCLOSED_LIMITATIONS**

The evidence is internally consistent, manifests verify, metrics reconcile exactly, and protocol/budget controls are evidenced.

## Suitability (conditional on carrying disclosed limitations/caveats)
1. **Research-paper drafting:** SUITABLE, provided F-001/F-004/F-005 and single-domain/small-seed limits are explicitly disclosed; no winner/superiority/compression/likelihood-equivalence claims.
2. **Technical report preparation:** SUITABLE, with same disclosures.
3. **Future GitHub publication review:** SUITABLE FOR REVIEW PREPARATION (not itself authorization to publish); include manifests/evidence packages and disclosed limitations.

Passing this audit does not itself authorize publication.
