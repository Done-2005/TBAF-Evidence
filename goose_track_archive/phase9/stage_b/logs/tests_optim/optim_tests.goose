import math;
import std;

// Stage B Tensor Foundation - CPU, f64, rank 0-3, row-major
// Canonical indexing: offset = i0*stride0 + i1*stride1 + i2*stride2
// Resizable data field must be last in Goose struct.

struct Tensor {
    rank: i64,
    shape0: i64,
    shape1: i64,
    shape2: i64,
    stride0: i64,
    stride1: i64,
    stride2: i64,
    n: i64,
    data: f64[>..]
}

fn t_make(rank:i64, s0:i64, s1:i64, s2:i64, fill:f64) -> Tensor {
    var n:i64 = 1;
    if rank >= 1 { n = n * s0; }
    if rank >= 2 { n = n * s1; }
    if rank >= 3 { n = n * s2; }
    if rank == 0 { n = 1; }
    var st0:i64 = 0; var st1:i64 = 0; var st2:i64 = 0;
    if rank == 1 { st0 = 1; }
    if rank == 2 { st1 = 1; st0 = s1; }
    if rank == 3 { st2 = 1; st1 = s2; st0 = s1 * s2; }
    var t = Tensor { rank: rank, shape0: s0, shape1: s1, shape2: s2, stride0: st0, stride1: st1, stride2: st2, n: n, data: [] };
    for i in 0..n { t.data.push(fill); }
    return t;
}

fn t_zeros(rank:i64, s0:i64, s1:i64, s2:i64) -> Tensor { return t_make(rank,s0,s1,s2,0.0); }
fn t_ones(rank:i64, s0:i64, s1:i64, s2:i64) -> Tensor { return t_make(rank,s0,s1,s2,1.0); }

fn t_from_array(rank:i64, s0:i64, s1:i64, s2:i64, vals: f64[>..]) -> Tensor, bool {
    var t = t_make(rank,s0,s1,s2,0.0);
    if vals.len != t.n { return t, false; }
    for i in 0..t.n { t.data[i as i32] = vals[i as i32]; }
    return t, true;
}

fn t_check_shape(rank:i64,s0:i64,s1:i64,s2:i64) -> bool {
    if rank < 0 || rank > 3 { return false; }
    if rank >= 1 && s0 <= 0 { return false; }
    if rank >= 2 && s1 <= 0 { return false; }
    if rank >= 3 && s2 <= 0 { return false; }
    return true;
}

fn t_offset(t: Tensor&, i0:i64, i1:i64, i2:i64) -> i64, bool {
    if t.rank == 0 {
        if i0 != 0 || i1 != 0 || i2 != 0 { return 0, false; }
        return 0, true;
    }
    if t.rank == 1 {
        if i0 < 0 || i0 >= t.shape0 || i1 != 0 || i2 != 0 { return 0, false; }
        return i0 * t.stride0, true;
    }
    if t.rank == 2 {
        if i0 < 0 || i0 >= t.shape0 || i1 < 0 || i1 >= t.shape1 || i2 != 0 { return 0, false; }
        return i0 * t.stride0 + i1 * t.stride1, true;
    }
    if i0 < 0 || i0 >= t.shape0 || i1 < 0 || i1 >= t.shape1 || i2 < 0 || i2 >= t.shape2 { return 0, false; }
    return i0 * t.stride0 + i1 * t.stride1 + i2 * t.stride2, true;
}

fn t_get(t: Tensor&, i0:i64, i1:i64, i2:i64) -> f64, bool {
    let off, ok = t_offset(t, i0, i1, i2);
    if !ok { return 0.0, false; }
    return t.data[off as i32], true;
}

fn t_set(t: Tensor&, i0:i64, i1:i64, i2:i64, v:f64) -> bool {
    let off, ok = t_offset(t, i0, i1, i2);
    if !ok { return false; }
    t.data[off as i32] = v;
    return true;
}

fn t_copy(src: Tensor&) -> Tensor {
    var t = t_make(src.rank, src.shape0, src.shape1, src.shape2, 0.0);
    for i in 0..src.n { t.data[i as i32] = src.data[i as i32]; }
    return t;
}

fn t_same_shape(a: Tensor&, b: Tensor&) -> bool {
    if a.rank != b.rank { return false; }
    if a.rank >= 1 && a.shape0 != b.shape0 { return false; }
    if a.rank >= 2 && a.shape1 != b.shape1 { return false; }
    if a.rank >= 3 && a.shape2 != b.shape2 { return false; }
    return true;
}

