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
// Linear: y = x @ W^T + b ; x [n,in], W [out,in], b [out], y [n,out]

fn linear_forward(x: Tensor&, w: Tensor&, b: Tensor&) -> Tensor, bool {
    let n = x.shape0; let in_d = x.shape1; let out_d = w.shape0;
    var y = t_zeros(2, n, out_d, 1);
    if x.rank != 2 || w.rank != 2 || b.rank != 1 { return y, false; }
    if w.shape1 != in_d || b.shape0 != out_d { return y, false; }
    for i in 0..n {
        for o in 0..out_d {
            var s:f64 = b.data[o as i32];
            for k in 0..in_d {
                let xv, _ = t_get(x, i, k, 0);
                let wv, _ = t_get(w, o, k, 0);
                s = s + xv * wv;
            }
            t_set(y, i, o, 0, s);
        }
    }
    return y, true;
}

fn linear_backward(grad_y: Tensor&, x: Tensor&, w: Tensor&, dw: Tensor&, db: Tensor&, dx: Tensor&) -> bool {
    // grad_y [n,out], x [n,in], w [out,in]
    let n = grad_y.shape0; let out_d = grad_y.shape1; let in_d = x.shape1;
    if x.shape0 != n || w.shape0 != out_d || w.shape1 != in_d { return false; }
    // dx = grad_y @ w  => [n,in]
    for i in 0..n {
        for k in 0..in_d {
            var s:f64 = 0.0;
            for o in 0..out_d {
                let gy, _ = t_get(grad_y, i, o, 0);
                let wv, _ = t_get(w, o, k, 0);
                s = s + gy * wv;
            }
            let cur, _ = t_get(dx, i, k, 0);
            t_set(dx, i, k, 0, cur + s);
        }
    }
    // dw += grad_y^T @ x => [out,in]
    for o in 0..out_d {
        for k in 0..in_d {
            var s:f64 = 0.0;
            for i in 0..n {
                let gy, _ = t_get(grad_y, i, o, 0);
                let xv, _ = t_get(x, i, k, 0);
                s = s + gy * xv;
            }
            let cur, _ = t_get(dw, o, k, 0);
            t_set(dw, o, k, 0, cur + s);
        }
    }
    // db += sum_i grad_y[i,:]
    for o in 0..out_d {
        var s:f64 = 0.0;
        for i in 0..n {
            let gy, _ = t_get(grad_y, i, o, 0);
            s = s + gy;
        }
        db.data[o as i32] = db.data[o as i32] + s;
    }
    return true;
}
// Embedding: weight [vocab, dim], pos [max_seq, dim]

fn emb_lookup(w: Tensor&, token:i64) -> Tensor, bool {
    // returns [dim]
    var out = t_zeros(1, w.shape1, 1, 1);
    if token < 0 || token >= w.shape0 { return out, false; }
    for d in 0..w.shape1 {
        let v, ok = t_get(w, token, d, 0);
        out.data[d as i32] = v;
    }
    return out, true;
}

fn emb_forward(tok_w: Tensor&, pos_w: Tensor&, tokens: i64[>..], seq_len:i64) -> Tensor, bool {
    // returns [seq_len, dim]
    let dim = tok_w.shape1;
    var out = t_zeros(2, seq_len, dim, 1);
    if seq_len < 0 || seq_len > pos_w.shape0 { return out, false; }
    for i in 0..seq_len {
        let tok = tokens[i as i32];
        if tok < 0 || tok >= tok_w.shape0 { return out, false; }
        for d in 0..dim {
            let tv, _ = t_get(tok_w, tok, d, 0);
            let pv, _ = t_get(pos_w, i, d, 0);
            t_set(out, i, d, 0, tv + pv);
        }
    }
    return out, true;
}

fn emb_backward(grad_out: Tensor&, tokens: i64[>..], seq_len:i64, d_tok: Tensor&, d_pos: Tensor&) -> bool {
    // grad_out [seq_len, dim]
    let dim = grad_out.shape1;
    if grad_out.shape0 != seq_len { return false; }
    for i in 0..seq_len {
        let tok = tokens[i as i32];
        if tok < 0 || tok >= d_tok.shape0 { return false; }
        for d in 0..dim {
            let g, _ = t_get(grad_out, i, d, 0);
            // accum tok
            let cur, _ = t_get(d_tok, tok, d, 0);
            t_set(d_tok, tok, d, 0, cur + g);
            // accum pos
            let cp, _ = t_get(d_pos, i, d, 0);
            t_set(d_pos, i, d, 0, cp + g);
        }
    }
    return true;
}
// Causal multi-head self-attention, single batch, seq [T, D]
// Wq,Wk,Wv,Wo: [D,D], b*: [D]

// Flat cache: [x(TD)|q(TD)|k(TD)|v(TD)|att(HTT)|context(TD)]
struct AttnCache {
    t: i64,
    d: i64,
    h: i64,
    dk: i64,
    off_x: i64,
    off_q: i64,
    off_k: i64,
    off_v: i64,
    off_att: i64,
    off_ctx: i64,
    buf: f64[>..]
}

