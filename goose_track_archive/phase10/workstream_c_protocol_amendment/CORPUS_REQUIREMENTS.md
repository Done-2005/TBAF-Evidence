# C-R2 Corpus Requirements

- **Amendment**: `C-R2`
- **Implements**: AMD-05 (corpus coverage)
- **Applies to**: a future, separately authorized `run_002`
- **Status**: `PROPOSED_FOR_INDEPENDENT_REVIEW`
- **No download, substitution or corpus change is authorized by this document**

This specification defines the corpus slices, provenance fields, licence rules, size minima, hash pinning and acceptance checks. It closes the C-R1 finding that `run_001` used only a 13,191-character synthetic LATIN corpus and therefore could not support natural-language or independent-multilingual claims.

---

## 1. Current state (must be preserved)

The approved `run_001` corpus is `stage_d_synth_research_corpus_v1`:

- path: `evidence/phase9/stage_d/datasets/corpus.json`
- SHA-256: `869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc`
- 360 documents, 13,191 characters / 13,191 UTF-8 bytes
- splits: train 251, val 54, test 55
- deterministic synthetic, LATIN only, maximum document 58 characters
- origin: locally generated; no external source

It remains valid for what it is: a controlled synthetic pipeline corpus. It is **not** natural language, and it must not be relabelled or substituted.

---

## 2. Required slices for a decision-grade natural-language claim

| Slice ID | Source class | Size target | Document regime | Purpose | Status if absent |
|---|---|---|---|---|---|
| `NL_SMALL_V2` | Independently sourced natural language, licence-reviewed | ≥ 1 MB, 100–1,000 docs | short/medium | latency and throughput stability | `NOT_AVAILABLE`; no NL-small claim |
| `NL_MEDIUM_V2` | Same provenance class | ≥ 10 MB, ideally 10–100 MB | ≥ 2 length regimes | scaling and throughput | `NOT_AVAILABLE`; no NL-medium claim |
| `NL_LONGFORM_V2` | Natural long documents | ≥ 10 MB contiguous | ≥ 100 docs ≥ 10 KB each | long-input behaviour | `NOT_AVAILABLE`; no longform claim |
| `MULTILINGUAL_V2` | Independently sourced multilingual | ≥ 1 MB, ≥ 5 languages, ≥ 6 scripts | parallel or comparable non-parallel | Unicode handling cost | `NOT_AVAILABLE`; no multilingual claim |
| `CODE_MIXED_V2` | Permissively licensed real source code + NL | ≥ 1 MB | repository-like | structural stress | `NOT_AVAILABLE`; no code-mixed claim |
| `ADVERSARIAL_V2` | Synthetic but fixed and hash-pinned | small | boundary/degenerate | robustness and tail latency | retain the `run_001` adversarial set if unchanged |

The synthetic corpus may remain as a separate `SYNTHETIC_CONTROL` class. It can never satisfy an NL or independent-multilingual requirement, and synthetic-derived scaling must never be presented as natural-language performance.

---

## 3. Provenance requirements

Every file, without exception, must record:

| Field | Requirement |
|---|---|
| `path` | Relative path inside the frozen corpus root |
| `origin` | Dataset name and/or URL |
| `origin_version` | Dataset version, snapshot date or commit |
| `license` | SPDX identifier where possible, plus licence name |
| `license_url` | Link to the licence text |
| `attribution` | Required attribution string, if any |
| `acquisition_date` | ISO-8601 date |
| `sha256` | Raw-byte SHA-256 of the file |
| `bytes` | UTF-8 byte count |
| `chars` | Unicode character count |
| `docs` | Document count |
| `class` | `NL`, `MULTILINGUAL`, `CODE_MIXED`, `ADVERSARIAL`, `SYNTHETIC_CONTROL` |
| `language` | BCP-47 tag(s) or `MULTI` |
| `script` | Unicode script(s) |
| `notes` | Transformations, filtering, deduplication |

