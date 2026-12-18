# Performance & Resource Consumption Audit

**Authoritative Hardware & Conditions:**
- **Host CPU:** `13th Gen Intel(R) Core(TM) i5-13420H` (`8` physical / `12` logical cores)
- **RAM / OS / Python:** `15.71 GiB` RAM, Windows 11 (`10.0.26300`), Python `3.12.10`
- **GPU (LM bounded runs only):** NVIDIA GeForce RTX 3050 6GB Laptop GPU (`0%` utilization during idle CPU benchmarks)

---

## 1. Authoritative Multi-Corpus Benchmark Comparison (`PHASE8_BENCHMARK_RESULTS.csv`, `repeat=5, warmup=1`)

### Track A — RTF (`0.2.1 -> 0.3.0 -> 0.4.0`, plus `0.4.1` patch spot-check)
| Corpus | Version | `tok/B` | Vocab (`util%`) | Fallback % | `enc_mean` (MB/s) | `dec_mean` (MB/s) | Decode Mode | Disk Snapshot (B) | `u32` Stream (B) | `fit_peak_mb` (`MiB`) | `enc_peak_mb` (`MiB`) |
|---|---|---:|---:|---:|---:|---:|---|---:|---:|---:|---:|
| `cpython_stdlib` | `0.2.1` | `0.2598` | `62,759` (`12.1%`) | `0.00%` *(3.69% UNK)* | `5.94 ± 0.11` | `54.71 ± 2.27` | `legacy_string_or_sym_decode` *(lossy)* | `6,766,786` | `1,352,056` | `11.748` | `2.982` |
| `cpython_stdlib` | `0.3.0` | `1.1268` | `21,706` (`30.3%`) | `31.54%` | `2.66 ± 0.18` | `4.18 ± 0.37` | `raw_byte_decode` *(exact)* | `796,785` | `5,864,008` | `9.603` | `12.091` |
| `cpython_stdlib` | **`0.4.0`** | **`0.6975`** | `38,496` (`23.2%`) | **`4.73%`** | **`5.23 ± 0.42`** | **`12.73 ± 0.13`** | `raw_byte_decode` *(exact)* | **`618,806`** | **`3,629,688`** | `20.187` | `13.782` |
| `gsm8k_main` | `0.3.0 -> 0.4.0` | `0.9753 -> 0.9721` | `12,002 -> 12,050` | `4.03% -> 3.73%` | `1.73 -> 2.60` | `4.26 -> 8.87` | `raw_byte_decode` *(exact)* | `360,641 -> 144,766` | `2,846,056 -> 2,836,704` | `3.23 -> 5.22` | `5.91 -> 7.03` |
| `mbpp_sanitized` | `0.3.0 -> 0.4.0` | `1.2585 -> 1.2227` | `935 -> 1,171` | `15.94% -> 13.21%` | `1.76 -> 2.84` | `3.87 -> 7.54` | `raw_byte_decode` *(exact)* | `25,604 -> 14,525` | `603,856 -> 586,688` | `0.20 -> 0.47` | `1.29 -> 1.75` |

### Track B — NRTF* (`0.1.0* -> 0.2.0* -> 0.3.0*`, strictly `NON_CANONICAL_INTERNAL_PROTOTYPE_*`)
| Corpus | Version | `tok/B` | Vocab (`util%`) | Fallback % | `enc_mean` (MB/s) | `dec_mean` (MB/s) | Decode Mode | Disk Snapshot (B) | `u32` Stream (B) | `fit_peak_mb` (`MiB`) | `enc_peak_mb` (`MiB`) |
|---|---|---:|---:|---:|---:|---:|---|---:|---:|---:|---:|
| `cpython_stdlib` | `0.1.0*` | `0.1092` | `142,042` (`8.7%`) | `0.00%` *(16.64% UNK)* | `41.48 ± 0.90` | `41.57 ± 0.97` | `legacy_string_or_sym_decode` *(lossy)* | `4,164,261` | `568,400` | `47.036` | `1.202` |
| `cpython_stdlib` | `0.2.0*` | `0.5108` | `8,192` (`60.5%`) | `29.98%` | `9.62 ± 0.14` | `5.61 ± 0.08` | `raw_byte_decode` *(exact)* | `137,748` | `2,658,048` | `7.157` | `5.480` |
| `cpython_stdlib` | **`0.3.0*`** | **`0.4047`** | `8,192` (`62.8%`) | **`17.09%`** | **`12.28 ± 0.23`** | **`22.28 ± 0.24`** | `raw_byte_decode` *(exact)* | **`86,314`** | **`2,105,980`** | `8.594` | `5.298` |

---

## 2. Profiler Hotspot Analysis (`cProfile` on `47,770 B` Python Buffer, Python `3.12.10`)

- **`RTF 0.4.0` Encode (`0.325s` total, `38,422` tokens):**
  1. `tokenize_atoms_v4`: `0.228s` (**70.2%** total time — driven by per-token loop over `10,800` `re.Match.span()` [`0.040s`] + `re.Match.group(0)` [`0.024s`] + `_fast_classify` [`0.046s`]).
  2. `_resolve_pair_tuple`: `0.055s` (`16.9%` across `19,570/18,400` calls).
- **`RTF 0.4.0` Decode (`0.141s` total):** Single Python loop in `decode_bytes()` (`0.112s` loop overhead + `0.027s` `list.append` + `0.001s` `b"".join`).
- **`NRTF 0.3.0*` Encode (`0.091s` total, `19,201` tokens):** Python span loop (`0.033s`) + `dict.get` (`0.017s` across `20,000` calls) + `list.append` (`0.016s`) + `_SPAN_RE.findall` (`0.015s`).
- **`NRTF 0.3.0*` Decode (`0.054s` total):** Python loop in `decode_bytes()` (`0.038s`) + `list.append` (`0.015s`).

## 3. Documented Memory & Patch Verification
- **Memory Regression Confirmed (`RTF 0.4.0` vs `0.3.0`):** `fit_peak_mb` grew from `9.60 -> 20.19 MiB` (`+110.2%`) and `encode_peak_mb` from `12.09 -> 13.78 MiB` (`+14.0%`) on CPython Stdlib due to subword/literal caches and larger default vocabulary (`38,496` vs `21,706`).
- **Patch `0.4.1` / `0.3.1*` Before-and-After Spot Check (`47,770 B` Python corpus, `warmup=1, repeat=5`):**
  - `RTF 0.4.0 -> 0.4.1`: enc `4.85 ± 0.23 -> 4.92 ± 0.07 MB/s`; dec `12.50 ± 0.35 -> 11.85 ± 0.78 MB/s` (no algorithmic slowdown).
  - `NRTF 0.3.0* -> 0.3.1*`: enc `15.21 ± 0.25 -> 14.57 ± 0.69 MB/s`; dec `24.05 ± 0.73 -> 22.46 ± 2.11 MB/s` (within normal host jitter).
