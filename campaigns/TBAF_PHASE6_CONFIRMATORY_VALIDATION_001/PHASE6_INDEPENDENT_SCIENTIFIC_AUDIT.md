# Independent Scientific Audit of TBAF Phase 6 (`TBAF_PHASE6_CONFIRMATORY_VALIDATION_001`)

**Audit Date:** `2026-12-17T21:30:00+05:30`  
**Scope:** Independent, read-only audit of scripts, frozen configurations, raw `.pt` checkpoints, split caches, 50 run logs, statistical calculations, CPU scaling data, figure CSVs, and publication bundle under `C:\Users\Done m s\RTF-V5\TBAF_PHASE6_CONFIRMATORY_VALIDATION_001\`.  
**Constraint Compliance:** Zero completed experimental outputs, configs, datasets, checkpoints, scripts, figures, or publication-bundle files were modified; nothing was rerun or pushed to GitHub.

---

## 1. Experimental Integrity

1. **Matrix & Execution Completeness (`50 / 50` PASS):**
   - [phase6_run_matrix.json](file:///C:/Users/Done%20m%20s/RTF-V5/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/configs/phase6_run_matrix.json) defines `50` runs (`5 arms × 2 datasets × 5 seeds: 20261221–20261225`). All `50 / 50` run folders contain valid `result.json` (`status = "COMPLETED"`), `STATUS.txt`, `losses.jsonl` (`600` logged optimizer steps each), and `checkpoint_best.pt`, with `0` missing or duplicate runs.
   - `configs/phase6_prereg_locked.json` matches its stored SHA-256 lock (`334b19359c4ed37cdcde2d705bab90a6b7254783ab96a4da5154d2f9d2c75949`).
   - All `50 / 50` runs report `"deterministic_algorithms_error": null` under PyTorch `2.13.0+cu130`.
2. **Checkpoint Hash Integrity (`50 / 50` PASS):**
   - Independent SHA-256 verification of all `50` `checkpoint_best.pt` binaries against `result.json["checkpoint"]["sha256"]` returned **`0` mismatches**.
   - All `62` staged files inside `publication_bundle/MANIFEST.sha256` verified with **`0` mismatches**.
3. **Dataset Hygiene & Subtle Subset Sampling Defect:**
   - Verified zero file-path overlap across CPython `3.12.10` stdlib (`train = 1,276` chunks / `545` paths, `validation = 198` / `68` paths, `test = 179` / `64` paths; `train_val = 0`, `train_test = 0`, `val_test = 0`).
   - **Audit Finding (`train_eval_subset` alphabetical bias):** In [prepare_phase6_datasets.py](file:///C:/Users/Done%20m%20s/RTF-V5/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/scripts/prepare_phase6_datasets.py#L98-L175), `cpython_stdlib` rows are preserved in sorted lexicographical path order, and [run_phase6.py](file:///C:/Users/Done%20m%20s/RTF-V5/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/scripts/run_phase6.py#L302) slices `train_docs[:250]` for `train_subset` evaluation. Consequently, `train_subset` evaluates early alphabetical modules (`__future__`, `asyncio`, `collections`, etc.) rather than an i.i.d. sample across `Lib/`, causing systematically higher train-subset NLL than full-corpus test NLL and yielding artificial **negative overfit gaps** (`-0.3104` nats for `BPE_2K` and `-0.0351` nats for `BYTE_260` on `cpython_stdlib`).
4. **Preregistration Scope Gap:**
   - `phase6_prereg_locked.json` locks arms, datasets, seeds, `BPB` comparability policies, and architectural fixes, **but does not pre-specify inferential statistical test formulas, Holm adjustment families, or Top-1 / throughput confirmatory hypotheses**. Those tests in `analyze_phase6.py` are analytical/post-hoc rather than strictly pre-registered confirmatory tests.

---

## 2. Model Architecture & Parameter Accounting

1. **Backbone Parity & Parameter Definition:**
   - Every run (`50 / 50`) reports `backbone_transformer_params = 3,159,552` (4 transformer blocks × `789,760` + final `ln_f` `512`).
   - **Audit Note on `pos_emb`:** `count_params()` in [run_phase6.py](file:///C:/Users/Done%20m%20s/RTF-V5/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/scripts/run_phase6.py#L188-L198) matches `"emb" in n`, grouping the shared `pos_emb` (`256 × 256 = 65,536` params) under `embedding_params` rather than `backbone_transformer_params`. Because `ctx = 256` and `d_model = 256` are constant across all runs, the true shared non-vocabulary core is `3,225,088` params (`3,159,552 + 65,536`).
2. **Total Parameter Divergence (`12.0×` Span):**
   - Vocabulary-dependent embeddings create large total parameter differences: `BYTE_260` (`3,291,648`), `BPE_2K` (`3,749,376`), `RTF_FLAT` (`7,092,736` GSM8K; `19,291,648` Stdlib), `RTF_FACTORED` (`7,104,256` GSM8K; `19,305,472` Stdlib), and `NRTF_CLEANROOM` (`15,285,760` GSM8K; `39,587,840` Stdlib — **`12.03×`** `BYTE_260`).
3. **Weight Tying & `FactoredGPTSmall` Structural Differences:**
   - Auditing `10 / 10` unique cell checkpoints confirmed bitwise equality (`torch.equal`) between tied embedding and output head tensors (`tok_emb == lm_head`, `value_emb == value_head`), plus identical `65,536`-element `causal_mask` buffers.
   - `FactoredGPTSmall` differs architecturally from `GPTSmall`: it sums 3 embeddings (`type + role + value + pos`) and predicts 3 separate heads (`type_head` and `role_head` **untied**, adding `+11,520` params on GSM8K and `+13,824` on Stdlib), optimizing `loss_t + loss_r + loss_v` where 2 of every 3 target factors are `<none>` padding tags. Thus, its step-0 loss (`15.02` / `16.81` nats) and trained `BPT` represent a **3-head factored surrogate sum**, not an equivalent 1-step flat categorical likelihood.

---

## 3. Tokenizer Validation (`RTF 0.2.1`, `RTF_FACTORED`, & `NRTF_CLEANROOM`)

1. **RTF Structured vs. Raw Source Guarantees:**
   - Structured `[T,R,V]` atom round-trip passes **`200/200` EXACT** (GSM8K, MBPP) and **`179/179` EXACT** (`cpython_stdlib`), and `V01–V05` schema guards plus `rtf_atoms` save/load PASS.
   - Raw source-text round-trip is **`NOT SUPPORTED`** on all splits, and `rtf_char` serialization fails (`AttributeError` = `RTF-SER-01`).
   - Held-out `<unk>` OOV rates: `0.83%` (GSM8K), `3.69%` (`cpython_stdlib`), `5.26%` (`mbpp_sanitized`).
2. **Critical Finding — 50% Structural Tag Inflation in `RTF_FLAT`:**
   - Direct inspection of `cache/*__RTF_FLAT/encoded_splits.pkl` proves that **`50.0%`** of all held-out `RTF_FLAT` test tokens are alternating structural `T:` / `R:` tags drawn from a tiny closed template (`8–9` types, `26–34` roles):
     - `gsm8k_main`: `0.32%` `T:`, `49.68%` `R:`, `48.85%` value atoms, `0.83%` `<unk>`, `0.32%` `<eos>`.
     - `cpython_stdlib`: `0.05%` `T:`, `49.95%` `R:`, `46.26%` value atoms, `3.69%` `<unk>`, `0.05%` `<eos>`.
   - Consequently, `RTF_FLAT`'s `57.39%` (GSM8K) and `55.67%` (Stdlib) Top-1 next-token accuracy reflects heavy predictability of alternating structural `R:` markers and `<unk>` classes — **it is NOT evidence of superior language-modeling capability over `BPE_2K` (`29.21%` / `26.10%`)**.
3. **Flat vs. Factored RTF:**
   - `RTF_FACTORED` offers **no measured benefit**: Top-1 joint accuracy matches `RTF_FLAT` (`57.30%` vs `57.39%` GSM8K; `55.65%` vs `55.67%` Stdlib), while total parameters are slightly higher, summed surrogate BPT is slightly worse (`3.331` vs `3.301`; `3.881` vs `3.785`), CPU encoding is slower (`0.50` vs `0.63 MB/s` GSM8K `N=500`), and Rényi `value`-channel efficiency is halved (`0.104` vs `0.205` on Stdlib) due to `<none>` frequency dominance.
4. **NRTF Clean-Room Prototype (`NON_CANONICAL_PROTOTYPE_0_1_0`):**
   - Verified 100% identical to `Done-2005/RTF-NRTF-Tokenizer` (`experimental/nrtf-aww-cleanroom-prototype`), **but remains non-canonical (`G4` provenance unresolved; original `aww 0.1.0` wheel failed `AWW-WHL-INST-01`)**.
   - Achieves highest token compression (`0.1845` GSM8K, `0.1092` Stdlib `tok/B`), at severe fidelity cost: `5.95%` (GSM8K), `16.64%` (Stdlib), and `27.90%` (MBPP) OOV `<unk>`, `188/200` and `171/179` lossy raw round-trips, massive vocabulary growth (`47,112` / `142,042`), `40.5–40.9%` test singletons, and lowest LM predictability (`21.60%` / `18.07%` Top-1, `8.241` / `10.349` BPT).

---

## 4. Statistical Validity

1. **Exact Arithmetic Recomputation (`PASS`):**
   - Independently recomputed all `10` cell means and sample SDs (`ddof=1`) with **`0.0` maximum discrepancy**, and verified all `paired_t` and `p` values in `phase6_statistical_tests.json` within `1e-12`.
2. **Assumptions Check (`n = 5`):**
   - Shapiro-Wilk normality tests on all `10` paired-difference vectors returned $p \in [0.1368, 0.9997]$ (no detectable non-normality, though Shapiro-Wilk has low power at $n=5$).
   - Exact non-parametric two-sided Wilcoxon signed-rank tests yield **`p = 0.0625`** across every pair (the mathematical floor at $n=5$ for `5/5` same-sign pairs).
3. **Why Reported `Hedges' g` (`-57.24` to `-276.17`) Is Inflated:**
   - First, `analyze_phase6.py` computes **unpaired** pooled-SD `hedges_g` rather than paired-difference Cohen's $d_z = \bar{d} / s_d$ (though $d_z$ itself is `-40.94` and `-144.72` for valid `BPB`, and `-69.53` to `-211.59` for `BPT`).
   - Second, and more fundamentally, all `5` seeds train and test on **the exact same pre-cached document splits** (`encoded_splits.pkl`), varying only weight init, dropout mask, and batch shuffle. Within-cell seed SD (`0.0026–0.0161` nats) measures only optimization noise — **not corpus/document sampling uncertainty**. Dividing multi-bit cross-tokenizer gaps by near-zero seed jitter produces artificially huge standardized effect sizes (`|g| > 50`) that must not be interpreted as population-level standardized effect sizes.
4. **Exploratory vs. Confirmatory Classification:**
   - Only `BYTE_260` vs `BPE_2K` lossless `BPB` tests test true equivalent byte-normalized cross-entropy; `BPT`, `Top-1 Acc`, and `overfit_gap` cross-arm tests are **strictly descriptive / stream-dependent**, and because `phase6_prereg_locked.json` did not pre-specify exact inferential tests or $\alpha$-families, all `p`-values are analytical rather than pre-registered confirmatory proof.

---

## 5. Performance, Generalization, & Confounds

1. **GSM8K vs. CPython Stdlib Separately:**
   - On `gsm8k_main` (`batch=8`, max vocab `47,112`), `BPE_2K` compresses lossless `BPB` from `2.9213` (`BYTE_260`) to `1.9024`; on `cpython_stdlib` (`batch=2`, max vocab `142,042`), `BPE_2K` improves `BPB` from `2.8794` to `1.9255`.
2. **8× Corpus-Epoch Exposure Confound (`600` Fixed Optimizer Steps):**
   - Holding step count (`600` steps) and sequence context (`256` tokens) fixed creates wildly unequal source-corpus exposure: on `cpython_stdlib`, `BYTE_260` saw **`0.55` corpus epochs** (`~4.79M` tokens), `BPE_2K` saw **`1.62` epochs**, `RTF_FLAT`/`RTF_FACTORED` saw **`1.86` epochs**, and `NRTF_CLEANROOM` saw **`4.41` epochs** (explaining much of `NRTF_CLEANROOM`'s higher `overfit_gap = +0.1515` Stdlib / `+0.3333` GSM8K).
3. **CPU Scaling Interference at `N = 500` (`cpython_stdlib`):**
   - Inspecting raw trial timings in [toyc_scaling_benchmark.json](file:///C:/Users/Done%20m%20s/RTF-V5/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/results/toyc_scaling_benchmark.json) revealed severe mid-batch regime shift during `[cpython_stdlib] N=500`: `BPE_2K_BATCH` swung from `1,292–1,916 ms` in trials 1–3 down to `375–419 ms` in trials 6–10 (`mean = 776.1 ms`, `SD = 540.2 ms`), while `RTF_FLAT` (`1.38 -> 3.98 MB/s`) and `NRTF_CLEANROOM` (`16.60 -> 47.44 MB/s`) jumped abruptly relative to steady `N=25–250` curves because concurrent Phase 5B `B013` CPU/memory pressure interfered with `task-601`. `N=500` Stdlib speedups (`47.44 MB/s`) are unreliable until re-run on an idle host.
4. **Top-1 Accuracy Insufficiency:**
   - As shown in Section 3 (`50.0%` `T:/R:` template tags in `RTF_FLAT`) and `OOV <unk>` absorption (`16.6%` Stdlib, `27.9%` MBPP in `NRTF`), Top-1 accuracy without downstream task evaluation (e.g., GSM8K exact numeric solve rate or HumanEval pass@k) or aligned lossless byte-level likelihood cannot measure true language-model competence.

---

## 6. Figures & Reproducibility

- All `9` figure CSV files under `figures/Source_Data/` (`Fig1`–`Fig9`) were cross-checked (`12, 12, 8, 10, 10, 18, 96, 70, 6` data rows) and match `results/*.json`.
- `Fig1`–`Fig9` axes, units, `NOT COMP.` `BPB` exclusions, and hardware footers accurately reflect the data, with two minor caveats:
  1. `Fig7` (`N=500` CPython Stdlib panel) plots the `B013`-perturbed jump (`BPE_2K_BATCH` `SD = 540 ms`, `NRTF` spike to `47.44 MB/s`).
  2. In `Fig3`, the `Byte-260` bar annotation `5.6 (exp 5.6)` slightly touches the overlaid uniform-entropy marker, and in `Fig4C`, adjacent bar text (`2.92 2.88`) nearly touches horizontally.
- All outputs are deterministically regenerable from supplied scripts ([PHASE6_REPRODUCIBILITY_CHECKLIST.md](file:///C:/Users/Done%20m%20s/RTF-V5/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/PHASE6_REPRODUCIBILITY_CHECKLIST.md)).

---

## 7. Research Claim Classifications (Summary)

Full structured table in [PHASE6_CLAIM_EVIDENCE_MATRIX.csv](file:///C:/Users/Done%20m%20s/RTF-V5/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/PHASE6_CLAIM_EVIDENCE_MATRIX.csv):
- **VALIDATED (`3`):** `CLM-01` (GPT-2 init & weight-tying remediation), `CLM-02` (Zero CPython stdlib path leakage & 100% test BPB denominator parity), `CLM-04` (`RTF 0.2.1` `V01–V05` guards & `100%` structured `[T,R,V]` round-trip fidelity).
- **PARTIALLY_VALIDATED (`3`):** `CLM-03` (`BPE_2K` outperforms `BYTE_260` on lossless `BPB`, qualified by post-hoc tests & unmatched epochs), `CLM-05` (`RTF_FLAT` code `tok/B` compression at cost of `62.7k` vocab, `3.69%` OOV, `12.1%` util, unsupported raw RT), `CLM-09` (`NRTF` prototype speed-vs-OOV/NLL trade-off, qualified by `N=500` CPU interference & 4.41-epoch exposure).
- **INCONCLUSIVE (`1`):** `CLM-08` (Canonical `NRTF`/`AWW` performance remains unproven because `NRTF_CLEANROOM` is a non-canonical prototype with `G4` unresolved).
- **NOT_VALIDATED (`3`):** `CLM-06` (`RTF_FLAT` LM accuracy/BPT superiority over `BPE_2K` — invalidated as a cross-arm LM comparison by `50.0%` alternating `T:/R:` tags, `BPB` incomparability, and `19.3M` vs `3.75M` total params), `CLM-07` (`RTF_FACTORED` improvement over `RTF_FLAT` — neutral/worse on NLL, total params, and CPU speed), `CLM-10` (Reported `Hedges' g` `-57` to `-276` as proof of generalizable superiority — invalidated by seed-only variance and post-hoc testing).

---

## 8. Recommended Remediation Before External Paper Submission

1. **Re-run [benchmark_toyc_scaling.py](file:///C:/Users/Done%20m%20s/RTF-V5/TBAF_PHASE6_CONFIRMATORY_VALIDATION_001/scripts/benchmark_toyc_scaling.py) on an idle CPU** (`0%` background GPU/training load) so `Fig7` `N=500` `cpython_stdlib` reflects clean timing without `B013` interference *(requires no GPU retraining)*.
2. **Audit/amend reporting metrics in `analyze_phase6.py` & `PHASE6_RESEARCH_VALIDATION_REPORT.md`:**
   - Replace unpaired `hedges_g` with paired $d_z$ alongside explicit seed-jitter variance disclosure, and label inferential tests analytical/exploratory rather than pre-registered.
   - Disclose `pos_emb` (`65,536` params), `12.0×` total-parameter span, `0.55–4.41` epoch exposure spread, alphabetical `train_docs[:250]` negative `overfit_gap` artifact, and `RTF_FLAT`'s `50.0%` `T:/R:` structural-tag share on Top-1 accuracy (optionally adding a read-only `value-atom-only` evaluation pass over existing checkpoints).
3. **Maintain strict claim discipline:** Present `RTF 0.2.1` as a deterministic **structured `[T,R,V]` AST/atom tokenizer** (not a lossless byte-stream LM tokenizer), keep `RTF_FACTORED` as a neutral/negative ablation, and keep `NRTF_CLEANROOM` strictly separated as an internal non-canonical word-level benchmark prototype pending `G4` resolution.

---

## Final Verdict

**`PARTIALLY_VALIDATED_REQUIRES_REMEDIATION`**

All 50 GPU runs executed cleanly without corruption, halting, or arithmetic errors, establishing clean engineering remediation of Phases 5/5B and honest descriptive profiles for `BYTE_260`, `BPE_2K`, `RTF 0.2.1`, and `NRTF_CLEANROOM`. However, before submitting or publishing Phase 6 as finished scientific evidence, the `N=500` CPU scaling measurement must be re-run on an idle system and reporting must remediate post-hoc statistical framing, inflated seed-only `Hedges' g`, alphabetical `train_eval_subset` negative gaps, `RTF` 50%-structural-tag Top-1 inflation, and total-param/epoch confounds.
