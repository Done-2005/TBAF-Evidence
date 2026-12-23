# Disk Backend Implementation Report (F-002)

## Implemented
- `run002_persistent_windows_backend.py` wires concrete persistent session-backed workers (disk/process/GPU) through `PersistentJsonlSubprocessSession`.
- `make_disk_worker_from_session()` issues `collect_disk` requests over persistent session (no per-sample process creation in worker/session path).

## Disk counter identity / semantics
- Read bytes/sec: `\PhysicalDisk(_Total)\Disk Read Bytes/sec`
- Write bytes/sec: `\PhysicalDisk(_Total)\Disk Write Bytes/sec`
- Idle % (optional): `\PhysicalDisk(_Total)\% Idle Time`; derived util = `100-idle` only when explicitly provided; marked derived/not saturation proof.

## Semantics preserved
- Read/write throughput separate.
- Raw cumulative baseline+monotonic delta supported (`read_bytes_total`,`write_bytes_total`,`sample_monotonic_s`): first sample `UNAVAILABLE initializing_first_disk_baseline`; negative delta/reset/rollover or non-positive dt => ERROR; no fake zero.
- Cooked bytes/sec mode supported.
- Missing/malformed => UNAVAILABLE/ERROR explicit.
- Utilization distinct from throughput; unavailable when not reliable.

## Limitations
- No real persistent PowerShell/PDH process started; command placeholder only.
- Real counter collection script/protocol endpoint must be provided/wired under separate authorization.
- Live overhead/sampling correctness still unvalidated.
