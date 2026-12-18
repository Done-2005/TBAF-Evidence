# Phase 8 Performance, Efficiency & Memory Analysis

Executed on an idle workstation (`Windows-11-10.0.26300-SP0`, `Python 3.12.10`, `Intel64 Family 6 Model 186 Stepping 2` `12` logical cores, `15.71 GB` RAM, `bg_cpu_pct = 16.67% -> 12.11%`, GPU `0%` / `8 MiB`). Every arm ran `1` warm-up pass + `5` full-split timed repetitions (`PHASE8_BENCHMARK_RESULTS.csv`).

## 1. Recovery of Phase 7 Pure-Python Speed Regressions (Objective C)

- **RTF Decode (`decode_bytes` SHA-256 verified):** `0.3.0` (`4.26 / 4.18 / 3.87 MB/s` across GSM8K/Stdlib/MBPP) $\to$ **`0.4.0` (`8.87 / 12.73 / 7.54 MB/s`)** — **`2.08x / 3.05x / 1.95x`** faster while maintaining `100.0%` raw byte parity.
- **RTF Encode (`encode_text`):** `0.3.0` (`1.73 / 2.66 / 1.76 MB/s`) $\to$ **`0.4.0` (`2.60 / 5.23 / 2.84 MB/s`)** — **`+50% / +97% / +61%`** faster (surpassing even lossy `0.2.1` on GSM8K & MBPP!).
- **NRTF Decode (`decode_bytes` SHA-256 verified):** `0.2.0` (`6.24 / 5.61 / 4.22 MB/s`) $\to$ **`0.3.0` (`16.41 / 22.28 / 14.61 MB/s`)** — **`2.63x / 3.97x / 3.46x`** faster.
- **NRTF Encode (`encode`):** `0.2.0` (`8.17 / 9.62 / 7.37 MB/s`) $\to$ **`0.3.0` (`8.67 / 12.28 / 9.22 MB/s`)**.

*Remaining Physical Constraint:* Pure-Python execution still lags native Rust/Cython (`NRTF 0.3.0` `12.28 MB/s` vs Phase 6 `BPE_2K` Rust batch `10.01 MB/s` enc & `18.07 MB/s` dec on Stdlib — notably **NRTF 0.3.0 now beats BPE_2K Rust batch on both Stdlib encode (`12.28 > 10.01 MB/s`) AND decode (`22.28 > 18.07 MB/s`)**, while `RTF 0.4.0` pure Python remains slower than Rust BPE!).

## 2. Token Expansion (`tok/B`) vs. Actual Serialized Storage Footprint (Objective D)

Per Objective D, **token count reduction is reported separately from byte storage size**:

| Corpus (Raw UTF-8) | Variant | Encoded Tokens | Tok / Byte | Snapshot JSON (Bytes) | `uint32` Stream (Bytes) | `uint16` Stream (Bytes) |
|---|---|---:|---:|---:|---:|---:|
| Stdlib (`1,301,038 B`) | `RTF 0.3.0` exact | `1,466,002` | `1.1268` | `796,785` | `5,864,008` | `2,932,004` |
| Stdlib (`1,301,038 B`) | **`RTF 0.4.0` exact** | **`907,422`** | **`0.6975`** | **`618,806`** | **`3,629,688`** | **`1,814,844`** |
| Stdlib (`1,301,038 B`) | `NRTF 0.2.0*` exact | `664,512` | `0.5108` | `137,748` | `2,658,048` | `1,329,024` |
| Stdlib (`1,301,038 B`) | **`NRTF 0.3.0*` exact** | **`526,495`** | **`0.4047`** | **`86,314`** | **`2,105,980`** | **`1,052,990`** |

Notice that **raw binary token IDs (`uint16` = `1.05 MB` for `NRTF 0.3.0*` Stdlib, `1.81 MB` for `RTF 0.4.0` Stdlib) are compact for GPU context feeding (`19%–39%` shorter sequences vs Phase 7), yet `uint16` IDs alone without entropy coding remain larger or near `1.0x` raw UTF-8 text** (`0.81x` for `NRTF 0.3.0*` Stdlib at `uint16`, `1.39x` for `RTF 0.4.0` Stdlib at `uint16` because `[T, R, V]` emits structural tags). Meanwhile, omitting redundant `stoi`/`vocab` dicts shrank **tokenizer snapshot files on disk by `22%–60%` vs Phase 7 and up to `97.9%` vs Phase 6 (`4.16 MB -> 86 KB`)**.
