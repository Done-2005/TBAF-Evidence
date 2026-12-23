# NRTF Acceptance Gate Register (Updated)

Generated: 2026-12-17T10:42:36
Candidate: nrtf-aww-cleanroom-prototype 0.1.0 (`nrtf_aww_cleanroom`, NON-CANONICAL)

| Gate | Status | Evidence |
|---|---|---|
| G1 Canonical architecture/spec | FAIL/UNRESOLVED | No owner-accepted canonical NRTF spec; existing report: UNRESOLVED/NOT ACCEPTED. |
| G2 Stable identity/version | PARTIAL | Prototype identity/version/source hashed; not canonical. |
| G3 Reproducible install/packaging | PASS (local prototype) | pytest 60 passed in source; no full external clean install in-session. |
| G4 License/ownership clearance | FAIL/UNRESOLVED | Rights/distribution review pending; local research only. |
| G5 Tokenization correctness | PASS (local prototype) | 60 pytest + contract/fresh-process checks pass. |
| G6 OOV/reconstruction behavior | PARTIAL | Contract-level roundtrip measured; OOV measured on GSM8K/MBPP; not original-byte guarantee. |
| G7 External-corpus validation | PARTIAL (local) | GSM8K/MBPP/python_stdlib local manifests; CodeSearchNet load failed. |
| G8 Reproducible benchmark implementation | PARTIAL | Scripts/manifests created; independent reproduction not performed. |

**Comparative claims allowed:** NO. **N3 blocked:** YES (G1/G4 unresolved). **N2 non-canonical feasibility:** allowed as bounded feasibility only.
