# Training and Generalization Audit

Generated: 2026-12-17T09:39:33
Scope: read-only audit. No reruns, no config changes.

## Evidence
- `runs/*/train.log`, `runs/*/result.json`, `runs/*/config.json` (30/30).
- `scripts/run_phase5.py` training/eval implementation.
- `datasets_prepared/mbpp/test_manifest.json`, `validation_manifest.json`; `datasets_prepared/gsm8k/test_manifest.json`, `validation_manifest.json`.
- `results/all_runs_raw.json`, `aggregate_stats.json`.

## Execution/selection controls (code-observed)
- Tokenizer fit on train only: `run_phase5.py:392-398`.
- Separate train/val/test sequence construction: `run_phase5.py:406-421`.
- Fixed 1000-step training, no early stopping, no best-checkpoint-by-val: `run_phase5.py:429-514`.
- One checkpoint saved at end (`:491-508`).
- Eval on val/test only (`:464-483`); no gradient updates during eval (`@torch.no_grad()` at `:239,251`).
- Logged step markers present for 1 and 1000 in all 30 logs; final line is COMPLETED in all 30 logs.

## Test/validation split integrity
- MBPP test UTF-8 bytes = 119956 (manifest) matches all 30 MBPP-run result `test_metrics.test_utf8_bytes`.
- MBPP validation UTF-8 bytes = 19039 matches.
- GSM8K test UTF-8 bytes = 729560 matches all 30 GSM8K-run results.
- GSM8K validation UTF-8 bytes = 392784 matches.

## Per-run trajectory summary
Values below are from `result.json` (`losses_first_last`, `final_train_loss`, val/test avg nats/token, BPT). Gap = test_avg_loss_nats_per_token - final_train_loss.


### mbpp_sanitized

| Arm | Seed | First loss | Final train | Val loss | Test loss | Gap (test-train) | Val BPT | Test BPT |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| bpe_baseline | 20261221 | 214.4326 | 0.0463 | 36.7333 | 36.7015 | 36.6553 | 52.9949 | 52.9491 |
| bpe_baseline | 20261222 | 214.7473 | 0.0547 | 35.3761 | 36.8313 | 36.7766 | 51.0369 | 53.1363 |
| bpe_baseline | 20261223 | 214.7102 | 0.0492 | 38.3847 | 39.7261 | 39.6769 | 55.3774 | 57.3126 |
| bpe_baseline | 20261224 | 213.9714 | 0.0480 | 36.6446 | 37.4198 | 37.3718 | 52.8669 | 53.9853 |
| bpe_baseline | 20261225 | 214.1909 | 0.0526 | 35.4043 | 36.9355 | 36.8829 | 51.0776 | 53.2867 |
| flat_rtf | 20261221 | 164.2548 | 0.3777 | 4.9887 | 5.2578 | 4.8800 | 7.1971 | 7.5854 |
| flat_rtf | 20261222 | 163.0083 | 0.4496 | 5.0455 | 5.0555 | 4.6060 | 7.2790 | 7.2936 |
| flat_rtf | 20261223 | 163.7000 | 0.4514 | 5.0125 | 5.2870 | 4.8356 | 7.2315 | 7.6275 |
| flat_rtf | 20261224 | 165.7813 | 0.2831 | 5.5811 | 5.9343 | 5.6512 | 8.0518 | 8.5615 |
| flat_rtf | 20261225 | 165.2338 | 0.3135 | 5.3764 | 5.5863 | 5.2728 | 7.7566 | 8.0593 |
| factored_rtf | 20261221 | 128.1700 | 0.5017 | 4.2655 | 4.5363 | 4.0346 | 6.1538 | 6.5445 |
| factored_rtf | 20261222 | 126.1277 | 0.5261 | 4.7703 | 5.0105 | 4.4843 | 6.8821 | 7.2286 |
| factored_rtf | 20261223 | 120.4645 | 0.5599 | 4.7550 | 5.0062 | 4.4463 | 6.8601 | 7.2224 |
| factored_rtf | 20261224 | 125.4289 | 0.5703 | 4.5710 | 4.9108 | 4.3405 | 6.5946 | 7.0848 |
| factored_rtf | 20261225 | 125.5749 | 0.5503 | 4.6303 | 4.8647 | 4.3144 | 6.6801 | 7.0182 |

### gsm8k_main

