# Phase 10 Risk and Blocker Register

## Status
Planning register. No blockers resolved by this document.

## A. Carried-forward blockers (must remain visible)

| ID | Source | Status | Blocks | Notes |
|---|---|---|---|---|
| IR-C4-001 | C4 V4 review | **CLOSED** (independent review accepted V4) | Manifest integrity (closed) | Do not reopen unless new evidence contradicts V4. |
| BDC-006 | Cycle 2/4 | **BLOCKING** | Campaign/training claims | Benchmark/campaign comparability defect remains unresolved. |
| IR-C2-011 | Cycle 2/4 | **NOT_VERIFIED** | Campaign/training | Semantic equivalence historical vs regenerated interchange not verified. |
| IR-C2-013 | Cycle 2/4 | **BLOCKING** | Campaign | Unresolved blocking campaign condition. |
| IR-C2-014 | Cycle 2/4 | **BLOCKING** | Campaign | Unresolved blocking campaign condition. |
| IR-C2-015 | Cycle 2/4 | **PARTIALLY_REMEDIATED** | Campaign | Partial only; not closed. |
| IR-C3-004 | Cycle 3/4 | **PARTIALLY_REMEDIATED** | Campaign | Partial only. |
| IR-C3-005 | Cycle 3/4 | **PARTIALLY_REMEDIATED** | Campaign | Partial only. |
| IR-C3-008 | Cycle 3/4 | **BLOCKING** | Campaign | Blocking. |
| IR-C3-009 | Cycle 3/4 | **PROPOSED_REQUIRES_APPROVAL** | Campaign | Not approved. |
| CAM-ENDPOINT | Campaign config V1 | **UNRESOLVED_BLOCKING** | Training/campaign execution | Primary endpoint/estimand must be fixed before execution. |
| CAM-RTF-AUTH | Campaign config V1 | **PROPOSED_REQUIRES_APPROVAL** | RTF training/interchange use | RTF interchange authority not approved. |
| CAM-GOOSE-IDENT | Campaign config V1 | **REQUIRES_ADDITIONAL_EVIDENCE** | Campaign execution | Goose executable identity/version/SHA-256 missing. |
| CAM-HW | Campaign config V1 | **REQUIRES_ADDITIONAL_EVIDENCE** | Benchmark/training comparability | Hardware/runtime environment not locked. |
| CAM-DET | Campaign config V1 | **REQUIRES_ADDITIONAL_EVIDENCE** | Training reproducibility | Determinism settings not confirmed. |

## B. Phase 10-specific risks

| Risk ID | Workstream | Risk | Impact | Mitigation (planning) | Status |
|---|---|---|---|---|---|
| P10-R-001 | A | Wrong package imported (repo source/other install) | Invalid evidence | Clean venv + module-path/sys.path capture + hash check | OPEN |
| P10-R-002 | A/B | RTF/NRTF API/semantic contract mismatch misread as defect | False failure | Contract adapter; per-tokenizer criteria | OPEN |
| P10-R-003 | B | Unicode/malformed inputs cause hang/crash | Incomplete validation / instability | Timeouts, subprocess isolation, bounded fixtures | OPEN |
| P10-R-004 | C | Process-wide RSS used as tokenizer-isolated memory | Misleading claim | Label metric source; mark isolated memory NOT_AVAILABLE if absent | OPEN |
| P10-R-005 | C | Corpus provenance/license unclear | Unpublishable/invalid benchmark | Fixed manifest with source/license/SHA-256; no ad-hoc downloads | OPEN |
| P10-R-006 | C | Cold/warm variance dominates | Inconclusive comparison | Interleaving, repetitions, CV threshold, sensitivity analysis | OPEN |
| P10-R-007 | C | Synthetic scaling mistaken for NL performance | Invalid claim | Separate corpus classes; no extrapolation claim | OPEN |
| P10-R-008 | D | Training differences misattributed to tokenizer | False conclusion | Causal attribution matrix; invalidate confounded runs | OPEN |
| P10-R-009 | D/E | Premature campaign/release action | Governance breach | Explicit authorization boundaries; no execution in planning | OPEN |
| P10-R-010 | All | Protected artifact mutation | Evidence integrity breach | Read-only handling; hash recheck before/after authorized runs | OPEN |

## C. Release/training claim gates

- No performance winner claim while P10-R-004/006/007 unresolved for the relevant metric.
- No training validation execution while CAM-* blockers and D prerequisites unresolved.
- No GitHub publish while E checklist incomplete and no publish authorization.
- No Goose five-seed campaign while any campaign-blocking defect remains unresolved.
