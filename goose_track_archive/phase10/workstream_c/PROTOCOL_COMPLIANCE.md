# Workstream C — Protocol Compliance

- Run: `run_001`
- Checks: PASS=15, PASS_WITH_CAVEAT=2, NOT_AVAILABLE=3, FAIL/INTERRUPTED=0

| check | status | evidence |
|---|---|---|
| Frozen inputs hash-verified before run | `PASS` | approved corpus 869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc; 18 workloads + 2 snapshots + 2 wheels verified |
| RTF/NRTF run independently, no cross-import | `PASS` | separate clean venv per tokenizer; separate worker process per cell; module_file recorded per run |
| Exact verified packages (no rebuild/replace) | `PASS` | RTF wheel e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64; NRTF wheel ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17 |
| Network isolation in worker | `PASS` | 256 workers, guard distribution {'PROCESS_SOCKET_BLOCK': 256}; each worker monkeypatches socket.connect/connect_ex/create_connection to raise; no network I/O performed |
| Power mode fixed and recorded | `PASS` | Power Scheme GUID: 381b4222-f694-41f0-9685-ff5bb260df2e  (Balanced) |
| 60s idle observation before run | `PASS` | mean 23.004% / min 16.234% / max 35.609% over 60 samples |
| CPU primary method (psutil) | `NOT_AVAILABLE` | psutil not pre-installed in either authorized venv; installing was not permitted; fallback used |
| CPU fallback method | `PASS_WITH_CAVEAT` | Windows GetProcessTimes (per process user+system) at 1.0 s process sampling; GetSystemTimes for idle check; process-wide, not tokenizer-isolated |
| Tokenizer-isolated CPU | `NOT_AVAILABLE` | no validated per-call isolation; process-wide CPU not attributed to tokenizer |
| Tokenizer-isolated memory | `NOT_AVAILABLE` | process-wide GetProcessMemoryInfo WorkingSetSize/PeakWorkingSetSize recorded; not labelled tokenizer-isolated |
| Warm/cold separation | `PASS` | warm = warmup 5 discarded then measured reps in one process; cold = fresh process per repetition |
| Cold definition honesty | `PASS_WITH_CAVEAT` | OS page/file cache NOT cleared; 'cold' means fresh process, not cold disk |
| Preregistered schedule / reps | `PASS` | alternating AB/BA blocks per cell; counts fixed in BENCHMARK_PLAN_LOCK.json before execution |
| No default outlier removal | `PASS` | primary aggregates use all repetitions; Tukey-fence sensitivity reported only |
| CV > 10% handling | `PASS` | 108 cell-metrics flagged INCONCLUSIVE_FOR_PERFORMANCE_CLAIM |
| Interruption handling | `PASS` | 0 invalid/interrupted commands; raw retained; no splicing |
| No downloads / package installs | `PASS` | no pip install, no index access, no git, no URL fetch during run |
| No source changes / no rebuild | `PASS` | only measurement tooling under workstream_c/tools was authored; packages untouched |
| Protected/historical evidence unchanged | `PASS` | re-verified own manifests at report time (workstream_a 11/11; workstream_b 326/326; pre_execution_locks 6/6; planning_review 5/5); see PROTECTED_EVIDENCE_INTEGRITY.json |
| tokens/sec restriction | `PASS` | tokens/sec reported tokenizer-native only, never as cross-tokenizer ranking |

