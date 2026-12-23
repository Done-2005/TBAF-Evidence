# Training Budget — Independent Verification (C-2)

**Task:** `D_REMEDIATION_INDEPENDENT_VERIFICATION_001`
**Scope:** C-2 — equal sequence passes, exposure ratio, real vs padding accounting, equal-step vs equal-token budgets
**Method:** independent simulation of the training schedule from the frozen source and frozen datasets (`scripts/independent_verify.py`, `verify_budget`).
**Verdict for C-2:** **CONFIRMED**, with an important clarification the remediation prose understates: the campaign's *primary* budget rule (matched **source** budget) **is satisfied**; only the *secondary* token budget is unequal.

---

## 1. Schedule derived from source (not from prose)

From `phase9/stage_d/logs/train_nrtf/train.goose`:

| Line | Content |
|---|---|
| 5124 | `fn main() {` |
| 5129 | `let steps:i64=300;` |
| 5130 | `let train_n:i64=tr_n();` |
| 5133 | `for step in 0..steps {` |
| 5134 | `let si = step % train_n;` |
| 5135 | `let sl = tr_len(si);` |
| 5136 | `if sl < 2 { continue; }` |
| 5141 | `let c,okf = tf_forward(tokens, sl-1, cfg, p);` |
| 5142 | `let loss,okb = tf_backward(tokens, targets, sl-1, cfg, p, c, g);` |

`tr_n()` returns `251` (`train.goose:1033`). The loop takes **one sequence per step**, index `step % 251`, with **no shuffle**. The forward pass is called with length `sl-1`; the last token is target only. `tf_forward` (`:789`) takes `t = seq_len` and allocates `[seq_len, dim]`; there is **no padding and no mask** path (`emb_forward` clamps `seq_len` only; there is no pad token handling). The same loop, same constants, and same `tr_n()=251` exist in `train_rtf/train.goose`.

Therefore per-token exposure is the sum over the 300 visited steps of `max(len(seq)-1, 0)`. There is **no padding**, so "raw token occurrences" and "supervised tokens" differ only by the final target token of each sequence (which is consumed as a target, not as a forward input).

## 2. Independent reproduction

Command:

```
py -3 NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/d_entry_remediation_verification/scripts/independent_verify.py
```

Output:

```
== BUDGET ==
ratio 3.174129353233831 seq_passes_equal True
exposure {'nrtf': 2412, 'rtf': 7656}
```

Machine output: `results/budget.json`. Dataset hashes used:

| Dataset | SHA-256 |
|---|---|
| `phase9/stage_d/datasets/nrtf_train.json` | `bddd9812799a9877555962d0b6472f71458e3f27d0f230c71e3b407e90c7663a` |
| `phase9/stage_d/datasets/rtf_train.json` | `aa6778cb7d63a3bfecf60ed5f8599a2482f452a9608f2ad17fc3119d960b49c9` |

### 2.1 Results table

| Quantity | NRTF | RTF |
|---|---|---|
| Training sequences `n` | 251 | 251 |
| Steps | 300 | 300 |
| Sequence passes | **1.1952191235059761** | **1.1952191235059761** |
| Sequences seen twice / once | 49 / 202 | 49 / 202 |
| Mean sequence length (tokens) | 9.0 | 26.44621513944223 |
| One-pass supervised tokens | 2008 | 6387 |
| **Supervised-token exposure (300 steps)** | **2412** | **7656** |
| Forward-input exposure (300 steps) | 2412 | 7656 |
| Raw token-occurrence exposure (300 steps) | 2712 | 7956 |
| Split raw tokens | 2259 | 6638 |

Ratio: `7656 / 2412 = 3.174129353233831` → **3.1741×**, exactly the remediation figure. Raw-occurrence ratio: `7956 / 2712 = 2.933628318584071`.

Sequence passes are mathematically identical because both datasets contain exactly 251 training sequences and the loop visits `step % 251` for 300 steps. Extra pass = `(300 - 251)/251 = 49/251 = 0.1952`.

### 2.2 Padding vs real-token accounting

