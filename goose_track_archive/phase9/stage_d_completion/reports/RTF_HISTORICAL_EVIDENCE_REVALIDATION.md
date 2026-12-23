# RTF_HISTORICAL_EVIDENCE_REVALIDATION
Generated: 2026-12-04T08:03:26.616285+05:30

## Objective
Revalidate RTF D1/D2 historical evidence against frozen wheel `relational_token_framework==0.2.2rc1` with fail-closed provenance.

## Frozen wheel
- SHA-256: `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64`
- Module: `C:\Users\Done m s\RTF-V5\NRTF_GOOSE_MODEL_RESEARCH_001\evidence\phase9\stage_d\envs\rtf_frozen\Lib\site-packages\rtf\__init__.py`
- `__version__`: `0.2.2-rc1`
- dist: `0.2.2rc1`
- site-packages: `True`

## Regenerated artifacts
- `results/cycle2/rtf_revalidation/rtf_d1_api_inventory_cycle2.json`
- `results/cycle2/rtf_revalidation/rtf_diagnostics_cycle2.json`
- `results/cycle2/rtf_revalidation/rtf_interchange_cycle2.json`
- `results/cycle2/rtf_revalidation/rtf_revalidation_manifest.json`

## Historical trust limitations (preserved, not overwritten)
- `stage_d/logs/d1_rtf_probe.json`, `rtf_api.json`, `rtf_import_probe.json`: contaminated by workspace shadow / missing provenance; not verified frozen-wheel evidence.
- `stage_d/interchange/rtf_encoded.json`: preserved historical output; provenance not recorded in artifact; cannot be treated as verified frozen-wheel output. Cycle 2 interchange is the provenance-verified replacement for completion analysis.

## Canonical observation
RTF CanonicalTokenizer decode remains token-string representation; raw-text roundtrip is not contractually equivalent to NRTF normalized text roundtrip.
