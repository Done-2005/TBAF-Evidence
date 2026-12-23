# PDH Counter Diagnostic Report (Read-Only)

Record UTC: 2026-12-11T01:02:32.881370Z
Scope: bounded read-only Windows PDH counter discovery/diagnosis only. No source modifications, no registry/counter rebuild, no driver/CUDA/env changes, no disk load, no calibration/QW/benchmark/pilot/RUN_002/training/inference, no Git/publish.

## Verdict
`COUNTER_PATH_CORRECTION_RECOMMENDED`

## Executive result
- The requested PhysicalDisk/LogicalDisk read/write bytes/sec and % Idle Time counters **exist and are valid** on this Windows installation (English names; enumerated by Get-Counter/typeperf; validated by `PdhValidatePathW`; bounded PDH query+format succeeded).
- The live failure `PdhAddCounter_failed_read_bytes_per_s_-2147481648` (PDH_CSTATUS_NO_COUNTER / 0x800007D0) is reproduced by the current implementation.
- Root cause is a **counter-path string bug in the current implementation**: `_PdhDiskReader.initialize()` uses raw string literals written as `r'\PhysicalDisk(_Total)\Disk Read Bytes/sec'` (double leading backslash in the actual string value). PDH expects a single leading backslash (`\PhysicalDisk(_Total)\...` as a string value). The same counter path with correct single-leading-backslash form validates and returns formatted values.
- This is **not** missing/disabled performance-counter registration, not localization, not PhysicalDisk-vs-LogicalDisk absence, and not a machine counter-unavailable condition for the target counters.

## Evidence (key)
- Correct path `\PhysicalDisk(_Total)\Disk Read Bytes/sec` (single leading backslash): `PdhValidatePathW=0x00000000`, `PdhAddEnglishCounterW=0x00000000`, collect+format OK, double value obtained.
- Same logical path as stored by current code (`\\PhysicalDisk(_Total)\\Disk Read Bytes/sec` string value, double leading backslash): `PdhValidatePathW=0x800007D0`, `PdhAddEnglishCounterW=0x800007D0` (PDH_CSTATUS_NO_COUNTER).
- Direct reproduction via existing code (no modification): `_PdhDiskReader.initialize()` -> `RuntimeError:PdhAddCounter_failed_read_bytes_per_s_-2147481648`; `PersistentWindowsDiskCollector.collect()` and responder `collect_disk` handler return the same explicit ERROR. 
- Stepwise reproduction using implementation's own `PdhAddEnglishCounterW` call shows AddEnglishCounterW returns `-2147481648/0x800007D0` for the malformed path; the same API call shape succeeds for the correct path.

## Candidate counters (all validated on this machine)
PhysicalDisk (instances observed: `0 C:`, `_Total`):
- `\PhysicalDisk(_Total)\Disk Read Bytes/sec` (OK)
- `\PhysicalDisk(_Total)\Disk Write Bytes/sec` (OK)
- `\PhysicalDisk(_Total)\% Idle Time` (OK)
- `\PhysicalDisk(0 C:)\Disk Read Bytes/sec` (OK)
- `\PhysicalDisk(0 C:)\Disk Write Bytes/sec` (OK)
- `\PhysicalDisk(0 C:)\% Idle Time` (OK)

LogicalDisk (instances observed: `C:`, `HarddiskVolume4`, `HarddiskVolume5`, `_Total`) also present/valid for same counter names; not interchangeable with PhysicalDisk semantics without explicit decision.

## Cleanup
All temporary PDH queries were closed (close return 0). No persistent query left open by diagnostics. No system changes made.
