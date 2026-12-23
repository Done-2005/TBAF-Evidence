# STAGE_D_DEFECT_REGISTER

## STD-001 - RTF structured encode_text unsupported for free text
- Component: RTF adapter / tokenizer API
- Repro: `RTFTokenizer(kind='structured').fit(...)` then `encode_text(...)` raised `"encode_text() is only for kind='char'/'atoms'"`.
- Evidence: `logs/d1_rtf_probe.json`
- Root cause: RTF 0.2.2rc1 structured tokenizer API differs from expected free-text encode path.
- Fix/workaround: selected `CanonicalTokenizer.fit_texts/encode_text/decode` as actual installed free-text path. Documented semantic differences.
- Status: mitigated with explicit limitation; no protected artifact changed.

## STD-002 - Goose file I/O limitation (inherited STC-004)
- Component: Goose runtime / harness boundary
- Repro: Goose stdlib in this environment lacks project-needed file read/write; Stage C used stdout/checkpoint boundary.
- Fix/workaround: Python harness writes deterministic interchange; Goose consumes assembled data; checkpoints emitted to stdout and persisted by harness; fresh process reloads reconstructed params.
- Status: documented limitation, not hidden.

## STD-003 - RTF package version string mismatch
- Component: RTF installed package metadata
- Observation: dist metadata is `0.2.2rc1` while `rtf.__version__` reports `0.1.7`.
- Evidence: `logs/d1_rtf_probe.json`
- Status: recorded as provenance caveat; protected wheel unchanged.
