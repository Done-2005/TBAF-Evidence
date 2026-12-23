# Workstream B - Functional Correctness Execution Report

- Generated: 2026-12-05 (Asia/Kolkata)
- Authorization: Workstream B only (user-authorized). C/D/E and the Goose
  five-seed campaign remain NOT_AUTHORIZED.
- Verdict: **WORKSTREAM_B_VERIFIED**

## 1. Controlling specifications and locks followed

- `evidence/phase10/planning/FUNCTIONAL_TEST_SPEC.md`
- `evidence/phase10/planning/pre_execution_locks/FUNCTIONAL_TEST_PLAN_LOCK.json`
  (copied byte-identically to `FUNCTIONAL_TEST_PLAN_LOCK.json`)
- `evidence/phase10/planning/EXECUTION_AUTHORIZATION_BOUNDARIES.md`
- `evidence/phase10/planning/WORKSTREAM_DEPENDENCY_MAP.md`
- `evidence/phase10/workstream_a/WORKSTREAM_A_EXECUTION_REPORT.md`
- `evidence/phase10/workstream_a/WORKSTREAM_A_SUMMARY.json`
- `evidence/phase10/workstream_a/ARTIFACT_INVENTORY_AND_HASHES.json`
- Stage D Cycle 2 Suite 1 baseline: `results/cycle2/suite1_{rtf,nrtf}_cycle2.json`

All controlling artifacts were read before execution. No Workstream A evidence
was modified.

## 2. Packages and environments

Packages are the Workstream A verified artifacts, installed only in the
Workstream A clean venvs; no install/build/replacement occurred in Workstream B.

| Adapter | Package | Version | Wheel SHA-256 | Venv Python |
|---|---|---|---|---|
| RTF | relational-token-framework | 0.2.2rc1 | `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64` | `%TEMP%\opencode\phase10_a\venv_rtf_022rc1\Scripts\python.exe` (3.12.10) |
| NRTF | nrtf-aww-cleanroom-prototype | 0.1.0 | `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17` | `%TEMP%\opencode\phase10_a\venv_nrtf_cleanroom\Scripts\python.exe` (3.12.10) |

Each case ran in its own subprocess of the matching venv. Imports resolved to
the venv `site-packages` (recorded in `API_CONTRACT_RECORDS.json` and
`EXECUTION_ENVIRONMENT.json`). No cross-install or repository-source import was
observed.

Host: Windows 11 (10.0.26300), Intel i5-13420H (8C/12T), ~15.7 GB RAM.
Memory was measured with Windows `GetProcessMemoryInfo` PeakWorkingSetSize at
100 ms sampling inside the worker (`rss_source` recorded per case).

## 3. Fixtures

- `fixtures/FIXTURES.json` - 70 fixed cases, generated and hashed before any
  functional run (`sha256 020c7bff919262c6e2954a3d72b8683a48fa73144026b219becd358161c399f0`).
- `fixtures/FIXTURE_MANIFEST.sha256` - fixture + corpus reference hashes.
- Corpus: `evidence/phase9/stage_d/datasets/corpus.json`
  (`sha256 869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc`,
  251 train documents).
- Categories: B-01 smoke, B-02 empty/boundary, B-03 unicode/multilingual,
  B-04 malformed/adversarial, B-05 long-form, B-06 determinism, B-07
  encode/decode consistency, B-08 stability/idempotence, B-09 batch/ordering,
  B-11 error handling, B-12 resource/limits. B-10 is the regression suite.
- Fixtures were not changed after execution began.

## 4. Contract-specific adapters (locked before functional claims)

RTF and NRTF were tested independently and are **not** interchangeable.

- **RTF** (`rtf.canonical.tokenizer.CanonicalTokenizer`):
  - raw-text fit: `fit_texts(texts)`;
  - `encode_text(str) -> list[int]` (EOS appended; OOV -> `<unk>` silently);
  - `decode(ids) -> list[str]` typed canonical symbol stream;
  - contract metric: canonical token-stream/ids idempotence and decode
    stability. Raw-text equality is not contractual.
- **NRTF** (`nrtf_aww_cleanroom.tokenizer.AwwCleanroomTokenizer`):
  - `AwwTokenizerConfig(unknown_policy='unk', normalization='NFC')`;
  - `fit(texts)`, `encode(str, add_eos=True) -> list[int]`,
    `decode(ids, skip_special=True, stop_at_eos=True) -> str`;
  - contract metric: NFC + whitespace-normalized raw text with documented
    UNK drop for OOV words.

## 5. Functional results (B-01..B-12)

Raw case records: `rtf/RTF_FUNCTIONAL_RESULTS.json`,
`nrtf/NRTF_FUNCTIONAL_RESULTS.json`; normalized comparison:
`FUNCTIONAL_COMPARISON_MATRIX.csv`.

