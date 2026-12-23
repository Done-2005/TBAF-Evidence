# SUITE2_FINAL_EFFICIENCY_REPORT
Generated: 2026-12-04T08:03:26.616285+05:30
Status: REMEDIATION_CYCLE2 - methodology-hardened rerun (bounded)

## Configuration
- Warmup: 2 runs; measured reps: 9; identical corpus: `stage_d/datasets/corpus.json` (360 docs, 251/54/55 split preserved).
- Provenance preflight: pass for both envs (site-packages + wheel SHA match).
- Timing boundaries separated: fit, per-doc encode, per-run encode batch, per-doc decode, per-run decode batch, serialize, deserialize, cold-process subprocess.
- Memory: Windows process-wide counters reported where available; tokenizer-isolated RSS = NOT_AVAILABLE (psutil unavailable); CPU utilization = NOT_AVAILABLE.

## Results (mean/p50/p95/p99 where applicable)
| Metric | NRTF clean-room | RTF frozen canonical |
|---|---:|---:|
| Fit s | 0.000344 | 0.008576 |
| Encode docs/s | 317893.27 | 26178.07 |
| Encode p50/p95/p99 doc s | 1.800000e-06/4.500000e-06/5.461000e-06 | 3.540000e-05/8.520000e-05/1.379050e-04 |
| Decode docs/s | 211520.01 | 182783.38 |
| Decode p50/p95/p99 doc s | 3.400000e-06/8.100000e-06/1.000000e-05 | 4.700000e-06/1.040500e-05/1.408300e-05 |
| Serialize mean s | 0.0010685555555555557 | 0.01711192222222222 |
| Deserialize mean s | 0.0016804666666666668 | 0.040880433333333334 |
| Snapshot bytes | 884 | 143213 |
| Cold-process runs s | [0.05462230000011914, 0.22500169999966602, 0.053850499999498425] | [0.15792120000060095, 0.4912497000004805, 0.16269999999985885] |

## Memory / CPU
- Process-wide Windows counters: NRTF `{'available': True, 'scope': 'process_wide_windows_counters', 'PeakWorkingSetSize': 30736384, 'WorkingSetSize': 30183424, 'PeakPagefileUsage': 17412096, 'PagefileUsage': 17412096}`; RTF `{'available': True, 'scope': 'process_wide_windows_counters', 'PeakWorkingSetSize': 34684928, 'WorkingSetSize': 34058240, 'PeakPagefileUsage': 21647360, 'PagefileUsage': 21647360}`.
- Tokenizer-isolated RSS: NOT_AVAILABLE (psutil unavailable).
- CPU utilization: NOT_AVAILABLE (psutil unavailable).

## Limitations
- 9 reps improves over preliminary but is not high-power for tight percentile claims; report dispersion and do not overclaim precision.
- Cold-process includes Python interpreter/import overhead.
- Python call overhead included in per-doc timings; not native-kernel microbenchmark.
- Scaling tiers derived from repeated corpus text; synthetic/derived, non-natural-language.
