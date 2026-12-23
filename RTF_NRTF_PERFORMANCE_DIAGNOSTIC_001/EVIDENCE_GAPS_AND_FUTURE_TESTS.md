# Evidence Gaps and Future Tests

**Package:** `RTF_NRTF_PERFORMANCE_DIAGNOSTIC_001`  
**Status:** Documentation only. **No experiment below is executed or authorized here; Phase 9 remains unauthorized.**

---

## 1. Critical Evidence Gaps Blocking Causal Root-Cause Claims

| Gap ID | Missing Evidence | Diagnostic Question It Blocks | Current Status |
|---|---|---|---|
| **G-01** | **Per-category token counts & span-miss logs** (whitespace, keyword, identifier, string literal, operator, digits, fallback trigger) | Exact share of RTF/NRTF token expansion caused by separate whitespace vs role doubling vs missed cross-boundary merges vs rare words/digits/Unicode | `NOT-MEASURED` (no encoded stream files archived; `DR-009`) |
| **G-02** | **Zipf / rank-frequency distributions & top-k frequent/rare token tables** | Which specific repeated patterns remain fragmented; exact tail mass beyond `V=8,192` (`NRTF`) and `V=38,496` (`RTF`) | `NOT-MEASURED` (only scalar `vocab_utilization_pct`, `singleton_pct`, and P7 `renyi_efficiency_2_5`) |
| **G-03** | **Joint matched-budget, matched-epoch, same-harness LM runs across all 4 families on all 3 corpora** (`GSM8K`, `CPython`, `MBPP`) | Whether `NRTF 0.3.0*` CPython BPB (`1.8010`) survives at equal parameters (`3.75M` & `5.32M`), equal epochs, and on prose (`GSM8K`) / small code (`MBPP`) | `NOT-MEASURED` (`MBPP` BPB absent for all arms; `P8` GSM8K absent; `P8` `BYTE`/`BPE` absent) |
| **G-04** | **Complete raw-stream BPB scoring** (scoring token 0 of every chunk via BOS/sliding window) + **matched P7 RTF `split_subwords=True` fit** | Eliminates `0.396%–0.607%` excluded first-token numerator gap and removes the P7 `split_subwords=False` fit mismatch | `NOT-MEASURED` |
| **G-05** | **Factorized ablation of RTF `R:` tag cost & `max_vocab`** | Separates true net BPB cost of `R:` tags (accounting for entropy reduction on `V:`), `ctx=256` byte-horizon shortening, and `V=38,496` vocab overfitting | `NOT-MEASURED` |
| **G-06** | **Factorized ablation of NRTF `P7 → P8` components** (`_CORE_WS_SEED` indents vs operators vs `_SUBCHUNK_RE` vs `+21%` epochs) | Separates algorithmic Python-span gains from extra training exposure (`1.142 → 1.381` ep) and checks byte-vs-span top-1 accuracy shift (`43.12% → 41.13%`) | `NOT-MEASURED` |
| **G-07** | **Per-document reconstruction & hash-pair logs, per-token NLLs, raw repetition timing arrays** | Turns `AGGREGATE-CONFIRMED` reconstruction (`1,755` docs), LM scoring, and throughput variance into directly replayable `VERIFIED` evidence | `NOT-VERIFIABLE` (`DR-009`..`DR-011`) |
| **G-08** | **Unified-harness throughput benchmark** (decimal `MB/s`, enforced idle CPU, raw repeats, pure-Python & compiled paths) on Linux + Windows | Enables valid head-to-head comparison of `RTF`, `NRTF*`, `BYTE_260`, and `BPE_2K` (including native Rust/Cython parity) | `NOT-MEASURED` (`DR-001`, `DR-005`) |
| **G-09** | **General natural-language corpus & downstream task utility** (beyond math/code next-token BPB) | Tests external validity beyond `GSM8K`/`CPython`/`MBPP` and tests whether RTF's explicit `[T, R, V]` roles help structured tasks (parsing, tool calling, code editing) | `NOT-MEASURED` |
| **G-10** | **NRTF external canonical identity / rights clearance (`G14 PARTIAL`)** | Required before any canonical NRTF release or production claim | `UNRESOLVED` (governance/legal, non-experimental) |

---

## 2. Prioritized Future Tests (If Separately Authorized)

