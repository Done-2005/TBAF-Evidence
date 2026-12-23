import std;
import math;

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
// Manual backward functions. Each returns grad wrt inputs; caller ensures shapes.

fn bw_add(grad_out: Tensor&) -> Tensor, Tensor {
    return t_copy(grad_out), t_copy(grad_out);
}
fn bw_sub(grad_out: Tensor&) -> Tensor, Tensor {
    var gn = op_smul(grad_out, -1.0);
    return t_copy(grad_out), gn;
}
fn bw_mul(grad_out: Tensor&, a: Tensor&, b: Tensor&) -> Tensor, Tensor {
    let ga, oka = op_mul(grad_out, b);
    let gb, okb = op_mul(grad_out, a);
    return ga, gb;
}
fn bw_smul(grad_out: Tensor&, s:f64) -> Tensor { return op_smul(grad_out, s); }

fn bw_matmul(grad_out: Tensor&, a: Tensor&, b: Tensor&) -> Tensor, Tensor, bool {
    // a[m,k], b[k,n], grad_out[m,n]
    var ga = t_zeros(a.rank,a.shape0,a.shape1,a.shape2);
    var gb = t_zeros(b.rank,b.shape0,b.shape1,b.shape2);
    if a.rank!=2 || b.rank!=2 || grad_out.rank!=2 { return ga, gb, false; }
    if a.shape0!=grad_out.shape0 || b.shape1!=grad_out.shape1 || a.shape1!=b.shape0 { return ga, gb, false; }
    // ga = grad_out * b^T
    let bt, okbt = t_transpose2(b);
    let ga2, okga = op_matmul(grad_out, bt);
    // gb = a^T * grad_out
    let at, okat = t_transpose2(a);
    let gb2, okgb = op_matmul(at, grad_out);
    if !okga || !okgb { return ga, gb, false; }
    return ga2, gb2, true;
}

fn bw_sum(grad_out_scalar:f64, a: Tensor&) -> Tensor {
    var g = t_zeros(a.rank,a.shape0,a.shape1,a.shape2);
    for i in 0..g.n { g.data[i as i32] = grad_out_scalar; }
    return g;
}
fn bw_mean(grad_out_scalar:f64, a: Tensor&) -> Tensor {
    let s = grad_out_scalar / (a.n as f64);
    var g = t_zeros(a.rank,a.shape0,a.shape1,a.shape2);
    for i in 0..g.n { g.data[i as i32] = s; }
    return g;
}

fn act_relu(x: Tensor&) -> Tensor {
    var y = t_copy(x);
    for i in 0..y.n { if y.data[i as i32] < 0.0 { y.data[i as i32] = 0.0; } }
    return y;
}
fn bw_relu(grad_out: Tensor&, x: Tensor&) -> Tensor, bool {
    var g = t_zeros(x.rank,x.shape0,x.shape1,x.shape2);
    if !t_same_shape(grad_out,x) { return g, false; }
    for i in 0..g.n {
        if x.data[i as i32] > 0.0 { g.data[i as i32] = grad_out.data[i as i32]; }
        else { g.data[i as i32] = 0.0; }
    }
    return g, true;
}

fn act_sigmoid(x: Tensor&) -> Tensor {
    var y = t_copy(x);
    for i in 0..y.n {
        let v = y.data[i as i32];
        var sv = v;
        if sv > 500.0 { sv = 500.0; }
        if sv < -500.0 { sv = -500.0; }
        y.data[i as i32] = 1.0 / (1.0 + exp(-sv));
    }
    return y;
}
fn bw_sigmoid(grad_out: Tensor&, y: Tensor&) -> Tensor, bool {
    var g = t_zeros(y.rank,y.shape0,y.shape1,y.shape2);
    if !t_same_shape(grad_out,y) { return g, false; }
    for i in 0..g.n {
        let yi = y.data[i as i32];
        g.data[i as i32] = grad_out.data[i as i32] * yi * (1.0 - yi);
    }
    return g, true;
}

