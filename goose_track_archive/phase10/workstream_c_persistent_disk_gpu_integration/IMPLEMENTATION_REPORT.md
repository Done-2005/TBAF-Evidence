# Persistent Disk and GPU Handler Integration

## Verdict
`PASS_WITH_LIMITATIONS` for implementation and deterministic validation.

## Changes
- `run002_windows_collectors.py`: added `PersistentWindowsDiskCollector` backed by one native Windows PDH query session. The first collection initializes the counters and returns explicit `UNAVAILABLE`; subsequent reads return separate read/write throughput and derived `% Idle Time` utilization. Invalid PDH values, unavailable counters, and exceptions return explicit error/unavailable payloads; no zero substitution.
- `run002_windows_persistent_responder.py`: added `build_windows_handlers()` and explicit `--enable-windows-telemetry` opt-in. GPU readings from the existing `WindowsGpuCollector` are converted to JSON numeric payloads while preserving `UNAVAILABLE`/`ERROR`. Responder error payloads no longer become successful `OK` responses.
- `run002_persistent_windows_backend.py`: disk `UNAVAILABLE` responses are preserved as unavailable metric readings instead of being raised as worker errors.
- Added deterministic integration tests in `test_c_r3_9_persistent_disk_gpu_integration.py`.
- `run002_drift.py` and coordinator were not changed.

## Boundaries
No live responder, PDH query, `nvidia-smi`, calibration, monitoring campaign, benchmark, RUN_002, pilot, training, inference, package installation, driver/CUDA change, Git operation, or publication was performed by this task.

## Prior evidence references
{
  "final_remediation_manifest_sha256": "ba847a91a372c4e0f455cca2eeb7406c3d777101b97f1146dff70e36a67607f1",
  "independent_review_manifest_sha256": "abb9c60693cc4b5ce8119f4adf92c1aa2f119398a1a56769def0872255a04283",
  "controlling_lock_sha256": "9fe8d57ecb24f8fa239a5d0d67b39b9e751a41893b0103cb633b0352345c19c5",
  "live_smoke_manifest_sha256": "1e9f4d7490cde931ad62661b08218b9740a92118613168b06ee569e3db959780",
  "windows_collector_integration": "evidence/phase10/workstream_c_windows_collector_integration",
  "windows_collector_smoke": "evidence/phase10/workstream_c_windows_collector_smoke_test",
  "live_smoke": "evidence/phase10/workstream_c_live_backend_smoke"
}

## Source hashes
{
  "run002_windows_collectors.py": "613ec9f1dc21a6bd6b728d4c677bfdccba533e9d6ab16b8df423fa97353e48d3",
  "run002_windows_persistent_responder.py": "afc4bcff43d4d95c395d623424ce5541b3b4ed2e14af7bead1454e44ff632d40",
  "run002_persistent_windows_backend.py": "843aafdfbf417009e9720a65ca5855abbe9feb6a06f1abe97e771907c93a086d",
  "test_c_r3_9_persistent_disk_gpu_integration.py": "1b06f8327932b2abbad93a97e725ff0320069255b5c68fdb4a66a67729b2f2f8",
  "run002_drift.py": "abe61efb151e5e2d4e96bed89276d03afb2ea3e97b389ebdc4f787e0b5f0ed70"
}

## Exact commands
[
  "Get-FileHash -Algorithm SHA256 <authoritative sources, prior manifests, controlling lock, live-smoke manifest>",
  "python -m pytest -q NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_persistent_disk_gpu_integration.py",
  "python -m pytest -q NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_persistent_disk_gpu_integration.py NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_windows_collectors_capture.py",
  "python -m pytest -q NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_persistent_disk_gpu_integration.py NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_final_persistent_remediation.py NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_persistent_remediation.py NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_persistent_optimization.py NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_windows_collectors_capture.py NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9_monitoring_calibration.py NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_9.py NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_8.py NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_4.py NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_9/run_002_impl/tests/test_c_r3_3.py",
  "python -m py_compile <modified implementation modules>"
]
