# OD-08 Platform Policy (C-R3)

- Decision ID: OD-08
- Status: RESOLVED_BY_C_R3_POLICY_DECISION_PENDING_INDEPENDENT_REVIEW (documentary; not execution authorization)
- Date: 2026-12-06T00:00:00+05:30

## Supported benchmark platform
- **Supported for comparative claims (this run lineage): Windows x64 only**, under the frozen environment-control gate and the preregistered host family used by Phase 10 run_001 lineage.
- Rationale: run_001 and frozen tool/manifest evidence are Windows-based; parts of CPU/process sampling and background-load semantics are Windows-specific. Cross-platform comparison without a dedicated protocol would violate comparability controls.

## Platform treatment
| Platform | Status | Treatment |
|---|---|---|
| Windows (x64, preregistered host class) | SUPPORTED_CONDITIONAL | Allowed only when prelaunch env gate PASS, quiet window, fixed power plan/plugged in, no updates/AV scan/backup/indexing active, tool/package/env manifests frozen and verified, and host-class policy recorded in plan lock. |
| Linux | NOT_SUPPORTED_FOR_THIS_RUN | Out of scope for current comparative claim. May be used only in a separately preregistered platform-specific evidence run with its own lock, manifests, env gate, and independent review; non-comparable to Windows lineage unless a cross-platform protocol is separately designed and accepted. |
| macOS | NOT_SUPPORTED_FOR_THIS_RUN | Same as Linux. |

## Cross-platform comparability
- Direct cross-platform performance comparison: **PROHIBITED**.
- No cross-platform performance claim may be made.
- Windows/Linux/macOS numbers, if ever produced under separate locks, are reported as `PLATFORM_SPECIFIC_NON_COMPARABLE` unless an explicitly accepted cross-platform normalization protocol is locked before execution.

## When a required platform is unavailable
- Required Windows preregistered host/quiet window unavailable: **run is BLOCKED** (no execution).
- Linux/macOS unavailable: does **not** block the Windows-scoped run; it only limits external validity.

## Reporting fields
Required in every run/environment record: `os_name`, `os_version`, `platform`, `machine`, `cpu_model`, `python_version`, `package_versions`, `host_id_hash_or_label`, `platform_scope_label`.
Allowed `platform_scope_label` values: `WINDOWS_X64_SUPPORTED_PRIMARY`, `LINUX_NOT_SUPPORTED_THIS_RUN`, `MACOS_NOT_SUPPORTED_THIS_RUN`, `PLATFORM_SPECIFIC_NON_COMPARABLE`.

## Boundary
No dependency install, no environment creation, no platform probes, no benchmark execution.
