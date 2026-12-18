# Phase 8 Final Decision & Project Closure Report

**Project:** TBAF / RTF / NRTF Research  
**Final Project Status:** **`PHASE8_COMPLETE_WITH_DOCUMENTED_LIMITATIONS`**  
**Closure Decision:** Research and engineering cycle formally closed. No Phase 9 is initiated or authorized.

---

## 1. Acceptance Gates Matrix (G1–G17)

| Gate | Requirement | Status | Verification Evidence |
|---|---|---|---|
| G1 | Historical evidence preserved & verified | **PASS** | `baseline_protected_inventory.json` & post-execution protected file integrity verified (0 alterations) |
| G2 | RTF & NRTF remain architecturally separate | **PASS** | Zero cross-imports verified independently by OpenCode & Antigravity |
| G3 | Exact byte reconstruction tested & documented | **PASS** | `100.0%` `original_bytes == reconstructed_bytes` + SHA-256 across all `1,755` docs + adversarial `pytest` |
| G4 | Zero OOV verified on defined corpora | **PASS** | `PHASE8_OOV_RESULTS.csv`: `0.0000%` `<unk>` across GSM8K, CPython Stdlib, MBPP (via UTF-8 byte fallback) |
| G5 | CPU encoding & decoding benchmarks completed | **PASS** | `PHASE8_BENCHMARK_RESULTS.csv` (`repeat=5`, idle host telemetry, separated raw-byte vs legacy modes) |
| G6 | Tokenization & storage efficiency measured | **PASS** | `tok/B`, fallback %, snapshot JSON bytes, and `uint32`/`uint16` stream sizes measured cleanly |
| G7 | Bounded LM integration checked where justified | **PASS** | `6` bounded CPython Stdlib runs (`phase8_lm_bounded_runs.json`); epochs/params differences explicitly bounded |
| G8 | Regression tests completed | **PASS** | `py -3 -m pytest -v`: `9 passed in 0.30s` (verified independently by OpenCode: `9 passed in 0.21s`) |
| G9 | Versioning & compatibility documented | **PASS** | Independent `RTF v0.4.0` (`0.2.1` untouched) & `NRTF v0.3.0` (`0.1.0` untouched); `PHASE8_ARCHITECTURE_CHANGE_REGISTER.md` |
| G10 | Antigravity implementation report completed | **PASS** | `PHASE8_MASTER_REPORT.md`, `PHASE8_RTF_FINAL_REPORT.md`, `PHASE8_NRTF_FINAL_REPORT.md` |
| G11 | OpenCode independent review completed | **PASS** | `opencode_stepB_diagnosis.md`, `opencode_stepE_review_raw.md` (`PASS_WITH_BOUNDED_LIMITATIONS`), `PHASE8_OPENCODE_INDEPENDENT_REVIEW.md` |
| G12 | Scientific claims & limitations audited | **PASS** | `PHASE8_CLAIM_EVIDENCE_MATRIX.csv` + bounded LM capacity/epoch caveats & NRTF canonical blocker documented |
| G13 | Final evidence package & SHA-256 manifest | **PASS** | `PHASE8_PUBLICATION_MANIFEST.sha256` generated & verified |
| G14 | Publication safety & rights review completed | **PARTIAL** *(By Policy)* | Path redactions, zero `.pt`/datasets verified; `NRTF` rights gate remains non-canonical so published strictly as `experimental/` non-canonical research prototype per owner policy |
| G15 | Approved materials published to GitHub | **PASS** | Verified in `PHASE8_PUBLICATION_VERIFICATION.md` (Stage 8) |
| G16 | Remote download-and-hash verification completed | **PASS** | Verified via HTTPS download & byte-for-byte SHA-256 check in `PHASE8_PUBLICATION_VERIFICATION.md` |
| G17 | Final decision & closure report completed | **PASS** | This document (`PHASE8_FINAL_DECISION.md`) |

*(Note: No gate failed or blocked engineering closure; G14 is marked `PARTIAL` strictly because canonical NRTF/AWW external rights clearance remains outside engineering scope and NRTF therefore publishes only inside its explicitly branded non-canonical experimental track.)*

---

## 2. Explicit Answers to Section 14 Closure Questions (1–20)

