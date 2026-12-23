# AUDIT_FINDING_RECONCILIATION
Generated: 2026-12-04T07:55:22.752853+05:30
Scope: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d_completion/`
Preservation: Original Stage D evidence untouched; preliminary completion outputs preserved and snapshotted in `machine/preliminary_snapshot/`.

## Reconciled findings

| ID | Original claim/location | Classification | Evidence | Reconciliation |
|---|---|---|---|---|
| STD-001 | Stage D D1 reported RTF structured `encode_text` unsupported / cited probe | **Incorrect historical diagnosis / Unverified claim** | `stage_d/logs/d1_rtf_probe.json` traceback shows `ValueError: tokenizer is not fitted` at workspace `rtf/tokenizer.py:193`; probe ran with cwd shadowing workspace `rtf` package (0.1.7). | The cited probe does not confirm the structured-kind `encode_text` branch. The limitation may still exist, but it must be reproduced against the frozen wheel with import provenance. Original Stage D report not rewritten. |
| STD-003 | RTF dist metadata 0.2.2rc1 vs `rtf.__version__` 0.1.7 | **Incorrect historical diagnosis** | Frozen wheel site-packages `_version.py` is `0.2.2-rc1`; `provenance_probe_runs.json` reproduces shadowing only when `python -c` runs from workspace root where `sys.path[0]==''` resolves `C:\Users\Done m s\RTF-V5\rtf` (0.1.7). Script-file imports from multiple cwds resolve to frozen wheel site-packages. | Not a wheel metadata/version defect. It is a workspace-shadowing/provenance-control defect in historical evidence collection. |
| D1 RTF probe | `stage_d/logs/d1_rtf_probe.json` | **Contaminated / Unverified for frozen wheel** | Traceback path is workspace 0.1.7; no module file/version/wheel hash recorded. | Treat as invalid for frozen-wheel conformance. Needs rerun through provenance-checked harness. |
| D1 RTF API inventory | `stage_d/logs/rtf_api.json` | **Contaminated** | Audit found API surface missing 0.2.2rc1 additive APIs; version 0.1.7. | Invalid for frozen-wheel API inventory. |
| D2 RTF adapter/interchange | `stage_d/adapters/rtf_encode.py`, `interchange/rtf_encoded.json` | **Unverified provenance / Partially trusted output** | Adapter hardcodes version; no `module.__file__`, dist metadata, wheel SHA in output. Script-from-adapters-dir likely avoids shadowing, but artifacts do not prove it. | Interchange data preserved; provenance is not defensible. Any completion use must regenerate or wrap with provenance checks and record module/wheel identity. |
| NRTF D1/D2 | `d1_nrtf_conformance.json`, NRTF adapter | **Confirmed result, weak reproducibility** | 15/15 pass recorded; module resolves to isolated site-packages; no harness source in Stage D. | Result accepted as historical observation; completion requires reproducible case ledger. |
| BDC-001 | Suite 1 snapshot case crashed on `None` | **Confirmed defect, fixed** | Preliminary NRTF run failed then reran after harness fix. | Fixed in `tools/suite1_tokenizer_correctness.py`; rerun recorded. |
| BDC-005 | Suite 3 draft had syntax/undefined Goose symbol | **Confirmed defect, fixed in smoke runner** | `suite3_goose_smoke.py` compiles; smoke run passed for both tokenizers. | Smoke runner validated; full multiseed runner still pending. |

## Status
- No original Stage D report/result was silently rewritten.
- Corrections are recorded here and in `machine/defect_register.json`.
