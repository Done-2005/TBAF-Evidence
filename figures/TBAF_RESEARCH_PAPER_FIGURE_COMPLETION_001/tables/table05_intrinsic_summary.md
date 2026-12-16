# Table 5. Intrinsic metrics on the test split

**Audit items addressed:** F02, F03, F04  
**Metric:** Fertility, bytes/token, UNK rate, round trip, word and character preservation.  
**Sources:** tokenizer_quality.json (52a560ccf36f)  
**Sealed run:** `tbaf-20261213T050535Z-607ee1de`  
**Method:** `scripts/tables.py` from `data/figure_data.json`; 0 new measurements.

RTF word and character scores use the sealed derived value-only surface basis (structural atoms omitted); they are **not** the declared RTF decode contract and must not be read as source-text reconstruction.

`NOT SUPPORTED` and `NOT APPLICABLE` are kept as text; no numeric zero is substituted.

| Arm | arm_id | Vocab | Tokens | Words | Tokens/100 words | Doc SD tokens/100 words | Bytes/token | UNK rate | Source-text round trip | Word multiset F1 | Char multiset F1 | Char sequence | Word-form coverage | Byte coverage | Char metric basis |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| RTF published 0.2.1 | rtf_published | 2430 | 2882 | 1200 | 240.167 | 40.105 | 2.3154 | 7.078% | NOT SUPPORTED | 0.572419 | 0.79772 | 0.785995 | NOT APPLICABLE | NOT MEASURED | derived_value_only_surface_text (structural atoms omitted; not the declared contract) |
| RTF candidate 0.2.2-rc1 | rtf_candidate | 2423 | 2882 | 1200 | 240.167 | 40.105 | 2.3154 | 7.078% | NOT SUPPORTED | 0.572419 | 0.79772 | 0.785995 | NOT APPLICABLE | NOT MEASURED | derived_value_only_surface_text (structural atoms omitted; not the declared contract) |
| AWW atom candidate | aww_candidate | 3205 | 1238 | 1200 | 103.167 | 0.507 | 5.3901 | 25.121% | MEASURED 0.00% (0/38) | 0.741776 | 0.754618 | 0.748446 | MEASURED (0.5485) | NOT MEASURED | declared_decode_output |
| BPE reference | bpe_reference | 2048 | 2065 | 1200 | 172.083 | 16.844 | 3.2315 | 0.000% | MEASURED 100.00% (38/38) | 1 | 1 | 1 | NOT APPLICABLE | MEASURED_BY_CONSTRUCTION (1.0000) | declared_decode_output |
| Character reference | char_reference | 61 | 6711 | 1200 | 559.25 | 39.534 | 0.9943 | 0.015% | MEASURED 97.37% (37/38) | 0.999178 | 0.999861 | 0.999861 | NOT APPLICABLE | MEASURED (0.9999) | declared_decode_output |

**Transformations:** Rates are reported as fractions in the CSV and as percentages in the PDF-facing table. NOT SUPPORTED / NOT APPLICABLE cells keep their status text and no numeric zero is substituted.

**Limitations:** RTF word and character metrics use derived value-only surface text, not the declared decode contract. Metrics are tokenizer-intrinsic and do not measure downstream model behaviour.
