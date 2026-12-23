# Model and Seed Decision — ODR-D-004 and ODR-D-005

**Task:** `PHASE10_OWNER_DECISION_RESOLUTION_001`
**Date:** 2026-12-13
**Decision status:** `ODR-D-004` `PENDING`; `ODR-D-005` `PENDING` — **not approved, not recorded.**
**Execution authorization:** none. `ODR-D-010 = NOT_GRANTED`.
**Register of record:** `phase10/workstream_d_entry_decision_package/OWNER_DECISION_REGISTER.md`.
**Preserves unchanged:** `MODEL_AND_TRAINING_CONFIGURATION_PROPOSAL.md`, `N_AND_SEED_RECONCILIATION.md`, `OWNER_DECISIONS_REQUIRED.md`, the additively corrected verifier v2, and all checkpoints/configs.

---

## 1. Model identity and configuration — `ODR-D-004`

### 1.1 Current status

`ODR-D-004` (`D-REQ-006`) is `PENDING`. A partial Phase 9 config and executed checkpoints exist. The original package claim “no model identity or training config record exists” is **false**; the correct task is to **amend**, not invent.

### 1.2 Controlling evidence

| Item | Value |
|---|---|
| Model config | `phase9/stage_d_completion/configs/model_benchmark_config.json`, SHA-256 `93f1f710dba5774fca4e9f8aca932c6b7c8c84c6e90b801f25d86042b3d620ac` |
| Parameter count | **4,245** (independently reproduced by additive v2) |
| Architecture | d_model 16, n_heads 2, d_ff 32, seq 48, block 1, dtype f64; vocab 37 |
| Optimizer | SGD with momentum; lr 0.03, momentum 0.9, grad_clip 1.0 |
| Schedule | 300 steps, batch = 1 sequence/step deterministic cycling (`si = step % 251`) |
| Checkpoints | NRTF `3abbcadbe406716ba475fb950fdf8937e486bd8cbe86a19f0f91af20e6499513`; RTF `352c24e6…`; 4,245 params each |
| Verifier correction | v1 read non-existent config keys and silently used defaults `16/2/32/48/37`; v2 reads the real `training` schema plus checkpoint vocab and fails closed. v1 SHA `4ce38e00…`; v2 SHA `43ac049c…`; 20 tests pass. |
| Reproduction contract | Generator not preserved (`RF-007`); recorded runnable program + seed patch are the only exact reproductions. |

**Important nuance:** the numeric values coincided with the defaults, so v1’s output looked right while its read path was wrong. v2 closes that integrity gap without changing the architecture or the config.

### 1.3 Unresolved fields the amendment must fix

Initialization scheme (source-defined: LCG `st=(st*1103515245+12345)%2147483648`, `u=st/2147483648`, `v=(u*2−1)*0.1`, seeds `seed+1..seed+9`, LayerNorm gammas 1.0), LR schedule (constant), evaluation cadence (program-fixed: step lines at 1/50/100/150/200/300 with first-64 train eval and full val; init/final full train; final val/test), checkpoint cadence (final only), stop criteria (max wall-clock), hardware record, and engine invocation mode.

### 1.4 Superseded recommendation

The original package’s “no model/config exists / owner must provide from scratch” is superseded. The executed artifacts and partial config are the amendment base. The v1 verifier’s silent-default read is superseded by v2; the original is preserved unchanged.

### 1.5 Recommendation

**Amend the existing Phase 9 config** and record the identity above. For the pilot, adopt reproduction contract **P2**: the recorded runnable `train.goose` programs plus the seed-parameterized patches are canonical and hash-pinned; **no regeneration claim** is made. The original stdout parser/converter is not preserved; the harness contract is a disclosed reconstruction.

### 1.6 Alternatives and consequences

| Option | Consequence | Recommended |
|---|---|---|
| **P2 recorded programs canonical** | Executable, hash-reproducible, honest about no generator; harness is reconstructed | **Yes (pilot)** |
| **P1 regenerate from generator** | Generator not preserved; would require building/preserving it first; new engineering before the pilot | No |
| **Invent a new model/config** | Forbidden; breaks comparability and frozen architecture | No |

### 1.7 Exact owner approval required

