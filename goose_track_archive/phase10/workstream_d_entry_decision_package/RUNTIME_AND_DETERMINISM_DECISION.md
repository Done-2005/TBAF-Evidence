# Runtime and Determinism Decision (D-REQ-007)

**Date:** 2026-12-12
**Status:** PROPOSAL FOR OWNER APPROVAL — NOT APPROVED

## Evidence (existing)

- Runtime freeze record (captured, pending review): `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_runtime_corpus_evidence_closure/RUNTIME_FREEZE_RECORD.json`.
- Machine: MSI Thin 15 B13UDX, Win11 Home 10.0.26300, i5-13420H (8C/12T), 16,869,146,624 bytes RAM.
- GPU: NVIDIA RTX 3050 6GB Laptop GPU (driver 32.0.16.2114), Intel UHD (32.0.101.6078). Power plan Balanced.
- Python 3.12.10 (`C:\Users\Done m s\AppData\Local\Programs\Python\Python312\python.exe`), pip 25.0.1, pytest 9.2.0.
- Packages (21): includes torch 2.13.0+cu130, numpy 2.5.3, pyarrow 26.0.1. No lockfile/immutable image.

## Proposed D runtime policy

- **Target machine:** this MSI system only (single-machine). No cross-machine comparability claim.
- **OS/runtime:** Windows 11 10.0.26300, Python 3.12.10, venv with recorded pip freeze.
- **GPU mode:** CUDA if used must be recorded (`torch.version.cuda`, `nvidia-smi`) at run time; CPU-only acceptable if chosen.
- **Concurrency:** max 1 concurrent run (per D protocol).
- **Pre-run capture:** pip freeze, python version, torch/cuda versions, git/file hashes of run scripts/configs, tokenizer hashes, dataset manifest hashes, GPU/driver state.
- **Reproducibility gaps accepted (if owner approves):** no immutable container/VM image; no CUDA toolkit hash beyond driver/runtime query; no thermal/AC-state lock; BIOS/microcode not independently verified; package wheels not hash-frozen beyond installed versions.

## Proposed determinism policy

- Fix and record seeds: Python `random`, NumPy, torch CPU/CUDA, data shuffling.
- Set deterministic flags where supported (e.g., `torch.use_deterministic_algorithms` where feasible; cuDNN deterministic/benchmark settings recorded). Record any operation that cannot be made deterministic.
- Disable/avoid nondeterministic data loader workers where practical (or fix worker seeds).
- Single run at a time; no background-load claim.
- Log all determinism settings in run manifest; any deviation invalidates comparability claim for that run.

## Risks / limitations

- Laptop thermal throttling/power management may affect wall time and possibly GPU kernel timing; correctness impact possible for non-deterministic ops.
- Windows + CUDA can have residual nondeterminism; must be disclosed.
- Environment drift possible without immutable image.

## Owner decision required

- [ ] Approve this runtime target and determinism policy
- [ ] Approve with modifications (specify)
- [ ] Require stronger freeze (specify what is feasible)
