# GOOSE_STAGE_C_TRAINING_REPORT
- Generated: 2026-12-03T20:52:43.320687+05:30
- Execution: Goose in-process actual forward/loss/backward/SGD update loop. Python did not train.

## Config
- vocab=32, seq=16 max, d_model=16, n_heads=2, d_ff=32, params=3568
- SGD lr=0.05, momentum=0.9, weight_decay=0, grad_clip=1.0
- steps=400, deterministic sample cycling by step%train_n, seq_len=8, next-token prediction

## Results
- init_train_loss=3.6681077930621235 init_train_acc=0.0
- final_train_loss=0.000234914276501049 final_train_acc=1.0
- final_val_loss=0.0002442745303851452 final_val_acc=1.0
- final_test_loss=0.0002255540226169528 final_test_acc=1.0

## History
[
  {
    "step": 1,
    "sample_loss": 3.7595521386542647,
    "train_loss": 3.521268478729145,
    "train_acc": 0.0,
    "val_loss": 3.5220222763519837,
    "val_acc": 0.0
  },
  {
    "step": 10,
    "sample_loss": 2.632605495132926,
    "train_loss": 2.1833384404416676,
    "train_acc": 0.40625,
    "val_loss": 2.162958055279829,
    "val_acc": 0.4375
  },
  {
    "step": 50,
    "sample_loss": 0.00020894631464862812,
    "train_loss": 0.0014477892250724536,
    "train_acc": 1.0,
    "val_loss": 0.0015438013116478538,
    "val_acc": 1.0
  },
  {
    "step": 100,
    "sample_loss": 0.00011886169559919122,
    "train_loss": 0.0005533802780541988,
    "train_acc": 1.0,
    "val_loss": 0.0005868347084313655,
    "val_acc": 1.0
  },
  {
    "step": 200,
    "sample_loss": 9.276418686304006e-05,
    "train_loss": 0.00037635539487303394,
    "train_acc": 1.0,
    "val_loss": 0.0003981875265890127,
    "val_acc": 1.0
  },
  {
    "step": 400,
    "sample_loss": 6.960403398790862e-05,
    "train_loss": 0.00023179419187301692,
    "train_acc": 1.0,
    "val_loss": 0.0002442745303851452,
    "val_acc": 1.0
  }
]

## Baseline comparison
- Random baseline acc ~1/32=0.03125. Model reaches 1.0 on val/test for this deterministic structured dataset.
- Improvement is large and measurable on held-out val/test.

## Evidence
- `logs/train/train.stdout.txt`, `logs/train/metrics.json`, `checkpoints/model_ckpt.json`
