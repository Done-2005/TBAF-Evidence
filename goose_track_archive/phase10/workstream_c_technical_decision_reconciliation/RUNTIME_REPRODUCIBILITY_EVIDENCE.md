# Runtime Reproducibility Evidence (Read-only capture)

Record UTC: 2026-12-11T01:39:54.444745Z
Scope: read-only inspection/capture only. No packages installed/changed, no drivers/settings changed, no immutable image created, no calibration executed.

## Target (existing environment)
- Machine: Micro-Star International Co., Ltd. Thin 15 B13UDX (MSI) (confirmed)
- OS: Microsoft Windows 11 Home Single Language 10.0.26300 Build 26300 64-bit, CSName MSI
- BIOS: E16R8IMS.70A, American Megatrends International, LLC., Version MSI_NB - 1072009
- CPU: 13th Gen Intel(R) Core(TM) i5-13420H, GenuineIntel, 8 cores / 12 logical, MaxClockSpeed 2100 MHz, ProcessorId BFEBFBFF000B06A2
- CPU microcode revision (registry, best-effort): Update Revision / Previous Update Revision = 0x0000410E (14,65,0,0); Identifier Intel64 Family 6 Model 186 Stepping 2; ~MHz 2611
- RAM: TotalPhysicalMemory 16,869,146,624 bytes; TotalVisibleMemorySize 16,473,776 KB

## Python / tools (captured)
- Python: 3.12.10 (tags/v3.12.10:0cc8128, Apr 8 2025, 12:21:36) [MSC v.1943 64 bit (AMD64)]
- Executable: `C:\Users\Done m s\AppData\Local\Programs\Python\Python312\python.exe`
- pip: 25.0.1
- pytest: 9.2.0

## Dependency inventory / reproducible lock info (read-only export; NOT approved lock)
- `pip list --format=json` captured (21 packages). SHA-256: `62b74d5ea299eaa7feba6c1e9d8157528fc34a77b78955d17c1a780ff4f67083` (artifact: temp capture during this session; content reproducible by same command on same env)
- `pip freeze` captured (20 lines). SHA-256: `ee1cc081086759672366435fbfca0481e3467f373a637b5bbf79fe2f4d59cac2` (artifact: temp capture during this session)
- No project-authoritative RUN_002 lockfile/constraints file was created/approved. Existing pyproject.toml files remain non-lock execution inputs.

## Package artifact hashes (dist-info RECORD SHA-256, read-only)
- numpy-2.5.3.dist-info RECORD sha256: `dbfda0d7ab2985241b724e0a90064d12c556ec885f8eed751a4cdc74cd9c658e`
- pip-25.0.1.dist-info RECORD sha256: `6559e6cf68d05156b20e00e6194bc24ea0e66d2ca135486997592b66ae741e77`
- pytest-9.2.0.dist-info RECORD sha256: `1db76b8f4aa98faa7b9063603072e062b900f47400e042bddd08148647a65be4`
- torch-2.13.0+cu130.dist-info RECORD sha256: `18f0d79dcc065f2ae4b5779505282bef6a6d6757a6ba3d65c6acce9b96f6a85a`
Note: RECORD hashes identify installed metadata file list/content as installed; they are not wheel-file origin hashes or an immutable image digest.

## CUDA / GPU / driver (captured)
- NVIDIA-SMI: driver `621.14`, CUDA UMD/driver API version reported by nvidia-smi: `13.5` (CUDA Version: 13.5)
- GPU: NVIDIA GeForce RTX 3050 6GB Laptop GPU, UUID GPU-7309b7f7-ea42-bc5a-a8f2-050e93b7343f, memory 6144 MiB, pstate P0, temp 45.28C, power 6.28W / [N/A], util sample 0 MiB used at capture
- Intel GPU: Intel(R) UHD Graphics, driver 32.0.101.6078
- NVIDIA display driver (WMI): 32.0.16.2114
- torch build: torch 2.13.0+cu130, torch.version.cuda `13.0`, torch.cuda.is_available()=True, cudnn 92000, device_count=1
- CUDA toolkit env vars: none found (CUDA_* not set)
- CUDA toolkit install dir `C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA`: not present
- CUDA toolkit version: **NOT INSTALLED/NOT CAPTURED as standalone toolkit** (only torch-bundled CUDA build + driver CUDA UMD reported)

## Power / thermal / performance state (read-only)
- Active power plan: Balanced (381b4222-f694-41f0-9685-ff5bb260df2e) [Active]
- Power overlay (ActiveOverlayAcPowerScheme): 00000000-0000-0000-0000-000000000000
- AC/battery (WMI Win32_Battery): BIF0_9, Status OK, BatteryStatus 2, EstimatedChargeRemaining 94% (interpretation: AC online/charging context; not a substitute for charger telemetry)
- Thermal zone (MSAcpi_ThermalZoneTemperature/root/wmi): **UNAVAILABLE/NO DATA** (query returned empty)
- Performance mode / vendor tuning: not captured (MSI-specific utility state not queried; no read-only source confirmed)

## Unsupported / unavailable / not captured
- Immutable environment image/container/VM digest: **N/A (bare metal, no image)**
- Standalone CUDA toolkit install: **not found**
- AC adapter wattage/charger identity: **not captured**
- Thermal/performance mode (MSI) / throttle reasons: **unsupported/unavailable via collected WMI sources**
- Full wheel/sdist origin hashes: **not captured** (only dist-info RECORD hashes captured)
- nvidia-smi field `cuda_version` not queryable via --query-gpu on this version (used summary output instead)

## Integrity note
- Captures are read-only observations. They do not constitute runtime freeze approval.
