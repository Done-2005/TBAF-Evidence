# IMPLEMENTATION_REPORT — Phase 4I Fit Protocol Alignment

- Package: `TBAF_PHASE4I_FIT_PROTOCOL_ALIGNMENT_001`
- Date (UTC): 2026-12-15
- Owner authorization: Option A approved (controlled correction to campaign runner/preflight fit-protocol separation). Existing preregistration remains authoritative.
- Verdict: **FIT_PROTOCOL_ALIGNMENT_VERIFIED**

## Scope / boundaries (respected)
- No training, no GPU execution, no inference, no benchmarking.
- No dependency installation.
- No changes to: RTF published wheel 0.2.1, RTF candidate wheel 0.2.2-rc1, AWW/BPE/char artifacts, sealed tokenizer identities, dataset/corpus, locked preregistration, locked M3 config.
- No preregistration amendment, no lock replacement, no additional arms.
- No Git commit/push, no publication.
- Original Phase 4H runner/evidence preserved unchanged.

## Root cause addressed (B4H-01)
Phase 4H runner/preflight fit tokenizers on 36-word train windows (`windows_36.json`) instead of the sealed canonical fit protocol (32-word train documents, 300 docs, 9600 words, docs SHA-256 `feae52eeeb94d9192977137c387d4cd3b36411d855f15c330a04b2e6b21059ff`). This produced RTF vocab size/hash mismatches. Forensic reproduction confirmed 32-word fit reproduces sealed RTF identities exactly.

## Controlled correction (smallest isolated)
- Copied `TBAF_PHASE4H_CAMPAIGN_EXECUTION_001/run_campaign.py` -> `TBAF_PHASE4I_FIT_PROTOCOL_ALIGNMENT_001/run_campaign_aligned.py` (original preserved).
- Changed tokenizer fit input to canonical 32-word train documents (`build_windows(train_text, 32)`) for all arms.
- Added explicit guards: fit docs SHA-256 must equal `feae52ee...` and count must equal 300.
- Kept model training/evaluation windowing on locked 36-word `windows_36.json` (train/val/test) unchanged.
- Recorded both protocols in run result (`fit_protocol` 32w, `model_window_protocol` 36w).
- Added `run_preflight_aligned.py` (CPU-only verification).

## Verification (CPU-only, executed)
Command: `gpu_env_rtf\Scripts\python.exe TBAF_PHASE4I_FIT_PROTOCOL_ALIGNMENT_001\run_preflight_aligned.py` (CPU-only tokenizer fit/encode checks; no training/inference/GPU compute).

All checks PASS (`all_ok: true`):

### Tokenizer identity reproduction (canonical 32-word fit protocol)
| Arm | Artifact hash | Vocab size (expected/actual) | Vocab SHA-256 match | 36w model window gate |
|---|---:|---:|---:|---:|
| rtf_published | MATCH | 2430 / 2430 | **MATCH** (`cd7cbd08...`) | PASS (max 102/103/100, no overflow) |
| rtf_candidate | MATCH | 2423 / 2423 | **MATCH** (`eb4c6944...`) | PASS (max 102/103/100) |
| aww_candidate | MATCH | 3205 / 3205 | **MATCH** (`14b224ea...`) | PASS (max 37/37/37) |
| bpe_reference | MATCH | 2048 / 2048 | **MATCH** (`6454e138...`) | PASS (max 83/78/79) |
| char_reference | MATCH | 61 / 61 | **MATCH** (`5eedf5ff...`) | PASS (max 224/222/216) |

### Locked invariants (unchanged)
- M3 config SHA-256: `1c1c2308b10a5b9bd837d9b69488ab1c45a02fffb4c7a6fafd867a4c232a3ce8` (MATCH).
- Tokenizer identity source SHA-256: `3c57b0fcd8f7f6ecdb47948d8893f5d0afe5df61792e465f85e9a3e7481724f7` (MATCH).
- Fit docs (32w): count 300, total words 9600, SHA-256 `feae52eeeb94d9192977137c387d4cd3b36411d855f15c330a04b2e6b21059ff` (MATCH).
- 36-word windows: SHA-256 `f95d9dd97a9034de4488d68a449cd097c01a06f1f160067d88843c5b3ca98ad6` (MATCH); counts 267/34/34.
- Dataset hashes: train `b5616967...`, val `a3999681...`, test `fd39642b...` (MATCH).
- Prereg lock: `TBAF-PREREG-LOCK-001` status LOCKED (unchanged).

## Campaign readiness
All five tokenizer identities reproduce exactly under the canonical 32-word fit protocol, and the 36-word model window gate passes for all arms. Locked prereg/config/dataset/window/identity artifacts remain unchanged. 

**Campaign is ready for execution under the existing owner authorization (Decision I), using `run_campaign_aligned.py` / the aligned preflight procedure.** No training was started in this phase.
