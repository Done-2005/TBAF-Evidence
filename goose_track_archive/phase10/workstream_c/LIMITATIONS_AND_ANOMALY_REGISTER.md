# Workstream C — Limitations and Anomaly Register

Run: `run_001`

## Limitations (carried forward and newly observed)

| ID | Limitation | Impact | Handling |
|---|---|---|---|
| C-L01 | Approved corpus is synthetic, 360 docs / 13,191 chars, max doc 58 chars, LATIN only | No natural-language performance claim possible | Label synthetic; natural-language scopes `NOT_AVAILABLE` |
| C-L02 | Natural-language NL-medium (10–100 MB) unavailable | Medium-scale NL throughput not measured | `NOT_AVAILABLE`; no external download/substitution |
| C-L03 | Independently sourced multilingual corpus unavailable | Multilingual throughput not measured on natural sources | Fixed authored synthetic multilingual sample only |
| C-L04 | Long/medium workloads derived by concatenation of synthetic docs | Not natural-language long documents | Labelled `derived_from_approved_corpus` |
| C-L05 | `psutil` not pre-installed; primary CPU sampling unavailable | No `cpu_percent` sampling / thread counts | Windows `GetProcessTimes` fallback; tokenizer-isolated CPU `NOT_AVAILABLE` |
| C-L06 | CPU/memory are process-wide | Cannot attribute to tokenizer-only work | Recorded `NOT_AVAILABLE` for isolated metrics |
| C-L07 | Windows process CPU timer resolution ~15.6 ms | Per-rep CPU coarse for short cells | Cell-level CPU aggregate; `CPU_MEASUREMENT_COARSE` flag when wall < 0.5 s |
| C-L08 | Cold = fresh process; OS page/file cache not cleared | Not a cold-disk measurement | Documented in plan and report |
| C-L09 | Decode/e2e/tokens-per-sec depend on token semantics and output work | Not cross-tokenizer comparable | Reported tokenizer-native only |
| C-L10 | NRTF OOV-drops non-Latin and code text on decode | NRTF decode output < input for those inputs | Tokenizer-native only; not a defect claim |
| C-L11 | Background load is a shared desktop (OpenCode harness, Discord, system) and agent-side tooling ran during part of the window | Adds noise; cannot support performance claims | Interleaved AB/BA design; CV flags; idle observation recorded; quiet re-run recommended |
| C-L12 | Preregistered per-rep totals on very small workloads are sub-millisecond | Relative CV is naturally high | CV>10% rule applied mechanically; no outlier removal |
| C-L13 | No numeric winner threshold preregistered | Cannot declare a speed winner | No winner; descriptive evidence only |

## Anomalies

| ID | Observation | Disposition |
|---|---|---|
| C-A01 | Pre-run Windows Disk Cleanup (`cleanmgr`) saturated ~1 core for >11 min | Waited for it to exit before the measured run; re-captured 60 s idle baseline; no scan active during run |
| C-A02 | Idle baseline mean 23.004% (min 16.234%, max 35.609%) | Remaining load is the agent harness + desktop apps; recorded; mitigated by interleaving |
| C-A03 | 108/108 cell-metrics exceeded CV 10% | Flagged `INCONCLUSIVE_FOR_PERFORMANCE_CLAIM`; no outliers removed; primary driver of verdict |
| C-A04 | RTF decode emits more characters than input (typed atom stream) | Expected contract difference; tokenizer-native only |
| C-A05 | RTF large-input warm-process encode was unstable (≈12–22 s/rep on 10 MB vs ≈5.7 s single-rep smoke) while CPU ~97% of one core and peak RSS ≤120 MB | Recorded observationally, not a defect claim; RTF large-input cells flagged INCONCLUSIVE; mechanism unestablished |
| C-A06 | Agent-side tooling (script authoring/compilation, evidence re-hashing, sampling) ran during part of the measured window | Recorded as a contamination limitation; CV rule already flags all cell-metrics; a quiet dedicated re-run is the recommended remedy |

## Interruptions

- Invalid/interrupted commands: **0**

