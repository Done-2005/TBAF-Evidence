# Rust Token Anatomy & Fallback Diagnostics (Decimal MB/s, Full SHA-256 Logs)

**Note:** Separate crates (`rtf_v4_rs` v0.4.1 and `nrtf_v3_rs` v0.3.1* non-canonical). Zero cross-imports. All rates are **decimal MB/s (`bytes / 1e6 / s`)**.

## gsm8k_main (1319 docs, 729560 bytes)

### RTF 0.4.1 (Rust) — `709176` tokens (`0.9721 tok/B`)
- `T:` = `1319` | `R:` = `353269` (`49.81%`) | `V:` = `353269` | `EOS:` = `1319`
- `WHITESPACE` pair tokens = `266532` (`37.58%` of total tokens)
- `UTF8_BYTE` fallback `V:B_xx` = `26451` (`3.73%`) → **`(R, V)` pair tokens = `52902` (`7.46%` of total tokens)**
- Top non-fallback roles: `WHITESPACE` (133266), `VARIABLE_BINDING` (103367), `INTEGER_LITERAL` (34841), `DELIMITER` (32982), `ARITHMETIC_OPERATOR` (11122), `RELATIONAL_OPERATOR` (9014), `FLOAT_LITERAL` (1172), `SUBWORD_CONT` (572)
- Fallback `V:B_xx` bytes by triggering role: `VARIABLE_BINDING` (23952), `INTEGER_LITERAL` (1719), `FLOAT_LITERAL` (570), `SUBWORD_CONT` (156), `WORD` (46), `DELIMITER` (8)

### NRTF 0.3.1* (Rust, non-canonical) — `371941` tokens (`0.5098 tok/B`)
- Direct span hits = `338310` (`90.96%`, incl. `133273` whitespace spans) | Subchunk hits = `2` (`0.00%`) | `<0x..>` fallback bytes = `32310` (`8.69%`) | `EOS` = `1319`
- Fallback `<0x..>` bytes by span class: `identifier_or_word` (30370), `digits` (1923), `non_ascii` (14), `symbol_or_punct` (3)

## cpython_stdlib (179 docs, 1301038 bytes)

### RTF 0.4.1 (Rust) — `907422` tokens (`0.6975 tok/B`)
- `T:` = `179` | `R:` = `453532` (`49.98%`) | `V:` = `453532` | `EOS:` = `179`
- `WHITESPACE` pair tokens = `280318` (`30.89%` of total tokens)
- `UTF8_BYTE` fallback `V:B_xx` = `42923` (`4.73%`) → **`(R, V)` pair tokens = `85846` (`9.46%` of total tokens)**
- Top non-fallback roles: `WHITESPACE` (140159), `SUBWORD_CONT` (103940), `VARIABLE_BINDING` (64873), `DELIMITER` (56927), `STRING_LITERAL` (14925), `RELATIONAL_OPERATOR` (5990), `INTEGER_LITERAL` (4962), `WORD` (2683)
- Fallback `V:B_xx` bytes by triggering role: `SUBWORD_CONT` (23458), `VARIABLE_BINDING` (18116), `INTEGER_LITERAL` (993), `STRING_LITERAL` (255), `FLOAT_LITERAL` (95), `DELIMITER` (6)

### NRTF 0.3.1* (Rust, non-canonical) — `526495` tokens (`0.4047 tok/B`)
- Direct span hits = `403151` (`76.57%`, incl. `152783` whitespace spans) | Subchunk hits = `33179` (`6.30%`) | `<0x..>` fallback bytes = `89986` (`17.09%`) | `EOS` = `179`
- Fallback `<0x..>` bytes by span class: `identifier_or_word` (88464), `digits` (1504), `non_ascii` (12), `symbol_or_punct` (6)

## mbpp_sanitized (257 docs, 119956 bytes)

### RTF 0.4.1 (Rust) — `146672` tokens (`1.2227 tok/B`)
- `T:` = `257` | `R:` = `73079` (`49.82%`) | `V:` = `73079` | `EOS:` = `257`
- `WHITESPACE` pair tokens = `34476` (`23.51%` of total tokens)
- `UTF8_BYTE` fallback `V:B_xx` = `19370` (`13.21%`) → **`(R, V)` pair tokens = `38740` (`26.41%` of total tokens)**
- Top non-fallback roles: `WHITESPACE` (17238), `DELIMITER` (14138), `VARIABLE_BINDING` (8960), `INTEGER_LITERAL` (4412), `SUBWORD_CONT` (3160), `STRING_LITERAL` (1827), `RELATIONAL_OPERATOR` (1435), `ARITHMETIC_OPERATOR` (628)
- Fallback `V:B_xx` bytes by triggering role: `VARIABLE_BINDING` (8252), `SUBWORD_CONT` (7690), `INTEGER_LITERAL` (1584), `FLOAT_LITERAL` (958), `STRING_LITERAL` (822), `DELIMITER` (56), `FUNCTION_CALL` (5), `EXCEPTION_HANDLING` (3)

### NRTF 0.3.1* (Rust, non-canonical) — `75097` tokens (`0.6260 tok/B`)
- Direct span hits = `52959` (`70.52%`, incl. `18213` whitespace spans) | Subchunk hits = `3647` (`4.86%`) | `<0x..>` fallback bytes = `18234` (`24.28%`) | `EOS` = `257`
- Fallback `<0x..>` bytes by span class: `identifier_or_word` (15888), `digits` (2330), `symbol_or_punct` (10), `non_ascii` (6)