Record in the register: the 4,245-parameter identity, config SHA-256 `93f1f710…`, the full amended training configuration (initialization, constant schedule, eval cadence, checkpoint cadence, stop criteria, hardware), and reproduction contract **P2**. Confirm that `ODR-D-009` separately covers the engine.

---

## 2. N, seeds, and training-budget policy — `ODR-D-005`

### 2.1 Current status

`ODR-D-005` (`D-REQ-010`) is `PENDING`. The register’s stale text recommends N=3 seeds `[42,1337,20261212]`. The preregistered design is **N=5 seeds `[42,43,44,45,46]`**, 10 run slots.

### 2.2 Controlling evidence

| Fact | Source |
|---|---|
| Seeds 42–46, 10 run slots | `SEED_REGISTRY_V1.json` (SHA-256 `98c3baa3…`) |
| `seed_set [42,43,44,45,46]`, 5 runs | `model_benchmark_config.json` |
| `seeds [42,43,44,45,46]`, `independent_runs_per_tokenizer: 5` | `CAMPAIGN_CONFIG_V1.json` |
| Budget policy | `matched_source_budget` = `REQUIRED_PRIMARY`; `matched_token_budget` = `SECONDARY` |
| Equal sequence passes | 300 steps × 1 seq/step over 251 train seqs ≈ 1.195 |
| Supervised-token exposure | NRTF 2,412; RTF 7,656; ratio **3.174129353233831×** |
| Pre-registered expectations | seeds 42–46 init loss/acc + static fingerprints + canaries (`results/seed_expectations.json`, SHA-256 `eaae8a42…`) |

### 2.3 Superseded recommendation

**N=3 `[42, 1337, 20261212]` is rejected** as the authoritative experiment count:

- it appears only in the package/register, not in any preregistration;
- `1337` and `20261212` have no seed-registry entry;
- `20261212` is the package date, not a preregistered seed;
- no power/variance analysis supports N=3;
- a reduction after an inconclusive Workstream C can be read as shrinking the design to fit the result.

N=3 must not be presented as the authoritative count. The historical text is preserved; the correction is additive.

### 2.4 Recommendation

Record **N=5 seeds `[42,43,44,45,46]`** as controlling. Adopt the **source-primary / token-secondary** budget policy and disclose the unequal token exposure rather than silently changing the schedule. A 300-step run is cheap (~4.2 s NRTF, ~15.7 s RTF), so compute is not the binding constraint.

If the owner wants a feasibility shakeout instead, **S2** is available only as a **formal pilot amendment** using the preregistered prefix `[42,43,44]`, explicitly labelled “feasibility pilot; no tokenizer-effect claim; no historical comparability.” Do not describe S2 as “smallest defensible” for effect estimation.

### 2.5 Alternatives and consequences

| Option | What it means | Consequence | Recommended |
|---|---|---|---|
| **S1 — N=5 `[42–46]`** | Preserve preregistration | 10 slots; descriptive per-seed reporting; supports the approved endpoint | **Yes** |
| **S2 — N=3 prefix `[42–44]`** | Formal pilot amendment | Shakeout only; no effect claim; must be recorded as a deviation | No (pilot-only fallback) |
| **S3 — defer** | Leave `D-REQ-010` open | A1 stays blocked | No |
| Register N=3 `[42,1337,20261212]` | Ad hoc seeds | Protocol deviation; not defensible | **Reject** |

### 2.6 Exact owner approval required

Record in the register: **N=5**, seeds **`[42,43,44,45,46]`**, the budget policy (source-primary; token-secondary), and the unequal-exposure disclosure. Any reduction to N=3 requires a separate formal amendment using `[42,43,44]`.

---

## 3. Cross-reference

- Endpoint coupling: the N/seed choice interacts with `ODR-D-003` (R1 BPC descriptive at N=5).
- Engine/config coupling: `ODR-D-004` and `ODR-D-009` must both be recorded; a config without a pinned engine is incomplete.
- Runtime coupling: seed equivalence is a separate empirical gate (see `SEED_RUNTIME_VERIFICATION_AUTHORIZATION_PROPOSAL.md`), not satisfied by this decision.

This document approves nothing and authorizes nothing.
