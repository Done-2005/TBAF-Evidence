# Collector Architecture Decision

## Authority / scope
Bounded implementation + synthetic/mock validation only (delegated technical decision-making authority). No live calibration, no live quiet-window capture, no periodic real monitoring, no benchmark/pilot/RUN_002, no training/inference.

## Verified source packages (unchanged)
- `workstream_c_windows_collector_integration/IMPLEMENTATION_MANIFEST.sha256` = `4184c779a679e16734958c18268e12ac03eb1b7a7d676a3437a813a97904b370` (verified)
- `workstream_c_windows_collector_smoke_test/SMOKE_TEST_MANIFEST.sha256` = `9272a36eb7d54268dbdb564aeebd1c23440dba5643e8cc8d3799db04e218fb5f` (verified)

## Decision
Adopt a hybrid coordinator (`run002_collector_coordinator.py`) with:
- **CPU/memory in-process** (existing fast Win32 API adapters retained; no subprocess per sample).
- **Disk as persistent worker** (`DiskCounterWorker` in `run002_persistent_collectors.py`) with cooked-bytes/sec mode and raw-cumulative delta mode (baseline + monotonic delta) for correct counter semantics/reset handling. No per-sample PowerShell startup. A persistent PowerShell JSONL session adapter shell is included for later authorized wiring; not started.
- **Process snapshots as 30-second worker** (`ProcessSnapshotWorker`) only on due cadence (every 30 samples by default). No per-1s process enumeration.
- **GPU as optional bounded worker** (`GpuCollectorWorker`) retaining nvidia-smi adapter semantics; explicit UNAVAILABLE/ERROR; no install/driver changes.
- **Slow optional collectors non-blocking** by coordinator contract: stale/missing/late results are recorded as status + timing/lateness; stale data is never reused as fresh OK measurement; 1s schedule continues.

## Alternatives considered
1. Keep per-sample PowerShell startup — rejected (smoke: disk ~2.304s, process snapshot ~1.173s; incompatible with 1s interval / 200ms p95 overhead target).
2. Native PDH in-process module — preferred long-term but higher implementation risk in this bounded pass without live validation; selected architecture keeps disk logic behind a persistent worker interface so PDH or persistent counter session can be wired without changing coordinator/evidence semantics.
3. Persistent PowerShell counter session — accepted as adapter shape (no live start); avoids per-sample startup when wired.

## Preserved constraints
1s schedule, 30s process snapshots, monotonic authoritative, explicit OK/UNAVAILABLE/ERROR, no missing->zero, no stale reuse, scheduling error distinct from interval, evaluator compatibility (`run002_drift.py` unchanged), default deny.