| Arm | Seed | First loss | Final train | Val loss | Test loss | Gap (test-train) | Val BPT | Test BPT |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| bpe_baseline | 20261221 | 215.8035 | 6.5423 | 6.4980 | 6.4987 | -0.0435 | 9.3746 | 9.3757 |
| bpe_baseline | 20261222 | 216.5184 | 6.4875 | 6.5036 | 6.4950 | 0.0075 | 9.3826 | 9.3703 |
| bpe_baseline | 20261223 | 215.2528 | 6.2669 | 6.4242 | 6.4346 | 0.1677 | 9.2681 | 9.2831 |
| bpe_baseline | 20261224 | 214.5577 | 6.4210 | 6.4735 | 6.4669 | 0.0459 | 9.3393 | 9.3297 |
| bpe_baseline | 20261225 | 215.4082 | 6.4650 | 6.5213 | 6.5132 | 0.0481 | 9.4083 | 9.3965 |
| flat_rtf | 20261221 | 124.5793 | 3.3412 | 3.3652 | 3.3772 | 0.0359 | 4.8549 | 4.8722 |
| flat_rtf | 20261222 | 123.2694 | 3.5525 | 3.3433 | 3.3418 | -0.2107 | 4.8234 | 4.8212 |
| flat_rtf | 20261223 | 127.5259 | 3.4681 | 3.4795 | 3.5173 | 0.0492 | 5.0198 | 5.0744 |
| flat_rtf | 20261224 | 125.3547 | 3.3449 | 3.3789 | 3.3810 | 0.0361 | 4.8747 | 4.8777 |
| flat_rtf | 20261225 | 124.2944 | 3.1999 | 3.3937 | 3.4421 | 0.2422 | 4.8961 | 4.9660 |
| factored_rtf | 20261221 | 96.2371 | 3.5411 | 3.4207 | 3.4419 | -0.0992 | 4.9350 | 4.9656 |
| factored_rtf | 20261222 | 94.2296 | 3.5321 | 3.3324 | 3.3578 | -0.1743 | 4.8076 | 4.8443 |
| factored_rtf | 20261223 | 90.5783 | 3.2748 | 3.2752 | 3.3205 | 0.0456 | 4.7251 | 4.7905 |
| factored_rtf | 20261224 | 97.0155 | 3.2398 | 3.4579 | 3.4902 | 0.2504 | 4.9886 | 5.0353 |
| factored_rtf | 20261225 | 95.3654 | 3.4544 | 3.4253 | 3.4385 | -0.0158 | 4.9416 | 4.9608 |

## Findings

### F-TRN-001 â€” MBPP BPE severe overfitting / invalid as performance baseline [CRITICAL]
- Evidence: all 5 seeds show train loss collapse (0.0463-0.0547) but test loss 36.70-39.73 nats/token (gap 36.66-39.68), test BPT 52.95-57.31.
- Control: same BPE code/config family on GSM8K gives train 6.27-6.54 / test 6.43-6.51 (gap -0.04 to 0.17), BPT ~9.28-9.40, indicating implementation can generalize on adequate data.
- Cause (evidence-consistent): MBPP train split is tiny (120 docs) with 1000 fixed steps; model memorizes training sequences.
- Conclusion: MBPP BPE is **not** a meaningful comparative performance baseline. Any MBPP "BPE vs RTF" performance-superiority claim is NOT supported.

### F-TRN-002 â€” MBPP RTF arms also overfit (large generalization gap) [HIGH]
- Flat RTF: train 0.283-0.451, test 5.056-5.934, gap 4.61-5.65.
- Factored RTF: train 0.502-0.570, test 4.536-5.010, gap 4.03-4.48.
- Conclusion: MBPP regime is overfit-prone for all arms. Lower RTF BPT on MBPP is descriptive within this regime but not a reliable generalization-quality claim.

### F-TRN-003 â€” GSM8K runs show no pathological overfitting [MEDIUM]
- BPE gap -0.04..0.17; Flat RTF -0.21..0.24; Factored RTF -0.17..0.25.
- No divergence/NaN/instability in logs or metrics.

### F-TRN-004 â€” Limited trajectory observability [MEDIUM]
- Training loss logged at step 1 and every 100 steps only (`run_phase5.py:456-457`); no per-step validation curve. Cannot locate exact overfitting onset epoch/step beyond coarse points.

### F-TRN-005 â€” Seed behavior [LOW/MEDIUM]
- Seed spreads (test BPT): MBPP BPE 4.36 (unstable), MBPP Flat 1.27, MBPP Factored 0.68, GSM8K BPE 0.11, GSM8K Flat 0.25, GSM8K Factored 0.24.
- No outlier seed indicates corruption; MBPP BPE spread is consistent with unstable overfit.

## Validity decision
- **MBPP performance comparison:** SCIENTIFICALLY INVALID for superiority/generalization claims (baseline overfit + all arms gapped).
- **GSM8K performance comparison:** LIMITED/DESCRIPTIVE ONLY. Runs are stable but metric comparability constraints remain (BPT tokenizer-stream dependent; RTF BPB not comparable).