There is no padding, so:
- forward input tokens = `sum(len(seq)-1)` = supervised tokens = 2412 / 7656;
- difference between raw occurrences and supervised tokens is exactly `n_seqs_visited_effectively` (the final token per visited sequence), giving 2712−2412 = 300 and 7956−7656 = 300.

So the 3.1741× gap is **not** a padding artifact. It is a genuine difference in tokens-per-sequence: RTF emits ~26.45 tokens/sequence versus NRTF ~9.0 on the *same* sequences.

## 3. Equal-step vs equal-token budgets

A fixed 300-step budget is a **fixed sequence budget**, not a fixed token budget. Illustrative equalized alternatives (computed, **NOT applied**):

| Target | Steps required | Resulting exposure |
|---|---|---|
| RTF reduced to NRTF exposure (2412) | **94** | 2426 (first step crossing) |
| NRTF raised to RTF exposure (7656) | **963** | 7663 (first step crossing) |

`results/budget.json` → `equal_token_alternative`.

These numbers are illustrative only. Applying either would change the preregistered 300-step design and would be an **amendment**, not a remediation. No dataset, config, seed set, or run was changed.

## 4. The crucial clarification: source budget *is* matched

`phase9/stage_d_completion/cycle3/campaign_design/CAMPAIGN_CONFIG_V1.json` `budgets` section states:

- `matched_source_budget.status = "REQUIRED_PRIMARY"`, definition "same source bytes/chars/documents/splits exposed per run; report source-byte and source-char totals", designation "PRIMARY for cross-tokenizer fairness under semantic differences".
- `matched_token_budget.status = "REQUIRED_SECONDARY_OR_PRIMARY_PER_POLICY"`, "SECONDARY - unless justified otherwise; token semantics differ".
- `notes`: "Do not treat token counts as equivalent information exposure across RTF/NRTF."

Under the actual loop, **both pipelines traverse the same 251 training sequences in the same deterministic order**, so at 300 steps they expose:
- the same documents, the same splits, the same sequence order;
- the same source characters (each pipeline's 251-sequence stream decodes to the same 251 source documents — verified by the 360/360 exact alignment in `ALIGNMENT_AND_BPC_VERIFICATION.md`);
- equal sequence passes (1.1952).

Therefore the campaign's **primary** fairness rule (matched source budget) **is satisfied**. Only the **secondary** token budget is unequal (3.1741×). This is an important correction to the framing in the remediation summary, which presents the 3.17× as if it were a primary fairness failure. It is a **comparability limitation for token-level metrics**, not a violation of the campaign's own primary budget rule — provided the analysis reports source totals and uses a source-normalized metric (BPC).

## 5. Consequences and defensible options

1. **Keep 300 steps (default).** Legitimate under the campaign's primary source-budget rule. Token-level losses remain not comparable; report them separately and use BPC for cross-tokenizer statements. No amendment needed.
2. **Token-equal schedule (amendment required).** E.g. 963 NRTF steps vs 300 RTF steps, or 94 RTF vs 300 NRTF. This changes the preregistered design, the meaning of "same run comparison window", and the compute budget. It must be an explicit owner amendment, not a silent change.
3. **Report both source and token totals.** Required by `matched_source_budget` regardless of option chosen.

Constraints preserved: N=5 and seeds `[42,43,44,45,46]` are **not** changed here. No run occurred.

## 6. Uncertainty

- The exposure figures are exact **given** the frozen datasets and the loop as written. They do not depend on floating point.
- The `if sl < 2 { continue; }` guard (line 5136) would skip a step and thus reduce exposure if any sequence had length < 2. All 251 training sequences have length ≥ 2 (mean 9.0 / 26.45, one-pass supervised 2008 / 6387 imply none is short), so the guard does not fire on this data. This was not explicitly instrumented, but the exposure arithmetic reproduces the remediation totals exactly, which is only consistent with the guard never firing.
- Actual wall-clock, memory, and hardware are out of scope and were not measured.

**Status:** C-2 `CONFIRMED`. Exposure ratio `CONFIRMED`; source-budget compliance `CONFIRMED`; token-equal alternative `OBSERVATION` (not applied).
