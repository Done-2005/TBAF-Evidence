# NRTF Validation Gate and Experiment Plan (Phase 5B Amendment Support)

Generated: 2026-12-17  
Status: **PLANNING ONLY — OWNER CONFIRMATION REQUIRED. NO EXECUTION.**

## 1. Scope correction acknowledgement

RTF and NRTF are both in scope. This plan adds NRTF as a separate, gated track. RTF evidence remains RTF-only; NRTF evidence remains NRTF-only.

## 2. Evidence baseline (verified, existing)

- `RTF_NRTF_SCIENTIFIC_RESEARCH/09_FINAL_REPORTS/NRTF_RESEARCH_EVIDENCE_REPORT.md`: “Final canonical/accepted NRTF architecture identity: UNRESOLVED / NOT ACCEPTED.” Original AWW 0.1.0 has identity/install/provenance issues; historical 25.12% OOV claim unvalidated. Clean-room prototype exists but is not canonical/accepted/distribution-authorized.
- `RTF_NRTF_SCIENTIFIC_RESEARCH/02_NRTF/Specifications/README.md` (clean-room prototype): internal research/evaluation prototype; rights/distribution review pending; not original AWW 0.1.0 repair; not canonical NRTF/AWW; not authorized for public distribution. Contract: whitespace-delimited atomic words (`split()` over NFC-normalized text), specials `<pad>=0,<unk>=1,<eos>=2`, deterministic JSON snapshot, strict decode.
- `RTF_NRTF_SCIENTIFIC_RESEARCH/02_NRTF/Specifications/NRTF_AWW_PROVENANCE_AND_VERSION_AUDIT.md`: 0.3.2.dev0 wheel is candidate/dev, not owner-declared authoritative freeze.
- Phase 5 audit: comparative claims invalid for Phase 5 RTF/BPE campaign; no NRTF runs.

## 3. Validation gate (must pass before comparative performance claims)

| ID | Gate | Pass criteria | Fail/unknown handling |
|---|---|---|---|
| G1 | Canonical architecture/spec | Owner-accepted versioned spec with contract (normalization, boundaries, unknown policy, decode/reconstruction, serialization) | No canonical claim; feasibility only |
| G2 | Stable tokenizer identity/version | Immutable package name/version/source hash; import identity; artifact SHA-256 | No comparative arm |
| G3 | Reproducible install/packaging | Clean-env build/install/import/test succeeds; commands/hashes recorded | No comparative arm |
| G4 | License/ownership clearance | Written clearance or license-compatible record for selected artifact | No publication/distribution; stop |
| G5 | Tokenization correctness | Deterministic encode/decode tests, special tokens, invalid-ID behavior, NFC behavior, fresh-process save/load | Block N2/N3 |
| G6 | OOV/reconstruction behavior | OOV policy declared; OOV measured on approved corpora; round-trip behavior measured per contract; no false source-text guarantee | Block comparative claims |
| G7 | External-corpus validation | Approved external corpora manifests; deterministic metrics; reproducible script | Block canonical/comparative claims |
| G8 | Reproducible benchmark implementation | Versioned scripts/configs/matrix; dry-run; hashes; reproducible outputs | Block N2/N3 |

## 4. Candidate artifacts (owner must select; no assumption)

| Candidate | Evidence status | Can be used now? |
|---|---|---|
| Original `nrtf-aww-experiment` 0.1.0 | Identity/install/provenance unresolved; historical OOV unvalidated | **No** (not for canonical/comparative claims) |
| `nrtf-aww-cleanroom-prototype` 0.1.0 (`nrtf_aww_cleanroom`) | Internal prototype; partial tests/contract; rights/distribution pending; not canonical | **Feasibility-only (N0/N1), owner-confirmed** |
| `nrtf-aww-tokenizer` 0.3.2.dev0 (dev wheel) | Candidate/dev; not owner-declared canonical freeze | **No** unless separately verified and owner-cleared |

## 5. Valid NRTF experiments (gated)

### N0 — Validation Gate Package (feasibility, no performance claim)
- Confirm candidate identity/version/hash.
- Run clean-env install/build/import/tests (record commands/outputs).
- Verify contract tests: NFC, whitespace split, specials, unk/error policy, strict decode, JSON save/load integrity, fresh-process.
- Produce pass/fail matrix for G1-G8.

### N1 — NRTF Feasibility Characterization (separately labeled)
- Datasets: only owner-approved/verified corpora (same Phase 5B approved splits for comparability of corpus; plus small diagnostic corpus for OOV edge cases).
- Metrics: vocab size, OOV count/rate, tokens/doc, tokens/byte or tokens/UTF-8 char (declared), avg/max seq length, encode/decode docs-per-sec, peak memory, save/load determinism, round-trip per contract.
- No LM training required. No superiority claim.

### N2 — NRTF Prototype LM Feasibility (optional; owner-confirmed; non-canonical)
- Preconditions: G2,G3,G5,G6,G8 minimum pass for selected candidate; G4 cleared for local research use.
- Arms: N2 only (single prototype arm), same A0–A2 dataset splits and logging/init controls.
- Label: “NON-CANONICAL NRTF PROTOTYPE FEASIBILITY — NOT COMPARATIVE PRODUCT CLAIM”.
- Metrics: train/val/test loss, tokenizer-stream BPT (labeled), OOV, round-trip per contract, runtime/memory. BPB NOT COMPARABLE unless byte-likelihood mapping proven.
- Statistics: n=5 feasibility only unless owner approves larger.

### N3 — Comparative LM Arm (BLOCKED)
- Only after G1-G8 pass + owner sign-off + frozen amended prereg.

## 6. Metric definitions (NRTF-specific)

- **OOV:** count/rate of inputs mapped to `<unk>` (or error events) under declared policy; denominator declared (tokens/docs/chars).
- **Round-trip (contractual):** for clean-room prototype, decode(encode(text)) returns token-joined normalized/contract text as defined; must not be reported as original-byte reconstruction unless contract proves it. Report `normalization_changed` and whitespace-collapse effects.
- **BPT:** tokenizer-stream bits/token-position; non-byte-comparable cross-tokenizer.
- **BPB:** NOT COMPARABLE unless proven lossless byte-likelihood mapping exists for the NRTF contract.
- **Efficiency:** docs/sec, bytes/sec, peak RSS/torch memory as applicable.

## 7. Risks / non-claims

- NRTF canonical identity unresolved.
- AWW != NRTF by assumption.
- Original 25.12% OOV is HISTORICAL_UNVALIDATED.
- No RTF acceptance transfer.
- No distribution/publication of rights-uncleared NRTF artifacts.

## 8. Owner confirmation needed

Select candidate, approve N0/N1/N2 scope, clear rights, set budget, and confirm amended preregistration before any run.