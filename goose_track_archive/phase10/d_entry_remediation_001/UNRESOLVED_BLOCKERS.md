# Unresolved Blockers

**Task:** `D_ENTRY_REMEDIATION_AND_TRAINING_READINESS_001`
**Date:** 2026-12-12
**Authorization:** NONE. This list records what remains open; it closes nothing.

Statuses below are **preserved unchanged** from the controlling registers:
`phase9/stage_d_completion/cycle4/reports/CYCLE4_DEFECT_REGISTER_UPDATE.json` and
`phase10/planning/RISK_AND_BLOCKER_REGISTER.md`. This remediation adds evidence; it does not amend statuses.

---

## A. Campaign blockers (all open; all set `blocks_campaign_authorization=true`)

| ID | Status (preserved) | Summary | Remaining acceptance criterion | Interaction with this task |
|---|---|---|---|---|
| IR-C2-011 | NOT_VERIFIED | Regenerated RTF interchange semantic equivalence to historical unprovenanced interchange not audited | Read-only semantic diff/equivalence audit if equivalence claim needed | Artifacts now hash-verified (`RF-008`); equivalence still not performed. `ODR-D-008`. |
| IR-C2-013 | BLOCKING | Full 5-seed Goose campaign not executed; smoke-only | Authorized full campaign with evidence | Not executed (correctly). `ODR-D-010`. |
| IR-C2-014 | BLOCKING | Hardened Suite 2 performance claims lack approved CPU/RSS tooling/reps | Hardened Suite 2 with approved tooling if definitive perf claims required | Out of D scope; untouched. |
| IR-C2-015 | PARTIALLY_REMEDIATED | Amended design not fully accepted | Independent review acceptance of amended design + blocking-field resolution | This task feeds the review; no acceptance claimed. |
| IR-C3-004 | PARTIALLY_REMEDIATED | Blocking config fields unresolved | Resolve/approve Goose exe identity/hash, init, eval cadence, endpoint, hardware, parallelism, determinism, RTF authority, lr/checkpoint | Engine identity now pinnable (`RF-006`); seed/ckpt gaps documented. `ODR-D-003/006/009`. |
| IR-C3-005 | PARTIALLY_REMEDIATED | Statistical plan fields unresolved | Approve endpoint/estimand, CI method, paired rule, multiplicity, threshold, rerun/invalid thresholds | Endpoint evidence added (BPC); decisions pending `ODR-D-001/002/003`. |
| IR-C3-008 | BLOCKING | Full 5-seed campaign not executed; readiness gate not authorized | Authorized readiness gate + explicit human authorization | Not executed. `ODR-D-010`. |
| IR-C3-009 | PROPOSED_REQUIRES_APPROVAL | C2 revalidated RTF authority proposed | Human approval of C2 revalidated RTF authority; semantic equivalence NOT_VERIFIED unless audited | Files verified; approval absent. `ODR-D-007/008`. |
| BDC-006 | BLOCKING | Full 5-seed independent Goose campaign not executed | Full campaign executed/authorized | Not executed. `ODR-D-010`. |

**None of the nine is closed by this task.** The remediation reduces ambiguity around them (engine identity, seed interface, alignment, exposure) but does not satisfy their acceptance criteria, which are authorization and execution acts.

---

## B. Pilot-blocking gaps (subset that prevents even a bounded pilot)

These are not necessarily register defects; they are missing prerequisites for any authorized run.

| Gap | Evidence | Owner action |
|---|---|---|
| No execution authorization | `ODR-D-010 = NOT_GRANTED` | Grant A1 (bounded) or A2 (full) |
| Endpoint decision | `RF-001/002`; `ODR-D-003` | Approve R1 or R3 |
| Seed patch not accepted | `C-5`; `RF-004` | Review + confirm seed-42 runtime equivalence |
| Engine identity not approved | `RF-006`; `ODR-D-009` | Approve identity object |
| Stop criteria / max wall-clock | config gap; `ODR-D-006` | Define H1 |
| Harness I/O boundary informal | `RF-011`; `ODR-D-006` | Formalize H1 |
| Determinism unproven | requires run | Prove under authorization |

---

## C. Technical limitations (not blockers per se; comparability constraints)

| Limitation | Consequence | Mitigation |
|---|---|---|
| Unequal supervised-token exposure (3.1741×) | Fixed steps ≠ fixed tokens | Use BPC; document exposure; `ODR-D-005` |
| Checkpoints not resumable | No mid-run recovery | Restart-from-seed (pilot); extend emitter (campaign) |
| Generator not preserved | Corpus→program not independently reproducible | P1/P2 (`ODR-D-004`) |
| Goose has no general file I/O | stdout-mediated boundary | Formalize + hash inputs (`ODR-D-006`) |
| C compiler absent | No `goose build` timing | Do not make build-time claims |
| Threads unsupported under `goose run` | No parallel speedup measurement | Out of scope |

---

## D. What is explicitly NOT a blocker anymore (resolved enough to proceed once authorized)

| Former concern | Resolution |
|---|---|
| "RTF cannot be source-aligned" | Resolved: exact 360/360 (`RF-001`) |
| "No common comparison unit exists" | Resolved: BPC constructible (`RF-001`); adoption pending approval |
| "No Goose executable found" | Resolved: engine identified + hashed (`RF-006`); approval pending |
| "Multi-seed impossible in Goose" | Resolved: argv+parse_int patch typechecks (`RF-010`); acceptance pending |
| "Model identity unknown" | Resolved: 4,245 params verified (`RF-009`) |

---

## Summary

- **Campaign blockers:** 9 of 9 still open. Statuses preserved.
- **Pilot gaps:** 7 prerequisites missing, all small and definable.
- **Technically resolved:** 5 former concerns now have evidence.
- **Verdict:** `REMEDIATION_PARTIAL` — meaningful progress, no authorization, no training.
