# Table 2. Tokenizer arm identity and artifact hashes

**Audit items addressed:** M10  
**Metric:** Arm role, adapter, version, vocabulary size and sealed hash chain.  
**Sources:** tokenizer_identity.json (3c57b0fcd8f7)  
**Sealed run:** `tbaf-20261213T050535Z-607ee1de`  
**Method:** `scripts/tables.py` from `data/figure_data.json`; 0 new measurements.

Hashes attest artifact identity, not tokenizer quality. The published arm is an immutable released wheel; the candidate arm is explicitly labelled as non-canonical.

| Arm | arm_id | Field | Value |
|---|---|---|---|
| RTF published 0.2.1 | rtf_published | role | published_baseline |
| RTF published 0.2.1 | rtf_published | identity_status | PUBLISHED_IMMUTABLE_BASELINE |
| RTF published 0.2.1 | rtf_published | adapter | rtf_wheel |
| RTF published 0.2.1 | rtf_published | package | relational_token_framework |
| RTF published 0.2.1 | rtf_published | version | 0.2.1 |
| RTF published 0.2.1 | rtf_published | module_version | 0.2.1 |
| RTF published 0.2.1 | rtf_published | tokenizer_kind | atoms |
| RTF published 0.2.1 | rtf_published | vocab_size | 2430 |
| RTF published 0.2.1 | rtf_published | artifact_path | artifacts/share/relational_token_framework-0.2.1-py3-none-any.whl |
| RTF published 0.2.1 | rtf_published | artifact_sha256 | 143e77ba1f5c1991e39afd3abf900a04b0bfae8d311f1cd80b5152d33cc79945 |
| RTF published 0.2.1 | rtf_published | artifact_hash_status | MATCH |
| RTF published 0.2.1 | rtf_published | identity_sha256 | ea97039a6cec795c2ac6c43da9cc1a74c65ab8ee86ecca0628eeadf4e7e51efb |
| RTF published 0.2.1 | rtf_published | contract_sha256 | da4703508a7a201519143013653411349bbc7e7b7c3cf2c5d6cd5acb1009ceff |
| RTF published 0.2.1 | rtf_published | vocab_sha256 | cd7cbd08f2e05a3bc59cb0d0e7628074540d7754a7f1b1fa585fd9c313a9355c |
| RTF published 0.2.1 | rtf_published | unknown_id | 1 |
| RTF published 0.2.1 | rtf_published | special_ids | 0, 2 |
| RTF published 0.2.1 | rtf_published | merge_count | — |
| RTF published 0.2.1 | rtf_published | declared_round_trip.contract | structured_atom_decode |
| RTF published 0.2.1 | rtf_published | declared_round_trip.description | decode(encode(text)) returns RTF atom symbols (for example 'V:word'), not the source text. Source-text round-trip is not a declared RTF capability. |
| RTF candidate 0.2.2-rc1 | rtf_candidate | role | candidate |
| RTF candidate 0.2.2-rc1 | rtf_candidate | identity_status | CANDIDATE_NOT_RELEASED |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adapter | rtf_wheel |
| RTF candidate 0.2.2-rc1 | rtf_candidate | package | relational_token_framework |
| RTF candidate 0.2.2-rc1 | rtf_candidate | version | 0.2.2-rc1 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | module_version | 0.2.2-rc1 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | tokenizer_kind | atoms |
| RTF candidate 0.2.2-rc1 | rtf_candidate | vocab_size | 2423 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | artifact_path | RTF_NRTF_PHASE7_RTF_IMPLEMENTATION_001/dist_phase8/relational_token_framework-0.2.2rc1-py3-none-any.whl |
| RTF candidate 0.2.2-rc1 | rtf_candidate | artifact_sha256 | e1ffdb9bbf8e62897508259ba26e4df0806aafb70e196a3f1118698a30204b64 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | artifact_hash_status | MATCH |
| RTF candidate 0.2.2-rc1 | rtf_candidate | identity_sha256 | b608ffaa1a243f328b868a06a7e998f33b1ae0925e2d2c8b1b2c68c3899cd3bc |
| RTF candidate 0.2.2-rc1 | rtf_candidate | contract_sha256 | 09614b7f95837bc75a548f423777965ea7b22016a098010a12b4d5502e061714 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | vocab_sha256 | eb4c6944492c9bc2f9c424562e94e0429cf130d7bd7f1fa2765fa4ca1fbfd120 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | unknown_id | 1 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | special_ids | 0, 2 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | merge_count | — |
| RTF candidate 0.2.2-rc1 | rtf_candidate | declared_round_trip.contract | structured_atom_decode |
| RTF candidate 0.2.2-rc1 | rtf_candidate | declared_round_trip.description | decode(encode(text)) returns RTF atom symbols (for example 'V:word'), not the source text. Source-text round-trip is not a declared RTF capability. |
| AWW atom candidate | aww_candidate | role | candidate |
| AWW atom candidate | aww_candidate | identity_status | NOT_CANONICAL_EXPERIMENTAL_CANDIDATE |
| AWW atom candidate | aww_candidate | adapter | aww_wheel |
| AWW atom candidate | aww_candidate | package | nrtf_aww |
| AWW atom candidate | aww_candidate | version | 0.1.0 |
| AWW atom candidate | aww_candidate | module_version | 0.1.0 |
| AWW atom candidate | aww_candidate | tokenizer_kind | — |
| AWW atom candidate | aww_candidate | vocab_size | 3205 |
| AWW atom candidate | aww_candidate | artifact_path | RTF_NRTF_OPTIMIZER_POC/artifacts/nrtf_aww_experiment-0.1.0-py3-none-any.whl |
| AWW atom candidate | aww_candidate | artifact_sha256 | 4195c8685e1e59fb70d21671db5a2b96fd80c7ed1a8bea417df257acea501e84 |
| AWW atom candidate | aww_candidate | artifact_hash_status | MATCH |
| AWW atom candidate | aww_candidate | identity_sha256 | a10b5d01f8407cc0e7756d8e600800a0b9c153d22c05cff83ebeeaf19db8e62b |
| AWW atom candidate | aww_candidate | contract_sha256 | 6c8302a51bef41ec48a1a135b7ab4553402fe618087fcfa788dea3938e0018ec |
| AWW atom candidate | aww_candidate | vocab_sha256 | d38257e6b990f26d40cb59bfe10b615b1bed2c245fe030ad5f31f318f546c045 |
| AWW atom candidate | aww_candidate | unknown_id | 1 |
| AWW atom candidate | aww_candidate | special_ids | 0, 2 |
| AWW atom candidate | aww_candidate | merge_count | — |
| AWW atom candidate | aww_candidate | declared_round_trip.contract | nfc_whitespace_normalized_text |
| AWW atom candidate | aww_candidate | declared_round_trip.description | decode(encode(text)) is expected to equal NFC(text) with whitespace-delimited tokens joined by single spaces. It is not expected to preserve original whitespace, and unknown words become '<unk>'. |
| BPE reference | bpe_reference | role | reference |
| BPE reference | bpe_reference | identity_status | BENCHMARK_REFERENCE_NOT_PRODUCT |
| BPE reference | bpe_reference | adapter | bpe_local |
| BPE reference | bpe_reference | package | tbaf_byte_bpe_reference |
| BPE reference | bpe_reference | version | 1.0.0 |
| BPE reference | bpe_reference | module_version | 1.0.0 |
| BPE reference | bpe_reference | tokenizer_kind | — |
| BPE reference | bpe_reference | vocab_size | 2048 |
| BPE reference | bpe_reference | artifact_path | tokenizer_adapters/vendor/bpe_tokenizer.py |
| BPE reference | bpe_reference | artifact_sha256 | f454c166d60b15fe2909008d60886dd4674de6749428a26fbbe4b0de7b42e0ca |
| BPE reference | bpe_reference | artifact_hash_status | MATCH |
| BPE reference | bpe_reference | identity_sha256 | 009b6cc47f3a2373de8154476263dc59a89ba29bb82ab4f2a8eee993d05d3772 |
| BPE reference | bpe_reference | contract_sha256 | 46fb0a9e2df0a882b1d4e8a4df1e1b8aa396c71ca3a3ad668149bcf2d8fedc0e |
| BPE reference | bpe_reference | vocab_sha256 | 358b6bc1acdda1c2ac67ab617a5ce7183a2fb57fdbfa60d5a188495fbdf56d2b |
| BPE reference | bpe_reference | unknown_id | 1 |
| BPE reference | bpe_reference | special_ids | 0, 2 |
| BPE reference | bpe_reference | merge_count | 1789 |
| BPE reference | bpe_reference | declared_round_trip.contract | exact_source_text |
| BPE reference | bpe_reference | declared_round_trip.description | byte-level tokenizer; decode(encode(text)) must reproduce valid UTF-8 source text exactly |
| Character reference | char_reference | role | reference |
| Character reference | char_reference | identity_status | BENCHMARK_REFERENCE_NOT_PRODUCT |
| Character reference | char_reference | adapter | char_local |
| Character reference | char_reference | package | tbaf_char_reference |
| Character reference | char_reference | version | 1.0.0 |
| Character reference | char_reference | module_version | 1.0.0 |
| Character reference | char_reference | tokenizer_kind | — |
| Character reference | char_reference | vocab_size | 61 |
| Character reference | char_reference | artifact_path | tokenizer_adapters/reference_char.py |
| Character reference | char_reference | artifact_sha256 | 2bbca865f3014e9433a88cda458dd6efb9a8e3156e2512fc7fb49ec5feed1934 |
| Character reference | char_reference | artifact_hash_status | MATCH |
| Character reference | char_reference | identity_sha256 | 4281a0950cc3ffff8926ffc578cdd1143814d97c5586ab69f1d413c124fa3074 |
| Character reference | char_reference | contract_sha256 | 57c76dcde26dbf7823f4bb299a41fc0c2ce2afbd2f0b137abf0a503c63eaaaee |
| Character reference | char_reference | vocab_sha256 | 5eedf5ffc01e1e19e647210ea6a61c12aae4e5c35a4cb76ab04da7ad8a839ff1 |
| Character reference | char_reference | unknown_id | 1 |
| Character reference | char_reference | special_ids | 0, 2 |
| Character reference | char_reference | merge_count | — |
| Character reference | char_reference | declared_round_trip.contract | exact_source_text_if_all_characters_seen |
| Character reference | char_reference | declared_round_trip.description | decode(encode(text)) is exact when every character occurred during fitting; unseen characters become UNK and decode as U+FFFD, so lossy cases are visible. |

**Transformations:** None; values are copied from the sealed identity document.

**Limitations:** Artifact hashes attest identity, not tokenizer quality.
