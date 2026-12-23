# Historical Evidence Consolidation (Phases 3, 4H, POC, 5, and 5B)

Generated: `2026-12-17T16:19:26`

## 1. Phase 3 Installation & Functional Validation (`RTF_NRTF_PHASE3_RELEASE_VALIDATION_001`)
- **RTF 0.2.1 (wheel + sdist):** 22/24 PASS; 2 FAIL (`['RTF-SER-01', 'RTF-SER-01']` — `RTFTokenizer.load()` fails to restore `_inner` on `kind='char'`).
- **Original AWW 0.1.0 wheel:** 1 FAIL (`AWW-WHL-INST-01` metadata name conflict), 10 NOT TESTED.

## 2. Phase 4H Single-Domain Descriptive Campaign (`TBAF_PHASE4H_CAMPAIGN_EXECUTION_001`)
- Audit verdict: **`AUDIT_PASSED_WITH_DISCLOSED_LIMITATIONS`** (`12/12` runs verified).
| Arm | Vocab | Recorded Params | Train Loss | Val BPT | Test BPT (stream-dependent) |
|---|---:|---:|---:|---:|---:|
| `rtf_published` | 2430 | 5,426,688 | 0.0558 | 21.89 | 22.39 |
| `aww_candidate` | 3205 | 5,625,088 | 0.0112 | 56.55 | 58.70 |
| `bpe_reference` | 2048 | 5,328,896 | 0.0080 | 54.10 | 55.29 |
| `char_reference` | 61 | 4,820,224 | 0.0134 | 24.19 | 24.55 |

## 3. Phase 5 Campaign (`TBAF_PHASE5_EXECUTION_001` — Diagnostic Replacement Required)
- **30/30** complete & SHA-256 verified, but scientifically invalid due to unscaled `N(0,1)` tied-weight init (step-1 loss `90.6-216.5`) and 120-doc MBPP overfitting (`bpe_baseline` test loss `37.52` nats).

## 4. Phase 5B Bounded Execution (`TBAF_PHASE5B_EXECUTION_001` — Final Harvested Record)
- Completed runs harvested: **12 / 21** (`B001`–`B012`). `B013` (`A1`, `python_stdlib`, vocab `487,977`) was stopped on explicit user order (`STARTED 2026-12-17T11:43:48; STOPPED_BY_USER_ORDER (487,977-vocab fp32 6GB VRAM PCIe thrashing)`); `B014`–`B021` not started.
- Note: `A0` (`BYTE_260`) reported `test_bpb` in `run_phase5b.py` divided 1,000-doc `nll_bits` by full-split bytes; exact recomputed BPB over the evaluated 1,000 docs is shown below:
| Run | Arm | Dataset | Params | Test Loss | Test BPT | Reported BPB (Buggy Denom) | Recomputed Exact BPB (1,000 docs) | Status |
|---|---|---|---:|---:|---:|---:|---:|---|
| `B001` | `A0` | `gsm8k_main` | 3,291,648 | 2.0962 | 3.0241 | 2.2713 | 3.0206 | `MEASURED` |
| `B002` | `A0` | `gsm8k_main` | 3,291,648 | 2.1052 | 3.0372 | 2.2811 | 3.0336 | `MEASURED` |
| `B003` | `A0` | `gsm8k_main` | 3,291,648 | 2.1121 | 3.0471 | 2.2885 | 3.0435 | `MEASURED` |
| `B004` | `A1` | `gsm8k_main` | 4,729,536 | 2.5147 | 3.6279 | null | null | `NOT COMPARABLE` |
| `B005` | `A1` | `gsm8k_main` | 4,729,536 | 2.5056 | 3.6148 | null | null | `NOT COMPARABLE` |
| `B006` | `A1` | `gsm8k_main` | 4,729,536 | 2.5014 | 3.6087 | null | null | `NOT COMPARABLE` |
| `B007` | `A2` | `gsm8k_main` | 4,738,368 | 2.5642 | 3.6994 | null | null | `NOT COMPARABLE` |
| `B008` | `A2` | `gsm8k_main` | 4,738,368 | 2.5470 | 3.6746 | null | null | `NOT COMPARABLE` |
| `B009` | `A2` | `gsm8k_main` | 4,738,368 | 2.5812 | 3.7238 | null | null | `NOT COMPARABLE` |
| `B010` | `A0` | `python_stdlib` | 3,291,648 | 2.1021 | 3.0327 | 2.0442 | 3.0215 | `MEASURED` |
| `B011` | `A0` | `python_stdlib` | 3,291,648 | 2.1232 | 3.0632 | 2.0647 | 3.0518 | `MEASURED` |
| `B012` | `A0` | `python_stdlib` | 3,291,648 | 2.1264 | 3.0677 | 2.0678 | 3.0563 | `MEASURED` |
