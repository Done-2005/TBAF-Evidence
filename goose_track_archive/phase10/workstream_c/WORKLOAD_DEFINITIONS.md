# Workstream C — Workload Definitions

- Run: `run_001`
- Approved corpus: `C:\Users\Done m s\RTF-V5\NRTF_GOOSE_MODEL_RESEARCH_001\evidence\phase9\stage_d\datasets\corpus.json`
- Approved corpus SHA-256: `869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc`
- Corpus note: Deterministic synthetic research corpus; NOT representative natural-language benchmark. Created for controlled tokenizer/model pipeline comparison.
- All workloads are shared byte-for-byte by both tokenizers (one JSON file per workload).

## Availability classification

| scope | availability |
|---|---|
| natural_language_NL_small | NOT_AVAILABLE: approved corpus is synthetic, not natural language |
| natural_language_NL_medium_10_100MB | NOT_AVAILABLE: approved corpus total is ~13 KB; no external download permitted |
| natural_language_NL_longform | DERIVED_FROM_APPROVED_CORPUS only (concatenation), not natural-language source documents |
| independent_multilingual_sources | NOT_AVAILABLE: fixed authored sample used instead; no external source |
| code_mixed | FIXED_AUTHORED_SYNTHETIC, repeated to ~1 MB |
| adversarial_boundary | FIXED_AUTHORED_SYNTHETIC |
| scaling | FIXED_AUTHORED_SYNTHETIC repeated sentence; no natural-language extrapolation |

## Workloads

| workload | class | docs | chars | utf8 bytes | min doc | max doc | file sha256 |
|---|---|---|---|---|---|---|---|
| `nl_train_251` | approved_corpus | 251 | 8,978 | 8,978 | 18 | 54 | `4b7a91abfe7e548e…` |
| `nl_all_360` | approved_corpus | 360 | 13,191 | 13,191 | 18 | 58 | `483eaccc5c54eb10…` |
| `len_short` | approved_corpus | 171 | 4,105 | 4,105 | 18 | 30 | `b9304dc9d32b0a68…` |
| `len_medium` | approved_corpus | 27 | 1,038 | 1,038 | 31 | 45 | `50b16dd23ff79612…` |
| `len_long` | approved_corpus | 162 | 8,048 | 8,048 | 46 | 58 | `b35a06e749f85a25…` |
| `longform_100x10k` | derived_from_approved_corpus | 100 | 1,026,113 | 1,026,113 | 10239 | 10292 | `9bd2d73c881c1225…` |
| `derived_medium_10mb` | derived_from_approved_corpus | 100 | 10,242,194 | 10,242,194 | 102399 | 102451 | `c1141c826a486680…` |
| `multilingual_11docs` | fixed_authored_synthetic | 12 | 305 | 660 | 11 | 40 | `a8e99fb2a3c714d3…` |
| `code_mixed_1mb` | fixed_authored_synthetic | 10 | 1,000,000 | 1,000,000 | 100000 | 100000 | `2d49cd25656b2cc8…` |
| `adversarial_boundary` | fixed_authored_synthetic | 9 | 339,527 | 346,327 | 0 | 262144 | `829ffdf732b82bc1…` |
| `scaling_64` | fixed_authored_synthetic | 1 | 64 | 64 | 64 | 64 | `37ffbabdaccdfb58…` |
| `scaling_256` | fixed_authored_synthetic | 1 | 256 | 256 | 256 | 256 | `4473c7079feb22fa…` |
| `scaling_1024` | fixed_authored_synthetic | 1 | 1,024 | 1,024 | 1024 | 1024 | `8d347f0035161ab5…` |
| `scaling_4096` | fixed_authored_synthetic | 1 | 4,096 | 4,096 | 4096 | 4096 | `e1f818defc1933b9…` |
| `scaling_16384` | fixed_authored_synthetic | 1 | 16,384 | 16,384 | 16384 | 16384 | `a38fab7c2c42fd29…` |
| `scaling_65536` | fixed_authored_synthetic | 1 | 65,536 | 65,536 | 65536 | 65536 | `1d75f84ddbec0e69…` |
| `scaling_262144` | fixed_authored_synthetic | 1 | 262,144 | 262,144 | 262144 | 262144 | `ce420e35bee80245…` |
| `scaling_1048576` | fixed_authored_synthetic | 1 | 1,048,576 | 1,048,576 | 1048576 | 1048576 | `7a9b9fcf333f58f5…` |

