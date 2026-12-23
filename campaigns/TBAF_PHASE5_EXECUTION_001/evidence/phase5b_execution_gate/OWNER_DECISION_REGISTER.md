# OWNER DECISION REGISTER — Phase 5B

Generated: 2026-12-17
Status: **PENDING OWNER SIGN-OFF (BLOCKING)**
Authority: Owner-recorded decisions only. This register does NOT invent or assume decisions.

## Sign-off
- Owner name/handle: ____________________
- Date/time: ____________________
- Signature/approval statement: ____________________
- Scope approved (planning only / full Phase 5B execution / partial): ____________________

## Decision table

| ID | Decision | Options (from planning) | Owner-recorded decision | Numeric/value details | Date | Notes / impact |
|---|---|---|---|---|---|---|
| D1 | Primary programming dataset | BigCode The Stack v2/dedup Python subset (verify-first recommendation) OR alternative | **UNRESOLVED** | exact snapshot/version: ___ | ___ | Must verify license/redistribution/provenance before download. |
| D2 | Programming dataset license allowlist / redistribution | permissive allowlist (e.g., MIT/Apache-2.0/BSD/ISC/CC0/Unlicense) — owner confirms | **UNRESOLVED** | allowlist: ___; redistribution policy: ___ | ___ | Blocks Stage 1. |
| D3 | Programming subset size / filtering / contamination controls | >=50MB UTF-8 train (preferred >=200MB), deterministic hash splits, dedup, contamination exclusion | **UNRESOLVED** | train/val/test sizes: ___; dedup: ___; contamination rules: ___ | ___ | Blocks Stage 1. |
| D4 | MBPP role | diagnostic-only (recommended) vs excluded | **UNRESOLVED** | ___ | ___ | Affects matrix/claims. |
| D5 | GSM8K role | keep GSM8K main as math dataset / add/replace; split protocol | **UNRESOLVED** | ___ | ___ | Affects dataset stage. |
| D6 | Initialization scheme | GPT-2-style proposal: Normal(0,0.02), residual 0.02/sqrt(2*n_layers), explicit tied-init rule | **UNRESOLVED** | std: ___; residual scaling: ___; untied head policy: ___ | ___ | Blocks Stage 2. |
| D7 | Determinism policy | fail-loud (recommended) vs allowlisted fallback with disclosure | **UNRESOLVED** | ___ | ___ | Blocks Stage 2. |
| D8 | RTF BPB policy | keep NOT COMPARABLE unless mapping proof passes (recommended) OR authorize mapping-feasibility spike | **UNRESOLVED** | ___ | ___ | Blocks metric/claim design. |
| D9 | Training mode | fixed-budget / early-stopping-on-val (recommended for programming) / fixed+invalidity threshold | **UNRESOLVED** | mode: ___ | ___ | Blocks Stage 4/7. |
| D10 | Training hyper-budgets | max steps, eval interval, patience, overfit threshold, batch/context, LR schedule details | **UNRESOLVED** | max_steps: ___; eval_every: ___; patience: ___; threshold: ___; batch/context: ___ | ___ | No values may be invented. |
| D11 | Sample size / statistics | n=20/cell (recommended) or staged 10->20 or other justified n | **UNRESOLVED** | n: ___; staged rule: ___ | ___ | Blocks matrix size. |
| D12 | Primary endpoint(s) / MDE / multiplicity | pre-registered primary endpoint(s), MDE delta, Holm correction policy | **UNRESOLVED** | primary: ___; MDE: ___; multiplicity: ___ | ___ | Blocks prereg/analysis validity. |
| D13 | Factored RTF ablation scope | A0-A2 only vs include A3-A4-A5-A6 | **UNRESOLVED** | arms: ___ | ___ | Blocks run matrix. |
| D14 | Compute/storage budget | max GPU-hours and disk; checkpoint retention (all vs best+last) | **UNRESOLVED** | GPU-hours: ___; disk: ___; retention: ___ | ___ | Blocks campaign sizing. |
| D15 | Publication acceptance criteria / boundary | no publication until P0 validity blockers resolved and prereg criteria met (recommended) | **UNRESOLVED** | criteria: ___ | ___ | Blocks Stage 12. |
| D16 | RTF BPB mapping spike authorization (if any) | separate feasibility spike before benchmark? | **UNRESOLVED** | ___ | ___ | Must not alter frozen RTF contract silently. |
| D17 | NRTF candidate artifact in scope | original AWW 0.1.0 / clean-room prototype 0.1.0 (
rtf_aww_cleanroom) / dev 0.3.2.dev0 / other | **UNRESOLVED** | exact version/hash/source: ___ | ___ | No assumption AWW==NRTF. Original AWW has unresolved identity/provenance; clean-room prototype is non-canonical/internal. |
| D18 | NRTF license/ownership/distribution clearance | written clearance / license-compatible record / not cleared | **UNRESOLVED** | ___ | ___ | Blocks any NRTF publication/distribution; may block execution depending on scope. |
| D19 | NRTF scope to execute (gated) | N0+N1 only (feasibility/characterization) / include N2 prototype LM feasibility / defer N3 until G1-G8 pass (recommended) | **UNRESOLVED** | ___ | ___ | N3 comparative performance claims blocked until NRTF validation gate G1-G8 passes. |
| D20 | NRTF validation-gate acceptance (G1-G8) | which gates must pass before which arm | **UNRESOLVED** | ___ | ___ | G1-G8 required before comparative performance claims. |
| D21 | NRTF BPB/reconstruction claim policy | NRTF BPB NOT COMPARABLE unless proven lossless byte-likelihood mapping; reconstruction per contract only | **UNRESOLVED** | ___ | ___ | Separate proof required; no transfer from RTF policy. |
| D22 | NRTF compute/storage budget | max GPU-hours/disk for N0-N2 | **UNRESOLVED** | ___ | ___ | Additive to Phase 5B budget. |

## Amendment log (append-only)
None.
