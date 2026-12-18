# Scientific Claim Reassessment (Phase 8 Comparative & Technical Audit)

This assessment updates and verifies every core claim from the Phase 8 comparative audit keeping verified observations strictly separated from confounds and unsupported conclusions.

---

## Reassessed Claims Table

| Claim Area | Reassessed Verdict | Supporting Technical Evidence & Explicit Boundaries |
|---|---|---|
| **1. `RTF 0.4.0` improvements over `RTF 0.3.0` (raw decode, encode, `tok/B`, snapshot)** | **SUPPORTED** *(Bounded to tested Python 3.12 CPU suite)* | Stdlib raw-byte decode `+204.55%` (`4.18 -> 12.73 MB/s`), encode `+96.62%` (`2.66 -> 5.23 MB/s`), `tok/B` `-38.10%` (`1.1268 -> 0.6975`), fallback `-85.00%` (`31.54% -> 4.73%`), snapshot JSON `-22.34%` (`796,785 -> 618,806 B`). Pure-Python overhead (`tokenize_atoms_v4` 70.2% of encode time) and `tok/B` inflation vs `BPE` remain. |
| **2. `NRTF 0.3.0*` improvements over `NRTF 0.2.0*` (raw decode, encode, `tok/B`, snapshot)** | **SUPPORTED** *(Strictly non-canonical prototype)* | Stdlib raw-byte decode `+297.15%` (`5.61 -> 22.28 MB/s`), encode `+27.65%` (`9.62 -> 12.28 MB/s`), `tok/B` `-20.77%` (`0.5108 -> 0.4047`), snapshot JSON `-37.34%` (`137,748 -> 86,314 B`). Prototype retains `NON_CANONICAL_INTERNAL_PROTOTYPE_*`. |
| **3. Bit-exact raw-byte reconstruction (`original_bytes == reconstructed_bytes`)** | **SUPPORTED** *(with bounded patch `0.4.1` / `0.3.1*` edge guards)* | `1,755/1,755` docs + `13/13` adversarial probes (`\x00`, NFD combining marks, CRLF/CR/FF/VT, collision markers, binary `\xff\xfe`) passed SHA-256 parity. New edge bugs found in `0.4.0` (`byte_fallback=False` under `strict=True`, `char` mode `strict=True`) and `0.3.0*` (`max_vocab_size 259..279` crash) are fixed in isolated patches `0.4.1` / `0.3.1*`. |
| **4. `0.00%` `<unk>` OOV on GSM8K, CPython Stdlib, MBPP** | **SUPPORTED WITH BOUNDED SCOPE** | Depends on deterministic byte-fallback slots (`R:UTF8_BYTE` / `<0x..>`); does **not** claim closed-vocabulary coverage on arbitrary unseen future inputs. |
| **5. Memory regressions on `RTF 0.4.0`** | **CONFIRMED** *(Honest trade-off retained)* | Stdlib `fit_peak_mb` rose `+110.22%` (`9.603 -> 20.187 MiB`) and `encode_peak_mb` `+13.99%` (`12.091 -> 13.782 MiB`) due to lookup caches & expanded default vocabulary (`38,496`). |
| **6. CPython Stdlib LM BPB changes (`0.4.0` vs `0.3.0`; `0.3.0*` vs `0.2.0*`)** | **DESCRIPTIVE ONLY / CONFOUNDED** | Lower BPB (`2.7592 -> 2.0193` RTF; `1.9898 -> 1.8010` NRTF*) mixes tokenization gains with unequal 600-step epochs (`0.567 -> 0.880` RTF; `1.142 -> 1.381` NRTF*) and unequal parameter budgets (`3.29M–13.08M`). **NRTF `value_known_acc` dropped `43.12% -> 41.13%`** despite lower BPB. Phase 8 GSM8K & MBPP LM runs remain `NOT MEASURED`. |
| **7. General BPE superiority / Native production throughput / Canonical NRTF acceptance** | **NOT SUPPORTED BY AVAILABLE EVIDENCE** | Capacity-matched Phase 8 BPE controls and GSM8K/MBPP Phase 8 LM runs were not conducted; pure-Python `RTF` remains slower than compiled native tokenizers; canonical NRTF/AWW identity, ownership, rights & external acceptance gates remain **UNRESOLVED**. |