## Per-workload purpose and provenance

### `nl_train_251` (approved_corpus)
- purpose: Primary encode/decode throughput on the tokenizer fit corpus (251 docs).
- provenance: `{"source_class": "approved_stage_d_corpus", "path": "C:\\Users\\Done m s\\RTF-V5\\NRTF_GOOSE_MODEL_RESEARCH_001\\evidence\\phase9\\stage_d\\datasets\\corpus.json", "sha256": "869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc", "name": "stage_d_synth_research_corpus_v1", "corpus_note": "Deterministic synthetic research corpus; NOT representative natural-language benchmark. Created for controlled tokenizer/model pipeline comparison.", "license_or_origin": "locally generated deterministic synthetic research corpus (see corpus note); no external source", "subset": "train"}`
- content SHA-256: `2b1b4398600922a33a6ad12509ca9a9d2acb1b7bf50b452d6479df4791114fab`

### `nl_all_360` (approved_corpus)
- purpose: Encode/decode throughput over the full approved corpus (360 docs, includes OOV docs).
- provenance: `{"source_class": "approved_stage_d_corpus", "path": "C:\\Users\\Done m s\\RTF-V5\\NRTF_GOOSE_MODEL_RESEARCH_001\\evidence\\phase9\\stage_d\\datasets\\corpus.json", "sha256": "869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc", "name": "stage_d_synth_research_corpus_v1", "corpus_note": "Deterministic synthetic research corpus; NOT representative natural-language benchmark. Created for controlled tokenizer/model pipeline comparison.", "license_or_origin": "locally generated deterministic synthetic research corpus (see corpus note); no external source", "subset": "all"}`
- content SHA-256: `eb3ed36e9c8362c762401006b703c7cfcde61690bf6955b980ea6ba739e0d65a`

### `len_short` (approved_corpus)
- purpose: Corpus-relative short documents (<=30 chars) from the approved corpus.
- provenance: `{"source_class": "approved_stage_d_corpus", "path": "C:\\Users\\Done m s\\RTF-V5\\NRTF_GOOSE_MODEL_RESEARCH_001\\evidence\\phase9\\stage_d\\datasets\\corpus.json", "sha256": "869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc", "name": "stage_d_synth_research_corpus_v1", "corpus_note": "Deterministic synthetic research corpus; NOT representative natural-language benchmark. Created for controlled tokenizer/model pipeline comparison.", "license_or_origin": "locally generated deterministic synthetic research corpus (see corpus note); no external source", "subset": "length_tier_short"}`
- content SHA-256: `aea737e80ba2f624b232a696a2919d08c595aed66ac51a3f09fd663c846fc7fd`

### `len_medium` (approved_corpus)
- purpose: Corpus-relative medium documents (31-45 chars) from the approved corpus.
- provenance: `{"source_class": "approved_stage_d_corpus", "path": "C:\\Users\\Done m s\\RTF-V5\\NRTF_GOOSE_MODEL_RESEARCH_001\\evidence\\phase9\\stage_d\\datasets\\corpus.json", "sha256": "869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc", "name": "stage_d_synth_research_corpus_v1", "corpus_note": "Deterministic synthetic research corpus; NOT representative natural-language benchmark. Created for controlled tokenizer/model pipeline comparison.", "license_or_origin": "locally generated deterministic synthetic research corpus (see corpus note); no external source", "subset": "length_tier_medium"}`
- content SHA-256: `c4afaa1515d8163de36295d97265384d9740774e06ed838f1e8023a0fbe135aa`

### `len_long` (approved_corpus)
- purpose: Corpus-relative long documents (>=46 chars) from the approved corpus.
- provenance: `{"source_class": "approved_stage_d_corpus", "path": "C:\\Users\\Done m s\\RTF-V5\\NRTF_GOOSE_MODEL_RESEARCH_001\\evidence\\phase9\\stage_d\\datasets\\corpus.json", "sha256": "869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc", "name": "stage_d_synth_research_corpus_v1", "corpus_note": "Deterministic synthetic research corpus; NOT representative natural-language benchmark. Created for controlled tokenizer/model pipeline comparison.", "license_or_origin": "locally generated deterministic synthetic research corpus (see corpus note); no external source", "subset": "length_tier_long"}`
- content SHA-256: `e0f4760c82df39a244a7be8cdc6d122f7136ff5c8f885e714121b93e9dcf1799`

