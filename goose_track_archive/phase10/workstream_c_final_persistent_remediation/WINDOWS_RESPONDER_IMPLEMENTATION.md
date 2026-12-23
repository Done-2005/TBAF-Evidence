# D-002 Windows JSONL Responder Implementation

## File
`run_002_impl/run002_windows_persistent_responder.py`

## Implemented
- `handle_request()` validates envelope (`dict`), request `id` (non-empty string), `op` (string), `args` (dict).
- Supported ops: `collect_disk`, `collect_process_snapshot`, `collect_gpu`, `ping`, `shutdown`.
- Returns one JSON object per request with preserved `id` and explicit `status` (`OK`/`ERROR`/`UNAVAILABLE`).
- Unknown op => ERROR `unknown_op`. Missing/invalid id/op/args => ERROR `invalid_request`. Handler exception => ERROR `handler_exception`.
- Process snapshot payload sanitized to minimized schema (pid/name/memory_bytes/memory_status/cpu_pct/cpu_pct_status; no command_line).
- GPU default handler returns UNAVAILABLE (`gpu_collector_not_configured`) when no reliable collector injected.
- `serve_jsonl()` reads stdin line-by-line, writes protocol only to stdout, diagnostics to stderr, continues after malformed JSON (emits error response with id null), rejects oversize line, exits cleanly on EOF or shutdown response.
- `build_default_handlers()` uses injected collector callables; defaults to explicit UNAVAILABLE. No per-request PowerShell/process creation in module.

## Real Windows collector integration status
- NOT live-wired/started. No real persistent PowerShell/PDH/nvidia-smi responder process executed.
- Real collector functions may be injected by a separate authorized launcher; this task does not create/start it.

## Safety
- No command lines collected/emitted.
- No accidental live collection on import/default main (default handlers unavailable).
