# JSONL Protocol Specification (Synthetic/Implementation)

## Transport/framing
- Newline-delimited JSON (one object per line).
- stdin: requests; stdout: protocol responses only; stderr: diagnostics only.
- Max line size guard: 1,048,576 bytes (oversize => ERROR response, no crash).

## Request schema
```json
{"id":"<non-empty string>","op":"<operation>","args":{ /* object, optional */ }}
```

## Response schema
Success:
```json
{"id":"<same id>","status":"OK","payload":{...}}
```
Error:
```json
{"id":"<same id or null>","status":"ERROR","error":"...","error_type":"..."}
```
Unavailable:
```json
{"id":"<same id>","status":"UNAVAILABLE","error":"...","payload":{...optional}}
```

## Supported operations
- `ping` -> `{"pong":true}`
- `collect_disk` -> disk payload (handler-provided). Expected keys may include `disk_read_bytes_per_s`, `disk_write_bytes_per_s`, `disk_util_pct`/reason; raw mode may include `read_bytes_total`,`write_bytes_total`,`sample_monotonic_s`.
- `collect_process_snapshot` -> minimized payload: `total_process_count`, `top_cpu[]`, `top_memory[]` (no command_line).
- `collect_gpu` -> GPU payload or UNAVAILABLE.
- `shutdown` -> `{"shutdown":true}` then responder exits after response.

## Correlation / errors
- Request ID preserved in normal responses.
- Malformed JSON: ERROR with `id:null`, `error_type:invalid_json`; server continues.
- Unknown op: ERROR `unknown_op`.
- Missing/invalid id/op/args: ERROR `invalid_request`.
- Handler exception: ERROR `handler_exception`.
- EOF: clean exit.

## Semantics notes
- Disk read/write throughput are separate fields.
- Raw cumulative disk counters require monotonic sample time and baseline initialization by collector layer; negative delta/reset/rollover/non-positive dt => explicit error (never fake zero).
- Utilization is distinct from throughput and must not be called saturation without evidence.
- Process snapshots are 30s cadence inputs and cannot prove absence of short-lived activity between snapshots.