fn act_tanh(x: Tensor&) -> Tensor {
    var y = t_copy(x);
    for i in 0..y.n {
        let v = y.data[i as i32];
        // stable tanh via exp
        if v > 20.0 { y.data[i as i32] = 1.0; }
        else { if v < -20.0 { y.data[i as i32] = -1.0; }
        else {
            let e2 = exp(2.0*v);
            y.data[i as i32] = (e2 - 1.0) / (e2 + 1.0);
        } }
    }
    return y;
}
fn bw_tanh(grad_out: Tensor&, y: Tensor&) -> Tensor, bool {
    var g = t_zeros(y.rank,y.shape0,y.shape1,y.shape2);
    if !t_same_shape(grad_out,y) { return g, false; }
    for i in 0..g.n {
        let yi = y.data[i as i32];
        g.data[i as i32] = grad_out.data[i as i32] * (1.0 - yi * yi);
    }
    return g, true;
}

fn act_softmax(x: Tensor&) -> Tensor, bool {
    var y = t_copy(x);
    if x.rank != 1 { return y, false; }
    var m:f64 = x.data[0];
    for i in 1..x.n { if x.data[i as i32] > m { m = x.data[i as i32]; } }
    var s:f64 = 0.0;
    for i in 0..x.n { let e = exp(x.data[i as i32] - m); y.data[i as i32] = e; s = s + e; }
    for i in 0..x.n { y.data[i as i32] = y.data[i as i32] / s; }
    return y, true;
}
// softmax + cross entropy combined: dL/dx = (softmax(x) - onehot(target)) /? no, for single sample CE loss = -log(p[target]), grad = p-onehot
fn softmax_cross_entropy(x: Tensor&, target:i64) -> f64, Tensor, bool {
    var g = t_zeros(x.rank,x.shape0,x.shape1,x.shape2);
    if x.rank != 1 { return 0.0, g, false; }
    if target < 0 || target >= x.n { return 0.0, g, false; }
    let p, ok = act_softmax(x);
    if !ok { return 0.0, g, false; }
    var pt = p.data[target as i32];
    if pt < 1e-15 { pt = 1e-15; }
    let loss = -log(pt);
    for i in 0..x.n { g.data[i as i32] = p.data[i as i32]; }
    g.data[target as i32] = g.data[target as i32] - 1.0;
    return loss, g, true;
}

fn bce_loss(pred: Tensor&, target: Tensor&) -> f64, Tensor, bool {
    var g = t_zeros(pred.rank,pred.shape0,pred.shape1,pred.shape2);
    if !t_same_shape(pred,target) { return 0.0, g, false; }
    var loss:f64 = 0.0;
    let n = pred.n as f64;
    for i in 0..pred.n {
        var p = pred.data[i as i32];
        let y = target.data[i as i32];
        if p < 1e-12 { p = 1e-12; }
        if p > 1.0 - 1e-12 { p = 1.0 - 1e-12; }
        loss = loss - (y * log(p) + (1.0 - y) * log(1.0 - p));
        // grad wrt pred (before mean) is (p-y)/(p*(1-p)); mean makes it /n
        g.data[i as i32] = ((p - y) / (p * (1.0 - p))) / n;
    }
    return loss / n, g, true;
}

struct LNCache {
    invstd: f64,
    mean: f64,
    n: i64,
    xhat: f64[>..]
}

fn layernorm_forward(x: Tensor&, gamma: Tensor&, beta: Tensor&, eps:f64) -> Tensor, LNCache, bool {
    var out = t_copy(x);
    var cache = LNCache { invstd: 0.0, mean: 0.0, n: x.n, xhat: [] };
    if x.rank != 1 || gamma.rank != 1 || beta.rank != 1 { return out, cache, false; }
    if x.n != gamma.n || x.n != beta.n { return out, cache, false; }
    var m:f64 = 0.0;
    for i in 0..x.n { m = m + x.data[i as i32]; }
    m = m / (x.n as f64);
    var v:f64 = 0.0;
    for i in 0..x.n { let d = x.data[i as i32] - m; v = v + d*d; }
    v = v / (x.n as f64);
    let inv = 1.0 / sqrt(v + eps);
    cache.mean = m; cache.invstd = inv; cache.n = x.n;
    for i in 0..x.n {
        let xh = (x.data[i as i32] - m) * inv;
        cache.xhat.push(xh);
        out.data[i as i32] = xh * gamma.data[i as i32] + beta.data[i as i32];
    }
    return out, cache, true;
}

