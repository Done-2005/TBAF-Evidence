# Corpus Origin Assessment (Phase 10 / Workstream C exit)

**Status:** Evidence-backed documentary assessment only. No legal conclusion, no approval, no execution authorization.  
**Date:** 2026-12-12

## Verdict

**Corpus origin: INTERNALLY GENERATED (deterministic synthetic), with no external source evidence found in inspected manifests/records.**

The corpus is not externally sourced and not mixed based on available evidence. "Locally generated" is supported by manifests/builder evidence; it does **not** by itself establish legal authorship/ownership, license, or permission to redistribute/publish.

## Evidence (actual)

| Evidence | Path | SHA-256 | Bytes | What it shows |
|---|---|---|---:|---|
| Stage D source corpus | `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d/datasets/corpus.json` | `869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc` | 39462 | JSON declares `name="stage_d_synth_research_corpus_v1"`, `generated="2026-12-03"`, `seed=20261203`, note: "Deterministic synthetic research corpus; NOT representative natural-language benchmark. Created for controlled tokenizer/model pipeline comparison." 360 docs, train/val/test split embedded. |
| Stage D corpus manifest | `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d/datasets/corpus_manifest.json` | `6c2dabb782d8b8d0f51349040dd5ea4e51adac96ed71a2753fae513c8ff552e8` | 173 | Declares corpus SHA-256 `869cb6...`, n_docs 360, splits (251/54/55). |
| Phase 10 workload builder | `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c/tools/build_workloads.py` | `0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a` | 13831 | Script header: "Build the frozen Workstream C benchmark corpus and workload set. Only the approved Stage D corpus is used as a source text (read-only). No external download or dataset substitution occurs..." Generates fixed authored synthetic/multilingual/code/adversarial/scaling workloads and derived concatenations; writes manifest + per-workload files. |
| Phase 10 corpus manifest | `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c/CORPUS_MANIFEST.json` | `0db0bef304ff193f14ff592d1646cc0e028ad36a722cbd4e5a36e5b552a3cea0` | 19978 | Declares approved corpus path/hash/name/note; `license_or_origin`: "locally generated deterministic synthetic research corpus; no external source"; workload provenance classes `approved_stage_d_corpus`, `derived_from_approved_stage_d_corpus`, `fixed_authored_synthetic`; availability marks natural-language sources as NOT_AVAILABLE / fixed authored synthetic. |
| Phase 10 corpus manifest sidecar | `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c/CORPUS_MANIFEST.sha256` | `d27004674d902351bfe504528a44526560ac43d2d9f720d31a9a6caabb8d8120` | 1800 | Hash sidecar for corpus manifest/workload files. |
| Provenance/license review record | `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_runtime_corpus_evidence_closure/CORPUS_PROVENANCE_LICENSE_REVIEW_RECORD.json` | `540abbbc47f8eed1c352ca22476450380537c6945a934cb38448c3fce9f9c5a6` | 17599 | Confirms raw-byte hash match for corpus/manifest; records generation method as "Deterministic authored/synthetic generation..." including `generator: "manual_deterministic_authoring"` reference and builder hash; states no external source evidence found; explicitly marks legal clearance/redistribution/use permission as NOT_GRANTED/NOT_ESTABLISHED; disposition `TECHNICAL_IDENTITY_VERIFIED_LEGAL_CLEARANCE_PENDING`. |
| Frozen input manifest (technical identity) | `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_runtime_corpus_evidence_closure/FROZEN_INPUT_MANIFEST.json` | `0f95c8cab80898289bf0db271138d6ffba1f6c0644605a4dad3597dd57e7ecbe` | 13817 | Technical identity freeze proposal; not legal freeze/approval. |

## What is established

- **Technical origin/provenance (evidenced):** source corpus and derived/fixed workloads are locally generated deterministic synthetic research artifacts; builder script and hashes are recorded; no external download/substitution is indicated by inspected evidence.
- **Integrity (evidenced):** corpus and manifest hashes are internally consistent across inspected records.

## What is NOT established (do not infer)

- Legal authorship/ownership beyond self-declared local generation.
- License grant or permission-to-use approval.
- Redistribution/publication permission.
- Formal frozen-version approval / change-control owner assignment.

## Minimum documentation sufficient to establish origin (engineering/provenance)

Already present: corpus JSON + stage_d manifest + build_workloads.py + CORPUS_MANIFEST.json/.sha256 + runtime closure provenance record + frozen input manifest.  
If needed for clarity only (additive): a one-page signed/owned provenance note referencing the same hashes and stating the human author/owner role (not a legal opinion). No new docs required unless owner requests.

## Separate permissions/decisions still relevant (owner/legal)

- Confirm responsible author/owner and project authority for the internally generated corpus.
- Record an explicit license/permission decision for intended research use.
- Record redistribution/publication decision if artifacts will be shared externally.
- Assign formal freeze/change-control owner (human decision record).

No legal conclusions or approvals are made by this assessment.
