# DECISION AMENDMENT 001 (Delegated)

Generated: 2026-12-17
Amends: D1 programming dataset selection

## Previous setting
Primary programming dataset: CodeSearchNet Python deterministic streamed subset (HF `code_search_net`, python).

## New setting
Primary programming dataset: **Python 3.12.10 standard library source corpus** (local, deterministic), extracted from `C:\Users\Done m s\AppData\Local\Programs\Python\Python312\Lib` (`*.py` files, excluding `__pycache__`/test noise as documented). 

## Reason
CodeSearchNet load failed in this environment (`datasets` 5.2.0: trust_remote_code unsupported; HF URI/script loading error for code_search_net). Accessing alternative HF code corpora would add uncertainty/size; local stdlib corpus is immediately available, license-clear (Python Software Foundation License, permissive), deterministic, hash-manifestable, and sufficiently sized for a bounded 6GB-GPU campaign.

## Evidence/size (measured)
- 10,176 .py files, 173,955,775 bytes (~165.9 MB) total (measured locally).

## Impact
- Improves license clarity and reproducibility.
- Domain is Python stdlib/implementation code (different from CodeSearchNet app code); documented as limitation.
- Splits will be deterministic by file-path hash (80/10/10), tokenizer fit on train only.
- No redistribution of raw corpus needed (publicly available as CPython stdlib; we publish manifests/hashes/scripts).

## Owner authority
Delegated technical decision under owner authorization (2026-12-17). Not claimed as explicit owner dataset choice.
