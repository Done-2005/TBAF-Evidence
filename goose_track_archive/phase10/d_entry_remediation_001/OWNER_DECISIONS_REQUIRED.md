# Owner Decisions Required

**Task:** `D_ENTRY_REMEDIATION_AND_TRAINING_READINESS_001`
**Date:** 2026-12-12
**Register:** `ODR-D-001..010` preserved unchanged. `ODR-D-010 = NOT_GRANTED`. This document does not grant, approve, or renumber any decision.

Each item below cites the existing ODR ID, the new finding(s) that inform it, the concrete choice(s), and the recommended option. Recommendations are advisory; the owner decides.

---

## ODR-D-003 — Primary endpoint / estimand

**Informed by:** `RF-001`, `RF-002` (BPC constructible; ordering inverts).
**Choice:**
- **R1 — Adopt BPC (bits per source character)** as the cross-tokenizer endpoint, with the alignment audit (`tools/alignment_audit.py`) preregistered as a mandatory precondition. Keep per-token CE/accuracy as within-tokenizer descriptive only.
- **R3 — Descriptive feasibility only** (no cross-tokenizer endpoint); report BPC as a diagnostic, not a claim.

**Recommended:** R1 (if a comparison is intended) else R3 (if pilot is feasibility-only).
**Why now:** The reconciliation's blocker was "no common unit." A common unit now exists and is exactly reproducible. Without a decision, any run produces a number with no agreed meaning.

---

## ODR-D-004 — Reproduction contract (generator vs recorded program)

**Informed by:** `RF-007` (generator not preserved).
**Choice:**
- **P1 — Preserve the generator**, then regenerate programs from corpus+split and hash them.
- **P2 — Adopt recorded runnable program + seed patch as canonical**, hash them, and explicitly state regeneration is not claimed.

**Recommended:** P2 for a bounded pilot; P1 for the full campaign.
**Why now:** Reproduction currently depends on an unpreserved transformation. This must be stated, not assumed.

---

## ODR-D-005 — Token-budget comparability

**Informed by:** `RF-003` (fixed steps ≠ fixed tokens; 3.1741× exposure).
**Choice:**
- **B1 — Keep preregistered 300 steps**, document unequal exposure, use BPC for comparison (no design change).
- **B2 — Amend to a token-equal schedule** (e.g., step cap per pipeline tuned to matched supervised exposure), preregistered *before* the campaign.

**Recommended:** B1 for pilot; decide B1 vs B2 before campaign.
**Why now:** If B2 is wanted, it must be preregistered before running; a post-hoc change invalidates comparability.

---

## ODR-D-006 — Harness boundary, checkpointing, and stop criteria

**Informed by:** `RF-005` (non-resumable), `RF-011` (informal stdout boundary).
**Choice:**
- **H1 — Pilot-grade:** formalize stdout interface (pre/post input hashes, single parser, version), define failure recovery as deterministic restart-from-seed, set stop criteria + max wall-clock.
- **H2 — Campaign-grade:** additionally extend checkpoint emitter to include momentum `v[]`, step, and RNG state for true resume.

**Recommended:** H1 for pilot; H2 before campaign.
**Why now:** Stop criteria and a controlled I/O boundary are prerequisites for any authorized run; resume strategy determines failure handling.

---

## ODR-D-007 — RTF interchange authority (recorded vs regenerated)

**Informed by:** `RF-008` (hashes match; authority record absent).
**Choice:**
- **I1 — Approve the recorded artifacts** (`rtf_encoded.json` `2a6d30a7…`) as authoritative for this campaign.
- **I2 — Regenerate and supersede** with a new manifest and explicit equivalence/scope-out record.

**Recommended:** I1 for pilot. I2 only if historical equivalence matters.
**Why now:** `CAM-RTF-AUTH` is an open governance blocker; the files are exact but not authorized.

---

## ODR-D-008 — RTF ↔ historical semantic equivalence (`IR-C2-011`)

**Informed by:** `RF-008`.
**Choice:**
- **E1 — Declare equivalence out of scope** for this campaign (record the scope-out explicitly).
- **E2 — Perform a read-only semantic diff/equivalence audit** before campaign.

**Recommended:** E1 for pilot; E2 if any claim depends on historical continuity.
**Why now:** `IR-C2-011` is `NOT_VERIFIED` and blocks campaign authorization.

---

## ODR-D-009 — Engine identity approval

**Informed by:** `RF-006` (engine executable found; hash pinnable).
**Choice:** Approve the engine-identity object:
```
path:    .../goose-v2026.5-windows-x64/goose.exe
sha256:  7461BE2D7417BFAC6C6FE7ABB05A14BE5EDACA3322E4D8C2DC8B57424F13DC01
version: goose v2026.5 (runtime e5a0f153665a)
program: <original or seed-parameterized hash>
```
**Recommended:** Approve.
**Why now:** The amendment's "no executable found" is outdated; the identity can be pinned now. Approval is required before runs are attributable to a known engine.

---

## ODR-D-010 — Execution authorization (pilot vs campaign)

**Informed by:** all findings; readiness in `GOOSE_CAMPAIGN_READINESS.md`.
**Choice:**
- **A0 — No authorization** (status quo).
- **A1 — Authorize a bounded feasibility pilot only** (e.g., seed 42 × 2 tokenizers; explicit stop criteria; no effect claims).
- **A2 — Authorize the full N=5 campaign** (requires all campaign blockers closed).

**Recommended:** A1 only after ODR-D-003 + ODR-D-006 + ODR-D-009 + seed-patch review are recorded. **A2 is not recommended now** (nine blockers open, determinism unproven, exposure unresolved).
**Why now:** This is the single gate that converts readiness into execution. Nothing runs until it is granted.

---

## Summary — minimum pilot package (if owner chooses A1)

1. `ODR-D-003`: approve R1 or R3.
2. `ODR-D-004`: choose P2.
3. `ODR-D-006`: choose H1 (stop criteria + I/O control).
4. `ODR-D-009`: approve engine identity.
5. Review + accept `patched/*.seedparam.goose`; confirm seed-42 runtime equivalence.
6. `ODR-D-010`: grant **A1 only**.

## Decisions explicitly NOT recommended now

- `ODR-D-010 = A2` (full campaign): nine blockers open; determinism not proven; exposure not resolved.
- Any silent change to seeds, architecture, data, or frozen specs (would require a separate amendment).

No decision above is marked approved. All remain the owner's to grant.