### `longform_100x10k` (derived_from_approved_corpus)
- purpose: 100 derived long documents, each built by deterministic concatenation of approved corpus documents to >=10,240 chars (protocol NL-longform shape).
- provenance: `{"source_class": "derived_from_approved_stage_d_corpus", "path": "C:\\Users\\Done m s\\RTF-V5\\NRTF_GOOSE_MODEL_RESEARCH_001\\evidence\\phase9\\stage_d\\datasets\\corpus.json", "sha256": "869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc", "name": "stage_d_synth_research_corpus_v1", "corpus_note": "Deterministic synthetic research corpus; NOT representative natural-language benchmark. Created for controlled tokenizer/model pipeline comparison.", "license_or_origin": "locally generated deterministic synthetic research corpus (see corpus note); no external source", "recipe": "concat ordered corpus docs from offset i*37 until >=10240 chars, join with single space"}`
- content SHA-256: `f61a86e8c6d09f105492ca4ff9cee287b338cdf03e21510729b6550cac6ef5ef`

### `derived_medium_10mb` (derived_from_approved_corpus)
- purpose: 100 derived ~100 KB documents (~10 MB total) built by deterministic concatenation of approved corpus documents. Synthetic-derived scaling workload, NOT natural language.
- provenance: `{"source_class": "derived_from_approved_stage_d_corpus", "path": "C:\\Users\\Done m s\\RTF-V5\\NRTF_GOOSE_MODEL_RESEARCH_001\\evidence\\phase9\\stage_d\\datasets\\corpus.json", "sha256": "869cb6337fdeaa55c69cc8ed9ec5c759db9cc79226f7e1e568ff8f9a2a2bfbfc", "name": "stage_d_synth_research_corpus_v1", "corpus_note": "Deterministic synthetic research corpus; NOT representative natural-language benchmark. Created for controlled tokenizer/model pipeline comparison.", "license_or_origin": "locally generated deterministic synthetic research corpus (see corpus note); no external source", "recipe": "concat ordered corpus docs from offset i*53 until >=102400 chars, join with single space"}`
- content SHA-256: `425e44c58af6b62000c451c1f252ff4df673bad04996b8fddb1baa24d1db6997`

### `multilingual_11docs` (fixed_authored_synthetic)
- purpose: Fixed multilingual sample covering 11 scripts plus mixed-script and ZWJ/combining text.
- provenance: `{"source_class": "fixed_authored_synthetic", "origin": "authored in tools/build_workloads.py for this benchmark; no external download", "builder_sha256": "0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a", "scripts": ["Latin-diacritics", "Cyrillic", "Greek", "Arabic", "Hebrew", "Devanagari", "Han", "Japanese", "Hangul", "Thai", "mixed", "emoji"]}`
- content SHA-256: `e9d913b78cf9acbe1e6fe6cd73b85b8c14beca6fcf4efebfcafac5e7c84095f7`

### `code_mixed_1mb` (fixed_authored_synthetic)
- purpose: ~1 MB fixed authored code+NL mix (10 x 100 KB docs). Structural stress, not natural language.
- provenance: `{"source_class": "fixed_authored_synthetic", "origin": "authored in tools/build_workloads.py for this benchmark; no external download", "builder_sha256": "0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a", "recipe": "repeat fixed authored code/NL block to 1,000,000 chars, split into 10 docs"}`
- content SHA-256: `3240010eabcc51f9e094ed0fc46d5ca80adba422fd89d23be43f8538c13dae68`

### `adversarial_boundary` (fixed_authored_synthetic)
- purpose: Fixed adversarial/boundary set: empty, whitespace, punctuation run, control chars, combining marks, ZWJ, bidi override, 64 KB phrase, 256 KB single-char run.
- provenance: `{"source_class": "fixed_authored_synthetic", "origin": "authored in tools/build_workloads.py for this benchmark; no external download", "builder_sha256": "0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a"}`
- content SHA-256: `73ca5f8c44def2f03328a0b9850bed43ea423fe511f350c827f5bf77d84b08a4`

### `scaling_64` (fixed_authored_synthetic)
- purpose: Scaling tier: exactly 64 chars from a fixed repeated sentence. Synthetic scaling, NOT natural-language performance.
- provenance: `{"source_class": "fixed_authored_synthetic", "origin": "authored in tools/build_workloads.py for this benchmark; no external download", "builder_sha256": "0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a", "recipe": "repeat fixed base sentence truncated to exactly 64 chars"}`
- content SHA-256: `951e7b7a7b8dda060ce51491c60778641f07e40a4ca0cbd334593eb2a4276b93`