fn attn_zero_cache(t:i64,d:i64,h:i64,dk:i64) -> AttnCache {
    let td = t*d;
    let htt = h*t*t;
    var c = AttnCache { t:t,d:d,h:h,dk:dk, off_x:0, off_q:td, off_k:2*td, off_v:3*td, off_att:4*td, off_ctx:4*td+htt, buf:[] };
    let total = 5*td + htt;
    for i in 0..total { c.buf.push(0.0); }
    return c;
}
fn ac_get(c: AttnCache&, off:i64, idx:i64) -> f64 { return c.buf[(off+idx) as i32]; }
fn ac_set(c: AttnCache&, off:i64, idx:i64, v:f64) { c.buf[(off+idx) as i32] = v; }
fn ac_add(c: AttnCache&, off:i64, idx:i64, v:f64) { c.buf[(off+idx) as i32] = c.buf[(off+idx) as i32] + v; }


fn attn_forward(x: Tensor&, wq: Tensor&, bq: Tensor&, wk: Tensor&, bk: Tensor&, wv: Tensor&, bv: Tensor&, wo: Tensor&, bo: Tensor&, nheads:i64) -> Tensor, AttnCache, bool {
    let t = x.shape0; let d = x.shape1;
    var out = t_zeros(2,t,d,1);
    let dk = d / nheads;
    var cache = attn_zero_cache(t,d,nheads,dk);
    if d % nheads != 0 { return out, cache, false; }
    // linear projections
    let q,okq = linear_forward(x,wq,bq);
    let k,okk = linear_forward(x,wk,bk);
    let v,okv = linear_forward(x,wv,bv);
    if !okq || !okk || !okv { return out, cache, false; }
    // store x,q,k,v
    for i in 0..(t*d) { ac_set(cache,cache.off_x,i,x.data[i as i32]); ac_set(cache,cache.off_q,i,q.data[i as i32]); ac_set(cache,cache.off_k,i,k.data[i as i32]); ac_set(cache,cache.off_v,i,v.data[i as i32]); }
    let scale = 1.0 / sqrt(dk as f64);
    // per head
    for hh in 0..nheads {
        let offh = hh * dk;
        for i in 0..t {
            // compute scores for row i
            var mval:f64 = -1000000000.0;
            for j in 0..(i+1) {
                var s:f64 = 0.0;
                for dd in 0..dk {
                    let qv2 = q.data[(i*d + offh + dd) as i32];
                    let kv2 = k.data[(j*d + offh + dd) as i32];
                    s = s + qv2 * kv2;
                }
                s = s * scale;
                if s > mval { mval = s; }
            }
            var sumexp:f64 = 0.0;
            for j in 0..(i+1) {
                var s:f64 = 0.0;
                for dd in 0..dk {
                    let qv2 = q.data[(i*d + offh + dd) as i32];
                    let kv2 = k.data[(j*d + offh + dd) as i32];
                    s = s + qv2 * kv2;
                }
                s = s * scale;
                let e = exp(s - mval);
                ac_set(cache,cache.off_att, hh*t*t + i*t + j, e);
                sumexp = sumexp + e;
            }
            for j in 0..(i+1) {
                ac_set(cache,cache.off_att, hh*t*t + i*t + j, ac_get(cache,cache.off_att, hh*t*t + i*t + j) / sumexp);
            }
            for j in (i+1)..t { ac_set(cache,cache.off_att, hh*t*t + i*t + j, 0.0); }
            // context i
            for dd in 0..dk {
                var s:f64 = 0.0;
                for j in 0..(i+1) {
                    let aij = ac_get(cache,cache.off_att, hh*t*t + i*t + j);
                    let vv2 = v.data[(j*d + offh + dd) as i32];
                    s = s + aij * vv2;
                }
                ac_set(cache,cache.off_ctx, i*d + offh + dd, s);
            }
        }
    }
    // output projection
    var ctx = t_zeros(2,t,d,1);
    for i in 0..(t*d) { ctx.data[i as i32] = ac_get(cache,cache.off_ctx,i); }
    let o, oko = linear_forward(ctx, wo, bo);
    if !oko { return out, cache, false; }
    return o, cache, true;
}

