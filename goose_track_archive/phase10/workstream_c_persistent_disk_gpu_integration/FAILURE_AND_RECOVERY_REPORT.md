# Failure, Recovery, and Lifecycle

- Responder maps handler `UNAVAILABLE` to JSONL `UNAVAILABLE`, and handler `ERROR` to JSONL `ERROR`; neither is returned as successful `OK`.
- Disk initialization is explicit and bounded by the persistent session request timeout.
- PDH handles are closed by `close_windows_handlers()` during explicit Windows-enabled responder shutdown.
- GPU subprocess timeout/exit/malformed handling remains bounded by the existing `WindowsGpuCollector` and `_run_cmd` timeout.
- Existing persistent session restart, request correlation, async worker, no-overlap, and shutdown behavior was preserved and covered by the established regression suite.
- Deterministic tests cover disk initialization, disk failure, GPU unavailable/error, responder mapping, and backend unavailable preservation.

Live process orphan cleanup and actual PDH/GPU behavior remain unvalidated here.