### `scaling_256` (fixed_authored_synthetic)
- purpose: Scaling tier: exactly 256 chars from a fixed repeated sentence. Synthetic scaling, NOT natural-language performance.
- provenance: `{"source_class": "fixed_authored_synthetic", "origin": "authored in tools/build_workloads.py for this benchmark; no external download", "builder_sha256": "0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a", "recipe": "repeat fixed base sentence truncated to exactly 256 chars"}`
- content SHA-256: `dd654c23a8558268457431a9266da13a6eb381753560c57f4de6ffca5eaad1a0`

### `scaling_1024` (fixed_authored_synthetic)
- purpose: Scaling tier: exactly 1024 chars from a fixed repeated sentence. Synthetic scaling, NOT natural-language performance.
- provenance: `{"source_class": "fixed_authored_synthetic", "origin": "authored in tools/build_workloads.py for this benchmark; no external download", "builder_sha256": "0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a", "recipe": "repeat fixed base sentence truncated to exactly 1024 chars"}`
- content SHA-256: `907481ec65374cd98e71787e30511d3ddd18e42b229c0be5964dcd1853567fad`

### `scaling_4096` (fixed_authored_synthetic)
- purpose: Scaling tier: exactly 4096 chars from a fixed repeated sentence. Synthetic scaling, NOT natural-language performance.
- provenance: `{"source_class": "fixed_authored_synthetic", "origin": "authored in tools/build_workloads.py for this benchmark; no external download", "builder_sha256": "0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a", "recipe": "repeat fixed base sentence truncated to exactly 4096 chars"}`
- content SHA-256: `24c3cbd0bdd28adfa764c1da31111599c6cf64a154e42b9b914c44138502f515`

### `scaling_16384` (fixed_authored_synthetic)
- purpose: Scaling tier: exactly 16384 chars from a fixed repeated sentence. Synthetic scaling, NOT natural-language performance.
- provenance: `{"source_class": "fixed_authored_synthetic", "origin": "authored in tools/build_workloads.py for this benchmark; no external download", "builder_sha256": "0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a", "recipe": "repeat fixed base sentence truncated to exactly 16384 chars"}`
- content SHA-256: `0b5369187e283d493738eb270b2cc71ac10f1fc2909a109cca712cca0913f087`

### `scaling_65536` (fixed_authored_synthetic)
- purpose: Scaling tier: exactly 65536 chars from a fixed repeated sentence. Synthetic scaling, NOT natural-language performance.
- provenance: `{"source_class": "fixed_authored_synthetic", "origin": "authored in tools/build_workloads.py for this benchmark; no external download", "builder_sha256": "0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a", "recipe": "repeat fixed base sentence truncated to exactly 65536 chars"}`
- content SHA-256: `70ee2441e9bc6ebc54935f377c99b9aab4049f60ee408943b3d71173931355eb`

### `scaling_262144` (fixed_authored_synthetic)
- purpose: Scaling tier: exactly 262144 chars from a fixed repeated sentence. Synthetic scaling, NOT natural-language performance.
- provenance: `{"source_class": "fixed_authored_synthetic", "origin": "authored in tools/build_workloads.py for this benchmark; no external download", "builder_sha256": "0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a", "recipe": "repeat fixed base sentence truncated to exactly 262144 chars"}`
- content SHA-256: `a960f83fd5e53838eb466a58de1a1c79e6c308ccab13263ac9f14423c6e788ae`

### `scaling_1048576` (fixed_authored_synthetic)
- purpose: Scaling tier: exactly 1048576 chars from a fixed repeated sentence. Synthetic scaling, NOT natural-language performance.
- provenance: `{"source_class": "fixed_authored_synthetic", "origin": "authored in tools/build_workloads.py for this benchmark; no external download", "builder_sha256": "0bbff782e4e89b70c256d130c74652d5fdc5036e1b170dc8ff4f667dd6908e6a", "recipe": "repeat fixed base sentence truncated to exactly 1048576 chars"}`
- content SHA-256: `1d6dbaa6c41e0845de331336f031885aafcbf729acea45a4ffe31cd6f245558f`

