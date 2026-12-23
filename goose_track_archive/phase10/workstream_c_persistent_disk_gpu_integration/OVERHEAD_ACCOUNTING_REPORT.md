# Overhead Accounting

No live measurements were collected in this implementation task.

Measured in deterministic tests: behavior and state transitions only. The PDH implementation avoids per-sample PowerShell process startup; actual PDH query latency is not claimed. Existing GPU command timeout and collector duration fields remain the source of runtime measurements when a separately authorized live smoke executes.

CAL-005 and CAL-007 compliance are not claimed. Startup, IPC, serialization, PDH query, `nvidia-smi`, shutdown, restart, and cleanup overhead require a separate bounded live smoke measurement.