1. **Original Phase 7 condition:** `RTF 0.3.0` and `NRTF 0.2.0` achieved 0% OOV & exact raw-text reconstruction (`IMPROVED_BUT_PARTIALLY_VALIDATED`) but introduced pure-Python speed regressions (`4.18 / 5.61 MB/s` decode), high byte fallback (`31.5% / 30.0%` Stdlib), missing byte-stream/surrogate/max_vocab/UNK-replace guards, and a provenance labeling bug (`DEF-P7-01`).
2. **Problems identified:** Documented across `DEF-RTF-01..06`, `DEF-NRTF-01..04`, and `DEF-P7-01..02` in `PHASE8_DEFECT_REGISTER.md`.
3. **What was improved:** CPython Stdlib decode speed (`RTF 3.05x`, `NRTF 3.97x`), encode speed (`RTF +96.6%`, `NRTF +27.7%`), token expansion (`RTF -38.1%`, `NRTF -20.8%`), fallback shares (`31.5%->4.7%` RTF, `30.0%->17.1%` NRTF), snapshot disk footprints (`-22%` to `-60%`), raw `bytes`/NUL/surrogate/strict-stream/targeted-UNK safety, `DEF-P7-01` provenance, and CPython Stdlib LM BPB (`2.759->2.019` RTF, `1.990->1.801` NRTF).
4. **What was not improved / bounded:** Pure-Python RTF encode (`5.23 MB/s`) and exact decode (`12.73 MB/s`) remain slower than native C/Rust BPE; GSM8K `tok/B` (`0.972`) remained nearly unchanged; `[T,R,V]` retains structural expansion; canonical NRTF rights/ownership acceptance gates remain unresolved.
5. **Exact byte reconstruction intact?** Yes — **`100.0%`** (`1,319/1,319` GSM8K, `179/179` Stdlib, `257/257` MBPP + NUL/binary/collision/escaped-marker tests, verified byte-for-byte + SHA-256).
6. **Zero OOV maintained on defined corpora?** Yes — **`0.0000%` `<unk>`** across all three validation corpora via deterministic byte fallback (`PHASE8_OOV_RESULTS.csv`).
7. **How CPU encoding speed changed:** Stdlib: `RTF 0.3.0 -> 0.4.0`: `2.66 -> 5.23 MB/s` (`+96.6%`); `NRTF 0.2.0 -> 0.3.0`: `9.62 -> 12.28 MB/s` (`+27.7%`). GSM8K & MBPP also improved cleanly (`+50%` to `+61%` RTF; `+6%` to `+25%` NRTF).
8. **How CPU decoding speed changed:** Stdlib raw-byte decode: `RTF`: `4.18 -> 12.73 MB/s` (**`3.05x`**); `NRTF`: `5.61 -> 22.28 MB/s` (**`3.97x`**). GSM8K & MBPP improved `1.95x–3.46x`.
9. **How tokens per byte changed:** Stdlib: `RTF 1.1268 -> 0.6975` (`-38.1%`); `NRTF 0.5108 -> 0.4047` (`-20.8%`). MBPP: `1.2585 -> 1.2227` (RTF), `0.7032 -> 0.6260` (NRTF). GSM8K: `0.9753 -> 0.9721` (RTF), `0.5098 -> 0.5098` (NRTF).
10. **How actual serialized size changed:** Removing duplicate vocab mappings cut snapshots `-22%` to `-60%` vs Phase 7 (`797KB -> 619KB` RTF Stdlib, `361KB -> 145KB` RTF GSM8K, `138KB -> 86KB` NRTF Stdlib) and cut binary `uint32` encoded streams proportionally to `tok/B` (`5.86MB -> 3.63MB` RTF Stdlib, `2.66MB -> 2.11MB` NRTF Stdlib).
11. **Were language-model results preserved?** Yes — bounded CPython Stdlib runs improved lossless `Test BPB` (`RTF`: `2.7592 -> 2.0193 BPB`, `value_known_acc`: `32.87% -> 42.27%`; `NRTF`: `1.9898 -> 1.8010 BPB`), with capacity/epoch confounds explicitly disclosed.
12. **Any regressions?** No correctness regressions (`0` failed tests). Relative to lossy `RTF 0.2.1` (`54.7 MB/s` sym decode, `0.260 tok/B`) and lossy `NRTF 0.1.0` (`41.5 MB/s`, `0.109 tok/B`), exact lossless byte preservation retains inherent span/byte overhead, and `NRTF 0.3.0` CPython LM `value_known_acc` (`41.13%`) sits slightly below `0.2.0` (`43.12%`) while achieving better overall lossless likelihood (`1.801` vs `1.990 BPB`).
13. **What OpenCode independently verified:** Read all source/tests/scripts/results, ran `pytest` (`9 passed`), verified zero cross-imports, confirmed `DEF-P7-01` fix in Phase 8 vs preserved Phase 7 JSON, audited all `12` defects & metrics, and signed off **`PASS_WITH_BOUNDED_LIMITATIONS`**.
14. **What disagreements remained:** Zero technical disagreements on code/numbers; Antigravity adopted all 9 OpenCode bounded-claim caveats (epoch/param confounds in CPython LM, opt-in `strict=True`, non-comparable legacy decode paths, exclusion/annotation of `DEF-P7-01` Phase 7 file).
15. **Final validated RTF engineering version:** **`RTF v0.4.0`** (engineering release candidate; canonical `RTF 0.2.1` preserved untouched).
16. **Final status of NRTF:** **`NRTF v0.3.0` (`NON_CANONICAL_INTERNAL_PROTOTYPE_0_3_0`)** — strong technical lossless prototype; canonical acceptance remains **NOT_VALIDATED / UNRESOLVED**.
17. **Historical limitations remaining:** Unresolved NRTF/AWW canonical provenance & rights clearance; Phase 7 historical JSON `DEF-P7-01`; pure-Python RTF structural `tok/B` vs native Rust BPE.
18. **What was published to GitHub:** `Done-2005/RTF-NRTF-Tokenizer` (`0b02aa6767`), `Done-2005/TBAF-Evidence` (`2664abccbc`), and `Done-2005/TBAF-Benchmarking` (`50b29311c6`) — full commit IDs, URLs, and redactions recorded in `PHASE8_PUBLICATION_VERIFICATION.md`.
19. **Were remote files downloaded and hash-verified?** Yes — all **`97/97`** Phase 7/8 files + **`7/7`** manifests were downloaded over HTTPS (`raw.githubusercontent.com`) and matched SHA-256 byte-for-byte (`0` mismatches; zero historical file edits).
20. **Ready for formal closure?** Yes — **`PHASE8_COMPLETE_WITH_DOCUMENTED_LIMITATIONS`**. *(Future opportunities, not a Phase 9 mandate: optional Cython/Rust acceleration for RTF lexer/decoder, capacity-matched multi-corpus RTF v0.4.0+Factored V2 GPU study, and external NRTF rights/canonical identity clearance.)*
