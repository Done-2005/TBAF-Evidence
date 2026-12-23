# SUITE1_FINAL_CORRECTNESS_REPORT
Generated: 2026-12-04T08:03:26.616285+05:30
Status: REMEDIATION_CYCLE2 - correctness/robustness rerun with provenance preflight

## Scope
- Frozen wheels only; no tokenizer package modifications.
- Provenance fail-closed preflight in every suite run: module file in env site-packages, dist metadata, direct_url wheel SHA-256 match.
- NRTF: `nrtf-aww-cleanroom-prototype==0.1.0`, wheel SHA `ce475cd380e04beaf452455b0790f353ae75675678816135b0bdfc6232f98c17`.
- RTF: `relational-token-framework==0.2.2rc1`, wheel SHA `e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64`.

## Results
| Experiment | Tokenizer | Total | Pass | Fail | Skip |
|---|---|---:|---:|---:|---:|
| S1-C2-NRTF-002 | nrtf_cleanroom | 58 | 58 | 0 | 0 |
| S1-C2-RTF-002 | rtf_frozen_canonical | 58 | 58 | 0 | 0 |

## Group coverage
- NRTF groups: {'functional': {'total': 34, 'passed': 34, 'failed': 0, 'skipped': 0}, 'unicode': {'total': 16, 'passed': 16, 'failed': 0, 'skipped': 0}, 'reliability': {'total': 5, 'passed': 5, 'failed': 0, 'skipped': 0}, 'robustness': {'total': 3, 'passed': 3, 'failed': 0, 'skipped': 0}}
- RTF groups: {'functional': {'total': 34, 'passed': 34, 'failed': 0, 'skipped': 0}, 'unicode': {'total': 16, 'passed': 16, 'failed': 0, 'skipped': 0}, 'reliability': {'total': 5, 'passed': 5, 'failed': 0, 'skipped': 0}, 'robustness': {'total': 3, 'passed': 3, 'failed': 0, 'skipped': 0}}

## Covered dimensions
- Functional: encode/decode/roundtrip on corpus samples, empty/whitespace/punct/numbers/mixed/long input.
- Unicode: NFC/NFD, combining, accented, Cyrillic/Greek/Arabic/Hebrew/Devanagari/CJK, emoji, mixed-language, ZWJ, RTL mark, unusual Unicode, NFC/NFD observation.
- Reliability: in-process determinism 30x, fresh-process determinism (3 processes, same train subset), snapshot save/load, corrupted snapshot handling, invalid token IDs.
- Robustness: seeded random ASCII (150), seeded random unicode (120), adversarial/stress (null/RTL override/zalgo/huge repeat/format controls/high unicode/long token).

## Limitations
- Suite is improved over preliminary 63-case smoke but still not exhaustive for all Unicode planes/scripts or all tokenizer contract edge cases; case ledger records exact cases.
- RTF decode/raw-text roundtrip is not contractually equivalent; contract-aware comparison used.
- No tokenizer package changed. Failures, if any, are reported as evidence, not patched in-package.
