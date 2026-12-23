# PHASE 5 EXECUTION STATE AND SCIENTIFIC VALIDITY AUDIT

- **Audit Date / Local Time:** `2026-12-17T11:13:51+05:30`
- **Primary Workspace Audited:** `C:\Users\Done m s\RTF-V5\TBAF_PHASE5_EXECUTION_001\`
- **Related Evidence Audited:** `C:\Users\Done m s\RTF-V5\RTF_NRTF_SCIENTIFIC_RESEARCH\`, `C:\Users\Done m s\RTF-V5\RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001\`, `C:\Users\Done m s\RTF-V5\RTF_NRTF_OPTIMIZER_POC\`
- **Mode:** Strictly read-only reconciliation and validity audit (no training processes started, restarted, paused, or terminated; no scripts, configs, datasets, checkpoints, manifests, or historical reports modified).

> **FINAL VERDICT:** **`EXISTING_CAMPAIGN_REQUIRES_REPLACEMENT`**

---

## 1. Actual Process State

### 1.1 Active Python / Campaign Processes (Verified Live via `Win32_Process`)

* **Original `TBAF_PHASE5_EXECUTION_001` Campaign Process (`run_campaign.py` / `run_phase5.py`):** **NOT RUNNING — FINISHED cleanly.**
  * The sequential campaign loop (`scripts/run_campaign.py`) completed all **30 / 30** runs on `2026-12-16` at **`19:48:11`** (`campaign.log` ends with `[30/30] RUN gsm8k_main__factored_rtf__seed_20261225`, `DONE gsm8k_main__factored_rtf__seed_20261225`, `CAMPAIGN LOOP FINISHED`).
  * Post-campaign scripts (`verify_runs.py` and `analyze_phase5.py`) subsequently ran on `2026-12-16` at `19:49:01–19:49:05`, updating `results/run_completion_matrix.{json,csv}` and writing `aggregate_stats.json`, `all_runs_raw.json`, `pairwise_vs_bpe.json`, and `per_run_results.csv`.
* **Other Active Python Process Observed (`2026-12-17T11:13:51+05:30`):**
  * `PID 14412` (Parent `PID 11288`), `python.exe` started `12/17/2026 11:05:57 AM`:
    `"C:\Users\Done m s\AppData\Local\Programs\Python\Python312\python.exe" "C:\Users\Done m s\RTF-V5\TBAF_PHASE5B_EXECUTION_001\scripts\run_phase5b.py" --run-id B011 --arm A0 --dataset python_stdlib --seed 20261222 --out-root "C:\Users\Done m s\RTF-V5\TBAF_PHASE5B_EXECUTION_001" --max-steps 600 --eval-every 100 --batch-size 4 --grad-accum 8`
  * This is a separate follow-on workspace (`TBAF_PHASE5B_EXECUTION_001`), outside `TBAF_PHASE5_EXECUTION_001\`, left untouched.

### 1.2 Latest Timestamps & `campaign.log` Tail (`TBAF_PHASE5_EXECUTION_001`)

* **`campaign.log`:** `81,302` bytes, last modified `2026-12-16T19:48:11`.
  * Final lines:
    ```text
    DONE gsm8k_main__factored_rtf__seed_20261225
    CAMPAIGN LOOP FINISHED
    ```
* **Latest completed run (`#30`, `gsm8k_main__factored_rtf__seed_20261225`):** `train.log` step `1000/1000` at `2026-12-16T19:48:01`; directory / artifacts finalized `2026-12-16T19:48:11`.
* **Results artifacts (`results/`):**
  * `run_completion_matrix.json` (`34,827` B) & `run_completion_matrix.csv` (`13,075` B): `2026-12-16T19:49:01` (`completed: 30` of `30`).
  * `aggregate_stats.json` (`12,385` B), `all_runs_raw.json` (`108,758` B), `pairwise_vs_bpe.json` (`1,009` B), `per_run_results.csv` (`12,533` B): `2026-12-16T19:49:05`.
