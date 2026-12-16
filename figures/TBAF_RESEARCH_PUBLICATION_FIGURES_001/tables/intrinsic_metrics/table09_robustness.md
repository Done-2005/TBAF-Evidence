# Table 9. Robustness probe outcomes and findings

**Audit items addressed:** M09, F13  
**Metric:** Probe outcome per arm; sealed findings list.  
**Sources:** robustness.json (3f49c3fed216)  
**Sealed run:** `tbaf-20261213T050535Z-607ee1de`  
**Method:** `scripts/tables.py` from `data/figure_data.json`; 0 new measurements.

Outcomes are copied from the sealed robustness document. `ACCEPTED*` / true `unexpected_acceptance` marks a probe the contract expected to reject.

A finding is an observation, not a severity or quality score. This is not a fuzz campaign and not a security assessment.

| Arm | arm_id | Family | Probe | Outcome | Unexpected | Error type |
|---|---|---|---|---|---|---|
| RTF published 0.2.1 | rtf_published | adversarial_text | combining_marks | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | control_characters | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | emoji_zwj | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | empty | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | invalid_surrogate | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | large_input | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | long_word | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | mixed_scripts | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | rtl_arabic | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | single_word | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | unicode_nfc | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | unicode_nfd | ok |  |  |
| RTF published 0.2.1 | rtf_published | adversarial_text | whitespace_only | ok |  |  |
| RTF published 0.2.1 | rtf_published | malformed_state | duplicate_ids | ok | true |  |
| RTF published 0.2.1 | rtf_published | malformed_state | empty_file | error | false | JSONDecodeError |
| RTF published 0.2.1 | rtf_published | malformed_state | json_scalar | error | false | TypeError |
| RTF published 0.2.1 | rtf_published | malformed_state | load_valid | ok | false |  |
| RTF published 0.2.1 | rtf_published | malformed_state | not_json | error | false | JSONDecodeError |
| RTF published 0.2.1 | rtf_published | malformed_state | null_json | error | false | TypeError |
| RTF published 0.2.1 | rtf_published | malformed_state | save_valid | ok | false |  |
| RTF published 0.2.1 | rtf_published | malformed_state | truncated_file | error | false | JSONDecodeError |
| RTF published 0.2.1 | rtf_published | malformed_state | wrong_version | ok | true |  |
| RTF published 0.2.1 | rtf_published | invalid_ids | 9 probes | 6 accepted / 3 errored |  |  |
| RTF published 0.2.1 | rtf_published | determinism | repeat cycles | identical |  |  |
| RTF published 0.2.1 | rtf_published | determinism | cross-process id hash | match |  |  |
| RTF published 0.2.1 | rtf_published | finding | rtf_published: malformed state 'wrong_version' was unexpectedly accepted |  |  |  |
| RTF published 0.2.1 | rtf_published | finding | rtf_published: malformed state 'duplicate_ids' was unexpectedly accepted |  |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | combining_marks | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | control_characters | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | emoji_zwj | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | empty | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | invalid_surrogate | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | large_input | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | long_word | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | mixed_scripts | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | rtl_arabic | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | single_word | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | unicode_nfc | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | unicode_nfd | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | adversarial_text | whitespace_only | ok |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | malformed_state | duplicate_ids | error | false | RTFSerializationError |
| RTF candidate 0.2.2-rc1 | rtf_candidate | malformed_state | empty_file | error | false | JSONDecodeError |
| RTF candidate 0.2.2-rc1 | rtf_candidate | malformed_state | json_scalar | error | false | RTFSerializationError |
| RTF candidate 0.2.2-rc1 | rtf_candidate | malformed_state | load_valid | ok | false |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | malformed_state | not_json | error | false | JSONDecodeError |
| RTF candidate 0.2.2-rc1 | rtf_candidate | malformed_state | null_json | error | false | RTFSerializationError |
| RTF candidate 0.2.2-rc1 | rtf_candidate | malformed_state | save_valid | ok | false |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | malformed_state | truncated_file | error | false | JSONDecodeError |
| RTF candidate 0.2.2-rc1 | rtf_candidate | malformed_state | wrong_version | error | false | RTFSerializationError |
| RTF candidate 0.2.2-rc1 | rtf_candidate | invalid_ids | 9 probes | 9 accepted / 0 errored |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | determinism | repeat cycles | identical |  |  |
| RTF candidate 0.2.2-rc1 | rtf_candidate | determinism | cross-process id hash | match |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | combining_marks | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | control_characters | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | emoji_zwj | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | empty | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | invalid_surrogate | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | large_input | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | long_word | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | mixed_scripts | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | rtl_arabic | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | single_word | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | unicode_nfc | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | unicode_nfd | ok |  |  |
| AWW atom candidate | aww_candidate | adversarial_text | whitespace_only | ok |  |  |
| AWW atom candidate | aww_candidate | malformed_state | duplicate_ids | error | false | ValueError |
| AWW atom candidate | aww_candidate | malformed_state | empty_file | error | false | JSONDecodeError |
| AWW atom candidate | aww_candidate | malformed_state | json_scalar | error | false | AttributeError |
| AWW atom candidate | aww_candidate | malformed_state | load_valid | ok | false |  |
| AWW atom candidate | aww_candidate | malformed_state | not_json | error | false | JSONDecodeError |
| AWW atom candidate | aww_candidate | malformed_state | null_json | error | false | AttributeError |
| AWW atom candidate | aww_candidate | malformed_state | save_valid | ok | false |  |
| AWW atom candidate | aww_candidate | malformed_state | truncated_file | error | false | JSONDecodeError |
| AWW atom candidate | aww_candidate | malformed_state | wrong_version | error | false | ValueError |
| AWW atom candidate | aww_candidate | invalid_ids | 9 probes | 0 accepted / 9 errored |  |  |
| AWW atom candidate | aww_candidate | determinism | repeat cycles | identical |  |  |
| AWW atom candidate | aww_candidate | determinism | cross-process id hash | match |  |  |
| BPE reference | bpe_reference | adversarial_text | combining_marks | ok |  |  |
| BPE reference | bpe_reference | adversarial_text | control_characters | ok |  |  |
| BPE reference | bpe_reference | adversarial_text | emoji_zwj | ok |  |  |
| BPE reference | bpe_reference | adversarial_text | empty | ok |  |  |
| BPE reference | bpe_reference | adversarial_text | invalid_surrogate | error |  |  |
| BPE reference | bpe_reference | adversarial_text | large_input | ok |  |  |
| BPE reference | bpe_reference | adversarial_text | long_word | ok |  |  |
| BPE reference | bpe_reference | adversarial_text | mixed_scripts | ok |  |  |
| BPE reference | bpe_reference | adversarial_text | rtl_arabic | ok |  |  |
| BPE reference | bpe_reference | adversarial_text | single_word | ok |  |  |
| BPE reference | bpe_reference | adversarial_text | unicode_nfc | ok |  |  |
| BPE reference | bpe_reference | adversarial_text | unicode_nfd | ok |  |  |
| BPE reference | bpe_reference | adversarial_text | whitespace_only | ok |  |  |
| BPE reference | bpe_reference | malformed_state | duplicate_ids | error | false | KeyError |
| BPE reference | bpe_reference | malformed_state | empty_file | error | false | JSONDecodeError |
| BPE reference | bpe_reference | malformed_state | json_scalar | error | false | AttributeError |
| BPE reference | bpe_reference | malformed_state | load_valid | ok | false |  |
| BPE reference | bpe_reference | malformed_state | not_json | error | false | JSONDecodeError |
| BPE reference | bpe_reference | malformed_state | null_json | error | false | AttributeError |
| BPE reference | bpe_reference | malformed_state | save_valid | ok | false |  |
| BPE reference | bpe_reference | malformed_state | truncated_file | error | false | JSONDecodeError |
| BPE reference | bpe_reference | malformed_state | wrong_version | error | false | ValueError |
| BPE reference | bpe_reference | invalid_ids | 9 probes | 0 accepted / 9 errored |  |  |
| BPE reference | bpe_reference | determinism | repeat cycles | identical |  |  |
| BPE reference | bpe_reference | determinism | cross-process id hash | match |  |  |
| BPE reference | bpe_reference | finding | bpe_reference: encode failed for input 'invalid_surrogate' (UnicodeEncodeError) |  |  |  |
| Character reference | char_reference | adversarial_text | combining_marks | ok |  |  |
| Character reference | char_reference | adversarial_text | control_characters | ok |  |  |
| Character reference | char_reference | adversarial_text | emoji_zwj | ok |  |  |
| Character reference | char_reference | adversarial_text | empty | ok |  |  |
| Character reference | char_reference | adversarial_text | invalid_surrogate | ok |  |  |
| Character reference | char_reference | adversarial_text | large_input | ok |  |  |
| Character reference | char_reference | adversarial_text | long_word | ok |  |  |
| Character reference | char_reference | adversarial_text | mixed_scripts | ok |  |  |
| Character reference | char_reference | adversarial_text | rtl_arabic | ok |  |  |
| Character reference | char_reference | adversarial_text | single_word | ok |  |  |
| Character reference | char_reference | adversarial_text | unicode_nfc | ok |  |  |
| Character reference | char_reference | adversarial_text | unicode_nfd | ok |  |  |
| Character reference | char_reference | adversarial_text | whitespace_only | ok |  |  |
| Character reference | char_reference | malformed_state | duplicate_ids | ok | true |  |
| Character reference | char_reference | malformed_state | empty_file | error | false | JSONDecodeError |
| Character reference | char_reference | malformed_state | json_scalar | error | false | AttributeError |
| Character reference | char_reference | malformed_state | load_valid | ok | false |  |
| Character reference | char_reference | malformed_state | not_json | error | false | JSONDecodeError |
| Character reference | char_reference | malformed_state | null_json | error | false | AttributeError |
| Character reference | char_reference | malformed_state | save_valid | ok | false |  |
| Character reference | char_reference | malformed_state | truncated_file | error | false | JSONDecodeError |
| Character reference | char_reference | malformed_state | wrong_version | error | false | ValueError |
| Character reference | char_reference | invalid_ids | 9 probes | 0 accepted / 9 errored |  |  |
| Character reference | char_reference | determinism | repeat cycles | identical |  |  |
| Character reference | char_reference | determinism | cross-process id hash | match |  |  |
| Character reference | char_reference | finding | char_reference: malformed state 'duplicate_ids' was unexpectedly accepted |  |  |  |

**Transformations:** Long-format rows: arm, probe family, probe, outcome, unexpected_acceptance.

**Limitations:** Six probe families; not a fuzz campaign and not a security assessment.
