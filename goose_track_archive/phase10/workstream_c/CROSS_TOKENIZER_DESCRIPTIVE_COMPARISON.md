# Workstream C — Cross-Tokenizer Descriptive Comparison

> No winner is declared. No numeric winner threshold was preregistered, and the two
> tokenizers emit different token semantics and output work. Tables are descriptive.

Directly comparable encode-side metrics only; identical inputs, same machine, same process discipline.

| workload | RTF enc chars/s (med) | NRTF enc chars/s (med) | RTF enc ms (med) | NRTF enc ms (med) | RTF CV% | NRTF CV% |
|---|---|---|---|---|---|---|
| `adversarial_boundary` | 8,406,676 | 142,580,804 | 40.394 | 2.457 | 24.1 | 91.4 |
| `code_mixed_1mb` | 5,608,995 | 56,358,438 | 178.421 | 17.744 | 18.5 | 21.0 |
| `derived_medium_10mb` | 659,273 | 8,379,520 | 16,109.712 | 1,249.318 | 25.7 | 28.2 |
| `len_long` | 1,064,637 | 20,639,618 | 7.559 | 0.390 | 50.3 | 95.4 |
| `len_medium` | 714,545 | 14,991,528 | 1.453 | 0.070 | 63.8 | 62.4 |
| `len_short` | 511,462 | 12,621,061 | 8.028 | 0.325 | 62.2 | 95.2 |
| `longform_100x10k` | 1,269,371 | 27,875,094 | 811.570 | 36.870 | 62.8 | 40.4 |
| `multilingual_11docs` | 220,631 | 8,507,687 | 1.384 | 0.036 | 43.2 | 13.9 |
| `nl_all_360` | 891,504 | 22,241,103 | 14.810 | 0.593 | 71.1 | 40.3 |
| `nl_train_251` | 1,187,905 | 18,827,022 | 7.558 | 0.478 | 82.0 | 56.9 |
| `scaling_1024` | 1,751,459 | 18,946,215 | 0.585 | 0.054 | 65.5 | 77.9 |
| `scaling_1048576` | 568,170 | 20,118,847 | 1,845.579 | 52.142 | 15.6 | 45.8 |
| `scaling_16384` | 1,663,545 | 33,227,450 | 9.922 | 0.493 | 34.0 | 74.2 |
| `scaling_256` | 597,380 | 9,575,747 | 0.429 | 0.027 | 45.3 | 40.6 |
| `scaling_262144` | 2,070,633 | 38,863,845 | 126.765 | 6.745 | 37.9 | 27.2 |
| `scaling_4096` | 930,529 | 25,334,735 | 4.405 | 0.162 | 60.0 | 95.0 |
| `scaling_64` | 595,728 | 4,429,119 | 0.108 | 0.014 | 78.2 | 37.0 |
| `scaling_65536` | 1,492,401 | 30,857,201 | 43.917 | 2.126 | 33.1 | 50.5 |

## Bootstrap 95% CIs (encode chars/s, median)

| workload | RTF 95% CI | NRTF 95% CI |
|---|---|---|
| `adversarial_boundary` | 7.21M – 8.71M | 104.39M – 219.57M |
| `code_mixed_1mb` | 4.59M – 6.13M | 49.37M – 72.24M |
| `derived_medium_10mb` | 490.39k – 805.52k | 6.09M – 10.18M |
| `len_long` | 707.85k – 1.18M | 16.30M – 24.09M |
| `len_medium` | 481.02k – 862.32k | 11.25M – 17.90M |
| `len_short` | 381.39k – 685.68k | 10.85M – 14.25M |
| `longform_100x10k` | 550.44k – 1.77M | 21.24M – 37.11M |
| `multilingual_11docs` | 190.55k – 324.37k | 8.00M – 9.09M |
| `nl_all_360` | 634.47k – 1.20M | 17.52M – 24.71M |
| `nl_train_251` | 1.05M – 1.25M | 13.23M – 21.45M |
| `scaling_1024` | 1.40M – 1.83M | 16.83M – 20.96M |
| `scaling_1048576` | 543.41k – 730.76k | 14.25M – 26.45M |
| `scaling_16384` | 1.38M – 1.94M | 23.02M – 40.97M |
| `scaling_256` | 454.51k – 710.58k | 8.29M – 11.20M |
| `scaling_262144` | 1.50M – 2.38M | 27.80M – 41.58M |
| `scaling_4096` | 691.41k – 1.53M | 14.83M – 32.51M |
| `scaling_64` | 365.25k – 667.48k | 3.92M – 4.85M |
| `scaling_65536` | 1.24M – 1.57M | 23.74M – 36.00M |

## Tokenizer-native only (NOT a cross-tokenizer speed ranking)

Decode and end-to-end figures operate on each tokenizer's own id stream. Output work differs
(e.g. RTF emits a typed canonical atom stream; NRTF emits whole-word ids and drops OOV).

See `aggregates/COMPARABILITY.json` for token/char output-work evidence.

