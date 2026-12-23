## Section 43 transcript - state use & generalization (blind interpretive)

results_sha256 5646562d76dbf83b923047da93dcb989f645606337914200fb82791f182bad7d date 2026-10-11 outcome H band +0.05 seeds [1001, 2002] shuffle_seed_43 4343

## Gates (frozen 43.7)
- G38: PASS
- G39: PASS
- G40: PASS

## Verdicts (frozen 43.8; judged under Outcome H)
- H38: per-seed classes ['sens+', 'sens+'] -> verdict CONFIRMED
- H39: per-seed classes ['tie', 'spec+'] -> verdict MIXED
- H40: per-seed classes ['gen+', 'tie'] -> verdict MIXED
- H41: per-seed classes ['eq+', 'eq+'] -> verdict CONFIRMED
- H42: per-seed classes ['tie', 'tie'] -> verdict MIXED

### H38-H42 components (numbers as recorded; rules applied verbatim)
- H38: {"s1001": {"I0": 0.8463, "I1": 0.524, "class": "sens+", "d": 0.3223}, "s2002": {"I0": 0.7752, "I1": 0.5344, "class": "sens+", "d": 0.2408}}
- H39: {"s1001": {"I0_flagged_em": 0.8, "I0_free_em": 0.88, "I1_flagged_em": 0.4522, "I1_free_em": 0.5611, "class": "tie", "drop_flagged": 0.3478, "drop_free": 0.3189, "flagged_n": 460, "free_n": 900, "i": 0.0289}, "s2002": {"I0_flagged_em": 0.7174, "I0_free_em": 0.8189, "I1_flagged_em": 0.3891, "I1_free_em": 0.6122, "class": "spec+", "drop_flagged": 0.3283, "drop_free": 0.2067, "flagged_n": 460, "free_n": 900, "i": 0.1216}}
- H40: {"s1001": {"F_unseen": 0.7625, "G_unseen": 0.6375, "H_unseen": 0.5375, "class": "gen+", "dFG": 0.125, "dFH": 0.225}, "s2002": {"F_unseen": 0.6375, "G_unseen": 0.55, "H_unseen": 0.6125, "class": "tie", "dFG": 0.0875, "dFH": 0.025}}
- H41: {"s1001": {"bpe": {"F": 0.2385, "F-G": -0.0151, "F-H": -0.0071, "G": 0.2536, "H": 0.2456}, "byte": {"F": 0.3218, "F-G": 0.0179, "F-H": 0.047, "G": 0.3039, "H": 0.2748}, "class": "eq+", "ds": [-0.0151, -0.0071, 0.0179, 0.047]}, "s2002": {"bpe": {"F": 0.2716, "F-G": 0.0304, "F-H": 0.0211, "G": 0.2412, "H": 0.2505}, "byte": {"F": 0.2693, "F-G": 0.0167, "F-H": 0.0141, "G": 0.2526, "H": 0.2552}, "class": "eq+", "ds": [0.0304, 0.0211, 0.0167, 0.0141]}}
- H42: {"s1001": {"class": "tie", "db_bpe": 0.0083, "dy_byte": 0.0132}, "s2002": {"class": "tie", "db_bpe": 0.0086, "dy_byte": 0.0078}}

### Interpretation (blind - derived only from the recorded numbers above)
- H38 (rtf eval-time sensitivity): classes ['sens+', 'sens+'] -> CONFIRMED. The F checkpoints' response to a negated flag at inference is material at both seeds; this measures response to the SHOWN hint (43.9.2), never the internal algorithm.
- H39 (specificity): classes ['tie', 'spec+'] -> MIXED. Subsets truth-defined 460/900 in BOTH conditions (43.9.3).
- H40 (unseen-family generalization): classes ['gen+', 'tie'] -> MIXED (read-only on frozen S41/S42 records; never judged there - 43.9.4).
- H41 (bpe/byte equivalence): classes ['eq+', 'eq+'] -> CONFIRMED (the +/-0.05 band IS the equivalence margin - 43.9.7).
- H42 (bpe/byte sensitivity): classes ['tie', 'tie'] -> MIXED.
- The five verdicts are reported jointly; no single one licenses a headline (43.8).