fn attn_backward(grad_out: Tensor&, cache: AttnCache&, wq: Tensor&, wk: Tensor&, wv: Tensor&, wo: Tensor&,
                 dwq: Tensor&, dbq: Tensor&, dwk: Tensor&, dbk: Tensor&, dwv: Tensor&, dbv: Tensor&, dwo: Tensor&, dbo: Tensor&, dx: Tensor&) -> bool {
    let t = cache.t; let d = cache.d; let h = cache.h; let dk = cache.dk;
    let scale = 1.0 / sqrt(dk as f64);
    // reconstruct ctx tensor
    var ctx = t_zeros(2,t,d,1);
    for i in 0..(t*d) { ctx.data[i as i32] = ac_get(cache,cache.off_ctx,i); }
    // backward through output projection: grad_out [T,D] -> dctx [T,D], dwo,dbo
    var dctx = t_zeros(2,t,d,1);
    if !linear_backward(grad_out, ctx, wo, dwo, dbo, dctx) { return false; }
    // backward through per-head attention into dq,dk,dv
    var dq = t_zeros(2,t,d,1);
    var dk_t = t_zeros(2,t,d,1);
    var dv_t = t_zeros(2,t,d,1);
    for hh in 0..h {
        let offh = hh * dk;
        // dV: dv[j,off+dd] += sum_i att[i,j] * dctx[i,off+dd]
        for i in 0..t {
            for j in 0..(i+1) {
                let aij = ac_get(cache,cache.off_att, hh*t*t + i*t + j);
                for dd in 0..dk {
                    let gctx = dctx.data[(i*d + offh + dd) as i32];
                    let dvcur = dv_t.data[(j*d + offh + dd) as i32];
                    dv_t.data[(j*d + offh + dd) as i32] = dvcur + aij * gctx;
                }
            }
        }
        // dAtt: dA[i,j] = sum_dd dctx[i,off+dd] * V[j,off+dd]
        // dScores = softmax_backward(dA) for row i
        for i in 0..t {
            // compute dAtt row
            var dA: f64[>..] = [];
            for j in 0..t { dA.push(0.0); }
            for j in 0..(i+1) {
                var s:f64 = 0.0;
                for dd in 0..dk {
                    let gctx = dctx.data[(i*d + offh + dd) as i32];
                    let vv2 = ac_get(cache,cache.off_v, j*d + offh + dd);
                    s = s + gctx * vv2;
                }
                dA[j as i32] = s;
            }
            // softmax backward: dS_j = A_j * (dA_j - sum_k A_k*dA_k)
            var dot:f64 = 0.0;
            for j in 0..(i+1) {
                let aij = ac_get(cache,cache.off_att, hh*t*t + i*t + j);
                dot = dot + aij * dA[j as i32];
            }
            var dS: f64[>..] = [];
            for j in 0..t { dS.push(0.0); }
            for j in 0..(i+1) {
                let aij = ac_get(cache,cache.off_att, hh*t*t + i*t + j);
                dS[j as i32] = aij * (dA[j as i32] - dot);
            }
            // dQ, dK from dS
            for j in 0..(i+1) {
                let ds = dS[j as i32] * scale;
                for dd in 0..dk {
                    let qv2 = ac_get(cache,cache.off_q, i*d + offh + dd);
                    let kv2 = ac_get(cache,cache.off_k, j*d + offh + dd);
                    dq.data[(i*d + offh + dd) as i32] = dq.data[(i*d + offh + dd) as i32] + ds * kv2;
                    dk_t.data[(j*d + offh + dd) as i32] = dk_t.data[(j*d + offh + dd) as i32] + ds * qv2;
                }
            }
        }
    }
    // backward through Q,K,V linear projections into x and param grads
    var x_t = t_zeros(2,t,d,1);
    for i in 0..(t*d) { x_t.data[i as i32] = ac_get(cache,cache.off_x,i); }
    // note: linear_backward accumulates into dx
    if !linear_backward(dq, x_t, wq, dwq, dbq, dx) { return false; }
    if !linear_backward(dk_t, x_t, wk, dwk, dbk, dx) { return false; }
    if !linear_backward(dv_t, x_t, wv, dwv, dbv, dx) { return false; }
    return true;
}

fn main() {
    var x = t_seeded(2,4,8,1,1);
    var wq=t_seeded(2,8,8,1,2); var bq=t_zeros(1,8,1,1);
    var wk=t_seeded(2,8,8,1,3); var bk=t_zeros(1,8,1,1);
    var wv=t_seeded(2,8,8,1,4); var bv=t_zeros(1,8,1,1);
    var wo=t_seeded(2,8,8,1,5); var bo=t_zeros(1,8,1,1);
    let y,cache,ok = attn_forward(x,wq,bq,wk,bk,wv,bv,wo,bo,2);
    print(ok, ",", y.shape0, ",", y.shape1);
    var x2=t_copy(x);
    for d in 0..8 { let v,_=t_get(x2,3,d,0); t_set(x2,3,d,0,v+1.0); }
    let y2,cache2,ok2 = attn_forward(x2,wq,bq,wk,bk,wv,bv,wo,bo,2);
    var same:bool=true;
    for d in 0..8 { let a,_=t_get(y,0,d,0); let b,_=t_get(y2,0,d,0); if a!=b { same=false; } }
    print(same);
    var s:f64=0.0; for j in 0..4 { s=s+ac_get(cache,cache.off_att, 0*4*4 + 2*4 + j); }
    print(s);
    print(ac_get(cache,cache.off_att, 0*4*4 + 1*4 + 3));
}
