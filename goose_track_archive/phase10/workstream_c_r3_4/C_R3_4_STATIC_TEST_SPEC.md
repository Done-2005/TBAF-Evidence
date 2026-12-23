# C-R3.4 Static Test Spec

## A6.2/A10.4 per-schedule CI (adversarial)
- both schedules pass CI+MME+same sign => candidate can be true (given other gates pass)
- schedule A passes, schedule B CI includes 1.0 => no winner
- schedule B passes, schedule A CI includes 1.0 => no winner
- both favorable point estimates but one CI includes 1.0 => no winner
- pooled CI would exclude 1.0 while one schedule CI includes 1.0 => no winner (pooled cannot compensate)
- opposite directions => no winner
- one schedule missing => hard failure
- one schedule malformed/incomplete observations => hard failure
- per-schedule CI exactly on boundary (lower==1.0) => fails (excludes 1.0 requires >1.0)

## AMB-001/002 / gates
- no p-value winner gate / no p_raw/holm in decision
- config rejects p_value_winner_gate true
- no hidden Holm reactivation
- CV uses block-level medians; boundary exact 10%; zero-mean fail-closed
- AMB-002 method recorded

## Malformed inputs / boundaries
- unknown config field rejected
- probe spacing inconsistent hard-fails
- missing timer ticks when required hard-fails
- missing/invalid drift fallback hard-fails
- unresolved prelaunch rejected for execution
- --execute refused; --input requires --dry-run-validate

## Packaging integrity
- manifest self-excluding, complete, no missing/extra/hash mismatch, no temp artifacts
- plan-lock raw SHA-256/size/scope explicit