fn t_reshape(src: Tensor&, rank:i64, s0:i64, s1:i64, s2:i64) -> Tensor, bool {
    var t = t_make(rank,s0,s1,s2,0.0);
    if !t_check_shape(rank,s0,s1,s2) { return t, false; }
    if t.n != src.n { return t, false; }
    for i in 0..src.n { t.data[i as i32] = src.data[i as i32]; }
    return t, true;
}

fn t_transpose2(src: Tensor&) -> Tensor, bool {
    var out = t_zeros(2, src.shape1, src.shape0, 1);
    if src.rank != 2 { return out, false; }
    for i in 0..src.shape0 {
        for j in 0..src.shape1 {
            let v, ok = t_get(src, i, j, 0);
            t_set(out, j, i, 0, v);
        }
    }
    return out, true;
}

// Deterministic seeded LCG for reproducible init. Values in [-1,1).
fn t_seeded(rank:i64,s0:i64,s1:i64,s2:i64,seed:i64) -> Tensor {
    var t = t_zeros(rank,s0,s1,s2);
    var state:i64 = seed;
    if state == 0 { state = 1234567; }
    for i in 0..t.n {
        state = (state * 1103515245 + 12345) % 2147483648;
        if state < 0 { state = -state; }
        let u = (state as f64) / 2147483648.0;
        t.data[i as i32] = u * 2.0 - 1.0;
    }
    return t;
}
// Stage B ops: forward ops on Tensor (imported with tensor.goose in same compile unit pattern via concatenation or include)
// This file assumes Tensor and t_* helpers are available in the same compilation.

fn op_add(a: Tensor&, b: Tensor&) -> Tensor, bool {
    var out = t_zeros(a.rank,a.shape0,a.shape1,a.shape2);
    if !t_same_shape(a,b) { return out, false; }
    for i in 0..a.n { out.data[i as i32] = a.data[i as i32] + b.data[i as i32]; }
    return out, true;
}
fn op_sub(a: Tensor&, b: Tensor&) -> Tensor, bool {
    var out = t_zeros(a.rank,a.shape0,a.shape1,a.shape2);
    if !t_same_shape(a,b) { return out, false; }
    for i in 0..a.n { out.data[i as i32] = a.data[i as i32] - b.data[i as i32]; }
    return out, true;
}
fn op_mul(a: Tensor&, b: Tensor&) -> Tensor, bool {
    var out = t_zeros(a.rank,a.shape0,a.shape1,a.shape2);
    if !t_same_shape(a,b) { return out, false; }
    for i in 0..a.n { out.data[i as i32] = a.data[i as i32] * b.data[i as i32]; }
    return out, true;
}
fn op_smul(a: Tensor&, s:f64) -> Tensor {
    var out = t_copy(a);
    for i in 0..out.n { out.data[i as i32] = out.data[i as i32] * s; }
    return out;
}
fn op_matmul(a: Tensor&, b: Tensor&) -> Tensor, bool {
    // a: [m,k], b: [k,n] -> [m,n]
    var out = t_zeros(2,1,1,1);
    if a.rank != 2 || b.rank != 2 { return out, false; }
    if a.shape1 != b.shape0 { return out, false; }
    let m = a.shape0; let k = a.shape1; let n = b.shape1;
    out = t_zeros(2,m,n,1);
    for i in 0..m {
        for p in 0..k {
            let aik, oka = t_get(a,i,p,0);
            for j in 0..n {
                let bkj, okb = t_get(b,p,j,0);
                let off, oko = t_offset(out,i,j,0);
                out.data[off as i32] = out.data[off as i32] + aik * bkj;
            }
        }
    }
    return out, true;
}
fn op_matvec(a: Tensor&, x: Tensor&) -> Tensor, bool {
    // a: [m,k], x: [k] -> [m]
    var out = t_zeros(1,1,1,1);
    if a.rank != 2 || x.rank != 1 { return out, false; }
    if a.shape1 != x.shape0 { return out, false; }
    let m = a.shape0; let k = a.shape1;
    out = t_zeros(1,m,1,1);
    for i in 0..m {
        var s:f64 = 0.0;
        for j in 0..k {
            let aij, oka = t_get(a,i,j,0);
            s = s + aij * x.data[j as i32];
        }
        out.data[i as i32] = s;
    }
    return out, true;
}
fn op_sum(a: Tensor&) -> f64 {
    var s:f64 = 0.0;
    for i in 0..a.n { s = s + a.data[i as i32]; }
    return s;
}
fn op_mean(a: Tensor&) -> f64 {
    if a.n == 0 { return 0.0; }
    return op_sum(a) / (a.n as f64);
}
fn op_max(a: Tensor&) -> f64, bool {
    if a.n == 0 { return 0.0, false; }
    var m:f64 = a.data[0];
    for i in 1..a.n { if a.data[i as i32] > m { m = a.data[i as i32]; } }
    return m, true;
}
struct SGD {
    lr: f64,
    momentum: f64,
    weight_decay: f64
}