### Tier 1 — Zero-Training / Low-Cost Diagnostic Instrumentation (no architecture change)
1. **Token-stream anatomy & miss profiler:** Re-run read-only encoding on `GSM8K`, `CPython`, `MBPP` in a new isolated directory (archiving per-document SHA-256 pairs, encoded streams, category shares, rank-frequency histograms, fallback trigger classes, and top-50 fragmented spans). Closes **G-01**, **G-02**, and **G-07** (reconstruction).
2. **Vocabulary/policy sweep (CPU-only):** Sweep `RTF 0.4.1` (`max_vocab ∈ {2k, 4k, 8k, 16k, None}`, `split_subwords ∈ {"fallback", "always"}`) and `NRTF 0.3.1*` (`max_vocab_size ∈ {2k, 4k, 8k, 16k}`, `min_freq ∈ {1, 2}`, cross-corpus CPython→MBPP transfer) to map the exact `tok/B` vs `fallback%` vs `fit_peak_mb` Pareto frontier.
3. **Unified idle-CPU benchmark (Windows + Linux):** Benchmark `RTF 0.4.1`, `NRTF 0.3.1*`, `BYTE_260`, `BPE_2K` (single-loop & Rust batch) in one script using **decimal `MB/s`**, enforced idle-CPU threshold (`<5%`), `repeat=10`, raw per-repeat arrays archived, and per-attribute `tracemalloc` diffs. Closes **G-08** and `RC-06`.

### Tier 2 — Core Causal LM Experiments (separately authorized GPU campaign)
4. **Pre-registered matched-budget LM tournament:** Joint harness running `BYTE_260`, `BPE_2K`, `BPE_8K`, `RTF 0.4.1` (tuned `max_vocab`), and (if governance permits) `NRTF 0.3.1*` on **`GSM8K`, `CPython`, `MBPP`, plus one general-NL corpus**:
   - Matched **total parameters** (`~3.75M` and `~5.32M` / `~7.1M`, matching **both** total and backbone core).
   - Matched **raw-byte corpus exposure** (`epochs`) and **matched effective byte context** (e.g., `ctx` scaled so all arms see ~768 bytes, alongside fixed `ctx=256` tokens).
   - Complete raw-stream BPB (BOS/sliding-window, zero dropped tokens), `n >= 5` seeds, confidence intervals, paired tests / equivalence margins, and saved per-token NLLs. Closes **G-03**, **G-04**, **G-07** (logits).
5. **Ablations inside existing architectures:**
   - **RTF:** compare `max_vocab ∈ {4k, 8k, 16k, uncapped}` and `split_subwords="always"` vs `"fallback"` on CPython at equal epochs (tests `RC-05`).
   - **NRTF\*:** ablate `_CORE_WS_SEED` indents, multi-char operators, and `_SUBCHUNK_RE` separately at constant epochs (`1.38 ep`) and log byte-vs-span top-1 accuracy (tests `RC-08`, `RC-09`, `RC-11`).
6. **Only if Tier 2 proves `R:` doubling is the decisive bottleneck:** separately evaluate whether *model-side* factored prediction (without altering the RTF tokenizer) or an explicit fused-token architectural variant recovers the gap—do **not** change RTF's `[T, R, V]` architecture before measuring this baseline.

### Tier 3 — External Validity & Governance
7. **Downstream structured-task check:** Compare `RTF` vs `BPE` on tasks aligned with RTF's design premise (tool-call parsing, syntax-role tagging, multi-language code/math routing) rather than BPB alone (closes **G-09**).
8. **Optional compiled lexer/LUT backend:** Cython/Rust port of unchanged `RTF 0.4.1` (`tokenize_atoms_v4` + `decode_bytes`) and `NRTF 0.3.1*` (`_SPAN_RE` + `_id_to_bytes`) to separate algorithmic cost from pure-Python interpreter cost.
9. **Governance resolution:** Complete external legal/ownership/specification review for `NRTF*` (`G14 PARTIAL`) or keep all public canonical claims restricted to `RTF` + `BYTE`/`BPE`.

---

## 3. Verification Note

- **Arithmetic discrepancy noted transparently (`RTF 0.4.0` s20261221):** Summing `count × nll_nats_per_tok` across `STRUCTURAL_R`, `VALUE_KNOWN`, and `SPECIAL_EOS` in `phase8_lm_bounded_runs.json` yields `1,811,955.12` nats vs stored `overall_nll_nats = 1,810,043.00` nats (`diff = 1,912.11` nats = `0.106%`). `NRTF 0.3.0*` s20261221 sums match to `0.00` nats (`1,619,995.74`). Worth checking in `evaluate_flat_categorized` during any future Tier 1 audit; does not affect any qualitative conclusion or `BPB` (`overall_nll_bits / test_bytes`) reported in Phase 10.
- **No Phase 9 authorized.** All files created in this diagnostic reside exclusively in `RTF_NRTF_PERFORMANCE_DIAGNOSTIC_001/`.
