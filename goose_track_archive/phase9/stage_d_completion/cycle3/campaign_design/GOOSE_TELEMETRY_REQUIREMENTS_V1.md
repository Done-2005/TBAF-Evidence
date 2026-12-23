# GOOSE_TELEMETRY_REQUIREMENTS_V1
Generated: 2026-12-04T08:17:27.989574+05:30
Status: DESIGN_ONLY_NOT_AUTHORIZED

## 1. Ownership
Goose owns model training operations (forward, loss, backward, optimizer, train/eval/infer). Python may orchestrate, capture, and manifest only.

## 2. Required per-run telemetry
| Field | Required | Notes |
|---|---:|---|
| train/eval/test loss | Yes | per configured eval cadence; exact metric names must match Goose output |
| learning rate | Yes | per step or per eval |
| throughput | Yes | tokens/s and/or steps/s; source-bytes/s where computable |
| tokens processed | Yes | train/val/test as applicable |
| source bytes/chars processed | Yes | from frozen corpus/split accounting |
| GPU utilization | Conditional | NOT_AVAILABLE if no GPU/telemetry tool; do not fabricate |
| CPU utilization | Conditional | NOT_AVAILABLE unless reliably measured; boundary documented |
| memory | Conditional | report boundary: process-wide RSS/peak, GPU VRAM, etc.; tokenizer-isolated not assumed |
| checkpoint creation | Yes | path, step, hash, size |
| checkpoint integrity | Yes | hash verify and load check |
| fresh-process reload inference | Yes | separate process; rc/stdout/stderr recorded |
| errors/warnings | Yes | stdout/stderr, fail steps, exit code |
| runtime | Yes | wall-clock start/end/duration |
| exit code | Yes | per process |

## 3. Measurement boundaries
Every resource metric must declare: tool, scope (system/process/container/GPU), sampling interval, units, and availability. Unavailable = `NOT_AVAILABLE` with reason.

## 4. Artifact layout (template)
`runs/<experiment_id>/run_record.json`, `config_resolved.json`, `provenance.json`, `train.stdout.log`, `train.stderr.log`, `eval.json`, `telemetry.json`, `resource_metrics.json`, `checkpoints/*`, `checkpoint_manifest.json`, `reload_check.json`, `hashes.sha256`.
