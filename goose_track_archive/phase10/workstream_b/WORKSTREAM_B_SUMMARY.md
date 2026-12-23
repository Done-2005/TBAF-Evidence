# Workstream B - Functional Correctness Summary

- Generated: 2026-12-05 (Asia/Kolkata)
- Verdict: **WORKSTREAM_B_VERIFIED**
- Scope: Workstream B only. Workstreams C/D/E and the Goose five-seed campaign
  were not executed and remain NOT_AUTHORIZED.

## What was verified

Functional correctness for the two verified wheels, each in its own clean venv,
under the locked functional test plan:

| | RTF 0.2.2rc1 | NRTF 0.1.0 |
|---|---|---|
| Fixed fixtures executed | 70 | 70 |
| Passed | 68 | 68 |
| Contract-not-applicable | 2 | 1 |
| Non-passing (attributed) | 0 | 1 |
| Unexplained failures | 0 | 0 |
| Regression (Cycle 2 Suite 1) | 58/58, 0 deltas | 58/58, 0 deltas |
| Suite wall | 46.703 s | 35.787 s |
| Peak RSS | ~163.1 MB | ~46.0 MB |

Limits: 1800 s suite wall and 1024 MB RSS global; both packages were far under.

## Findings

1. **RTF `ValueError("too many values to unpack (expected 3)")`** -
   `PROBE_MISUSE`, not a defect. `fit()` is the structured-table builder
   (`(tag, dom, desc)` rows); the raw-text API is `fit_texts(texts)`, which
   succeeds on the same input. Exact traceback and source contract are in
   `rtf_failure/RTF_FIT_ERROR_ATTRIBUTION.json` and `FAILURE_TAXONOMY.md`.
2. **NRTF `B08_idempotence_unicode`** - `CONTRACT_LIMITED_LOSSY_OOV_ROUNDTRIP`,
   not a defect and not silent corruption. All words were OOV under
   `unknown_policy='unk'`; `decode(skip_special=True)` drops `<unk>`, so
   `encode(decode(encode(x)))` differs. A covered-text control is idempotent and
   `unknown_policy='error'` raises explicitly. Evidence in
   `nrtf/NRTF_B08_IDEMPOTENCE_ATTRIBUTION.json`.
3. `B04_invalid_utf8_bytes` is CONTRACT_NOT_APPLICABLE for both (str-only APIs,
   bounded rejection recorded); RTF `B11_invalid_config` is N/A (no config object).

No genuine tokenizer defect was found. No package was rebuilt, replaced, edited,
or reinstalled. No source, Git, publication, benchmark, or training action was
taken. Workstream A evidence is unchanged.

## Why VERIFIED rather than PARTIAL

The specification's workstream PASS criterion is: no unexplained crashes, hangs,
or data corruption; all contract-defined roundtrip/determinism cases pass; and
regressions are explained. Both packages meet that criterion:

- No timeout, hang, OOM, or crash on valid in-contract input.
- All contract-defined roundtrip, determinism, ordering, snapshot, and error
  handling cases pass for both packages.
- The one non-passing probe is explicitly attributed to the documented lossy
  UNK policy, with a covered-text control and an explicit error-policy check.
- Both 58/58 regression baselines reproduce with zero per-case deltas.

The non-passing probe is retained in the raw matrix and register rather than
reclassified or removed.

## Artifacts

- `WORKSTREAM_B_EXECUTION_REPORT.md` - full report.
- `WORKSTREAM_B_SUMMARY.json` - machine-readable summary.
- `FAILURE_TAXONOMY.md` - failure classes and attributions.
- `rtf/RTF_FUNCTIONAL_RESULTS.json`, `nrtf/NRTF_FUNCTIONAL_RESULTS.json` - raw case results.
- `API_CONTRACT_RECORDS.json` - per-package contract evidence.
- `FUNCTIONAL_COMPARISON_MATRIX.csv` - normalized side-by-side matrix.
- `REGRESSION_RESULTS.json` + `regression/` - B-10 evidence.
- `RESOURCE_LIMIT_RESULTS.json` - B-05/B-06/B-12 measurements.
- `FAILED_SKIPPED_UNAVAILABLE_REGISTER.json` - non-passing register.
- `EXECUTION_ENVIRONMENT.json` - host/venv/fixture metadata.
- `COMMAND_LOG.md` + `commands/` - executed commands.
- `WORKSTREAM_B_MANIFEST.sha256` - self-excluding SHA-256 manifest.

## Stop point

Workstream B is complete. No Workstream C decision is made here; await separate
authorization.
