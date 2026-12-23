# Verification Procedure (Deterministic)

1. **Manifest integrity (raw bytes)**
   - Read `PLAN_LOCK_ADDENDUM_MANIFEST.sha256`.
   - For each line `<sha256>  <relative_path>`, compute SHA-256 over raw file bytes.
   - Confirm every entry matches, no missing files, no extra package files except manifest itself (self-excluding), and entry count is exact.

2. **Base lock provenance**
   - Confirm `BASE_LOCK_PROVENANCE.json` identifies `NRTF_GOOSE_MODEL_RESEARCH_001/evidence/phase10/workstream_c_r3_8/C_R3_8_CONTROLLING_BENCHMARK_PLAN_LOCK.json` with SHA-256 `51da16cc27aa18936ad6e4b720271f0da43c49a6eb0283eca87e4171c088d9a9` and bytes `7861`.
   - Recompute base lock hash/bytes from repository file; confirm unchanged.
   - Confirm C-R3.4 lock remains historical (`35c24337ba80d672b6af639f4d5da439888bc07d7ff76d658a31a94f45e0c5de`, 12044 bytes).

3. **Source traceability**
   - Verify every `_SOURCE_REFS.json` entry exists and matches raw-byte SHA-256 and byte count.
   - Confirm C-R3.9 review manifest hash is `e94d10f68f11086090ab519413ce4304fde5d93be9e9e0c73979e6c297902d8a`.

4. **Binding checks (documentary/static)**
   - A7: both SCHEDULE_A and SCHEDULE_B required independently; pooled A+B descriptive-only; fail-closed list present; no pooled field listed as gate input.
   - HOLM-C: `holm_alpha`/`holm_family` absent/rejected; no p-value/Holm/alpha decision path; 4-metric transparency scope retained; no new winner criterion.
   - CV-A: ddof=1; per-side/per-schedule; all four combos required; no pooling/ratio-CV/max-side substitute; fail-closed; legacy pooled CV descriptive-only.
   - Descriptive-only: pooled A7 + legacy pooled CV fields explicitly non-gating/non-winner/non-authorization.

5. **Boundary checks**
   - Confirm `PILOT_AUTHORIZATION=NOT_GRANTED`, `RUN_002_AUTHORIZATION=NONE`, execution not authorized.
   - Confirm R39-IR-002 remains partial/open; no exhaustive schema-hardening closure claimed.
   - Confirm no historical artifact modified by this addendum package.

6. **Result**
   - PASS only if all checks pass. Any mismatch => REVISION_REQUIRED / BLOCKED as appropriate.
