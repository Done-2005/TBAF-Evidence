# Workstream C bounded live backend smoke

## Scope
Real persistent responder/session startup, bounded JSONL protocol and lifecycle tests, real Windows process snapshots through `ctypes`/PSAPI, async cache handoff, a 3-sample one-second scheduler smoke, and one read-only `nvidia-smi` query. This was not a benchmark or calibration campaign.

## Explicitly not performed
No quiet-window capture, formal calibration, periodic monitoring campaign, benchmark, pilot, RUN_002, training, inference, storage stress, package/environment/driver/CUDA installation, Git operation, or publication. OD-05 remains unset; `PILOT_AUTHORIZATION=NOT_GRANTED`; `RUN_002_AUTHORIZATION=NONE`; Workstreams D/E remain not started.

## Source changes
None. The authoritative implementation files were not modified. A separate temporary launcher was used at `C:\Users\Done m s\AppData\Local\Temp\opencode\live_responder_launcher.py`; it was not added to the repository/evidence manifest. It injected a read-only PSAPI process handler and explicit `UNAVAILABLE` disk/GPU handlers. No per-request PowerShell collector was used.

## Boundaries
Disk throughput was requested through the persistent responder but returned explicit `UNAVAILABLE` because no persistent disk counter handler is implemented/configured. GPU responder telemetry likewise returned explicit `UNAVAILABLE`; `nvidia-smi` was queried once independently, read-only.
