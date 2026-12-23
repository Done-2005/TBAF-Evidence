# GOOSE_STAGE_B_TENSOR_FOUNDATION_REPORT
- Generated: 2026-12-03T20:29:57.684275+05:30
- Status: VERIFIED (bounded CPU rank 0-3)

## Design
- Storage: flat `f64[>..]` as final struct field (Goose resizable-field rule).
- Dtype: `f64`.
- Shape: `shape0,shape1,shape2`, `rank` 0-3.
- Strides: row-major, canonical `offset = i0*stride0 + i1*stride1 + i2*stride2`.
- Rank 1: stride0=1; rank 2: stride1=1,stride0=shape1; rank 3: stride2=1,stride1=shape2,stride0=shape1*shape2.
- Bounds checking on get/set/offset; invalid returns false/zero.
- Init: zeros, ones, seeded deterministic LCG (`state*1103515245+12345 mod 2^31`, map to [-1,1)).
- Copy: explicit `t_copy` deep-copies data.
- Mutation: explicit set; no aliasing through copy.

## Supported ops
create/init, zeros, ones, seeded, shape inspection, get/set, copy, reshape(valid only), transpose2, add/sub/mul/smul, matmul, matvec, sum, mean, max.

## Tests
- tensor_tests: rc=0, PASS=12 FAIL=0
ALL_PASS
- ops_tests: rc=0, PASS=7 FAIL=0
ALL_PASS
- Nonsquare matrix/transpose, 3D indexing, invalid reshape, bounds, deterministic seed, incompatible matmul covered.

## Limitations
- Rank <=3 by design; no broadcasting; no views/strided slicing; no autograd graph.
- Goose `[inner][outer]` array literal ordering hazard documented; all tests use explicit set/get.
