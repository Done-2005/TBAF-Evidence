# Table 6. Vocabulary composition by category

**Audit items addressed:** M02  
**Metric:** Declared vocabulary entries by sealed category.  
**Sources:** tokenizer_quality.json (52a560ccf36f)  
**Sealed run:** `tbaf-20261213T050535Z-607ee1de`  
**Method:** `scripts/tables.py` from `data/figure_data.json`; 0 new measurements.

Category names are tokenizer-specific: a RTF `value` atom, an AWW `whole_word_atom`, a BPE `merge` and a character `character` entry are not equivalent units.

| Arm | arm_id | Category | Entries | Share of arm | Arm total |
|---|---|---|---|---|---|
| RTF published 0.2.1 | rtf_published | numeric | 0 | 0 | 2430 |
| RTF published 0.2.1 | rtf_published | other | 0 | 0 | 2430 |
| RTF published 0.2.1 | rtf_published | row_role_tag | 18 | 0.007407 | 2430 |
| RTF published 0.2.1 | rtf_published | special | 3 | 0.001235 | 2430 |
| RTF published 0.2.1 | rtf_published | type_tag | 3 | 0.001235 | 2430 |
| RTF published 0.2.1 | rtf_published | value | 2406 | 0.990123 | 2430 |
| RTF published 0.2.1 | rtf_published | TOTAL | 2430 | 1 | 2430 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | numeric | 0 | 0 | 2423 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | other | 0 | 0 | 2423 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | row_role_tag | 12 | 0.004953 | 2423 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | special | 3 | 0.001238 | 2423 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | type_tag | 2 | 8.254e-04 | 2423 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | value | 2406 | 0.992984 | 2423 |
| RTF candidate 0.2.2-rc1 | rtf_candidate | TOTAL | 2423 | 1 | 2423 |
| AWW atom candidate | aww_candidate | special | 3 | 9.360e-04 | 3205 |
| AWW atom candidate | aww_candidate | whole_word_atom | 3202 | 0.999064 | 3205 |
| AWW atom candidate | aww_candidate | TOTAL | 3205 | 1 | 3205 |
| BPE reference | bpe_reference | byte | 256 | 0.125 | 2048 |
| BPE reference | bpe_reference | merge | 1789 | 0.873535 | 2048 |
| BPE reference | bpe_reference | special | 3 | 0.001465 | 2048 |
| BPE reference | bpe_reference | TOTAL | 2048 | 1 | 2048 |
| Character reference | char_reference | character | 58 | 0.95082 | 61 |
| Character reference | char_reference | special | 3 | 0.04918 | 61 |
| Character reference | char_reference | TOTAL | 61 | 1 | 61 |

**Transformations:** Long-format rows: arm, category, count, share of arm total.

**Limitations:** Category semantics are tokenizer-specific and not cross-comparable one-to-one.
