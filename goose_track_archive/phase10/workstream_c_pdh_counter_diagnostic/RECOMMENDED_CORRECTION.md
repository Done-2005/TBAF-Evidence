# Recommended Correction (Smallest Justified)

## Diagnostic verdict
`COUNTER_PATH_CORRECTION_RECOMMENDED`

## Root cause
`_PdhDiskReader.initialize()` in `run002_windows_collectors.py` uses PDH counter path string values with an extra leading backslash. The source literals are written as raw strings with a doubled leading backslash (`r'\\PhysicalDisk...'`), so the resulting Python string value begins with two backslash characters. PDH rejects them with `PDH_CSTATUS_NO_COUNTER` (0x800007D0).

## Smallest justified next action (DO NOT implement now; separate authorized change)
1. Correct the three PDH path string literals in `_PdhDiskReader.initialize()` to proper single-leading-backslash PDH paths:
   - `\PhysicalDisk(_Total)\Disk Read Bytes/sec`
   - `\PhysicalDisk(_Total)\Disk Write Bytes/sec`
   - `\PhysicalDisk(_Total)\% Idle Time`
   In Python source, use raw strings like `r'\PhysicalDisk(_Total)\Disk Read Bytes/sec'` so the resulting string value has one leading backslash; do not double the leading backslash.
2. Keep object/instance/semantics unchanged: PhysicalDisk `_Total`, same counters, same PDH API shape, same init-baseline-then-read pattern, same derived utilization label (`not_saturation;may_be_imprecise`), same no-zero substitution / explicit error behavior.
3. Add/adjust a focused regression test that asserts the exact path strings passed to PdhAddEnglishCounterW (or the stored path map) are the correct single-leading-backslash values. Keep existing behavior tests.
4. Re-run bounded local tests, then re-run the bounded live PDH disk smoke (explicitly authorized) to confirm real values / explicit status.
5. Only after disk+GPU live handler smokes pass should any separate calibration planning/execution decision be considered (and only with explicit authorization).

## What not to do
- Do not rebuild/repair Windows performance counters or edit registry.
- Do not switch to LogicalDisk without an explicit semantic decision.
- Do not substitute zero for unavailable counters.
- Do not label %IdleTime-derived value as saturation.
- Do not proceed to calibration/quiet-window/benchmark/pilot/RUN_002 automatically.

## Confidence
High. The malformed path fails with the exact observed error code; the corrected path validates and returns live formatted values on this same machine; direct reproduction through existing implementation confirms the same failure.
