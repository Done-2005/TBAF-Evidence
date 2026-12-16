# PHASE4H_CAMPAIGN_VERIFICATION_REPORT

- Phase: `TBAF_PHASE4H_CAMPAIGN_EXECUTION_001`
- Date (UTC): 2026-12-15
- Prereg lock: `TBAF-PREREG-LOCK-001` (manifest 5/5 BAD=0, reverified)
- Phase 4I alignment manifest: 7/7 BAD=0 (reverified)
- Aligned preflight: PASS (`all_ok:true`, tokenizer identities + 36-word gates + hashes/config)
- Runner: `TBAF_PHASE4I_FIT_PROTOCOL_ALIGNMENT_001/run_campaign_aligned.py`

## Execution summary
- Planned runs: 12 (4 arms x 3 seeds)
- Completed runs: 12
- Failed/blocked runs: 0
- Run issues detected: 0
- Cumulative GPU-hours after campaign: 2.099649 / 4.0 (stop at 3.8)

## Per-run results (descriptive)
| run | status | vocab | final train loss | val bits/token | test bits/token | gpu_h | peak_alloc_GB | nan/inf | overflow |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| rtf_published__seed_20261213 | COMPLETED | 2430 | 0.055651 | 22.426039 | 23.242148 | 0.164996 | 0.712 | False | False |
| rtf_published__seed_20261214 | COMPLETED | 2430 | 0.053338 | 21.217470 | 21.770299 | 0.168394 | 0.712 | False | False |
| rtf_published__seed_20261215 | COMPLETED | 2430 | 0.058558 | 22.017935 | 22.149203 | 0.165724 | 0.712 | False | False |
| aww_candidate__seed_20261213 | COMPLETED | 3205 | 0.007847 | 53.873586 | 54.169754 | 0.174323 | 0.753 | False | False |
| aww_candidate__seed_20261214 | COMPLETED | 3205 | 0.015584 | 56.365715 | 60.337880 | 0.172070 | 0.753 | False | False |
| aww_candidate__seed_20261215 | COMPLETED | 3205 | 0.010079 | 59.412674 | 61.600669 | 0.178918 | 0.753 | False | False |
| bpe_reference__seed_20261213 | COMPLETED | 2048 | 0.007540 | 54.477796 | 56.698529 | 0.178371 | 0.691 | False | False |
| bpe_reference__seed_20261214 | COMPLETED | 2048 | 0.008539 | 54.363649 | 55.515266 | 0.188820 | 0.691 | False | False |
| bpe_reference__seed_20261215 | COMPLETED | 2048 | 0.007993 | 53.460431 | 53.643154 | 0.185668 | 0.691 | False | False |
| char_reference__seed_20261213 | COMPLETED | 61 | 0.013422 | 23.838203 | 23.685682 | 0.171316 | 0.605 | False | False |
| char_reference__seed_20261214 | COMPLETED | 61 | 0.013469 | 25.347757 | 25.892610 | 0.159980 | 0.605 | False | False |
| char_reference__seed_20261215 | COMPLETED | 61 | 0.013396 | 23.392036 | 24.069054 | 0.176695 | 0.605 | False | False |

## Per-arm descriptive aggregates (mean / min / max / pop std; n=3 seeds)
| arm | n | vocab | params | final loss mean±std | val bpt mean±std | test bpt mean±std | gpu_h mean |
|---|---:|---:|---:|---:|---:|---:|---:|
| rtf_published | 3 | 2430 | 5426688 | 0.055849 ± 0.002136 | 21.887148 ± 0.501988 | 22.387217 ± 0.624005 | 0.166371 |
| aww_candidate | 3 | 3205 | 5625088 | 0.011170 ± 0.003251 | 56.550659 ± 2.265101 | 58.702768 ± 3.246518 | 0.175104 |
| bpe_reference | 3 | 2048 | 5328896 | 0.008024 ± 0.000409 | 54.100625 ± 0.455078 | 55.285649 ± 1.257874 | 0.184287 |
| char_reference | 3 | 61 | 4820224 | 0.013429 ± 0.000030 | 24.192666 ± 0.836837 | 24.549115 ± 0.962800 | 0.169330 |

## Boundaries / notes
- Descriptive only. No tokenizer winner, no model-superiority claim, no source-text compression claim, no source-text likelihood-equivalence claim.
- All runs used locked config SHA-256 `1c1c2308...`, sealed tokenizer artifacts, canonical 32-word tokenizer-fit protocol (`feae52ee...`), and locked 36-word model windows (`f95d9dd9...`).
- Final checkpoint only evaluated per run; no unregistered checkpoint selection.
- No NaN/Inf/overflow detected; no identity/config/window mismatches detected by run records.
- No Git commit/push/publication performed. No frozen evidence modified.

## Verdict
`CAMPAIGN_COMPLETE`