| Category | RTF pass / total | RTF N/A | RTF fail | NRTF pass / total | NRTF N/A | NRTF fail |
|---|---:|---:|---:|---:|---:|---:|
| B-01 smoke/contract | 5 / 5 | 0 | 0 | 5 / 5 | 0 | 0 |
| B-02 empty/boundary | 6 / 6 | 0 | 0 | 6 / 6 | 0 | 0 |
| B-03 unicode/multilingual | 16 / 16 | 0 | 0 | 16 / 16 | 0 | 0 |
| B-04 malformed/adversarial | 9 / 10 | 1 | 0 | 9 / 10 | 1 | 0 |
| B-05 long-form | 2 / 2 | 0 | 0 | 2 / 2 | 0 | 0 |
| B-06 determinism | 2 / 2 | 0 | 0 | 2 / 2 | 0 | 0 |
| B-07 encode/decode consistency | 8 / 8 | 0 | 0 | 8 / 8 | 0 | 0 |
| B-08 stability/idempotence | 5 / 5 | 0 | 0 | 4 / 5 | 0 | 1* |
| B-09 batch/ordering | 2 / 2 | 0 | 0 | 2 / 2 | 0 | 0 |
| B-11 error handling | 9 / 10 | 1 | 0 | 10 / 10 | 0 | 0 |
| B-12 resource/limits | 4 / 4 | 0 | 0 | 4 / 4 | 0 | 0 |
| **Total** | **68 / 70** | **2** | **0** | **68 / 70** | **1** | **1*** |

\* `B08_idempotence_unicode` is a contract-limited lossy-OOV observation, not a
defect: all words were out of vocabulary, `decode(skip_special=True)` drops
`<unk>`, and the covered-text control is idempotent. See `FAILURE_TAXONOMY.md`
and `nrtf/NRTF_B08_IDEMPOTENCE_ATTRIBUTION.json`. It is retained as non-passing
and is not counted as a contract-defined idempotence pass.

Key observations:
- B-02: RTF empty/whitespace input produces a defined idempotent canonical
  template (`Q : T: ENGLISH E ASK ENGLISH <eos>`); NRTF returns the empty string.
  No crash/hang.
- B-03: RTF and NRTF both handled Latin diacritics, combining marks, NFD,
  Cyrillic, Greek, Arabic, Hebrew, Devanagari, CJK, emoji, ZWJ, RTL marks,
  bidi override, zero-width/BOM, mixed scripts, and supplementary-plane text
  without crash. Raw-text recovery follows each declared contract.
- B-06: 30 in-process repeats identical for both; 5 fresh processes loading the
  saved snapshot produced identical ids for both.
- B-08: snapshot save/load encode equality and vocab hash equality held for both;
  double decode stable for both.
- B-09: per-item outputs identical under original, reversed, shuffled, and
  interleaved-repeat batch orders for both.
- B-11: invalid types raise explicit exceptions for both. RTF raises `TypeError`
  subclasses; NRTF raises `TokenizerError` with a message. No silent bad output.
- B-12: 10,000 repeated calls, a 1,048,576-character line, 900,000-character
  deep repetition, and a 2,000-call memory-plateau loop completed for both.

## 6. Required RTF `ValueError` investigation

The Stage D / Workstream A minimal `fit([...])` failure was reproduced with the
exact traceback (`rtf_failure/RTF_FIT_ERROR_ATTRIBUTION.json`).

- Classification: **PROBE_MISUSE**, not a tokenizer defect.
- Cause: `fit()` is the structured-table builder expecting
  `(tag, dom, desc)` rows; the probe passed raw strings.
- Correct path: `fit_texts(texts)` succeeds on the same input; `fit()` with
  packaged default tables also succeeds.
- No package change, rebuild, or replacement was made.

## 7. B-10 regression (Stage D Cycle 2 Suite 1)

Re-run on the packaged versions in the Workstream B clean venvs:

| Adapter | Baseline | Re-run | Deltas | Provenance |
|---|---|---|---|---|
| RTF | 58/58 | 58/58 | 0 | venv site-packages, wheel SHA verified |
| NRTF | 58/58 | 58/58 | 0 | venv site-packages, wheel SHA verified |

Evidence: `REGRESSION_RESULTS.json`,
`regression/suite1_{rtf,nrtf}_phase10b.json`,
`regression/regression_{rtf,nrtf}_summary.json`.

## 8. Resource and limit enforcement

Locked ceilings were enforced per category by subprocess timeout; input sizes
were checked against category ceilings before execution.

- Suite wall: RTF 46.703 s, NRTF 35.787 s (limit 1800 s).
- Peak RSS: RTF 171,069,440 bytes (~163.1 MB), NRTF 48,263,168 bytes (~46.0 MB)
  (limit 1024 MB).
- No timeout, hang, or memory-limit breach.
- Details: `RESOURCE_LIMIT_RESULTS.json`.

## 9. Non-passing register

`FAILED_SKIPPED_UNAVAILABLE_REGISTER.json` records:
- unresolved: none;
- skipped: none;
- unavailable: none;
- contract-not-applicable: 2 (invalid UTF-8 bytes for both; RTF config validation);
- attributed non-passing: 1 (NRTF B-08 unicode idempotence, contract-limited).

## 10. Boundary confirmation

- No Workstream C/D/E execution.
- No Goose five-seed campaign.
- No source edits, package rebuild/replacement, or install outside the existing
  clean venvs.
- No benchmarks, training, or inference claims.
- No Git operations and no publication.
- No historical or protected evidence modified; Workstream A evidence unchanged.
- Campaign remains NOT_AUTHORIZED.

## 11. Verdict

**WORKSTREAM_B_VERIFIED** - All authorized functional categories were executed
for RTF and NRTF independently under locked limits. Both packages pass their
contract-defined roundtrip/determinism/error-handling cases and reproduce their
58/58 regression baselines with zero deltas. The mandatory RTF `ValueError` was
attributed to probe misuse, not a defect. The single non-passing NRTF case is a
documented lossy-OOV limitation, recorded transparently, with no silent
corruption and no defect. Work is stopped after B pending a separate Workstream
C decision.