fn layernorm_backward(grad_out: Tensor&, x: Tensor&, gamma: Tensor&, cache: LNCache&) -> Tensor, Tensor, Tensor, bool {
    var dx = t_zeros(x.rank,x.shape0,x.shape1,x.shape2);
    var dgamma = t_zeros(gamma.rank,gamma.shape0,gamma.shape1,gamma.shape2);
    var dbeta = t_zeros(gamma.rank,gamma.shape0,gamma.shape1,gamma.shape2);
    if grad_out.rank!=1 || x.rank!=1 || gamma.rank!=1 { return dx,dgamma,dbeta,false; }
    let N = x.n;
    let nf = N as f64;
    var sum_dy:f64 = 0.0;
    var sum_dy_xhat:f64 = 0.0;
    for i in 0..N {
        let dy = grad_out.data[i as i32];
        dgamma.data[i as i32] = dy * cache.xhat[i as i32];
        dbeta.data[i as i32] = dy;
        let dy_g = dy * gamma.data[i as i32];
        sum_dy = sum_dy + dy_g;
        sum_dy_xhat = sum_dy_xhat + dy_g * cache.xhat[i as i32];
    }
    for i in 0..N {
        let dy_g = grad_out.data[i as i32] * gamma.data[i as i32];
        dx.data[i as i32] = (cache.invstd / nf) * (nf * dy_g - sum_dy - cache.xhat[i as i32] * sum_dy_xhat);
    }
    return dx, dgamma, dbeta, true;
}

