# GOOSE_STAGE_B_XOR_TRAINING_REPORT
- Generated: 2026-12-03T20:29:57.684275+05:30
- Model: MLP 2->4->1, tanh hidden, sigmoid output, BCE, SGD lr=0.5, 5000 steps, seed 42/43 via Goose LCG.
- Execution: Goose in-process runtime; Python used only as independent reference.

## Goose run 1
init_loss=0.6936196260055882
step=1 loss=0.6936196260055882
step=10 loss=0.6930582694349241
step=100 loss=0.683635679446184
step=500 loss=0.01729295179551284
step=1000 loss=0.005875746264370398
step=2000 loss=0.0023363736121712756
step=5000 loss=0.0006948186754676354
final_preds=
  in=0.0,0.0 target=0.0 pred=0.00015361094253203515
  in=0.0,1.0 target=1.0 pred=0.999158439270712
  in=1.0,0.0 target=1.0 pred=0.9993007092833195
  in=1.0,1.0 target=0.0 pred=0.0010828866338704513
correct=4/4
param_checksum=-21.204765358828457

## Reproducibility (same seed, second run)
- stdout identical: True
- losses identical: True
- preds identical: True
- checksum identical: True
- run2 correct: 4

## Python independent reference (same init/algorithm)
- init_loss: 0.6936196260055884
- final_preds: [0.00015361094253203486, 0.999158439270712, 0.9993007092833195, 0.0010828866338704521]
- correct: 4
- param_checksum: -21.204765358828457
- loss history: [{'step': 1, 'loss': 0.6936196260055884}, {'step': 10, 'loss': 0.6930582694349241}, {'step': 100, 'loss': 0.683635679446184}, {'step': 500, 'loss': 0.017292951795512927}, {'step': 1000, 'loss': 0.005875746264370398}, {'step': 2000, 'loss': 0.0023363736121712756}, {'step': 5000, 'loss': 0.0006948186754676354}]

## Acceptance
- Actual Goose execution: PASS
- Nonlinear hidden layer: PASS (tanh)
- Nonzero gradients / params change: PASS (loss 0.6936 -> 0.000695, checksum -21.2048)
- All 4 XOR inputs learned threshold 0.5: PASS (correct=4/4)
- Final predictions/loss saved: PASS
- Fixed-seed reproducible: PASS
- Python reference agrees: PASS (same final preds/checksum pattern)
- No hidden Python training: PASS
