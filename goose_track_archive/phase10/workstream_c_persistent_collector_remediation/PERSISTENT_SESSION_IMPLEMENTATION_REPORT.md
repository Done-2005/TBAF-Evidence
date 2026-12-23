# Persistent Session Implementation Report (F-001)

## Implemented
`run002_persistent_collectors.py` adds `PersistentJsonlSubprocessSession`.

### Protocol
- Newline-delimited JSON.
- Request: `{"id":"<uuid>","op":"collect","args":{...}}`
- Response: `{"id":"<uuid>","status":"OK","payload":{...}}` or `{"id":"<uuid>","status":"ERROR","error":"..."}`

### Bounded behavior
- Persistent child process via injectable `popen_factory` (default `subprocess.Popen` only when explicitly started; not started in tests/task).
- Bounded request/read timeout (`max_read_s`, also per-request timeout arg) -> `TimeoutError` explicit.
- Bounded stop (`max_stop_s`) closes stdin, waits, then kill/terminate fallback; joins reader threads bounded; closes streams.
- Bounded restart (`max_restart_attempts`, `restart_window_s`, `restart_backoff_s` exponential capped) -> explicit `SessionProtocolError` on exhaustion.
- Handles partial/multiple JSONL lines via buffered queue; ignores unrelated/stale response IDs; malformed JSON/EOF/child exit/invalid response/missing status => explicit error.
- stderr captured separately (bounded buffer) from stdout machine-readable channel.
- No stale cached data returned as fresh success for a request.

### Synthetic tests
- framing/multiple responses + unrelated ID ignored
- malformed JSON fails explicitly
- child exit fails explicitly
- read timeout enforced
- stop timeout bounded

### Limitations
- Not started against a real Windows PowerShell process in this task.
- Reader uses line-based JSONL (robust for newline-delimited framing); non-newline partial object mid-line depends on process flushing newline protocol.
- Backoff uses `time.sleep` (bounded small in fake mode) — acceptable for control path; real integration should use injectable sleep if needed.