fn absf(x:f64)->f64 { if x<0.0 { return -x; } return x; }
fn check_grad(name:u8[:], ana:Tensor&, num:Tensor&, atol:f64, rtol:f64) -> bool {
    var ok:bool = true; var max_abs:f64=0.0; var max_rel:f64=0.0;
    for i in 0..ana.n {
        let a=ana.data[i as i32]; let n=num.data[i as i32];
        let ae=absf(a-n); let re=ae/(absf(a)+absf(n)+1e-12);
        if ae>max_abs { max_abs=ae; } if re>max_rel { max_rel=re; }
        if ae>atol && re>rtol { ok=false; }
    }
    if ok { print("CHECK ",name," ok=1 max_abs=",max_abs," max_rel=",max_rel); }
    else { print("CHECK ",name," ok=0 max_abs=",max_abs," max_rel=",max_rel); }
    return ok;
}
fn main() {
    let eps:f64=0.00001; let atol:f64=0.001; let rtol:f64=0.001;
    var pass:i64=0; var fail:i64=0;
    {
        var logits=t_zeros(1,4,1,1);
        logits.data[0 as i32]=1.0; logits.data[1 as i32]=2.0; logits.data[2 as i32]=-1.0; logits.data[3 as i32]=0.5;
        let target:i64=1;
        let loss, g, ok = softmax_cross_entropy(logits, target);
        var na=t_zeros(1,4,1,1);
        for i in 0..4 {
            var lp=t_copy(logits); var lm=t_copy(logits);
            lp.data[i as i32]=lp.data[i as i32]+eps; lm.data[i as i32]=lm.data[i as i32]-eps;
            let lsp,_,_=softmax_cross_entropy(lp,target);
            let lsm,_,_=softmax_cross_entropy(lm,target);
            na.data[i as i32]=(lsp-lsm)/(2.0*eps);
        }
        if check_grad("softmax_ce", g, na, atol, rtol) { pass=pass+1; } else { fail=fail+1; }
    }
    {
        var pred=t_zeros(1,4,1,1);
        pred.data[0 as i32]=0.8; pred.data[1 as i32]=0.2; pred.data[2 as i32]=0.6; pred.data[3 as i32]=0.4;
        var tgt=t_zeros(1,4,1,1);
        tgt.data[0 as i32]=1.0; tgt.data[1 as i32]=0.0; tgt.data[2 as i32]=1.0; tgt.data[3 as i32]=0.0;
        let loss,g,ok=bce_loss(pred,tgt);
        var na=t_zeros(1,4,1,1);
        for i in 0..4 {
            var pp=t_copy(pred); var pm=t_copy(pred);
            pp.data[i as i32]=pp.data[i as i32]+eps; pm.data[i as i32]=pm.data[i as i32]-eps;
            let lp,_,_=bce_loss(pp,tgt); let lm,_,_=bce_loss(pm,tgt);
            na.data[i as i32]=(lp-lm)/(2.0*eps);
        }
        if check_grad("bce", g, na, atol, rtol) { pass=pass+1; } else { fail=fail+1; }
    }
    {
        var x=t_seeded(1,5,1,1,30);
        var gamma=t_ones(1,5,1,1);
        gamma.data[1 as i32]=1.5; gamma.data[3 as i32]=0.8;
        var beta=t_zeros(1,5,1,1);
        beta.data[2 as i32]=0.1;
        let y,cache,ok=layernorm_forward(x,gamma,beta,0.00001);
        var go=t_seeded(1,5,1,1,31);
        let dx,dgamma,dbeta,okb=layernorm_backward(go,x,gamma,cache);
        var ndx=t_zeros(1,5,1,1);
        for i in 0..5 {
            var xp=t_copy(x); var xm=t_copy(x);
            xp.data[i as i32]=xp.data[i as i32]+eps; xm.data[i as i32]=xm.data[i as i32]-eps;
            let yp,_,_=layernorm_forward(xp,gamma,beta,0.00001);
            let ym,_,_=layernorm_forward(xm,gamma,beta,0.00001);
            var sp:f64=0.0; var sm2:f64=0.0;
            for j in 0..5 { sp=sp+yp.data[j as i32]*go.data[j as i32]; sm2=sm2+ym.data[j as i32]*go.data[j as i32]; }
            ndx.data[i as i32]=(sp-sm2)/(2.0*eps);
        }
        var ndg=t_zeros(1,5,1,1);
        for i in 0..5 {
            var gp=t_copy(gamma); var gm=t_copy(gamma);
            gp.data[i as i32]=gp.data[i as i32]+eps; gm.data[i as i32]=gm.data[i as i32]-eps;
            let yp,_,_=layernorm_forward(x,gp,beta,0.00001);
            let ym,_,_=layernorm_forward(x,gm,beta,0.00001);
            var sp:f64=0.0; var sm2:f64=0.0;
            for j in 0..5 { sp=sp+yp.data[j as i32]*go.data[j as i32]; sm2=sm2+ym.data[j as i32]*go.data[j as i32]; }
            ndg.data[i as i32]=(sp-sm2)/(2.0*eps);
        }
        var ndb=t_zeros(1,5,1,1);
        for i in 0..5 {
            var bp=t_copy(beta); var bm=t_copy(beta);
            bp.data[i as i32]=bp.data[i as i32]+eps; bm.data[i as i32]=bm.data[i as i32]-eps;
            let yp,_,_=layernorm_forward(x,gamma,bp,0.00001);
            let ym,_,_=layernorm_forward(x,gamma,bm,0.00001);
            var sp:f64=0.0; var sm2:f64=0.0;
            for j in 0..5 { sp=sp+yp.data[j as i32]*go.data[j as i32]; sm2=sm2+ym.data[j as i32]*go.data[j as i32]; }
            ndb.data[i as i32]=(sp-sm2)/(2.0*eps);
        }
        if check_grad("ln_dx", dx, ndx, atol, rtol) { pass=pass+1; } else { fail=fail+1; }
        if check_grad("ln_dgamma", dgamma, ndg, atol, rtol) { pass=pass+1; } else { fail=fail+1; }
        if check_grad("ln_dbeta", dbeta, ndb, atol, rtol) { pass=pass+1; } else { fail=fail+1; }
    }
    print("GRAD_PASS=", pass, " GRAD_FAIL=", fail);
    if fail==0 { print("ALL_GRAD_PASS"); }
}
