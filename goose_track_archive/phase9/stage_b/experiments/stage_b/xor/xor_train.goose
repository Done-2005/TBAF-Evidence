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

fn absf(x:f64)->f64 { if x<0.0 { return -x; } return x; }

fn main() {
    // dataset
    var X = t_zeros(2,4,2,1);
    t_set(X,0,0,0,0.0); t_set(X,0,1,0,0.0);
    t_set(X,1,0,0,0.0); t_set(X,1,1,0,1.0);
    t_set(X,2,0,0,1.0); t_set(X,2,1,0,0.0);
    t_set(X,3,0,0,1.0); t_set(X,3,1,0,1.0);
    var Y = t_zeros(1,4,1,1);
    Y.data[0 as i32]=0.0; Y.data[1 as i32]=1.0; Y.data[2 as i32]=1.0; Y.data[3 as i32]=0.0;

    // params: W1 [4,2], b1 [4], W2 [1,4], b2 [1]
    var W1 = t_seeded(2,4,2,1, 42);
    var b1 = t_zeros(1,4,1,1);
    var W2 = t_seeded(2,1,4,1, 43);
    var b2 = t_zeros(1,1,1,1);
    // scale down init
    for i in 0..W1.n { W1.data[i as i32] = W1.data[i as i32] * 0.5; }
    for i in 0..W2.n { W2.data[i as i32] = W2.data[i as i32] * 0.5; }

    let lr:f64 = 0.5;
    let steps:i64 = 5000;

    // initial loss
    var loss0:f64=0.0;
    for k in 0..4 {
        // forward
        var x = t_zeros(1,2,1,1);
        x.data[0 as i32]=X.data[(k*2) as i32]; x.data[1 as i32]=X.data[(k*2+1) as i32];
        let z1,ok1 = op_matvec(W1,x);
        let z1b,ok1b = op_add(z1,b1);
        let h = act_tanh(z1b);
        // W2 is 1x4, h is 4
        let z2,ok2 = op_matvec(W2,h);
        let z2b,ok2b = op_add(z2,b2);
        let p = act_sigmoid(z2b);
        let yv = Y.data[k as i32];
        var pv = p.data[0 as i32];
        if pv < 0.000000001 { pv = 0.000000001; }
        if pv > 0.999999999 { pv = 0.999999999; }
        loss0 = loss0 - (yv * log(pv) + (1.0-yv)*log(1.0-pv));
    }
    loss0 = loss0 / 4.0;
    print("init_loss=", loss0);

    for step in 0..steps {
        var gW1 = t_zeros(2,4,2,1); var gb1=t_zeros(1,4,1,1);
        var gW2 = t_zeros(2,1,4,1); var gb2=t_zeros(1,1,1,1);
        var loss:f64=0.0;
        for k in 0..4 {
            var x = t_zeros(1,2,1,1);
            x.data[0 as i32]=X.data[(k*2) as i32]; x.data[1 as i32]=X.data[(k*2+1) as i32];
            let yv = Y.data[k as i32];
            // forward
            let z1,_ = op_matvec(W1,x);
            let z1b,_ = op_add(z1,b1);
            let h = act_tanh(z1b);
            let z2,_ = op_matvec(W2,h);
            let z2b,_ = op_add(z2,b2);
            let p = act_sigmoid(z2b);
            var pv = p.data[0 as i32];
            if pv < 0.000000001 { pv = 0.000000001; }
            if pv > 0.999999999 { pv = 0.999999999; }
            loss = loss - (yv * log(pv) + (1.0-yv)*log(1.0-pv));
            // backward: BCE+sigmoid => dL/dz2b = p-y
            let dz2b = pv - yv;
            // gW2 += dz2b * h^T  (1x4)
            for j in 0..4 { gW2.data[j as i32] = gW2.data[j as i32] + dz2b * h.data[j as i32]; }
            gb2.data[0 as i32] = gb2.data[0 as i32] + dz2b;
            // dh = W2^T * dz2b (4)
            var dh = t_zeros(1,4,1,1);
            for j in 0..4 { dh.data[j as i32] = W2.data[j as i32] * dz2b; }
            // dz1b = dh * (1-h*h)
            var dz1b = t_zeros(1,4,1,1);
            for j in 0..4 { let hj=h.data[j as i32]; dz1b.data[j as i32] = dh.data[j as i32] * (1.0 - hj*hj); }
            // gW1 += dz1b * x^T (4x2)
            for i in 0..4 {
                for j in 0..2 {
                    let off = i*2+j;
                    gW1.data[off as i32] = gW1.data[off as i32] + dz1b.data[i as i32] * x.data[j as i32];
                }
            }
            // gb1 += dz1b
            for i in 0..4 { gb1.data[i as i32] = gb1.data[i as i32] + dz1b.data[i as i32]; }
        }
        loss = loss / 4.0;
        // update
        for i in 0..W1.n { W1.data[i as i32] = W1.data[i as i32] - lr * (gW1.data[i as i32] / 4.0); }
        for i in 0..b1.n { b1.data[i as i32] = b1.data[i as i32] - lr * (gb1.data[i as i32] / 4.0); }
        for i in 0..W2.n { W2.data[i as i32] = W2.data[i as i32] - lr * (gW2.data[i as i32] / 4.0); }
        for i in 0..b2.n { b2.data[i as i32] = b2.data[i as i32] - lr * (gb2.data[i as i32] / 4.0); }
        if step==0 || step==9 || step==99 || step==499 || step==999 || step==1999 || step==4999 {
            print("step=", step+1, " loss=", loss);
        }
    }

    // eval
    print("final_preds=");
    var correct:i64=0;
    for k in 0..4 {
        var x = t_zeros(1,2,1,1);
        x.data[0 as i32]=X.data[(k*2) as i32]; x.data[1 as i32]=X.data[(k*2+1) as i32];
        let z1,_ = op_matvec(W1,x);
        let z1b,_ = op_add(z1,b1);
        let h = act_tanh(z1b);
        let z2,_ = op_matvec(W2,h);
        let z2b,_ = op_add(z2,b2);
        let p = act_sigmoid(z2b);
        let pv=p.data[0 as i32];
        let yv=Y.data[k as i32];
        let pred = pv >= 0.5;
        let targetb = yv >= 0.5;
        if pred == targetb { correct = correct + 1; }
        print("  in=", x.data[0 as i32], ",", x.data[1 as i32], " target=", yv, " pred=", pv);
    }
    print("correct=", correct, "/4");
    // param checksum
    var csum:f64=0.0; for i in 0..W1.n { csum=csum+W1.data[i as i32]; } for i in 0..W2.n { csum=csum+W2.data[i as i32]; }
    print("param_checksum=", csum);
}
