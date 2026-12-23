# Freshness Configuration Migration

## Change
- Canonical name: `max_cached_result_age_s` (seconds).
- Deprecated alias accepted: `max_collector_duration_s`.

## Meaning
- Maximum acceptable cached-result age measured at sample time: `sample_monotonic_s - produced_monotonic_s`.
- This is a freshness/age bound only. It is NOT an operation timeout.

## Separate timeout settings
- Operation/read/stop timeouts remain on workers/session (`max_read_duration_s`, `max_stop_duration_s`, session `max_read_s`/`max_stop_s`).

## Compatibility
- Coordinator accepts alias and maps it to `max_cached_result_age_s` without threshold change.
- Existing tests updated only where needed for async process-snapshot contract; no historical evidence/manifests modified.

## Active references retained
- `run002_collector_coordinator.py` retains alias parameter/documentation for backward compatibility.