fn sgd_init(lr:f64, momentum:f64, weight_decay:f64) -> SGD {
    return SGD { lr: lr, momentum: momentum, weight_decay: weight_decay };
}

fn sgd_step(opt: SGD&, param: Tensor&, grad: Tensor&, vel: Tensor&) -> bool {
    if !t_same_shape(param,grad) || !t_same_shape(param,vel) { return false; }
    for i in 0..param.n {
        var g = grad.data[i as i32];
        if opt.weight_decay != 0.0 { g = g + opt.weight_decay * param.data[i as i32]; }
        var v = opt.momentum * vel.data[i as i32] + g;
        vel.data[i as i32] = v;
        param.data[i as i32] = param.data[i as i32] - opt.lr * v;
    }
    return true;
}

fn sgd_zero(vel: Tensor&) { for i in 0..vel.n { vel.data[i as i32] = 0.0; } }

fn clip_grad_norm(g: Tensor&, max_norm:f64) -> f64, bool {
    var ss:f64 = 0.0;
    for i in 0..g.n { ss = ss + g.data[i as i32] * g.data[i as i32]; }
    let n = sqrt(ss);
    if max_norm <= 0.0 { return n, false; }
    if n > max_norm {
        let scale = max_norm / (n + 1e-12);
        for i in 0..g.n { g.data[i as i32] = g.data[i as i32] * scale; }
    }
    return n, true;
}

fn main() {
    var pass:i64=0; var fail:i64=0;
    // SGD basic
    var p = t_zeros(1,2,1,1); p.data[0 as i32]=1.0; p.data[1 as i32]=-2.0;
    var g = t_zeros(1,2,1,1); g.data[0 as i32]=0.1; g.data[1 as i32]=-0.5;
    var v = t_zeros(1,2,1,1);
    let opt = sgd_init(0.1, 0.0, 0.0);
    let ok = sgd_step(opt, p, g, v);
    // p = p - lr*g => [0.99, -1.95]
    if ok && p.data[0 as i32]>0.989 && p.data[0 as i32]<0.991 && p.data[1 as i32]> -1.951 && p.data[1 as i32]< -1.949 { pass=pass+1; } else { fail=fail+1; print("FAIL 1",p.data[0 as i32],p.data[1 as i32]); }
    // momentum
    var p2=t_zeros(1,1,1,1); p2.data[0 as i32]=1.0;
    var g2=t_zeros(1,1,1,1); g2.data[0 as i32]=1.0;
    var v2=t_zeros(1,1,1,1);
    let opt2=sgd_init(0.1, 0.9, 0.0);
    sgd_step(opt2,p2,g2,v2); // v=1, p=0.9
    sgd_step(opt2,p2,g2,v2); // v=0.9*1+1=1.9, p=0.71
    if p2.data[0 as i32] > 0.709 && p2.data[0 as i32] < 0.711 { pass=pass+1; } else { fail=fail+1; print("FAIL 2",p2.data[0 as i32]); }
    // weight decay
    var p3=t_zeros(1,1,1,1); p3.data[0 as i32]=2.0;
    var g3=t_zeros(1,1,1,1); g3.data[0 as i32]=0.0;
    var v3=t_zeros(1,1,1,1);
    let opt3=sgd_init(0.1, 0.0, 0.5); // g_eff=0+0.5*2=1, p=1.9
    sgd_step(opt3,p3,g3,v3);
    if p3.data[0 as i32]>1.899 && p3.data[0 as i32]<1.901 { pass=pass+1; } else { fail=fail+1; print("FAIL 3",p3.data[0 as i32]); }
    // zero grad
    var p4=t_zeros(1,1,1,1); p4.data[0 as i32]=3.0;
    var g4=t_zeros(1,1,1,1);
    var v4=t_zeros(1,1,1,1);
    let opt4=sgd_init(0.1,0.0,0.0);
    sgd_step(opt4,p4,g4,v4);
    if p4.data[0 as i32]==3.0 { pass=pass+1; } else { fail=fail+1; print("FAIL 4"); }
    // clip
    var gc=t_zeros(1,2,1,1); gc.data[0 as i32]=3.0; gc.data[1 as i32]=4.0; // norm 5
    let n,okc=clip_grad_norm(gc, 2.5);
    if okc && n>4.99 && n<5.01 && gc.data[0 as i32]>1.499 && gc.data[0 as i32]<1.501 { pass=pass+1; } else { fail=fail+1; print("FAIL 5",n,gc.data[0 as i32]); }
    print("PASS=",pass," FAIL=",fail);
    if fail==0 { print("ALL_PASS"); }
}
