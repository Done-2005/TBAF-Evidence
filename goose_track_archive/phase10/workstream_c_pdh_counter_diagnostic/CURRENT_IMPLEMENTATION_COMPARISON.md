# Current Implementation Comparison (Read-Only)

## Current implementation (inspected, not modified)
File: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/run002_windows_collectors.py`

`_PdhDiskReader.initialize()` currently does:
- `PdhOpenQueryW(None, 0, ...)`
- `PdhAddEnglishCounterW` for these path string values:
  - `read_bytes_per_s`: `r'\\PhysicalDisk(_Total)\\Disk Read Bytes/sec'` (source literal as written)
  - `write_bytes_per_s`: `r'\\PhysicalDisk(_Total)\\Disk Write Bytes/sec'`
  - `idle_pct`: `r'\\PhysicalDisk(_Total)\\% Idle Time'`
- baseline `PdhCollectQueryData`
- on first `collect()` after init returns `UNAVAILABLE disk_counter_initializing`; next `read()` collects and formats with `PdhGetFormattedCounterValue(PDH_FMT_DOUBLE)`.
- derives `disk_util_pct = clamp(100-idle,0,100)` and labels note `source=PhysicalDisk_%IdleTime_derived;not_saturation;may_be_imprecise`.

## Actual bug
The raw-string literals contain an extra leading backslash in the resulting Python string value (string begins with `\\PhysicalDisk...` i.e. two backslash chars, instead of `\PhysicalDisk...` i.e. one backslash char). This makes the PDH path invalid.
- Bad string value (current): `\\PhysicalDisk(_Total)\\Disk Read Bytes/sec` (two leading backslash chars) -> PDHValidatePathW/AddEnglishCounterW = 0x800007D0 (PDH_CSTATUS_NO_COUNTER).
- Correct string value: `\PhysicalDisk(_Total)\Disk Read Bytes/sec` (one leading backslash char) -> PDHValidatePathW/AddEnglishCounterW = 0x00000000 and formatted values returned.

## Why the earlier live smoke saw this
The bounded live smoke launched the persistent responder which uses `PersistentWindowsDiskCollector` -> `_PdhDiskReader.initialize()`; AddEnglishCounterW failed on the malformed path, raising `PdhAddCounter_failed_read_bytes_per_s_-2147481648`, surfaced as explicit ERROR with no zero substitution. This matches exactly.

## Semantic comparison (no change recommended beyond path fix)
- Counter object: PhysicalDisk is the correct object for physical disk throughput/idle semantics already chosen by implementation; LogicalDisk exists but is not interchangeable (logical volumes/mount points; different aggregation/meaning).
- Read/write bytes/sec: `Disk Read Bytes/sec` and `Disk Write Bytes/sec` preserve intended throughput semantics.
- Utilization: `% Idle Time` is available; deriving `100-%IdleTime` is acceptable only as a derived utilization proxy and must remain labeled not-saturation / may-be-imprecise (current label does this). Do not label as saturation.
- Sampling: PDH rate/cooked counters require baseline collect then a later collect; implementation already does this (init collect + next read collect). Bounded probe confirms this pattern works.
- Instance: `_Total` exists and matches current intended aggregate; `0 C:` also exists but would change scope to one disk instance. Keep `_Total` unless separately justified.
- API: `PdhAddEnglishCounterW` is available and appropriate for English counter names; also safe given English names on this system. No API-usage defect found besides malformed path strings.

## What is NOT the cause
- Not missing/disabled counter registration (counters enumerate and validate).
- Not localization (English names present; English API available).
- Not PhysicalDisk object missing.
- Not instance naming absence (`_Total` and `0 C:` both present).
- Not PDH collect/format behavior (correct paths collect/format successfully).