* **Empty scaffold directories remaining at `TBAF_PHASE5_EXECUTION_001\`:** `checkpoints\`, `figures\`, `manifests\`, `models\`, `stats\`.

### 1.3 Explanation of Discrepancy Between Earlier `4/30`, `8/30`, `14/30`, and Current `30/30` Reports

There is **no hidden failure or metric manipulation** across those counts — they are point-in-time snapshots taken while `run_campaign.py` executed sequentially on `2026-12-16` from `15:17:04` to `19:48:11`:

| Report / Snapshot | Timestamp (`2026-12-16`) | Completed Reported | Exact Execution State at That Moment |
|---|---|---:|---|
| `RTF_NRTF_SCIENTIFIC_RESEARCH` (`09_FINAL_REPORTS/*`, `08_PUBLICATION_EVIDENCE/*`) | `15:57:53` | **4 / 30** | `mbpp_sanitized__bpe_baseline` seeds `21–24` completed (`25` finished at `15:49:44`, `flat_rtf` in progress) |
| Initial `results/run_completion_matrix.{json,csv}` snapshot | `16:08:45` | **8 / 30** | `bpe_baseline` (`5/5`) + `flat_rtf` seeds `21–23` (`3/5`) completed; `flat_rtf` seed `24` actively writing (`has_config=true, has_log=true, has_result=false`, hence `INCOMPLETE_OR_MISSING_RESULT`) |
| Prior audit snapshot (`14/30`) | `~16:53–16:59` | **14 / 30** | `bpe_baseline` (`5/5`) + `flat_rtf` (`5/5`) + `factored_rtf` seeds `21–24` (`4/5`) completed; `factored_rtf` seed `25` running (`16:53:16–17:00:01`) |
| Mid-campaign check (before GSM8K completion) | `17:13:13` | **15 / 30** | All 15 MBPP runs completed; Run #16 (`gsm8k_main__bpe_baseline__seed_20261221`) running `ByteBpeTokenizer.fit()` (`config.json` existed without `result.json`); #17–30 not started |
| **Final Campaign & Current Audit State** | **`19:48:11` (`2026-12-17T11:13:51`)** | **30 / 30** | **All 30 expected runs COMPLETE** (`15` MBPP finished `15:24–17:00`; `15` GSM8K finished `17:32–19:48`) |

Note also why `gsm8k_main__bpe_baseline` took ~21–22 minutes per run (`17:00 -> 17:32 -> 17:54 -> 18:15 -> 18:36 -> 18:57`): `ByteBpeTokenizer.fit()` in `bpe_tokenizer.py` (L61–92) rebuilds `Counter(zip(ids, ids[1:]))` over `3,644,058` bytes on each of `1,789` merges per seed.

---

## 2. Reconciled 30-Run Matrix (`configs/run_matrix.json`)

Every expected run directory exists (`30/30`), training started and reached `1000/1000` in every run (`30/30`), every `result.json` is valid (`30/30`), and every `checkpoint.pt` loads cleanly on CPU and matches its recorded SHA-256 and byte length (`30/30`):

| # | Expected `run_id` | Dir | Started | Last Step (`train.log`) | `result.json` Valid | `checkpoint.pt` Readable | Hash + Size Match | Final Status |
|---:|---|---|---|---|---|---|---|---|
| 1 | `mbpp_sanitized__bpe_baseline__seed_20261221` | Yes | Yes | `1000/1000` (`loss 0.0463`) | Yes | Yes | **PASS** (`0ff60364…`) | **COMPLETE** |
| 2 | `mbpp_sanitized__bpe_baseline__seed_20261222` | Yes | Yes | `1000/1000` (`loss 0.0547`) | Yes | Yes | **PASS** (`ebcb7c19…`) | **COMPLETE** |
| 3 | `mbpp_sanitized__bpe_baseline__seed_20261223` | Yes | Yes | `1000/1000` (`loss 0.0492`) | Yes | Yes | **PASS** (`abdbc131…`) | **COMPLETE** |
| 4 | `mbpp_sanitized__bpe_baseline__seed_20261224` | Yes | Yes | `1000/1000` (`loss 0.0480`) | Yes | Yes | **PASS** (`78ea46a6…`) | **COMPLETE** |
| 5 | `mbpp_sanitized__bpe_baseline__seed_20261225` | Yes | Yes | `1000/1000` (`loss 0.0526`) | Yes | Yes | **PASS** (`57ae15f4…`) | **COMPLETE** |
| 6 | `mbpp_sanitized__flat_rtf__seed_20261221` | Yes | Yes | `1000/1000` (`loss 0.3777`) | Yes | Yes | **PASS** (`93a594ff…`) | **COMPLETE** |
| 7 | `mbpp_sanitized__flat_rtf__seed_20261222` | Yes | Yes | `1000/1000` (`loss 0.4496`) | Yes | Yes | **PASS** (`7062227c…`) | **COMPLETE** |
| 8 | `mbpp_sanitized__flat_rtf__seed_20261223` | Yes | Yes | `1000/1000` (`loss 0.4514`) | Yes | Yes | **PASS** (`9bce5b7f…`) | **COMPLETE** |
| 9 | `mbpp_sanitized__flat_rtf__seed_20261224` | Yes | Yes | `1000/1000` (`loss 0.2831`) | Yes | Yes | **PASS** | **COMPLETE** |
| 10 | `mbpp_sanitized__flat_rtf__seed_20261225` | Yes | Yes | `1000/1000` (`loss 0.3135`) | Yes | Yes | **PASS** | **COMPLETE** |
| 11 | `mbpp_sanitized__factored_rtf__seed_20261221` | Yes | Yes | `1000/1000` (`loss 0.5017`) | Yes | Yes | **PASS** (`945ff15c…`) | **COMPLETE** |
| 12 | `mbpp_sanitized__factored_rtf__seed_20261222` | Yes | Yes | `1000/1000` (`loss 0.5261`) | Yes | Yes | **PASS** | **COMPLETE** |
| 13 | `mbpp_sanitized__factored_rtf__seed_20261223` | Yes | Yes | `1000/1000` (`loss 0.5599`) | Yes | Yes | **PASS** | **COMPLETE** |
| 14 | `mbpp_sanitized__factored_rtf__seed_20261224` | Yes | Yes | `1000/1000` (`loss 0.5703`) | Yes | Yes | **PASS** | **COMPLETE** |
| 15 | `mbpp_sanitized__factored_rtf__seed_20261225` | Yes | Yes | `1000/1000` (`loss 0.5503`) | Yes | Yes | **PASS** | **COMPLETE** |
| 16 | `gsm8k_main__bpe_baseline__seed_20261221` | Yes | Yes | `1000/1000` (`loss 6.5423`) | Yes | Yes | **PASS** | **COMPLETE** |
| 17 | `gsm8k_main__bpe_baseline__seed_20261222` | Yes | Yes | `1000/1000` (`loss 6.4875`) | Yes | Yes | **PASS** | **COMPLETE** |
| 18 | `gsm8k_main__bpe_baseline__seed_20261223` | Yes | Yes | `1000/1000` (`loss 6.2669`) | Yes | Yes | **PASS** | **COMPLETE** |
| 19 | `gsm8k_main__bpe_baseline__seed_20261224` | Yes | Yes | `1000/1000` (`loss 6.4210`) | Yes | Yes | **PASS** | **COMPLETE** |
| 20 | `gsm8k_main__bpe_baseline__seed_20261225` | Yes | Yes | `1000/1000` (`loss 6.4650`) | Yes | Yes | **PASS** | **COMPLETE** |
| 21 | `gsm8k_main__flat_rtf__seed_20261221` | Yes | Yes | `1000/1000` (`loss 3.3412`) | Yes | Yes | **PASS** | **COMPLETE** |
| 22 | `gsm8k_main__flat_rtf__seed_20261222` | Yes | Yes | `1000/1000` (`loss 3.5525`) | Yes | Yes | **PASS** | **COMPLETE** |
| 23 | `gsm8k_main__flat_rtf__seed_20261223` | Yes | Yes | `1000/1000` (`loss 3.4681`) | Yes | Yes | **PASS** | **COMPLETE** |
| 24 | `gsm8k_main__flat_rtf__seed_20261224` | Yes | Yes | `1000/1000` (`loss 3.3449`) | Yes | Yes | **PASS** | **COMPLETE** |
| 25 | `gsm8k_main__flat_rtf__seed_20261225` | Yes | Yes | `1000/1000` (`loss 3.1999`) | Yes | Yes | **PASS** | **COMPLETE** |
| 26 | `gsm8k_main__factored_rtf__seed_20261221` | Yes | Yes | `1000/1000` (`loss 3.5411`) | Yes | Yes | **PASS** | **COMPLETE** |
| 27 | `gsm8k_main__factored_rtf__seed_20261222` | Yes | Yes | `1000/1000` (`loss 3.5321`) | Yes | Yes | **PASS** | **COMPLETE** |
| 28 | `gsm8k_main__factored_rtf__seed_20261223` | Yes | Yes | `1000/1000` (`loss 3.2748`) | Yes | Yes | **PASS** | **COMPLETE** |
| 29 | `gsm8k_main__factored_rtf__seed_20261224` | Yes | Yes | `1000/1000` (`loss 3.2398`) | Yes | Yes | **PASS** | **COMPLETE** |
| 30 | `gsm8k_main__factored_rtf__seed_20261225` | Yes | Yes | `1000/1000` (`loss 3.4544`) | Yes | Yes | **PASS** | **COMPLETE** |

**Totals:** `COMPLETE = 30`, `INCOMPLETE = 0`, `FAILED = 0`, `NOT_STARTED = 0`, `UNKNOWN = 0` (`Total = 30`).

---

## 3. Integrity Verification

* **Preregistration (`configs/phase5_prereg_locked.json`):** SHA-256 `8a0d69622e5de48c135aea93f0a8f9ae15b106a615790c6a70239a5fb77ac3fa` matches `configs/phase5_prereg_locked.sha256` and the copy in `RTF_NRTF_SCIENTIFIC_RESEARCH/08_PUBLICATION_EVIDENCE/Experiment_Inventory/phase5_prereg_locked.json`. **PASS.**
* **Run Matrix (`configs/run_matrix.json`):** SHA-256 `c98b31530eec6b823d1032b9e1348ebba5c6e35f587a45169ca5d2ff977f448a` matches `08_PUBLICATION_EVIDENCE/Experiment_Inventory/run_matrix.json`. **PASS.**
* **Tokenizer Artifacts (`phase5_prereg_locked.json`):**
  * `bpe_tokenizer.py`: `f454c166d60b15fe2909008d60886dd4674de6749428a26fbbe4b0de7b42e0ca`. **PASS.**
  * `relational_token_framework-0.2.1-py3-none-any.whl`: `143e77ba1f5c1991e39afd3abf900a04b0bfae8d311f1cd80b5152d33cc79945`. **PASS.**
* **Run Artifacts (`30/30`):** All 30 `checkpoint.pt` files load cleanly via `torch.load(..., map_location="cpu", weights_only=False)` with `model_state` present, exact byte-size match, and exact SHA-256 match against `result.json`. All 30 `config.json` files are present and match matrix identity. **PASS (`30/30`).**
* **Dataset Manifests (`datasets_prepared/{mbpp,gsm8k}/{train,validation,test}`):**
  * `sha256_jsonl`: **6/6 PASS** (`load_docs()` reads `.jsonl`).
  * `sha256_text` vs `.txt`: Manifest hashes `"\n".join(docs).encode("utf-8")` (verified exact on `mbpp/train`: `55ff3a28…`), while Windows `.txt` files contain `\r\n` CRLF translation. Does not affect `.jsonl` training/evaluation inputs.
* **Related Evidence Manifests (`RTF_NRTF_SCIENTIFIC_RESEARCH`):**
  * `08_PUBLICATION_EVIDENCE/Manifests/MANIFEST.sha256`: **57/57 OK, BAD=0, MISSING=0**.
  * `09_FINAL_REPORTS/MANIFEST.sha256`: **57/57 OK, BAD=0, MISSING=0**.

---

## 4. Initialization Defect Analysis (`scripts/run_phase5.py`)

### 4.1 Exact Implementation Findings

Inspected `scripts/run_phase5.py` L148–196 (`GPTSmall` and `FactoredGPTSmall`):

1. **Token / Value Embeddings:**
   * `GPTSmall` (L160): `self.tok_emb = nn.Embedding(vocab_size, d_model, padding_idx=PAD)`
   * `FactoredGPTSmall` (L178–180): `self.type_emb`, `self.role_emb`, `self.value_emb = nn.Embedding(..., d_model, padding_idx=PAD)`
   * **No custom initialization is applied.** PyTorch default `nn.Embedding` initialization draws weights from $\mathcal{N}(0, 1)$ (`std ≈ 1.0`).
2. **Positional Embeddings:** `self.pos_emb = nn.Embedding(ctx, d_model)` — also default $\mathcal{N}(0, 1)$.
3. **Weight Tying & Absent Output-Head Scaling:**
   * `GPTSmall` (L165–166): `self.lm_head = nn.Linear(d_model, vocab_size, bias=False); self.lm_head.weight = self.tok_emb.weight`
   * `FactoredGPTSmall` (L185): `self.value_head = nn.Linear(d_model, value_vocab, bias=False); self.value_head.weight = self.value_emb.weight`
   * Untied `self.type_head` and `self.role_head` (L186–187) retain Kaiming-uniform `nn.Linear` initialization (`std ≈ 0.035–0.042`).
   * **Output logits are NOT scaled** (no $1/\sqrt{d_{\text{model}}}$, no `0.02` std init).
4. **Scope & Persistence Across All Completed Runs:**
   * **Affects all 3 arms** (`bpe_baseline`, `flat_rtf`, and `factored_rtf` via tied `value_head` = `value_emb`) and **both datasets** (`mbpp_sanitized` and `gsm8k_main`).
   * **Present in all 30/30 run histories** (`losses_first_last[0]` in `result.json`) and persists into final checkpoints (`emb[1:].std = 0.9805–0.9820`; mean row norms `17.53–17.54` at `d_model=320`, `15.69–15.70` at `d_model=256`, `13.58` at `d_model=192`).

### 4.2 Mechanism & Initial Cross-Entropy Comparison

Because `CausalBlock` uses pre-LayerNorm residuals (`x = x + attn(ln1(x))`, `x = x + mlp(ln2(x))`), the residual stream remains dominated by the $\mathcal{N}(0,1)$ input embedding (`tok_emb(inp) + pos_emb(pos)` in `GPTSmall`; 4 summed embeddings in `FactoredGPTSmall`). `self.ln_f(x)` normalizes coordinate variance to `1`, preserving high cosine alignment with `tok_emb(inp)`. Dotting with the unscaled tied `lm_head.weight = tok_emb.weight` creates an extreme logit spike on the **current input token** `inp_t`, making `P(argmax == inp_t) ≈ 1.0000` at step 0 instead of near-uniform logits:

| Arm × Dataset | `d_model` | Tied Output Vocab $V$ | Expected Uniform CE $\ln(V)$ | Measured Step-0 CE (Synthetic Causal Input) | Step-0 Self-Logit `inp_t` & `P(argmax == inp)` | Recorded Step-1 Loss Range (`30/30` Actual Runs) |
|---|---:|---:|---:|---:|---:|---|
| MBPP `bpe_baseline` | `320` | `2048` | `7.6246` | **`214.02`** | `214.35` (`1.0000`) | **`213.97 – 214.75`** (`5/5`) |
| MBPP `flat_rtf` | `256` | `1303` | `7.1724` | **`164.46`** | `164.92` (`1.0000`) | **`163.01 – 165.78`** (`5/5`) |
| MBPP `factored_rtf` | `256` | `1288` (+`6`, `21`) | `~11.99`* (`7.16+1.79+3.04`) | **`130.05`** (`t:1.88, r:3.19, v:124.98`) | `v: 123.76` (`1.0000`) | **`120.46 – 128.17`** (`5/5`) |
| GSM8K `bpe_baseline` | `320` | `2048` | `7.6246` | **`214.99`** | `215.35` (`1.0000`) | **`214.56 – 216.52`** (`5/5`) |
| GSM8K `flat_rtf` | `192` | `15107` | `9.6229` | **`125.73`** | `126.51` (`1.0000`) | **`123.27 – 127.53`** (`5/5`) |
| GSM8K `factored_rtf` | `192` | `15085` (+`8`, `26`) | `~14.96`* (`9.62+2.08+3.26`) | **`97.36`** (`t:2.23, r:3.41, v:91.71`) | `v: 91.32` (`0.9971`) | **`90.58 – 97.02`** (`5/5`) |

*\*Note: Actual `factored_rtf` inputs frequently contain `<none>` in `value` when emitting `T:`/`R:` tokens, shifting real step-1 loss slightly below the synthetic all-active draw.*

### 4.3 Impact Assessment

* **Training stability:** `clip_grad_norm_(..., 1.0)` prevented `NaN` divergence across all 30 runs, **but** step-1 cross-entropy sits **6×–28× above entropy**, forcing a short 1,000-step budget (`49` warmup steps, `lr_peak=3e-4`) to spend optimization budget undoing a ~95–215 logit self-copying spike.
* **Comparability between tokenizer arms (COMPROMISED):** Because ~5M parameter-matching varied `d_model` across arms/datasets (`320` BPE vs `256` MBPP RTF vs `192` GSM8K RTF) and `FactoredGPTSmall` sums 4 embeddings (halving the normalized input projection vs `GPTSmall`), **initial loss distortion differs systematically across arms**: `215.5` vs `125.0` vs `94.7` on GSM8K; `214.4` vs `164.4` vs `125.2` on MBPP.
* **Interpretation of final test losses (COMPROMISED):** Inflated `emb.std ≈ 0.98` persists through step 1000 (`norm ≈ 13.6–17.5`), keeping logits sharp/overconfident. Combined with 120-doc MBPP memorization, this drives catastrophic held-out cross-entropy blow-up on BPE.
* **Scientific validity of the current campaign:** Compromised — arm-to-arm comparisons cannot isolate tokenizer representation effects from initialization-scale asymmetry and baseline collapse.

---

## 5. MBPP Overfitting Audit (& GSM8K Contrast)

### 5.1 MBPP Results Across All 15 Completed Runs

`mbpp_sanitized` train contains only **`120` documents (`58,551` bytes)**, yielding `121` chunks (`12,708` tokens) for BPE (**`~264.5` epochs** in 1,000 steps) and `197` chunks (`35,516` tokens) for RTF (**`~162.4` epochs**), trained with `~5.01M` parameters and `dropout = 0.0`:

| Arm & Seed | Step-1 Loss | Final Train Loss | Val Loss | Test Loss | Test BPT | Test BPB | BPB Status | Gap (Test − Train) |
|---|---:|---:|---:|---:|---:|---:|---|---:|
| **`bpe_baseline` (`oov=0.0`, `0.2911` tok/B)** | | | | | | | | |
| `seed_20261221` | `214.4326` | `0.0463` | `36.7333` | `36.7015` | `52.9491` | `15.2933` | `MEASURED` | `+36.6553` |
| `seed_20261222` | `214.7473` | `0.0547` | `35.3761` | `36.8313` | `53.1363` | `15.3474` | `MEASURED` | `+36.7766` |
| `seed_20261223` | `214.7102` | `0.0492` | `38.3847` | `39.7261` | `57.3126` | `16.5537` | `MEASURED` | `+39.6769` |
| `seed_20261224` | `213.9714` | `0.0480` | `36.6446` | `37.4198` | `53.9853` | `15.5926` | `MEASURED` | `+37.3718` |
| `seed_20261225` | `214.1909` | `0.0526` | `35.4043` | `36.9355` | `53.2867` | `15.3908` | `MEASURED` | `+36.8829` |
| **BPE Mean ± SD** | **`214.41 ± 0.33`** | **`0.0501 ± 0.0034`** | **`36.51 ± 1.23`** | **`37.52 ± 1.26`** | **`54.13 ± 1.82`** | **`15.64 ± 0.53`** | — | **`+37.47 ± 1.26`** |
| **`flat_rtf` (`oov=0.0526`, `0.5887` tok/B)** | | | | | | | | |
| `seed_20261221` | `164.2548` | `0.3777` | `4.9887` | `5.2578` | `7.5854` | `null` | `NOT COMPARABLE` | `+4.8800` |
| `seed_20261222` | `163.0083` | `0.4496` | `5.0455` | `5.0555` | `7.2936` | `null` | `NOT COMPARABLE` | `+4.6060` |
| `seed_20261223` | `163.7000` | `0.4514` | `5.0125` | `5.2870` | `7.6275` | `null` | `NOT COMPARABLE` | `+4.8356` |
| `seed_20261224` | `165.7813` | `0.2831` | `5.5811` | `5.9343` | `8.5615` | `null` | `NOT COMPARABLE` | `+5.6512` |
| `seed_20261225` | `165.2338` | `0.3135` | `5.3764` | `5.5863` | `8.0593` | `null` | `NOT COMPARABLE` | `+5.2728` |
| **Flat RTF Mean ± SD** | **`164.40 ± 1.12`** | **`0.3751 ± 0.0769`** | **`5.20 ± 0.26`** | **`5.42 ± 0.34`** | **`7.83 ± 0.49`** | — | — | **`+5.05 ± 0.41`** |
| **`factored_rtf` (`oov=0.0526`, `0.5887` tok/B)** | | | | | | | | |
| `seed_20261221` | `128.1700` | `0.5017` | `4.2655` | `4.5363` | `6.5445` | `null` | `NOT COMPARABLE` | `+4.0346` |
| `seed_20261222` | `126.1277` | `0.5261` | `4.7703` | `5.0105` | `7.2286` | `null` | `NOT COMPARABLE` | `+4.4843` |
| `seed_20261223` | `120.4645` | `0.5599` | `4.7550` | `5.0062` | `7.2224` | `null` | `NOT COMPARABLE` | `+4.4463` |
| `seed_20261224` | `125.4289` | `0.5703` | `4.5710` | `4.9108` | `7.0848` | `null` | `NOT COMPARABLE` | `+4.3405` |
| `seed_20261225` | `125.5749` | `0.5503` | `4.6303` | `4.8647` | `7.0182` | `null` | `NOT COMPARABLE` | `+4.3144` |
| **Factored RTF Mean ± SD** | **`125.15 ± 2.84`** | **`0.5417 ± 0.0277`** | **`4.60 ± 0.20`** | **`4.87 ± 0.19`** | **`7.02 ± 0.28`** | — | — | **`+4.32 ± 0.18`** |

### 5.2 GSM8K Summary (`6,726` Train Docs, No Overfitting Collapse — Yet Still Init-Confounded)

| Arm (`5` seeds each) | Step-1 Loss (Mean ± SD) | Final Train Loss | Val Loss | Test Loss | Test BPT | Test BPB (Status) | Gap (Test − Train) |
|---|---:|---:|---:|---:|---:|---|---|
| `bpe_baseline` (`oov=0.0`) | `215.51 ± 0.72` | `6.4365 ± 0.1044` | `6.4841 ± 0.0376` | `6.4817 ± 0.0312` | `9.3511 ± 0.0451` | `2.7996 ± 0.0135` (`MEASURED`) | `+0.0451 ± 0.0780` |
| `flat_rtf` (`oov=0.0083`) | `125.00 ± 1.60` | `3.3813 ± 0.1348` | `3.3921 ± 0.0522` | `3.4119 ± 0.0691` | `4.9223 ± 0.0997` | `null` (`NOT COMPARABLE`) | `+0.0306 ± 0.1608` |
| `factored_rtf` (`oov=0.0083`) | `94.69 ± 2.52` | `3.4084 ± 0.1426` | `3.3823 ± 0.0758` | `3.4098 ± 0.0689` | `4.9193 ± 0.0994` | `null` (`NOT COMPARABLE`) | `+0.0013 ± 0.1622` |

**Conclusion on Overfitting:**
* MBPP BPE overfitting is **100% consistent across all 5 seeds** (`test_loss` `36.70–39.73` nats/tok, `test_bpb` `15.29–16.55` bits/byte — **~4.9× worse than uniform random guessing** $\ln(2048) = 7.6246$ nats/tok!).
* On GSM8K (`6,726` docs), BPE shows virtually zero overfitting (`gap = +0.045`, `test_bpb = 2.80`), proving MBPP's `37.52`-nat collapse comes from combining a tiny `120`-doc split (`264.5` epochs, `dropout=0.0`) with the unscaled $\mathcal{N}(0,1)$ tied-weight regime.

---

## 6. Metric Validity and Comparability

1. **BPB (`test_bpb`):** Validly `MEASURED` only on `bpe_baseline` (`oov=0.0`, `source_text` round-trip `1.0`). Both RTF arms remain strictly `NOT COMPARABLE` (`test_bpb = null`, `source_text` round-trip `NOT SUPPORTED`).
2. **BPT (`test_bpt`):** Strictly tokenizer-stream-dependent (`0.5887` vs `0.2911` tokens/UTF-8 byte on MBPP). Moreover, `factored_rtf` BPT divides `(loss_t + loss_r + loss_v)` by `tgtV != PAD` count, mixing three heads into one atom-level rate.
3. **Why `results/pairwise_vs_bpe.json` Cannot Be Cited as Scientific Proof:** `pairwise_vs_bpe.json` computes huge negative BPT differences and Hedges' $g$ (`-46.31` / `g = -31.37` and `-47.11` / `g = -32.69` on MBPP; `-4.43` / `g ≈ -51.7` on GSM8K). Those statistics compare non-equivalent token streams across architectures with asymmetric `95–216`-nat initialization bias and (on MBPP) a catastrophically collapsed BPE baseline.
4. **Attention Mask & Specials Hygiene:** Unlike the Optimizer POC, `GPTSmall` and `FactoredGPTSmall` correctly enforce causal upper-triangle masking on right-padded sequences (`ignore_index=PAD`). Minor contract note: `ByteBpeTokenizer` uses `SPECIALS = ("<pad>", "<unk>", "<eos>")` (`EOS=2`, no appended EOS) vs `run_phase5.py`'s `EOS=3` (no `PAD=0` conflict).

---

## 7. Impact on Existing Conclusions

* Completing `30/30` runs in `TBAF_PHASE5_EXECUTION_001` **does not rescue its comparative validity**: the MBPP arm comparisons are dominated by BPE calibration collapse + asymmetric initialization, and even the cleaner GSM8K runs suffer a **120-nat initial loss gap** (`215.5` BPE vs `94.7` Factored / `125.0` Flat) across tuned `d_model` values over just `1,000` steps.
* `D-RTF-P5-001` and `PUBLICATION_READINESS_ASSESSMENT.md` (`ADDITIONAL EXPERIMENTS REQUIRED`) in `RTF_NRTF_SCIENTIFIC_RESEARCH` remain valid — and are now reinforced by root-cause identification of the tied-weight init defect.

---

## 8. Publication-Readiness Implications (Reconciled Across Projects)

Engineering verification (deterministic execution, logs, SHA-256 verification) does **not** equate to scientific validity or publication authorization:

| Project / Campaign | Engineering Verification | Scientific Evidence Status | Preserved Blockers & Limitations | Publication Authorization |
|---|---|---|---|---|
| **RTF (`0.2.1` / Copy-3)** | Strong spec freeze (`RTF-TOK-C3-F1`, manifests verified); Phase 3 `RTF-SER-01` defect | Partial/historical claims not fully reconciled to raw logs; source-text decode `NOT SUPPORTED` | `BPB` non-comparable without lossless byte mapping; human/legal (`PB4-048`) & security (`PB4-043..047`) audits not performed | **NOT AUTHORIZED** |
| **NRTF (Clean-Room Prototype)** | Bounded Phase 6/7/8 validation with SHA-256 manifests | Synthetic/bounded only; non-canonical and non-RTF-quality-comparable | Distribution rights unresolved; external-corpus OOV/fuzz/build gaps open | **NOT AUTHORIZED** |
| **AWW Original (`0.1.0`)** | **FAIL** — identity mismatch & clean-venv install failure (`Phase 3`) | Unvalidated `25.12%` OOV claim (`D-NRTF-003`) | Unresolved rights/provenance/redistribution (`D-NRTF-002`); `NOT_CANONICAL` | **BLOCKED / NOT AUTHORIZED** |
| **TBAF Phase 4H** | **PASS WITH LIMITATIONS** (`12/12` runs & hashes verified; `AUDIT_PASSED_WITH_DISCLOSED_LIMITATIONS`) | Bounded single-domain descriptive record (`n=3`); significance/winner claims prohibited | `F-001` (`n_params` +65536 buffer), `F-004` (`bpt` stream-dependent), `F-005` narrow determinism; no human external audit | **NOT AUTHORIZED** |
| **Optimizer POC** | 8 same-family OpenCode lanes (`ACCEPT WITH ADDITIVE CORRECTIONS`); unauthenticated Gemini web review (not captured in repo) | Descriptive bridge observation only (unconsumed attention masks, `0` train vs `166/250` eval UNK, unnormalized CE) | No `BPE-2048`/`BYTE` POC runs; no cold-process reproduction; superiority claims forbidden | **NOT AUTHORIZED** |
| **TBAF Phase 5 (`TBAF_PHASE5_EXECUTION_001`)** | **30/30 COMPLETE**, all checkpoints readable & SHA-256 verified | **Invalid for arm-to-arm comparison** (unscaled $\mathcal{N}(0,1)$ tied-weight init + 5/5 MBPP BPE memorization collapse + stream-dependent BPT) | Cannot support tokenizer-merit conclusions even at `30/30`; `figures/` empty | **NOT AUTHORIZED — REQUIRES REPLACEMENT** |

---

## 9. Recommended Decision Options

1. **Preserve `TBAF_PHASE5_EXECUTION_001` Immutable as Historical Diagnostic Evidence:**
   * Do **not** overwrite `TBAF_PHASE5_EXECUTION_001/runs/`, `configs/`, `results/`, or `scripts/run_phase5.py`. Label all `pairwise_vs_bpe.json` / `aggregate_stats.json` outputs from `TBAF_PHASE5_EXECUTION_001` strictly as `DIAGNOSTIC_HISTORICAL_UNSCALED_TIED_INIT`.
2. **Require a Separate Replacement Campaign for Any Scientific / Publication Claims:**
   * **Separate Workspace & Campaign ID:** (Note: `TBAF_PHASE5B_EXECUTION_001` was independently observed active on `2026-12-17`; ensure any replacement campaign carries its own distinct campaign ID, e.g., `TBAF_PHASE5B_EXECUTION_001` or a dedicated `TBAF_PHASE5_REPLACEMENT_002`, and never shares `runs/` or `results/` with `TBAF_PHASE5_EXECUTION_001`.)
   * **New Locked Configuration Hashes & Explicit Preregistration Amendment:**
     * Lock new preregistration JSON + `.sha256` and run matrix JSON + `.sha256`.
     * Fix tied-weight initialization (`std=0.02` or $1/\sqrt{d_{\text{model}}}$ logit scaling, verifying step-0 CE $\approx \ln(V)$ for every arm × dataset before multi-seed launch).
     * Replace or properly regularize/size the 120-document MBPP programming split (`dropout`, larger public code corpus, or bounded early-stopping rule preregistered cleanly).
     * Cache deterministic per-dataset train-split tokenizers (SHA-256 verified) to eliminate redundant 25–30 min BPE re-fitting per seed.
3. **Human & Legal Gate Before Any Publication Claim:**
   * Even after a technically clean replacement campaign completes, retain all `RTF` BPB non-comparability guardrails, `NRTF`/`AWW` canonical & rights disclaimers, and obtain formal human/legal review (`PB4-048` equivalent) before any external release.

---

## 10. Explicit Actions NOT Performed

* Did **not** start, restart, resume, pause, or terminate any process (`TBAF_PHASE5_EXECUTION_001` had already exited normally; `TBAF_PHASE5B_EXECUTION_001` `PID 14412` was left untouched).
* Did **not** modify any script, configuration, dataset, `result.json`, `train.log`, `checkpoint.pt`, or manifest in `TBAF_PHASE5_EXECUTION_001\`, `TBAF_PHASE5B_EXECUTION_001\`, or `RTF_NRTF_SCIENTIFIC_RESEARCH\`.
* Did **not** overwrite `results/run_completion_matrix.{json,csv}` or any prior report.
* Did **not** generate publication figures or publish anything to GitHub.
* Did **not** execute or modify any replacement campaign.

---

## Final Verdict

### **`EXISTING_CAMPAIGN_REQUIRES_REPLACEMENT`**

Although all `30/30` runs in `TBAF_PHASE5_EXECUTION_001` completed cleanly with full SHA-256 checkpoint and manifest integrity, the campaign is scientifically non-valid for its preregistered arm comparison: every run used unscaled $\mathcal{N}(0,1)$ tied embeddings/output heads producing `90.6–216.5` nat step-1 loss (`P(argmax == inp_t) ≈ 1.0`) confounded with `d_model` and embedding summation depth, and all 5 MBPP `bpe_baseline` seeds suffered severe memorization collapse (`test_loss = 37.52 ± 1.26` nats/token, ~4.9× worse than uniform random guessing). `TBAF_PHASE5_EXECUTION_001` must be preserved as historical diagnostic evidence and replaced by a separately preregistered, hash-locked campaign with corrected initialization and programming-domain controls.
