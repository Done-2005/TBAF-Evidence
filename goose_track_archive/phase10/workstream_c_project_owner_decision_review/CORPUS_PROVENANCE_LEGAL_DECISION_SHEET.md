# Corpus Provenance / Legal Decision Sheet

Record UTC: 2026-12-11T01:31:55.095885Z
Status: DECISION REQUIRED - NOT CLEARED. No legal clearance or permission is granted by this document.

## Verified technical facts (evidence-backed)
- Source corpus: `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase9/stage_d/datasets/corpus.json` SHA-256 `869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc` (39462 bytes), hash-verified.
- Corpus manifest: `.../workstream_c/CORPUS_MANIFEST.json` SHA-256 `0db0bef304ff193f14ff592d1646cc0e028ad36a722cbd4e5a36e5b552a3cea0` (19978 bytes), sidecar matches.
- Workload identity: 18/18 declared workload files present and SHA-256 matched (prior verified inventory / closure record).
- Builder identity: `tools/build_workloads.py` SHA-256 `0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a`.
- Declared origin: "locally generated deterministic synthetic research corpus; no external source"; stage_d generator `manual_deterministic_authoring`; manifest note says not representative natural-language benchmark.

## Unresolved decisions (human/legal/owner)
| Decision | Current state | Required decision-maker | Closure condition |
|---|---|---|---|
| Authorship/provenance confirmation | PENDING | Project owner / legal reviewer | Written confirmation of who authored/generated content and that no third-party material is included (or issues documented) |
| License determination | PENDING | Project owner / legal reviewer | Written license or internal-use-only determination |
| Permission to use for research/benchmark purpose | PENDING | Project owner (legal input as needed) | Written permission/approval for intended use scope |
| Permission to redistribute or publish | PENDING | Legal reviewer / project owner | Written redistribution/publication decision (allow/deny/conditions) |
| Corpus freeze/change-control owner | PENDING | Project owner | Named owner + freeze/version/change-control record |

## Important boundary
- Technical hash identity verification is **not** legal clearance.
- "Synthetic/local/no external source" declaration is **not** by itself a license grant, permission record, or redistribution approval.
- Do not use/redistribute/publish beyond what an authorized human/legal reviewer approves.

## Recommended disposition (procedural, non-legal)
DEFER execution-related use until legal/owner decisions are recorded. Assistant does not provide legal clearance.