## Secondaries S1-S5 (recorded, NEVER judged)
- S1 (I2/I3/I4 macros): {"I2": {"bpe_s1001": 0.2412, "bpe_s2002": 0.2685, "byte_s1001": 0.3206, "byte_s2002": 0.2698, "rtf_s1001": 0.695, "rtf_s2002": 0.6463}, "I3": {"bpe_s1001": 0.237, "bpe_s2002": 0.2729, "byte_s1001": 0.3221, "byte_s2002": 0.2625, "rtf_s1001": 0.7175, "rtf_s2002": 0.6674}, "I4": {"bpe_s1001": 0.2258, "bpe_s2002": 0.2643, "byte_s1001": 0.3057, "byte_s2002": 0.267, "rtf_s1001": 0.645, "rtf_s2002": 0.6435}}
- S2 (flip rates I0->I1): {"bpe_s1001": 0.1816, "bpe_s2002": 0.1743, "byte_s1001": 0.0816, "byte_s2002": 0.1279, "rtf_s1001": 0.4199, "rtf_s2002": 0.3463}
- S2 (flip rates I0->I2): {"bpe_s1001": 0.0978, "bpe_s2002": 0.0816, "byte_s1001": 0.0449, "byte_s2002": 0.0669, "rtf_s1001": 0.2081, "rtf_s2002": 0.1846}
- S3 (truth-class EMs): 5 conditions x 6 cells, counts 215/421/245/479 verified
- S5 (bpb context within cell): recorded per cell

## D5 upgrade probe (S4; context-only, NEVER judged)
- 2026-10-11 user ruling: run all 12 D5 cells; the four H x {rtf,bpe} cells are flagged id_space_mismatch = uninterpretable (S42.9 disclosure-11 precedent: 'each arm's vocab ids do not map to other renders' vocab ids'); no ledger edit; S4 never judged
- affected (id_space_mismatch = uninterpretable): ['bpe_H_s1001', 'bpe_H_s2002', 'rtf_H_s1001', 'rtf_H_s2002'] -> flagged UNINTERPRETABLE
- valid cells: ['bpe_G_s1001', 'bpe_G_s2002', 'byte_G_s1001', 'byte_G_s2002', 'byte_H_s1001', 'byte_H_s2002', 'rtf_G_s1001', 'rtf_G_s2002']
- distinction: uninterpretable is NOT a valid negative result: an id-space-mismatched EM measures token-id scramble, never context use; within the valid cells a small S4 delta IS a valid (negative) context-sensitivity result
  - bpe_G_s1001: em_on_I0 0.2536 em_own 0.2536 delta +0.0000 [valid context-only delta]
  - bpe_G_s2002: em_on_I0 0.2427 em_own 0.2412 delta +0.0015 [valid context-only delta]
  - bpe_H_s1001: em_on_I0 0.2414 em_own 0.2456 delta -0.0042 [UNINTERPRETABLE (id_space_mismatch - not a valid negative result)]
  - bpe_H_s2002: em_on_I0 0.2695 em_own 0.2505 delta +0.0190 [UNINTERPRETABLE (id_space_mismatch - not a valid negative result)]
  - byte_G_s1001: em_on_I0 0.2966 em_own 0.3039 delta -0.0073 [valid context-only delta]
  - byte_G_s2002: em_on_I0 0.2573 em_own 0.2526 delta +0.0047 [valid context-only delta]
  - byte_H_s1001: em_on_I0 0.2734 em_own 0.2748 delta -0.0014 [valid context-only delta]
  - byte_H_s2002: em_on_I0 0.2604 em_own 0.2552 delta +0.0052 [valid context-only delta]
  - rtf_G_s1001: em_on_I0 0.7245 em_own 0.7227 delta +0.0018 [valid context-only delta]
  - rtf_G_s2002: em_on_I0 0.6612 em_own 0.6567 delta +0.0045 [valid context-only delta]
  - rtf_H_s1001: em_on_I0 0.6622 em_own 0.6719 delta -0.0097 [UNINTERPRETABLE (id_space_mismatch - not a valid negative result)]
  - rtf_H_s2002: em_on_I0 0.6544 em_own 0.6862 delta -0.0318 [UNINTERPRETABLE (id_space_mismatch - not a valid negative result)]

## Disclosures (43.9, verbatim scope)
- No training of any kind; frozen checkpoints only; Sections 1-42 sealed (138-sha re-verified at G38, results end, record).
- Eval-time interventions are inconsistency probes: EM loss measures hint-TRUST at inference, NOT the internal arithmetic algorithm (43.9.2); small sensitivity never implies the flag was useless in training (complementary to S42).
- I2 is a seed-locked random null (4343), never adversarial; match-rate recorded, never adjusted (43.9.5).
- Band +/-0.05 everywhere; macro-EM only cross-condition; bpb/AUC context-only within cell; cross-stream raw scores never compared (43.9.7).
- Framing inputs cited as inputs, never evidence; no general reasoning/understanding/memory/agency claims; no LLM-scale claim; no causal claim beyond these checkpoints, corpus, interventions and band; no composite score across H38-H42; S41 H32 and S42 H35-H37 not re-judged (43.9.9).
- G38 reads 'rows digests I0==S41 frozen' through the A1 substitute integrity check; D5 H x {rtf,bpe} cells flagged id_space_mismatch (user rulings 2026-10-11, recorded in md43/construction_s43.json; ledger unedited).
