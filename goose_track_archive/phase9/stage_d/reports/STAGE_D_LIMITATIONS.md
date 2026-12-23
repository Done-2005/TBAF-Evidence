# STAGE_D_LIMITATIONS
- Manual backward (not autograd), CPU/in-process Goose only. No GPU, no threading, no native executable claim.
- Goose file-I/O limitation requires harness-mediated interchange/checkpoint persistence.
- Corpus is deterministic synthetic research corpus; **not** representative natural-language benchmark.
- RTF `CanonicalTokenizer` semantics differ materially from NRTF clean-room word tokenizer; decode returns token strings and roundtrip-to-original-raw-text is not equivalent. Cross-tokenizer comparability is limited.
- Single-run exploratory evidence only; no multi-seed significance/CI claims.
- Normalized bpb/bpc not reported as valid due semantic/denominator mismatch.
- Stage C regression suite not rerun in this pass; Stage C evidence remains preserved.
- Original AWW IP rights unresolved; NRTF clean-room prototype used for internal research only.
- RTF 0.2.1 wheel, Copy-3 spec hash, and F2 receipt hash were not found at expected paths in this workspace scan; not modified.
