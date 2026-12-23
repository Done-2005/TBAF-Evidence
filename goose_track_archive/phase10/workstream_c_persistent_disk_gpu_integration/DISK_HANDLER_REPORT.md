# Persistent Disk Handler

`PersistentWindowsDiskCollector` uses a single native PDH query session (`PdhOpenQueryW`, `PdhAddEnglishCounterW`, `PdhCollectQueryData`, `PdhGetFormattedCounterValue`) rather than starting PowerShell for each request.

Counters:
- `\PhysicalDisk(_Total)\Disk Read Bytes/sec`
- `\PhysicalDisk(_Total)\Disk Write Bytes/sec`
- `\PhysicalDisk(_Total)\% Idle Time`

The first query collection establishes the PDH baseline and returns `UNAVAILABLE` with `disk_counter_initializing`. Later reads return separate read/write throughput fields. Utilization is `100 - idle`, clamped to 0–100, and labeled `derived;not_saturation;may_be_imprecise`.

PDH open/add/collect/read failures, invalid values, and out-of-range idle values return explicit `ERROR` payloads. No missing value is converted to zero. `close()` closes the PDH query and clears handles.

Validation is deterministic/fake-reader only. A separate bounded live smoke test is still required to validate actual PDH counter availability and timing on the target Windows machine.
