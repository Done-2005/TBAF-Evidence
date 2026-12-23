# Workstream E — GitHub Release Readiness Checklist (Preparation Only)

## Status
**PREPARATION ONLY. NO PUBLISH/PUSH/RELEASE.**

## Scope
Checklist for future release preparation of both tokenizers (RTF and NRTF) after evidence gates pass. RTF and NRTF are tracked independently.

## 1. Artifact identity and integrity
- [ ] Exact release candidate artifact(s) identified (wheel/sdist) per tokenizer.
- [ ] SHA-256 recorded for every release artifact.
- [ ] Package name/version/API contract confirmed from package metadata.
- [ ] Build provenance recorded (source commit/tag if later authorized; build command; environment).
- [ ] No artifact rebuilt after verification without version/hash update.
- [ ] AWW original artifact excluded from release packages.

## 2. Verification evidence
- [ ] Workstream A provenance report complete (clean env install/import/module path).
- [ ] Workstream B functional results complete and independently recorded.
- [ ] Workstream C benchmark protocol/results complete (or explicitly marked not-run/not-claimed).
- [ ] Known failures/limitations documented with evidence.
- [ ] No unresolved BLOCKING defect for claimed capability.

## 3. Documentation
- [ ] README/install instructions per package (clean venv, Python version, platform).
- [ ] API documentation (encode/decode/tokenize contract, inputs/outputs, errors).
- [ ] Compatibility matrix (OS/Python versions tested).
- [ ] Determinism/encoding caveats documented.
- [ ] RTF/NRTF semantic differences documented (no false equivalence).
- [ ] Changelog/version notes.

## 4. Reproducibility
- [ ] Reproduction commands for A/B/C included.
- [ ] Corpus manifests/hashes published or referenced (if redistributable).
- [ ] Environment capture included.
- [ ] Result manifests/checksums included.

## 5. Security/legal/provenance
- [ ] License/rights confirmed for each package and corpus.
- [ ] AWW original IP/right boundary documented; clean-room status evidence referenced.
- [ ] No secrets/credentials/private data in artifacts.
- [ ] Dependency/license scan recorded (when authorized).

## 6. Release packaging controls (future, authorized only)
- [ ] Tag/version naming approved.
- [ ] Release notes drafted from evidence.
- [ ] Checksums file generated (`SHA256SUMS` style).
- [ ] Signature/provenance attestation plan recorded.
- [ ] Publish target confirmed (GitHub release/TestPyPI/PyPI) — **not executed now**.

## 7. Explicit non-claims
Release materials must not claim:
- training superiority without D evidence;
- benchmark winner without C sufficient evidence;
- cross-tokenizer semantic equivalence without proof;
- Goose campaign readiness.

## Exit condition for E planning
- Checklist complete and referenced by Phase 10 plan.
- No GitHub push/publish performed.
