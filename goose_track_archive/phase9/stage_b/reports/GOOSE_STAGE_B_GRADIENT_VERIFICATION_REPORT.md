# GOOSE_STAGE_B_GRADIENT_VERIFICATION_REPORT
- Generated: 2026-12-03T20:29:57.684275+05:30
- Method: central finite differences `g_num=(L(theta+eps)-L(theta-eps))/(2eps)`, eps=1e-5
- Tolerances: atol=1e-3, rtol=1e-3 (per-check max_abs/max_rel recorded in stdout)
- Python/NumPy: independent reference for XOR only; gradient checks compare Goose analytic vs Goose numeric.

## Basic checks (all PASS)
CHECK add_da ok=1 max_abs=6.551204023708124e-12 max_rel=3.2756020118416945e-12
CHECK add_db ok=1 max_abs=6.551204023708124e-12 max_rel=3.2756020118416945e-12
CHECK sub_da ok=1 max_abs=6.551204023708124e-12 max_rel=3.2756020118416945e-12
CHECK sub_db ok=1 max_abs=6.551204023708124e-12 max_rel=3.2756020118416945e-12
CHECK mul_da ok=1 max_abs=7.591399731055049e-12 max_rel=2.3457023602532022e-11
CHECK mul_db ok=1 max_abs=6.90433821226577e-12 max_rel=1.7772779863296716e-11
CHECK smul_da ok=1 max_abs=4.849454171562684e-12 max_rel=3.886256573462463e-12
CHECK matmul_da ok=1 max_abs=4.327149749627779e-12 max_rel=5.491479504077459e-12
CHECK matmul_db ok=1 max_abs=3.1282754164863036e-12 max_rel=3.350307402646043e-12
CHECK sum_da ok=1 max_abs=6.551204023708124e-12 max_rel=3.2756020118416945e-12
CHECK mean_da ok=1 max_abs=1.0918765891432258e-12 max_rel=3.2756297674091216e-12
CHECK relu_da ok=1 max_abs=1.565336749109747e-11 max_rel=7.826683745606078e-12
CHECK sigmoid_da ok=1 max_abs=1.0288575547079404e-11 max_rel=7.649195571629127e-11
CHECK tanh_da ok=1 max_abs=7.807310353769026e-12 max_rel=1.7623241810094308e-11
GRAD_PASS=14 GRAD_FAIL=0
ALL_GRAD_PASS

## Advanced checks (all PASS)
CHECK softmax_ce ok=1 max_abs=4.641780015912644e-12 max_rel=7.648790581236192e-11
CHECK bce ok=1 max_abs=3.6036285067098106e-11 max_rel=4.324354207859583e-11
CHECK ln_dx ok=1 max_abs=2.6353408344448326e-09 max_rel=3.180882334681979e-10
CHECK ln_dgamma ok=1 max_abs=1.3451795233265784e-11 max_rel=2.356334012106033e-11
CHECK ln_dbeta ok=1 max_abs=1.0299427977145115e-11 max_rel=5.990826445014291e-12
GRAD_PASS=5 GRAD_FAIL=0
ALL_GRAD_PASS

## Coverage
Add, Sub, Mul, Scalar Mul, Matmul, Sum, Mean, ReLU (away from 0), Sigmoid, Tanh, Softmax+CE, BCE, LayerNorm (dx,dgamma,dbeta).
Nondifferentiable ReLU at 0 not claimed; tested away from boundary.
