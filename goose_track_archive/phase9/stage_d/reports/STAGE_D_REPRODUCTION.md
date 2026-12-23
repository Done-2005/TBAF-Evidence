# STAGE_D_REPRODUCTION
1. Verify protected hashes recorded in `machine/protected_hashes_pre.json` and `machine/protected_hashes_post.json`.
2. Create isolated venvs under `evidence/phase9/stage_d/envs/` and install exact wheels by hash (no deps):
   - `nrtf_aww_cleanroom_prototype-0.1.0-py3-none-any.whl` (ce475cd3...)
   - `relational_token_framework-0.2.2rc1-py3-none-any.whl` (e1ffdb9b...)
3. Run adapters with actual wheels:
   - `envs/nrtf_cleanroom/Scripts/python.exe adapters/nrtf_encode.py adapters/nrtf_input.json`
   - `envs/rtf_frozen/Scripts/python.exe adapters/rtf_encode.py adapters/rtf_input.json`
4. Validate interchange/corpus hashes against `interchange/INTERCHANGE_MANIFEST.json`.
5. Assemble and run Goose training scripts (`logs/train_nrtf/train.goose`, `logs/train_rtf/train.goose`) with Goose v2026.5. Goose performs model training/eval; harness captures stdout.
6. Parse checkpoint params from stdout into `checkpoints/*_ckpt.json`; run fresh-process inference scripts `logs/infer_*/infer.goose`.
7. Regenerate reports/charts/manifest. Note: charts in this pass were generated with stdlib PNG writer because matplotlib was unavailable.

Limitations: Goose file-I/O boundary requires harness-mediated persistence; results are single-run on synthetic corpus.
