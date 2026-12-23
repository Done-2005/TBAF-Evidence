# Workstream C — Reproducibility

Run: `run_001`

## Frozen tool hashes

- `build_workloads.py`: `0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a`
- `bench_worker.py`: `5436431e8612fea7f572b78c8accd44ee83e848a1f8396fa708bbc98104f9ba5`
- `run_benchmarks.py`: `3997b139685cdb00a04aeea049431ef1b3627c11f1a944fe7fe709338e8f9ba1`

## Inputs

- Approved corpus: `C:\Users\Done m s\RTF-V5\NRTF_GOOSE_MODEL_RESEARCH_001\evidence\phase9\stage_d\datasets\corpus.json` SHA-256 `869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc`
- Corpus manifest: `CORPUS_MANIFEST.json` SHA-256 `0db0bef304ff193f14ff592d1646cc0e028ad36a722cbd4e5a36e5b552a3cea0`
- Plan lock: `BENCHMARK_PLAN_LOCK.json` SHA-256 `11f380ec777a258f00bc624dbbbb09b16a5a7ecca076bb85942cdc0012927d17`
- RTF snapshot SHA-256 `731e7389b67deb0946301f988bce761ea2f34060d3bd3c5427d59a140edb7ef5`
- NRTF snapshot SHA-256 `ed2b81ff1c9bdb0a04209ad77f3fd380a3c618538ad74286c7df21c0fee75df2`

## Environment

- OS: Windows-11-10.0.26300-SP0
- CPU: 13th Gen Intel(R) Core(TM) i5-13420H (8C/12T)
- RAM: 15.7 GiB
- Host Python: 3.12.10 (tags/v3.12.10:0cc8128, Apr  8 2025, 12:21:36) [MSC v.1943 64 bit (AMD64)]
- Power plan: Power Scheme GUID: 381b4222-f694-41f0-9685-ff5bb260df2e  (Balanced)

## Exact commands

```powershell
cd "C:\Users\Done m s\RTF-V5\NRTF_GOOSE_MODEL_RESEARCH_001\evidence\phase10\workstream_c"
python tools\build_workloads.py                 # writes CORPUS_MANIFEST.json + workloads/
python tools\make_plan_lock.py                   # writes BENCHMARK_PLAN_LOCK.json
python tools\run_benchmarks.py --idle-seconds 60  # 60 s idle + full schedule -> raw/run_001/
python tools\analyze.py --run run_001            # -> aggregates/run_001/
python tools\build_report.py                     # -> report/*.md, PROTOCOL_COMPLIANCE.json
python tools\make_manifest.py                    # -> SHA256SUMS.txt (self-excluding)
```

## Schedule reproducibility

- Seed: 20261205
- Order rule: alternating AB/BA by block index for warm and by repetition index for cold
- Warm cells: 18; cold cells: 8
- Raw schedule: `raw/run_001/SCHEDULE.json` SHA-256 `9347254181a262057a3c88a2ee60adf1369250d9a134d9200454dca71e8c159f`
- Commands: `raw/run_001/COMMANDS.json` SHA-256 `bde6719d5613973ec542a1f092dec41fa708dc8319d00279875efc7daf66b12e`

## Re-run policy

- Re-running creates a new `raw/run_00N/` directory; prior runs are never overwritten.
- Any interruption is retained and marked `INVALID_INTERRUPTED`; partial data is not spliced.