A `CORPUS_MANIFEST v2` must list every file, the aggregate byte/char/doc totals, and an aggregate manifest hash. The manifest itself must be hashed and frozen in the plan lock before execution.

---

## 4. Licence rules

Allowed without further approval:

- public domain;
- CC0;
- CC BY (with attribution);
- CC BY-SA (with attribution and share-alike compliance);
- MIT, Apache-2.0, BSD for code.

Requires explicit approval:

- CC BY-NC (non-commercial) — only if the project use is non-commercial and the reviewer approves;
- CC BY-ND (no derivatives) — only if the benchmark does not create a derivative distribution;
- any custom or unclear licence;
- any source whose terms conflict with the project’s distribution.

Prohibited:

- unlicensed or unknown-licence text;
- scraped text without a clear licence;
- any source that requires network access during the run;
- any source that cannot be hash-pinned.

The licence register is a review artefact. It must be approved before any download.

---

## 5. Acquisition and freezing procedure

1. Complete the licence register with candidate sources and approval status (OD-02).
2. Obtain explicit download authorization. **No download is authorized by C-R2.**
3. Stage files outside the benchmark run window.
4. Normalize line endings and encoding to UTF-8 without altering content semantics; record the transformation and re-hash.
5. Deduplicate and document the method; retain the pre-dedup hash if content changes.
6. Build `CORPUS_MANIFEST v2` with per-file and aggregate hashes.
7. Freeze the manifest hash in the new `BENCHMARK_PLAN_LOCK`.
8. Verify every file hash immediately before launch and again after the run.
9. If any hash mismatches, STOP; do not substitute a file.

No mutable online fetch is permitted during a run. Any need to download is a blocking event: stop and record `BLOCKED_DOWNLOAD_REQUIRED`.

---

## 6. Representativeness requirements

- NL-small and NL-medium must come from the same provenance class so that scaling is not confounded by source change.
- NL-longform must be genuine long documents, not concatenations of short synthetic docs.
- Multilingual must be independently sourced; authored samples do not satisfy it.
- At least 5 languages and 6 scripts; record the language/script inventory.
- Code/mixed must be a real permissively licensed repository sample, not an authored repetition.
- Adversarial-boundary may remain synthetic but must be fixed and hash-pinned.
- Document the domain, length distribution and any filtering; report them as strata.

If a required slice cannot be obtained, the corresponding claim is `NOT_AVAILABLE` and is removed from the conclusions. Substitution with synthetic or derived text is prohibited.

---

## 7. Acceptance criteria

| ID | Criterion |
|---|---|
| AC-05a | Every file has path, origin, version, license, acquisition date and SHA-256. |
| AC-05b | Every licence is allowlisted or explicitly approved. |
| AC-05c | `CORPUS_MANIFEST v2` verifies 100% of files and has an aggregate manifest hash. |
| AC-05d | NL claims are supported only by independently sourced natural-language slices. |
| AC-05e | Multilingual coverage is ≥ 5 languages and ≥ 6 scripts, independently sourced. |
| AC-05f | No online fetch occurs during the run; all files are pre-staged and hash-verified. |
| AC-05g | Minimum sizes are met per slice, or the missing slice is `NOT_AVAILABLE` and excluded from claims. |

---

## 8. What must not happen

- Do not relabel the synthetic corpus as natural language.
- Do not present synthetic-derived scaling as NL performance.
- Do not download or substitute during C-R2.
- Do not pool a new corpus version with `run_001` in one estimate.
- Do not use an unlicensed or unclear source.
- Do not claim multilingual coverage from the 305-character authored sample.

---

## 9. Reviewer checklist

1. Confirm the slice table and minima.
2. Confirm every provenance field is present.
3. Confirm the licence allowlist and approvals.
4. Confirm the manifest verifies 100% and the aggregate hash is frozen.
5. Confirm NL claims are backed only by NL sources.
6. Confirm multilingual is independent and meets language/script minima.
7. Confirm no download occurred during C-R2.
8. Confirm `run_001`'s synthetic status and `NOT_AVAILABLE` declarations are preserved.
