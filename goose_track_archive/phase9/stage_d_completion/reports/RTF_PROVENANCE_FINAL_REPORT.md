# RTF_PROVENANCE_FINAL_REPORT
Generated: 2026-12-04T08:03:26.616285+05:30

## Verdict
PASS for provenance-controlled cycle 2 RTF runs.

## Evidence
- `machine/provenance_gate_runs.json`: script-file imports across workspace root, `RTF-V5\rtf`, stage_d, completion, tools all resolve to frozen env site-packages with wheel SHA OK.
- `machine/provenance_probe_runs.json`: shadow reproduced only for cwd-sensitive `python -c` at workspace root (`sys.path[0]==''` -> workspace `rtf` 0.1.7). This explains STD-003/D1 contamination.
- Cycle 2 Suite 1/2/RTF revalidation all used fail-closed provenance preflight and recorded module/wheel identity.

## Controls required going forward
- No `python -c` provenance probes from workspace root without explicit sys.path guard.
- Every RTF/NRTF benchmark invocation must record module file, dist version, wheel SHA, and site-packages containment.
- Historical unprovenanced RTF outputs remain quarantined as non-verified.
