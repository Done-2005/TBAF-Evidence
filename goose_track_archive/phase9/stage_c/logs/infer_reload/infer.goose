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
// Helpers to bridge flat TFParams buffer with Tensor-based linear/attn ops.

fn t_from_buf(off:i64, rank:i64, s0:i64, s1:i64, s2:i64, buf: f64[>..]&) -> Tensor {
    var t = t_zeros(rank,s0,s1,s2);
    for i in 0..t.n { t.data[i as i32] = buf[(off+i) as i32]; }
    return t;
}

fn buf_accum_tensor(off:i64, t: Tensor&, buf: f64[>..]&) {
    for i in 0..t.n { buf[(off+i) as i32] = buf[(off+i) as i32] + t.data[i as i32]; }
}

fn buf_write_tensor(off:i64, t: Tensor&, buf: f64[>..]&) {
    for i in 0..t.n { buf[(off+i) as i32] = t.data[i as i32]; }
}
// Tiny decoder-only transformer, 1 block, pre-LN
// Flat param buffer layout to satisfy Goose single-resizable-field rule.

struct TFConfig {
    vocab: i64,
    seq: i64,
    d_model: i64,
    n_heads: i64,
    d_ff: i64
}

struct TFParams {
    vocab: i64, seq: i64, d_model: i64, d_ff: i64,
    off_tok: i64, off_pos: i64,
    off_ln1g: i64, off_ln1b: i64,
    off_wq: i64, off_bq: i64, off_wk: i64, off_bk: i64, off_wv: i64, off_bv: i64, off_wo: i64, off_bo: i64,
    off_ln2g: i64, off_ln2b: i64,
    off_w1: i64, off_b1: i64, off_w2: i64, off_b2: i64,
    off_lnfg: i64, off_lnfb: i64,
    off_wvocab: i64, off_bvocab: i64,
    n: i64,
    buf: f64[>..]
}

fn tp_get(p: TFParams&, off:i64, idx:i64)->f64 { return p.buf[(off+idx) as i32]; }
fn tp_set(p: TFParams&, off:i64, idx:i64, v:f64) { p.buf[(off+idx) as i32]=v; }
fn tp_add(p: TFParams&, off:i64, idx:i64, v:f64) { p.buf[(off+idx) as i32]=p.buf[(off+idx) as i32]+v; }

fn tf_param_count(cfg: TFConfig&) -> i64 {
    let d=cfg.d_model; let v=cfg.vocab; let s=cfg.seq; let f=cfg.d_ff;
    return v*d + s*d + d+d + d*d+d + d*d+d + d*d+d + d*d+d + d+d + f*d+f + d*f+d + d+d + v*d+v;
}

fn tf_init_params(cfg: TFConfig&, seed:i64) -> TFParams {
    let d=cfg.d_model; let v=cfg.vocab; let s=cfg.seq; let f=cfg.d_ff;
    var p = TFParams { vocab:v, seq:s, d_model:d, d_ff:f,
        off_tok:0, off_pos:0, off_ln1g:0, off_ln1b:0,
        off_wq:0, off_bq:0, off_wk:0, off_bk:0, off_wv:0, off_bv:0, off_wo:0, off_bo:0,
        off_ln2g:0, off_ln2b:0, off_w1:0, off_b1:0, off_w2:0, off_b2:0,
        off_lnfg:0, off_lnfb:0, off_wvocab:0, off_bvocab:0, n:0, buf:[] };
    var o:i64=0;
    p.off_tok=o; o=o+v*d;
    p.off_pos=o; o=o+s*d;
    p.off_ln1g=o; o=o+d; p.off_ln1b=o; o=o+d;
    p.off_wq=o; o=o+d*d; p.off_bq=o; o=o+d;
    p.off_wk=o; o=o+d*d; p.off_bk=o; o=o+d;
    p.off_wv=o; o=o+d*d; p.off_bv=o; o=o+d;
    p.off_wo=o; o=o+d*d; p.off_bo=o; o=o+d;
    p.off_ln2g=o; o=o+d; p.off_ln2b=o; o=o+d;
    p.off_w1=o; o=o+f*d; p.off_b1=o; o=o+f;
    p.off_w2=o; o=o+d*f; p.off_b2=o; o=o+d;
    p.off_lnfg=o; o=o+d; p.off_lnfb=o; o=o+d;
    p.off_wvocab=o; o=o+v*d; p.off_bvocab=o; o=o+v;
    p.n=o;
    for i in 0..o { p.buf.push(0.0); }
    // init
    let sc=0.1;
    fn fill_seeded(p2: TFParams&, off:i64, n:i64, seed2:i64, scale:f64) {
        var st = seed2; if st==0 { st=1234567; }
        for i in 0..n {
            st = (st * 1103515245 + 12345) % 2147483648;
            if st < 0 { st = -st; }
            let u = (st as f64) / 2147483648.0;
            p2.buf[(off+i) as i32] = (u*2.0-1.0) * scale;
        }
    }
    fill_seeded(p,p.off_tok,v*d,seed+1,sc);
    fill_seeded(p,p.off_pos,s*d,seed+2,sc);
    for i in 0..d { p.buf[(p.off_ln1g+i) as i32]=1.0; }
    fill_seeded(p,p.off_wq,d*d,seed+3,sc);
    fill_seeded(p,p.off_wk,d*d,seed+4,sc);
    fill_seeded(p,p.off_wv,d*d,seed+5,sc);
    fill_seeded(p,p.off_wo,d*d,seed+6,sc);
    for i in 0..d { p.buf[(p.off_ln2g+i) as i32]=1.0; }
    fill_seeded(p,p.off_w1,f*d,seed+7,sc);
    fill_seeded(p,p.off_w2,d*f,seed+8,sc);
    for i in 0..d { p.buf[(p.off_lnfg+i) as i32]=1.0; }
    fill_seeded(p,p.off_wvocab,v*d,seed+9,sc);
    return p;
}

fn tf_zero_grads_like(p: TFParams&) -> TFParams {
    var g = TFParams { vocab:p.vocab, seq:p.seq, d_model:p.d_model, d_ff:p.d_ff,
        off_tok:p.off_tok, off_pos:p.off_pos, off_ln1g:p.off_ln1g, off_ln1b:p.off_ln1b,
        off_wq:p.off_wq, off_bq:p.off_bq, off_wk:p.off_wk, off_bk:p.off_bk, off_wv:p.off_wv, off_bv:p.off_bv, off_wo:p.off_wo, off_bo:p.off_bo,
        off_ln2g:p.off_ln2g, off_ln2b:p.off_ln2b, off_w1:p.off_w1, off_b1:p.off_b1, off_w2:p.off_w2, off_b2:p.off_b2,
        off_lnfg:p.off_lnfg, off_lnfb:p.off_lnfb, off_wvocab:p.off_wvocab, off_bvocab:p.off_bvocab, n:p.n, buf:[] };
    for i in 0..p.n { g.buf.push(0.0); }
    return g;
}
// Forward pass cache - flattened buffers.

struct TFCache {
    t: i64, d: i64, vocab: i64, d_ff: i64, n_heads: i64,
    o_x: i64, o_ln1: i64, o_ln1m: i64, o_ln1i: i64, o_att: i64, o_r1: i64,
    o_ln2: i64, o_ln2m: i64, o_ln2i: i64, o_ff1: i64, o_ff1a: i64, o_r2: i64,
    o_lnfm: i64, o_lnfi: i64, o_lnf: i64, o_logits: i64,
    att_off_x: i64, att_off_q: i64, att_off_k: i64, att_off_v: i64, att_off_att: i64, att_off_ctx: i64,
    buf: f64[>..]
}

fn tf_cache_init(t:i64,d:i64,vocab:i64,d_ff:i64,n_heads:i64) -> TFCache {
    let td=t*d; let tff=t*d_ff; let tv=t*vocab; let htt=n_heads*t*t;
    var o:i64=0;
    let o_x=o; o=o+td; let o_ln1=o; o=o+td; let o_ln1m=o; o=o+t; let o_ln1i=o; o=o+t;
    let o_att=o; o=o+td; let o_r1=o; o=o+td; let o_ln2=o; o=o+td; let o_ln2m=o; o=o+t; let o_ln2i=o; o=o+t;
    let o_ff1=o; o=o+tff; let o_ff1a=o; o=o+tff; let o_r2=o; o=o+td;
    let o_lnfm=o; o=o+t; let o_lnfi=o; o=o+t; let o_lnf=o; o=o+td; let o_logits=o; o=o+tv;
    let att_off_x=o; o=o+td; let att_off_q=o; o=o+td; let att_off_k=o; o=o+td; let att_off_v=o; o=o+td; let att_off_att=o; o=o+htt; let att_off_ctx=o; o=o+td;
    var c = TFCache { t:t,d:d,vocab:vocab,d_ff:d_ff,n_heads:n_heads,
        o_x:o_x,o_ln1:o_ln1,o_ln1m:o_ln1m,o_ln1i:o_ln1i,o_att:o_att,o_r1:o_r1,
        o_ln2:o_ln2,o_ln2m:o_ln2m,o_ln2i:o_ln2i,o_ff1:o_ff1,o_ff1a:o_ff1a,o_r2:o_r2,
        o_lnfm:o_lnfm,o_lnfi:o_lnfi,o_lnf:o_lnf,o_logits:o_logits,
        att_off_x:att_off_x,att_off_q:att_off_q,att_off_k:att_off_k,att_off_v:att_off_v,att_off_att:att_off_att,att_off_ctx:att_off_ctx, buf:[] };
    for i in 0..o { c.buf.push(0.0); }
    return c;
}
fn tc_get(c: TFCache&, off:i64, idx:i64)->f64 { return c.buf[(off+idx) as i32]; }
fn tc_set(c: TFCache&, off:i64, idx:i64, v:f64) { c.buf[(off+idx) as i32]=v; }

fn tf_ln_forward_buf(xoff:i64, outoff:i64, moff:i64, ioff:i64, buf: f64[>..]&, t:i64, d:i64, gamma_off:i64, beta_off:i64, pbuf: f64[>..]&) {
    let eps:f64 = 0.00001;
    for r in 0..t {
        var m:f64=0.0;
        for j in 0..d { m=m+buf[(xoff+r*d+j) as i32]; }
        m=m/(d as f64);
        var v:f64=0.0;
        for j in 0..d { let ddv=buf[(xoff+r*d+j) as i32]-m; v=v+ddv*ddv; }
        v=v/(d as f64);
        let inv=1.0/sqrt(v+eps);
        buf[(moff+r) as i32]=m; buf[(ioff+r) as i32]=inv;
        for j in 0..d {
            let xh=(buf[(xoff+r*d+j) as i32]-m)*inv;
            buf[(outoff+r*d+j) as i32]=xh*pbuf[(gamma_off+j) as i32]+pbuf[(beta_off+j) as i32];
        }
    }
}

fn tf_forward(tokens: i64[>..]&, seq_len:i64, cfg: TFConfig&, p: TFParams&) -> TFCache, bool {
    let t=seq_len; let d=cfg.d_model; let vcb=cfg.vocab; let dff=cfg.d_ff; let nh=cfg.n_heads;
    var c = tf_cache_init(t,d,vcb,dff,nh);
    if t<1 || t>cfg.seq { return c,false; }
    // embedding
    for i in 0..t {
        let tok=tokens[i as i32];
        if tok<0 || tok>=vcb { return c,false; }
        for j in 0..d {
            let tv2 = p.buf[(p.off_tok + tok*d + j) as i32];
            let pv2 = p.buf[(p.off_pos + i*d + j) as i32];
            tc_set(c,c.o_x,i*d+j,tv2+pv2);
        }
    }
    // LN1
    tf_ln_forward_buf(c.o_x,c.o_ln1,c.o_ln1m,c.o_ln1i,c.buf,t,d,p.off_ln1g,p.off_ln1b,p.buf);
    // Attention
    var xln1=t_zeros(2,t,d,1);
    for i in 0..(t*d) { xln1.data[i as i32]=c.buf[(c.o_ln1+i) as i32]; }
    let wq=t_from_buf(p.off_wq,2,d,d,1,p.buf); let bq=t_from_buf(p.off_bq,1,d,1,1,p.buf);
    let wk=t_from_buf(p.off_wk,2,d,d,1,p.buf); let bk=t_from_buf(p.off_bk,1,d,1,1,p.buf);
    let wv=t_from_buf(p.off_wv,2,d,d,1,p.buf); let bv=t_from_buf(p.off_bv,1,d,1,1,p.buf);
    let wo=t_from_buf(p.off_wo,2,d,d,1,p.buf); let bo=t_from_buf(p.off_bo,1,d,1,1,p.buf);
    let attn_out,ac,okatt = attn_forward(xln1,wq,bq,wk,bk,wv,bv,wo,bo,nh);
    if !okatt { return c,false; }
    for i in 0..(t*d) { tc_set(c,c.o_att,i,attn_out.data[i as i32]); tc_set(c,c.o_r1,i,c.buf[(c.o_x+i) as i32]+attn_out.data[i as i32]); }
    for i in 0..(t*d) { tc_set(c,c.att_off_x,i,ac_get(ac,ac.off_x,i)); tc_set(c,c.att_off_q,i,ac_get(ac,ac.off_q,i)); tc_set(c,c.att_off_k,i,ac_get(ac,ac.off_k,i)); tc_set(c,c.att_off_v,i,ac_get(ac,ac.off_v,i)); tc_set(c,c.att_off_ctx,i,ac_get(ac,ac.off_ctx,i)); }
    let htt=nh*t*t; for i in 0..htt { tc_set(c,c.att_off_att,i,ac_get(ac,ac.off_att,i)); }
    // LN2
    tf_ln_forward_buf(c.o_r1,c.o_ln2,c.o_ln2m,c.o_ln2i,c.buf,t,d,p.off_ln2g,p.off_ln2b,p.buf);
    var xln2=t_zeros(2,t,d,1);
    for i in 0..(t*d) { xln2.data[i as i32]=c.buf[(c.o_ln2+i) as i32]; }
    let w1=t_from_buf(p.off_w1,2,dff,d,1,p.buf); let b1=t_from_buf(p.off_b1,1,dff,1,1,p.buf);
    let ff1,okff1 = linear_forward(xln2,w1,b1);
    if !okff1 { return c,false; }
    for i in 0..(t*dff) { let vff=ff1.data[i as i32]; tc_set(c,c.o_ff1,i,vff); if vff<0.0 { tc_set(c,c.o_ff1a,i,0.0); } else { tc_set(c,c.o_ff1a,i,vff); } }
    var ff1a=t_zeros(2,t,dff,1);
    for i in 0..(t*dff) { ff1a.data[i as i32]=c.buf[(c.o_ff1a+i) as i32]; }
    let w2=t_from_buf(p.off_w2,2,d,dff,1,p.buf); let b2=t_from_buf(p.off_b2,1,d,1,1,p.buf);
    let ff2,okff2 = linear_forward(ff1a,w2,b2);
    if !okff2 { return c,false; }
    for i in 0..(t*d) { tc_set(c,c.o_r2,i,c.buf[(c.o_r1+i) as i32]+ff2.data[i as i32]); }
    // final LN
    tf_ln_forward_buf(c.o_r2,c.o_lnf,c.o_lnfm,c.o_lnfi,c.buf,t,d,p.off_lnfg,p.off_lnfb,p.buf);
    var xlnf=t_zeros(2,t,d,1);
    for i in 0..(t*d) { xlnf.data[i as i32]=c.buf[(c.o_lnf+i) as i32]; }
    let wvocab=t_from_buf(p.off_wvocab,2,vcb,d,1,p.buf); let bvocab=t_from_buf(p.off_bvocab,1,vcb,1,1,p.buf);
    let logits,okl = linear_forward(xlnf,wvocab,bvocab);
    if !okl { return c,false; }
    for i in 0..(t*vcb) { tc_set(c,c.o_logits,i,logits.data[i as i32]); }
    return c,true;
}
// Manual backward for tiny transformer. Accumulates into grads (flat TFParams).

fn tf_backward(tokens: i64[>..]&, targets: i64[>..]&, seq_len:i64, cfg: TFConfig&, p: TFParams&, c: TFCache&, g: TFParams&) -> f64, bool {
    let t=seq_len; let d=cfg.d_model; let vcb=cfg.vocab; let dff=cfg.d_ff; let nh=cfg.n_heads;
    let td=t*d; let tv=t*vcb; let tff=t*dff; let htt=nh*t*t;
    var g_x:f64[>..]=[]; var g_ln1:f64[>..]=[]; var g_r1:f64[>..]=[];
    var g_ln2:f64[>..]=[]; var g_ff1:f64[>..]=[]; var g_ff1a:f64[>..]=[]; var g_r2:f64[>..]=[];
    var g_lnf:f64[>..]=[]; var g_logits:f64[>..]=[];
    for i in 0..td { g_x.push(0.0); g_ln1.push(0.0); g_r1.push(0.0); g_ln2.push(0.0); g_r2.push(0.0); g_lnf.push(0.0); }
    for i in 0..tff { g_ff1.push(0.0); g_ff1a.push(0.0); }
    for i in 0..tv { g_logits.push(0.0); }

    var loss:f64=0.0; var nloss:i64=0;
    for i in 0..t {
        let tgt = targets[i as i32];
        if tgt < 0 { continue; }
        if tgt >= vcb { return 0.0,false; }
        var mval:f64 = -1000000000.0;
        for j in 0..vcb { let lv=c.buf[(c.o_logits+i*vcb+j) as i32]; if lv>mval { mval=lv; } }
        var se:f64=0.0;
        for j in 0..vcb { se=se+exp(c.buf[(c.o_logits+i*vcb+j) as i32]-mval); }
        let lse=mval+log(se);
        loss = loss + (lse - c.buf[(c.o_logits+i*vcb+tgt) as i32]);
        for j in 0..vcb {
            let pprob = exp(c.buf[(c.o_logits+i*vcb+j) as i32]-mval)/se;
            var gg2 = pprob;
            if j == tgt { gg2 = gg2 - 1.0; }
            g_logits[(i*vcb+j) as i32] = g_logits[(i*vcb+j) as i32] + gg2;
        }
        nloss = nloss + 1;
    }
    if nloss > 0 { let nf2 = nloss as f64; loss = loss / nf2; for i in 0..tv { g_logits[i as i32] = g_logits[i as i32] / nf2; } }

    // vocab projection backward
    var xlnf=t_zeros(2,t,d,1);
    for i in 0..td { xlnf.data[i as i32]=c.buf[(c.o_lnf+i) as i32]; }
    var glog=t_zeros(2,t,vcb,1);
    for i in 0..tv { glog.data[i as i32]=g_logits[i as i32]; }
    var dlnf_t2=t_zeros(2,t,d,1);
    let wvocab=t_from_buf(p.off_wvocab,2,vcb,d,1,p.buf);
    var dwvocab=t_zeros(2,vcb,d,1); var dbvocab=t_zeros(1,vcb,1,1);
    if !linear_backward(glog,xlnf,wvocab,dwvocab,dbvocab,dlnf_t2) { return 0.0,false; }
    buf_accum_tensor(p.off_wvocab, dwvocab, g.buf); buf_accum_tensor(p.off_bvocab, dbvocab, g.buf);
    for i in 0..td { g_lnf[i as i32]=g_lnf[i as i32]+dlnf_t2.data[i as i32]; }

    // final LN backward -> g_r2
    let nf = d as f64;
    for r in 0..t {
        let inv = c.buf[(c.o_lnfi+r) as i32];
        let m = c.buf[(c.o_lnfm+r) as i32];
        var sum_dy:f64=0.0; var sum_dy_xh:f64=0.0;
        for j in 0..d {
            let dy = g_lnf[(r*d+j) as i32];
            let xh = (c.buf[(c.o_r2+r*d+j) as i32]-m)*inv;
            g.buf[(g.off_lnfg+j) as i32] = g.buf[(g.off_lnfg+j) as i32] + dy*xh;
            g.buf[(g.off_lnfb+j) as i32] = g.buf[(g.off_lnfb+j) as i32] + dy;
            let dyg = dy * p.buf[(p.off_lnfg+j) as i32];
            sum_dy = sum_dy + dyg; sum_dy_xh = sum_dy_xh + dyg*xh;
        }
        for j in 0..d {
            let dy = g_lnf[(r*d+j) as i32];
            let xh = (c.buf[(c.o_r2+r*d+j) as i32]-m)*inv;
            let dyg = dy * p.buf[(p.off_lnfg+j) as i32];
            g_r2[(r*d+j) as i32] = g_r2[(r*d+j) as i32] + (inv/nf)*(nf*dyg - sum_dy - xh*sum_dy_xh);
        }
    }

    // residual 2
    for i in 0..td { g_r1[i as i32]=g_r1[i as i32]+g_r2[i as i32]; }
    // FFN backward
    var ff1a_t=t_zeros(2,t,dff,1);
    for i in 0..tff { ff1a_t.data[i as i32]=c.buf[(c.o_ff1a+i) as i32]; }
    var gff2_t=t_zeros(2,t,d,1);
    for i in 0..td { gff2_t.data[i as i32]=g_r2[i as i32]; }
    var dff1a_t=t_zeros(2,t,dff,1);
    let w2=t_from_buf(p.off_w2,2,d,dff,1,p.buf); var dw2=t_zeros(2,d,dff,1); var db2=t_zeros(1,d,1,1);
    if !linear_backward(gff2_t,ff1a_t,w2,dw2,db2,dff1a_t) { return 0.0,false; }
    buf_accum_tensor(p.off_w2,dw2,g.buf); buf_accum_tensor(p.off_b2,db2,g.buf);
    for i in 0..tff { g_ff1a[i as i32]=g_ff1a[i as i32]+dff1a_t.data[i as i32]; }
    for i in 0..tff { if c.buf[(c.o_ff1+i) as i32] > 0.0 { g_ff1[i as i32]=g_ff1a[i as i32]; } else { g_ff1[i as i32]=0.0; } }
    var xln2_t=t_zeros(2,t,d,1);
    for i in 0..td { xln2_t.data[i as i32]=c.buf[(c.o_ln2+i) as i32]; }
    var gff1_t=t_zeros(2,t,dff,1);
    for i in 0..tff { gff1_t.data[i as i32]=g_ff1[i as i32]; }
    var dln2_t=t_zeros(2,t,d,1);
    let w1=t_from_buf(p.off_w1,2,dff,d,1,p.buf); var dw1=t_zeros(2,dff,d,1); var db1=t_zeros(1,dff,1,1);
    if !linear_backward(gff1_t,xln2_t,w1,dw1,db1,dln2_t) { return 0.0,false; }
    buf_accum_tensor(p.off_w1,dw1,g.buf); buf_accum_tensor(p.off_b1,db1,g.buf);
    for i in 0..td { g_ln2[i as i32]=g_ln2[i as i32]+dln2_t.data[i as i32]; }

    // LN2 backward
    for r in 0..t {
        let inv = c.buf[(c.o_ln2i+r) as i32];
        let m = c.buf[(c.o_ln2m+r) as i32];
        var sum_dy:f64=0.0; var sum_dy_xh:f64=0.0;
        for j in 0..d {
            let dy = g_ln2[(r*d+j) as i32];
            let xh = (c.buf[(c.o_r1+r*d+j) as i32]-m)*inv;
            g.buf[(g.off_ln2g+j) as i32] = g.buf[(g.off_ln2g+j) as i32] + dy*xh;
            g.buf[(g.off_ln2b+j) as i32] = g.buf[(g.off_ln2b+j) as i32] + dy;
            let dyg = dy * p.buf[(p.off_ln2g+j) as i32];
            sum_dy = sum_dy + dyg; sum_dy_xh = sum_dy_xh + dyg*xh;
        }
        for j in 0..d {
            let dy = g_ln2[(r*d+j) as i32];
            let xh = (c.buf[(c.o_r1+r*d+j) as i32]-m)*inv;
            let dyg = dy * p.buf[(p.off_ln2g+j) as i32];
            g_r1[(r*d+j) as i32] = g_r1[(r*d+j) as i32] + (inv/nf)*(nf*dyg - sum_dy - xh*sum_dy_xh);
        }
    }

    // residual 1
    for i in 0..td { g_x[i as i32]=g_x[i as i32]+g_r1[i as i32]; }
    var gatt_t=t_zeros(2,t,d,1);
    for i in 0..td { gatt_t.data[i as i32]=g_r1[i as i32]; }
    // attention backward
    var ac = AttnCache { t:t,d:d,h:nh,dk:d/nh, off_x:0,off_q:td,off_k:2*td,off_v:3*td,off_att:4*td,off_ctx:4*td+htt, buf:[] };
    for i in 0..td { ac.buf.push(c.buf[(c.att_off_x+i) as i32]); }
    for i in 0..td { ac.buf.push(c.buf[(c.att_off_q+i) as i32]); }
    for i in 0..td { ac.buf.push(c.buf[(c.att_off_k+i) as i32]); }
    for i in 0..td { ac.buf.push(c.buf[(c.att_off_v+i) as i32]); }
    for i in 0..htt { ac.buf.push(c.buf[(c.att_off_att+i) as i32]); }
    for i in 0..td { ac.buf.push(c.buf[(c.att_off_ctx+i) as i32]); }
    var dx_ln1=t_zeros(2,t,d,1);
    let wq=t_from_buf(p.off_wq,2,d,d,1,p.buf); let wk=t_from_buf(p.off_wk,2,d,d,1,p.buf); let wv=t_from_buf(p.off_wv,2,d,d,1,p.buf); let wo=t_from_buf(p.off_wo,2,d,d,1,p.buf);
    var dwq=t_zeros(2,d,d,1); var dbq=t_zeros(1,d,1,1); var dwk=t_zeros(2,d,d,1); var dbk=t_zeros(1,d,1,1); var dwv=t_zeros(2,d,d,1); var dbv=t_zeros(1,d,1,1); var dwo=t_zeros(2,d,d,1); var dbo=t_zeros(1,d,1,1);
    if !attn_backward(gatt_t, ac, wq,wk,wv,wo, dwq,dbq,dwk,dbk,dwv,dbv,dwo,dbo, dx_ln1) { return 0.0,false; }
    buf_accum_tensor(p.off_wq,dwq,g.buf); buf_accum_tensor(p.off_bq,dbq,g.buf); buf_accum_tensor(p.off_wk,dwk,g.buf); buf_accum_tensor(p.off_bk,dbk,g.buf);
    buf_accum_tensor(p.off_wv,dwv,g.buf); buf_accum_tensor(p.off_bv,dbv,g.buf); buf_accum_tensor(p.off_wo,dwo,g.buf); buf_accum_tensor(p.off_bo,dbo,g.buf);
    for i in 0..td { g_ln1[i as i32]=g_ln1[i as i32]+dx_ln1.data[i as i32]; }

    // LN1 backward -> g_x
    for r in 0..t {
        let inv = c.buf[(c.o_ln1i+r) as i32];
        let m = c.buf[(c.o_ln1m+r) as i32];
        var sum_dy:f64=0.0; var sum_dy_xh:f64=0.0;
        for j in 0..d {
            let dy = g_ln1[(r*d+j) as i32];
            let xh = (c.buf[(c.o_x+r*d+j) as i32]-m)*inv;
            g.buf[(g.off_ln1g+j) as i32] = g.buf[(g.off_ln1g+j) as i32] + dy*xh;
            g.buf[(g.off_ln1b+j) as i32] = g.buf[(g.off_ln1b+j) as i32] + dy;
            let dyg = dy * p.buf[(p.off_ln1g+j) as i32];
            sum_dy = sum_dy + dyg; sum_dy_xh = sum_dy_xh + dyg*xh;
        }
        for j in 0..d {
            let dy = g_ln1[(r*d+j) as i32];
            let xh = (c.buf[(c.o_x+r*d+j) as i32]-m)*inv;
            let dyg = dy * p.buf[(p.off_ln1g+j) as i32];
            g_x[(r*d+j) as i32] = g_x[(r*d+j) as i32] + (inv/nf)*(nf*dyg - sum_dy - xh*sum_dy_xh);
        }
    }

    // embedding backward
    for i in 0..t {
        let tok = tokens[i as i32];
        if tok < 0 || tok >= p.vocab { return 0.0,false; }
        for j in 0..d {
            let gg3 = g_x[(i*d+j) as i32];
            g.buf[(g.off_tok + tok*d + j) as i32] = g.buf[(g.off_tok + tok*d + j) as i32] + gg3;
            g.buf[(g.off_pos + i*d + j) as i32] = g.buf[(g.off_pos + i*d + j) as i32] + gg3;
        }
    }

    return loss, true;
}
// SGD on flat TFParams buffer

fn sgd_step_flat(lr:f64, momentum:f64, weight_decay:f64, p: TFParams&, g: TFParams&, v: TFParams&) {
    for i in 0..p.n {
        var gg = g.buf[i as i32];
        if weight_decay != 0.0 { gg = gg + weight_decay * p.buf[i as i32]; }
        var vv = momentum * v.buf[i as i32] + gg;
        v.buf[i as i32] = vv;
        p.buf[i as i32] = p.buf[i as i32] - lr * vv;
    }
}

fn zero_flat(g: TFParams&) { for i in 0..g.n { g.buf[i as i32] = 0.0; } }

fn grad_norm_flat(g: TFParams&) -> f64 {
    var ss:f64=0.0; for i in 0..g.n { let v=g.buf[i as i32]; ss=ss+v*v; } return sqrt(ss);
}

fn clip_grad_flat(g: TFParams&, max_norm:f64) -> f64 {
    let n = grad_norm_flat(g);
    if max_norm > 0.0 && n > max_norm {
        let sc = max_norm / (n + 0.000000000001);
        for i in 0..g.n { g.buf[i as i32] = g.buf[i as i32] * sc; }
    }
    return n;
}

fn load_ckpt(p: TFParams&) {
p.buf[0 as i32]=-0.08076561614871025;
p.buf[1 as i32]=-0.09191879918798805;
p.buf[2 as i32]=-0.006037276424467564;
p.buf[3 as i32]=0.027322102244943382;
p.buf[4 as i32]=-0.047255105897784234;
p.buf[5 as i32]=0.03770683677867055;
p.buf[6 as i32]=0.025990791805088523;
p.buf[7 as i32]=-0.013462599832564592;
p.buf[8 as i32]=0.047431674599647526;
p.buf[9 as i32]=0.016591461841017008;
p.buf[10 as i32]=0.07839918415993452;
p.buf[11 as i32]=-0.08394858846440911;
p.buf[12 as i32]=0.033294553682208065;
p.buf[13 as i32]=-0.03621136946603656;
p.buf[14 as i32]=-0.04809770192950964;
p.buf[15 as i32]=0.07132134689018131;
p.buf[16 as i32]=-0.012750441581010819;
p.buf[17 as i32]=-0.0651261909864843;
p.buf[18 as i32]=-0.0023658523336052895;
p.buf[19 as i32]=0.0824488869868219;
p.buf[20 as i32]=-0.07675878070294857;
p.buf[21 as i32]=-0.09331441400572658;
p.buf[22 as i32]=-0.033559644035995005;
p.buf[23 as i32]=-0.010492668766528369;
p.buf[24 as i32]=0.0554017499089241;
p.buf[25 as i32]=0.024176258686929943;
p.buf[26 as i32]=0.02809202205389738;
p.buf[27 as i32]=-0.0006468788720667362;
p.buf[28 as i32]=-0.09699289835989476;
p.buf[29 as i32]=0.0031217937357723713;
p.buf[30 as i32]=-0.020828536711633205;
p.buf[31 as i32]=0.00767173869535327;
p.buf[32 as i32]=-0.10324736597516786;
p.buf[33 as i32]=0.08148137727201989;
p.buf[34 as i32]=0.07125842748566422;
p.buf[35 as i32]=0.10304524284047657;
p.buf[36 as i32]=-0.08658608412077715;
p.buf[37 as i32]=-0.07008824428682747;
p.buf[38 as i32]=0.014178531225472444;
p.buf[39 as i32]=0.030708235980773577;
p.buf[40 as i32]=0.13231763058987145;
p.buf[41 as i32]=-0.09551707571152673;
p.buf[42 as i32]=-0.019963781098453728;
p.buf[43 as i32]=0.10918627053270898;
p.buf[44 as i32]=-0.015187501568306594;
p.buf[45 as i32]=0.020210074454587088;
p.buf[46 as i32]=0.05332389253240748;
p.buf[47 as i32]=-0.2408135279068757;
p.buf[48 as i32]=0.041889634373813385;
p.buf[49 as i32]=-0.14853472496871636;
p.buf[50 as i32]=-0.12863768987164878;
p.buf[51 as i32]=0.009927311592100009;
p.buf[52 as i32]=0.15368606742931742;
p.buf[53 as i32]=0.07519098639174168;
p.buf[54 as i32]=0.005342763849355274;
p.buf[55 as i32]=0.09630170752952341;
p.buf[56 as i32]=-0.049500493119116466;
p.buf[57 as i32]=0.035046902760551446;
p.buf[58 as i32]=-0.19552438785812754;
p.buf[59 as i32]=-0.19604582439314808;
p.buf[60 as i32]=0.07819149564730855;
p.buf[61 as i32]=-0.16200374634121784;
p.buf[62 as i32]=-0.08746049137679904;
p.buf[63 as i32]=0.22565391485800634;
p.buf[64 as i32]=0.26329010398937014;
p.buf[65 as i32]=0.0008977250054883712;
p.buf[66 as i32]=0.022285648515142368;
p.buf[67 as i32]=-0.217227015742773;
p.buf[68 as i32]=-0.19088872746805624;
p.buf[69 as i32]=0.12611299951778837;
p.buf[70 as i32]=0.05646455506490186;
p.buf[71 as i32]=-0.3067477586063053;
p.buf[72 as i32]=-0.1387318134948966;
p.buf[73 as i32]=-0.027903982855832486;
p.buf[74 as i32]=0.023691620264594496;
p.buf[75 as i32]=0.12780118546803484;
p.buf[76 as i32]=0.1033989730044185;
p.buf[77 as i32]=0.11587554842716802;
p.buf[78 as i32]=0.17252913776679213;
p.buf[79 as i32]=0.0556025738766604;
p.buf[80 as i32]=0.010857241380169854;
p.buf[81 as i32]=-0.18472039525609674;
p.buf[82 as i32]=-0.052767790599445454;
p.buf[83 as i32]=0.12236630934038875;
p.buf[84 as i32]=0.04332723334305744;
p.buf[85 as i32]=0.03908644398164632;
p.buf[86 as i32]=0.3857056311147249;
p.buf[87 as i32]=0.05694432148118437;
p.buf[88 as i32]=0.09960409625931413;
p.buf[89 as i32]=-0.11986569504266704;
p.buf[90 as i32]=-0.1629599681169268;
p.buf[91 as i32]=-0.12156343112231821;
p.buf[92 as i32]=0.0733768694350163;
p.buf[93 as i32]=0.138435323896692;
p.buf[94 as i32]=-0.3393795373697426;
p.buf[95 as i32]=0.2416141444597081;
p.buf[96 as i32]=-0.2489762086051292;
p.buf[97 as i32]=-0.03353498380603711;
p.buf[98 as i32]=0.3559040685155068;
p.buf[99 as i32]=0.029604365588395062;
p.buf[100 as i32]=0.04016661121391807;
p.buf[101 as i32]=-0.2527440510827999;
p.buf[102 as i32]=-0.005669057388970197;
p.buf[103 as i32]=0.12110605747670775;
p.buf[104 as i32]=0.1783483688715797;
p.buf[105 as i32]=-0.043341043430515154;
p.buf[106 as i32]=0.018052306495336342;
p.buf[107 as i32]=0.25707007916123437;
p.buf[108 as i32]=-0.09463036147619555;
p.buf[109 as i32]=0.06441926193060553;
p.buf[110 as i32]=0.06672715779732445;
p.buf[111 as i32]=-0.16492641515138817;
p.buf[112 as i32]=-0.0007905257705958504;
p.buf[113 as i32]=-0.06806338082194144;
p.buf[114 as i32]=0.09052417205843778;
p.buf[115 as i32]=0.09898084689804972;
p.buf[116 as i32]=0.1317999632708236;
p.buf[117 as i32]=-0.10288831315259282;
p.buf[118 as i32]=-0.42568733854817836;
p.buf[119 as i32]=0.23814967365905437;
p.buf[120 as i32]=0.04871687743189335;
p.buf[121 as i32]=0.10517915315136248;
p.buf[122 as i32]=0.27391727769260277;
p.buf[123 as i32]=-0.0798980002147144;
p.buf[124 as i32]=-0.052600453539399995;
p.buf[125 as i32]=0.0339400460950442;
p.buf[126 as i32]=-0.043733512343583435;
p.buf[127 as i32]=-0.22907698010916833;
p.buf[128 as i32]=-0.014391800032709973;
p.buf[129 as i32]=0.24574504099484193;
p.buf[130 as i32]=-0.14093867490949868;
p.buf[131 as i32]=0.015086413513606161;
p.buf[132 as i32]=-0.2291986682776309;
p.buf[133 as i32]=0.08384971881309732;
p.buf[134 as i32]=0.16712793696387965;
p.buf[135 as i32]=-0.14610722643551322;
p.buf[136 as i32]=-0.08123325873711265;
p.buf[137 as i32]=0.06705194484650037;
p.buf[138 as i32]=0.17738435300303765;
p.buf[139 as i32]=0.15461930678923277;
p.buf[140 as i32]=-0.2457133914822749;
p.buf[141 as i32]=-0.05383169840560033;
p.buf[142 as i32]=0.08101675120845356;
p.buf[143 as i32]=-0.14200324547503668;
p.buf[144 as i32]=0.0664955521299882;
p.buf[145 as i32]=-0.023392166759974613;
p.buf[146 as i32]=-0.2052866397349674;
p.buf[147 as i32]=0.13564539806705192;
p.buf[148 as i32]=0.09935747907245081;
p.buf[149 as i32]=0.12296819824173762;
p.buf[150 as i32]=-0.10252801516835633;
p.buf[151 as i32]=0.07151002693423442;
p.buf[152 as i32]=-0.05994714944730423;
p.buf[153 as i32]=-0.1147864341311962;
p.buf[154 as i32]=-0.10782886515235038;
p.buf[155 as i32]=-0.19927437502375034;
p.buf[156 as i32]=0.10962858023213266;
p.buf[157 as i32]=-0.29110015957082314;
p.buf[158 as i32]=0.02590062196795656;
p.buf[159 as i32]=0.29216875056327624;
p.buf[160 as i32]=-0.02170313820242882;
p.buf[161 as i32]=-0.07072094669565558;
p.buf[162 as i32]=-0.019487162865698338;
p.buf[163 as i32]=0.09590514665469528;
p.buf[164 as i32]=0.007418133690953255;
p.buf[165 as i32]=0.01741618486121297;
p.buf[166 as i32]=-0.09591212999075652;
p.buf[167 as i32]=-0.025220370013266803;
p.buf[168 as i32]=0.00582038164138794;
p.buf[169 as i32]=0.07299086386337876;
p.buf[170 as i32]=0.018959212116897106;
p.buf[171 as i32]=0.0041858284734189516;
p.buf[172 as i32]=-0.06662596054375172;
p.buf[173 as i32]=0.02720264093950391;
p.buf[174 as i32]=-0.018995164893567562;
p.buf[175 as i32]=-0.041339457500725985;
p.buf[176 as i32]=0.027920427173376085;
p.buf[177 as i32]=0.03273391583934426;
p.buf[178 as i32]=-0.04273548517376185;
p.buf[179 as i32]=0.008283480163663625;
p.buf[180 as i32]=0.04225905574858189;
p.buf[181 as i32]=0.05786614837124944;
p.buf[182 as i32]=0.09710682351142169;
p.buf[183 as i32]=-0.06162059428170324;
p.buf[184 as i32]=0.004181806743144989;
p.buf[185 as i32]=0.0927054443396628;
p.buf[186 as i32]=-0.07668200302869083;
p.buf[187 as i32]=0.04070466300472617;
p.buf[188 as i32]=-0.031696012988686566;
p.buf[189 as i32]=0.06126751648262144;
p.buf[190 as i32]=0.061862676776945597;
p.buf[191 as i32]=-0.08013192610815167;
p.buf[192 as i32]=-0.07155774161219597;
p.buf[193 as i32]=0.03317202040925622;
p.buf[194 as i32]=0.029066527448594573;
p.buf[195 as i32]=-0.04126378828659654;
p.buf[196 as i32]=-0.04071055762469769;
p.buf[197 as i32]=0.028696265537291765;
p.buf[198 as i32]=0.09497072864323855;
p.buf[199 as i32]=0.08657304970547558;
p.buf[200 as i32]=-0.04386380016803742;
p.buf[201 as i32]=0.010938301030546427;
p.buf[202 as i32]=-0.058391657657921314;
p.buf[203 as i32]=-0.006336015556007624;
p.buf[204 as i32]=0.04138958565890789;
p.buf[205 as i32]=-0.04116062326356769;
p.buf[206 as i32]=-0.06504744496196509;
p.buf[207 as i32]=0.036174234282225375;
p.buf[208 as i32]=0.006638478487730026;
p.buf[209 as i32]=0.014815779123455287;
p.buf[210 as i32]=-0.07071320507675409;
p.buf[211 as i32]=-0.025008387211710215;
p.buf[212 as i32]=0.059015885367989546;
p.buf[213 as i32]=0.0007500422187149525;
p.buf[214 as i32]=0.02274672407656908;
p.buf[215 as i32]=-0.0076963228173553945;
p.buf[216 as i32]=0.040608121454715734;
p.buf[217 as i32]=0.09609153354540467;
p.buf[218 as i32]=-0.017215894348919392;
p.buf[219 as i32]=-0.07034074822440743;
p.buf[220 as i32]=-0.010339135304093361;
p.buf[221 as i32]=-0.028183584939688446;
p.buf[222 as i32]=-0.03969745393842459;
p.buf[223 as i32]=-0.00873567359521985;
p.buf[224 as i32]=0.012332085520029068;
p.buf[225 as i32]=-0.02600302090868354;
p.buf[226 as i32]=0.011215112172067165;
p.buf[227 as i32]=0.056262329872697595;
p.buf[228 as i32]=-0.06625814847648144;
p.buf[229 as i32]=0.050730359274894;
p.buf[230 as i32]=0.04417382348328829;
p.buf[231 as i32]=0.04374877838417888;
p.buf[232 as i32]=0.09706900715827943;
p.buf[233 as i32]=0.016176616493612527;
p.buf[234 as i32]=-0.08677898067981005;
p.buf[235 as i32]=0.07427029898390174;
p.buf[236 as i32]=-0.020555271580815316;
p.buf[237 as i32]=0.04545619981363416;
p.buf[238 as i32]=0.07411260101944209;
p.buf[239 as i32]=0.07155802799388766;
p.buf[240 as i32]=-0.0066070474684238436;
p.buf[241 as i32]=-0.005843217577785254;
p.buf[242 as i32]=-0.07693685088306666;
p.buf[243 as i32]=-0.05175461554899812;
p.buf[244 as i32]=-0.05743231736123562;
p.buf[245 as i32]=0.03619947256520391;
p.buf[246 as i32]=0.03666291553527117;
p.buf[247 as i32]=0.019320218544453385;
p.buf[248 as i32]=-0.09946283251047135;
p.buf[249 as i32]=0.013814399484544992;
p.buf[250 as i32]=0.03171669077128172;
p.buf[251 as i32]=-0.012938664946705104;
p.buf[252 as i32]=-0.018635043874382973;
p.buf[253 as i32]=-0.006624325644224882;
p.buf[254 as i32]=0.06375454608350993;
p.buf[255 as i32]=-0.058790608216077095;
p.buf[256 as i32]=-0.02926217243075371;
p.buf[257 as i32]=0.020845726225525142;
p.buf[258 as i32]=0.08296445067971946;
p.buf[259 as i32]=-0.08187782699242235;
p.buf[260 as i32]=0.086390595510602;
p.buf[261 as i32]=-0.02942098705098033;
p.buf[262 as i32]=0.06629676390439272;
p.buf[263 as i32]=0.06266423789784313;
p.buf[264 as i32]=0.036577787995338444;
p.buf[265 as i32]=0.08123510712757707;
p.buf[266 as i32]=-0.0555093975737691;
p.buf[267 as i32]=-0.06341905603185297;
p.buf[268 as i32]=0.04534220211207867;
p.buf[269 as i32]=0.07255115704610944;
p.buf[270 as i32]=0.04277208242565394;
p.buf[271 as i32]=0.017106845509260893;
p.buf[272 as i32]=0.013330333679914475;
p.buf[273 as i32]=0.03672372261062264;
p.buf[274 as i32]=-0.04602556321769953;
p.buf[275 as i32]=-0.07044153297320009;
p.buf[276 as i32]=0.08290468193590642;
p.buf[277 as i32]=-0.0018500137142837048;
p.buf[278 as i32]=0.06283000726252795;
p.buf[279 as i32]=0.0576614516787231;
p.buf[280 as i32]=-0.02369707077741623;
p.buf[281 as i32]=-0.06472166096791625;
p.buf[282 as i32]=0.04018411170691252;
p.buf[283 as i32]=0.07536208471283318;
p.buf[284 as i32]=-0.0244060043245554;
p.buf[285 as i32]=-0.04168165875598789;
p.buf[286 as i32]=-0.07411921378225088;
p.buf[287 as i32]=0.04387319190427661;
p.buf[288 as i32]=-0.08681903108954431;
p.buf[289 as i32]=0.03656005868688226;
p.buf[290 as i32]=-0.08092959765344859;
p.buf[291 as i32]=0.01770441299304366;
p.buf[292 as i32]=0.04160090871155262;
p.buf[293 as i32]=-0.03094722656533122;
p.buf[294 as i32]=0.09468915928155185;
p.buf[295 as i32]=0.003426850121468306;
p.buf[296 as i32]=-0.04862847328186035;
p.buf[297 as i32]=-0.007606930192559958;
p.buf[298 as i32]=-0.03513954896479845;
p.buf[299 as i32]=0.014922091271728277;
p.buf[300 as i32]=0.005634741112589836;
p.buf[301 as i32]=-0.08062770469114185;
p.buf[302 as i32]=-0.09603189136832953;
p.buf[303 as i32]=0.06886560870334506;
p.buf[304 as i32]=0.06034710630774498;
p.buf[305 as i32]=0.00223339656367898;
p.buf[306 as i32]=-0.04384848270565272;
p.buf[307 as i32]=0.06419453239068389;
p.buf[308 as i32]=-0.06123288236558438;
p.buf[309 as i32]=0.014287130255252124;
p.buf[310 as i32]=0.043972608633339405;
p.buf[311 as i32]=-0.010690201539546251;
p.buf[312 as i32]=0.028989391028881074;
p.buf[313 as i32]=-0.056362350936979055;
p.buf[314 as i32]=0.09700472783297301;
p.buf[315 as i32]=0.0007626726292073727;
p.buf[316 as i32]=0.07327571772038936;
p.buf[317 as i32]=-0.007232537399977446;
p.buf[318 as i32]=-0.080906624160707;
p.buf[319 as i32]=0.017175648640841246;
p.buf[320 as i32]=-0.08206700608134271;
p.buf[321 as i32]=0.07773177335038782;
p.buf[322 as i32]=-0.08696117345243692;
p.buf[323 as i32]=-0.0278522782959044;
p.buf[324 as i32]=0.09248802550137043;
p.buf[325 as i32]=-0.07928781239315869;
p.buf[326 as i32]=0.08145061898976565;
p.buf[327 as i32]=-0.030105963069945577;
p.buf[328 as i32]=-0.013090792298316957;
p.buf[329 as i32]=-0.07032019859179854;
p.buf[330 as i32]=0.02252392452210188;
p.buf[331 as i32]=0.08736991276964545;
p.buf[332 as i32]=0.0956250797957182;
p.buf[333 as i32]=-0.04108233852311969;
p.buf[334 as i32]=-0.0605122109875083;
p.buf[335 as i32]=0.06662923945114017;
p.buf[336 as i32]=0.09708975479006768;
p.buf[337 as i32]=-0.05584739884361625;
p.buf[338 as i32]=-0.017524749971926212;
p.buf[339 as i32]=0.0411672524176538;
p.buf[340 as i32]=0.03764522410929203;
p.buf[341 as i32]=-0.09395354865118861;
p.buf[342 as i32]=-0.05843467097729445;
p.buf[343 as i32]=-0.060002319235354665;
p.buf[344 as i32]=-0.011569462716579437;
p.buf[345 as i32]=-0.08420337354764343;
p.buf[346 as i32]=0.009746898524463178;
p.buf[347 as i32]=-0.0867857293225825;
p.buf[348 as i32]=0.04408785663545132;
p.buf[349 as i32]=-0.08340391470119357;
p.buf[350 as i32]=0.034554424323141576;
p.buf[351 as i32]=0.02278668386861682;
p.buf[352 as i32]=0.03201538696885109;
p.buf[353 as i32]=-0.005297332908958197;
p.buf[354 as i32]=-0.02287441734224558;
p.buf[355 as i32]=-0.05765922898426652;
p.buf[356 as i32]=0.0009171802550554276;
p.buf[357 as i32]=-0.006132197659462691;
p.buf[358 as i32]=-0.0025692475959658624;
p.buf[359 as i32]=-0.09032677980139853;
p.buf[360 as i32]=0.057399815320968633;
p.buf[361 as i32]=0.06687459880486131;
p.buf[362 as i32]=0.0844243822619319;
p.buf[363 as i32]=0.07575058033689858;
p.buf[364 as i32]=0.01936595253646374;
p.buf[365 as i32]=0.05793530242517591;
p.buf[366 as i32]=0.049868232943117624;
p.buf[367 as i32]=0.09394265962764621;
p.buf[368 as i32]=0.05495476350188255;
p.buf[369 as i32]=-0.09030186673626305;
p.buf[370 as i32]=0.004576494358479977;
p.buf[371 as i32]=0.09324029898270965;
p.buf[372 as i32]=-0.02422076426446438;
p.buf[373 as i32]=-0.01138650355860591;
p.buf[374 as i32]=-0.06416722219437361;
p.buf[375 as i32]=0.07920752046629786;
p.buf[376 as i32]=-0.04678964763879776;
p.buf[377 as i32]=-0.07759043192490936;
p.buf[378 as i32]=-0.09527101684361697;
p.buf[379 as i32]=-0.09358194926753641;
p.buf[380 as i32]=-0.07354185320436955;
p.buf[381 as i32]=0.043427256215363745;
p.buf[382 as i32]=0.08217604104429484;
p.buf[383 as i32]=0.06612621946260333;
p.buf[384 as i32]=0.07119963243603707;
p.buf[385 as i32]=0.03156453678384424;
p.buf[386 as i32]=-0.05766346994787455;
p.buf[387 as i32]=0.0329222328029573;
p.buf[388 as i32]=-0.0024963926523923876;
p.buf[389 as i32]=0.05058016451075673;
p.buf[390 as i32]=0.03222916889935732;
p.buf[391 as i32]=0.014121821802109481;
p.buf[392 as i32]=0.0458023339509964;
p.buf[393 as i32]=-0.028493241127580407;
p.buf[394 as i32]=0.0362551836296916;
p.buf[395 as i32]=0.04564026584848762;
p.buf[396 as i32]=-0.050339906290173535;
p.buf[397 as i32]=-0.023076734971255064;
p.buf[398 as i32]=-0.04560345020145178;
p.buf[399 as i32]=0.0781007911078632;
p.buf[400 as i32]=0.03408861681818962;
p.buf[401 as i32]=-0.06016321023926139;
p.buf[402 as i32]=-0.08716389033943416;
p.buf[403 as i32]=-0.0030726560391485694;
p.buf[404 as i32]=0.0181593868881464;
p.buf[405 as i32]=0.07092381240800023;
p.buf[406 as i32]=0.02574956435710192;
p.buf[407 as i32]=0.02017173944041133;
p.buf[408 as i32]=-0.009337179362773895;
p.buf[409 as i32]=0.027880770806223157;
p.buf[410 as i32]=0.027019341103732587;
p.buf[411 as i32]=0.017825184669345618;
p.buf[412 as i32]=0.02756432257592678;
p.buf[413 as i32]=-0.01936597777530551;
p.buf[414 as i32]=0.09062033537775278;
p.buf[415 as i32]=-0.003635822702199221;
p.buf[416 as i32]=0.020007214695215228;
p.buf[417 as i32]=0.0261591793037951;
p.buf[418 as i32]=-0.04157247189432383;
p.buf[419 as i32]=0.09228077894076706;
p.buf[420 as i32]=-0.018387458845973016;
p.buf[421 as i32]=0.046659820992499594;
p.buf[422 as i32]=-0.005804522149264813;
p.buf[423 as i32]=-0.0816527363844216;
p.buf[424 as i32]=0.0038257479667663575;
p.buf[425 as i32]=0.004855578485876322;
p.buf[426 as i32]=0.082459688000381;
p.buf[427 as i32]=0.006365141179412604;
p.buf[428 as i32]=-0.07193976230919362;
p.buf[429 as i32]=-0.029870403837412598;
p.buf[430 as i32]=-0.008890151046216488;
p.buf[431 as i32]=-0.009851444233208896;
p.buf[432 as i32]=-0.09661220088601113;
p.buf[433 as i32]=0.0692853675223887;
p.buf[434 as i32]=-0.08361504469066859;
p.buf[435 as i32]=0.07249205922707916;
p.buf[436 as i32]=0.09852591194212437;
p.buf[437 as i32]=0.05566294612362981;
p.buf[438 as i32]=0.02904029805213213;
p.buf[439 as i32]=0.019872759561985733;
p.buf[440 as i32]=-0.06312807351350784;
p.buf[441 as i32]=0.0903645315207541;
p.buf[442 as i32]=-0.05956366825848818;
p.buf[443 as i32]=0.028636844363063574;
p.buf[444 as i32]=-0.07666588164865971;
p.buf[445 as i32]=0.029339430201798678;
p.buf[446 as i32]=-0.09270058330148459;
p.buf[447 as i32]=-0.09357952075079085;
p.buf[448 as i32]=0.03170961812138558;
p.buf[449 as i32]=0.010078391525894403;
p.buf[450 as i32]=0.09390443619340659;
p.buf[451 as i32]=-0.08744491869583726;
p.buf[452 as i32]=-0.07864078395068647;
p.buf[453 as i32]=0.031667318660765886;
p.buf[454 as i32]=-0.08957071136683226;
p.buf[455 as i32]=-0.09879303248599172;
p.buf[456 as i32]=-0.0480709582567215;
p.buf[457 as i32]=-0.07804964547976852;
p.buf[458 as i32]=-0.05376874525099993;
p.buf[459 as i32]=-0.08899862179532647;
p.buf[460 as i32]=0.0648691188544035;
p.buf[461 as i32]=-0.01444765729829669;
p.buf[462 as i32]=-0.08320476021617651;
p.buf[463 as i32]=0.04488087547942996;
p.buf[464 as i32]=-0.09950120523571969;
p.buf[465 as i32]=-0.07348933657631278;
p.buf[466 as i32]=-0.056896109320223334;
p.buf[467 as i32]=-0.016051883343607187;
p.buf[468 as i32]=0.01936904527246952;
p.buf[469 as i32]=-0.06073355553671718;
p.buf[470 as i32]=-0.017820411734282973;
p.buf[471 as i32]=-0.02095699729397893;
p.buf[472 as i32]=-0.0033283457159996033;
p.buf[473 as i32]=-0.03823485290631652;
p.buf[474 as i32]=-0.07245168555527925;
p.buf[475 as i32]=0.06380420168861747;
p.buf[476 as i32]=0.058445268496871;
p.buf[477 as i32]=-0.015583472978323699;
p.buf[478 as i32]=-0.001624605618417263;
p.buf[479 as i32]=-0.06703495280817151;
p.buf[480 as i32]=0.028328327089548112;
p.buf[481 as i32]=0.008663970325142146;
p.buf[482 as i32]=-0.06397688630968333;
p.buf[483 as i32]=0.02963381176814437;
p.buf[484 as i32]=0.05360886640846729;
p.buf[485 as i32]=-0.05108679560944438;
p.buf[486 as i32]=0.02678021062165499;
p.buf[487 as i32]=0.0853083553723991;
p.buf[488 as i32]=0.07932119965553285;
p.buf[489 as i32]=0.07157038385048509;
p.buf[490 as i32]=0.06951324325054885;
p.buf[491 as i32]=0.05637514879927039;
p.buf[492 as i32]=-0.060860528424382214;
p.buf[493 as i32]=0.06493955152109265;
p.buf[494 as i32]=-0.09301016833633186;
p.buf[495 as i32]=-0.09915732787922026;
p.buf[496 as i32]=0.03181808814406395;
p.buf[497 as i32]=-0.06627052566036583;
p.buf[498 as i32]=0.03962377514690161;
p.buf[499 as i32]=-0.06094081187620759;
p.buf[500 as i32]=0.05192902125418186;
p.buf[501 as i32]=0.011919854301959278;
p.buf[502 as i32]=-0.05960795562714338;
p.buf[503 as i32]=0.04216489074751735;
p.buf[504 as i32]=-0.05635401159524918;
p.buf[505 as i32]=0.0877369144000113;
p.buf[506 as i32]=-0.010326351411640644;
p.buf[507 as i32]=-0.007971571478992702;
p.buf[508 as i32]=-0.05367449261248112;
p.buf[509 as i32]=-0.06551164044067263;
p.buf[510 as i32]=0.048760377801954746;
p.buf[511 as i32]=0.05641780300065875;
p.buf[512 as i32]=-0.042063136907425636;
p.buf[513 as i32]=-0.07620778443399559;
p.buf[514 as i32]=0.04362211939496761;
p.buf[515 as i32]=0.07431742479873264;
p.buf[516 as i32]=0.018700823344366155;
p.buf[517 as i32]=-0.06055810599109891;
p.buf[518 as i32]=-0.054059500172280034;
p.buf[519 as i32]=0.03260185589164796;
p.buf[520 as i32]=0.14434106344944556;
p.buf[521 as i32]=-0.010734936783067705;
p.buf[522 as i32]=-0.0905277755911088;
p.buf[523 as i32]=0.013135117670582381;
p.buf[524 as i32]=0.11625266486934642;
p.buf[525 as i32]=-0.1486634927645404;
p.buf[526 as i32]=0.09666965752063955;
p.buf[527 as i32]=0.025029234992128557;
p.buf[528 as i32]=0.046096681937093965;
p.buf[529 as i32]=-0.09701791839091882;
p.buf[530 as i32]=0.07644167202866387;
p.buf[531 as i32]=-0.15047815187841462;
p.buf[532 as i32]=-0.024389850052978394;
p.buf[533 as i32]=0.04171738597702275;
p.buf[534 as i32]=-0.23185265235863908;
p.buf[535 as i32]=-0.11251688685587075;
p.buf[536 as i32]=-0.10688497996405279;
p.buf[537 as i32]=-0.08329027458034932;
p.buf[538 as i32]=0.16164409642951738;
p.buf[539 as i32]=-0.055310445144133726;
p.buf[540 as i32]=0.012443279837484816;
p.buf[541 as i32]=0.11653857188092043;
p.buf[542 as i32]=0.039556135608945685;
p.buf[543 as i32]=-0.04611013769297081;
p.buf[544 as i32]=-0.07146645036584733;
p.buf[545 as i32]=0.17084806110403544;
p.buf[546 as i32]=-0.10809049880549591;
p.buf[547 as i32]=0.01670841112041131;
p.buf[548 as i32]=0.007526737024011421;
p.buf[549 as i32]=0.038112559838550185;
p.buf[550 as i32]=0.33592109722426927;
p.buf[551 as i32]=0.0008171122531104999;
p.buf[552 as i32]=-0.03192813746457801;
p.buf[553 as i32]=-0.02435345176557948;
p.buf[554 as i32]=0.024545380119857865;
p.buf[555 as i32]=0.08258255684700794;
p.buf[556 as i32]=-0.09833210907993693;
p.buf[557 as i32]=0.11157146347122275;
p.buf[558 as i32]=-0.15831498293687088;
p.buf[559 as i32]=0.11180368164716462;
p.buf[560 as i32]=-0.06283326828175081;
p.buf[561 as i32]=-0.046427119577665925;
p.buf[562 as i32]=0.08220858670097449;
p.buf[563 as i32]=-0.03768229451677056;
p.buf[564 as i32]=0.019168001319144683;
p.buf[565 as i32]=-0.07191155360219519;
p.buf[566 as i32]=0.03993883016828477;
p.buf[567 as i32]=0.10594402734689522;
p.buf[568 as i32]=-0.014753241347155707;
p.buf[569 as i32]=0.036497154334805076;
p.buf[570 as i32]=-0.08890801505150948;
p.buf[571 as i32]=0.003724825369008122;
p.buf[572 as i32]=0.0848256123157576;
p.buf[573 as i32]=-0.07325973665215636;
p.buf[574 as i32]=0.025953650425330804;
p.buf[575 as i32]=-0.025578488062620253;
p.buf[576 as i32]=0.05575245169212552;
p.buf[577 as i32]=-0.0907497384890598;
p.buf[578 as i32]=0.08526135082740456;
p.buf[579 as i32]=-0.07217333051028382;
p.buf[580 as i32]=0.01051930565007821;
p.buf[581 as i32]=0.07631450964893463;
p.buf[582 as i32]=-0.1822143731237272;
p.buf[583 as i32]=-0.05254597787814599;
p.buf[584 as i32]=-0.08339361780390778;
p.buf[585 as i32]=-0.0503778321180511;
p.buf[586 as i32]=0.14290489907574716;
p.buf[587 as i32]=-0.05070668611244827;
p.buf[588 as i32]=0.05445266250299763;
p.buf[589 as i32]=0.18156324176876787;
p.buf[590 as i32]=0.11982009184173886;
p.buf[591 as i32]=0.011233223030279885;
p.buf[592 as i32]=-0.06601599388195498;
p.buf[593 as i32]=0.10028901199601906;
p.buf[594 as i32]=-0.12845577900454785;
p.buf[595 as i32]=-0.04645729649957018;
p.buf[596 as i32]=-0.06720092680032981;
p.buf[597 as i32]=-0.006039456318658829;
p.buf[598 as i32]=0.29977433933269343;
p.buf[599 as i32]=0.005072758719448498;
p.buf[600 as i32]=-0.0348111236955645;
p.buf[601 as i32]=-0.027881270412768257;
p.buf[602 as i32]=0.034824323204365674;
p.buf[603 as i32]=0.03831031174680218;
p.buf[604 as i32]=-0.10421792749649025;
p.buf[605 as i32]=0.08506560833927015;
p.buf[606 as i32]=-0.13669936891773654;
p.buf[607 as i32]=0.0921108785125787;
p.buf[608 as i32]=-0.10364060908146835;
p.buf[609 as i32]=-0.03714677749712285;
p.buf[610 as i32]=0.0663227400483935;
p.buf[611 as i32]=0.008909039283088397;
p.buf[612 as i32]=0.09527909410854202;
p.buf[613 as i32]=0.016793321436994576;
p.buf[614 as i32]=0.023104836239959615;
p.buf[615 as i32]=0.10024510476904176;
p.buf[616 as i32]=-0.003271648862908732;
p.buf[617 as i32]=0.007840012900629698;
p.buf[618 as i32]=-0.09370764661133085;
p.buf[619 as i32]=-0.04498395827212769;
p.buf[620 as i32]=0.16487633443801866;
p.buf[621 as i32]=-0.04947199992790697;
p.buf[622 as i32]=0.0015149137481022454;
p.buf[623 as i32]=-0.005025028118211041;
p.buf[624 as i32]=0.03533501671627164;
p.buf[625 as i32]=0.028736742772161962;
p.buf[626 as i32]=-0.05927456514909864;
p.buf[627 as i32]=-0.08277489170432091;
p.buf[628 as i32]=-0.09894100418314339;
p.buf[629 as i32]=-0.07170633915811778;
p.buf[630 as i32]=-0.02412227625027299;
p.buf[631 as i32]=0.013723470643162728;
p.buf[632 as i32]=0.06904117437079549;
p.buf[633 as i32]=0.05087725389748812;
p.buf[634 as i32]=0.09961495427414775;
p.buf[635 as i32]=0.07150110006332398;
p.buf[636 as i32]=-0.045850378926843405;
p.buf[637 as i32]=0.0652027128264308;
p.buf[638 as i32]=0.019324573781341316;
p.buf[639 as i32]=-0.02916141338646412;
p.buf[640 as i32]=-0.03770908219739795;
p.buf[641 as i32]=-0.07978558447211981;
p.buf[642 as i32]=0.0037816639058291914;
p.buf[643 as i32]=-0.02845009341835976;
p.buf[644 as i32]=-0.00883300444111228;
p.buf[645 as i32]=-0.05991895589977503;
p.buf[646 as i32]=-0.09988328600302339;
p.buf[647 as i32]=-0.025030272826552392;
p.buf[648 as i32]=-0.050608654599636795;
p.buf[649 as i32]=-0.07963742297142745;
p.buf[650 as i32]=0.07851776955649258;
p.buf[651 as i32]=-0.09101241379976273;
p.buf[652 as i32]=0.08771460438147188;
p.buf[653 as i32]=-0.05590084362775088;
p.buf[654 as i32]=0.04841695567592979;
p.buf[655 as i32]=-0.09512105323374272;
p.buf[656 as i32]=0.03610951649025083;
p.buf[657 as i32]=-0.0634281700477004;
p.buf[658 as i32]=-0.01008862452581525;
p.buf[659 as i32]=0.03468312695622444;
p.buf[660 as i32]=-0.059534731414169074;
p.buf[661 as i32]=0.07748516853898764;
p.buf[662 as i32]=-0.0558316164650023;
p.buf[663 as i32]=0.07787810452282429;
p.buf[664 as i32]=-0.007358798664063216;
p.buf[665 as i32]=0.08932175803929568;
p.buf[666 as i32]=-0.09343476565554738;
p.buf[667 as i32]=0.08610219657421113;
p.buf[668 as i32]=-0.05237010484561325;
p.buf[669 as i32]=-0.07938143331557512;
p.buf[670 as i32]=-0.033686894271522765;
p.buf[671 as i32]=0.01467261426150799;
p.buf[672 as i32]=-0.07842036886140705;
p.buf[673 as i32]=0.042915187217295175;
p.buf[674 as i32]=-0.06368450270965696;
p.buf[675 as i32]=-0.010349107533693315;
p.buf[676 as i32]=0.06442622700706124;
p.buf[677 as i32]=0.08012395408004523;
p.buf[678 as i32]=0.017011003848165274;
p.buf[679 as i32]=0.07920519448816776;
p.buf[680 as i32]=0.0008842480368912221;
p.buf[681 as i32]=-0.010928064398467541;
p.buf[682 as i32]=-0.062049536127597095;
p.buf[683 as i32]=-0.061980508267879486;
p.buf[684 as i32]=0.03354759300127626;
p.buf[685 as i32]=-0.09003519881516696;
p.buf[686 as i32]=-0.07914151707664133;
p.buf[687 as i32]=-0.006500381603837014;
p.buf[688 as i32]=0.0018494551070034504;
p.buf[689 as i32]=-0.09447743650525808;
p.buf[690 as i32]=-0.09207066791132093;
p.buf[691 as i32]=-0.05747379884123802;
p.buf[692 as i32]=-0.009368342068046332;
p.buf[693 as i32]=-0.09246280435472727;
p.buf[694 as i32]=-0.00089277857914567;
p.buf[695 as i32]=0.027504463866353038;
p.buf[696 as i32]=-0.017926633637398482;
p.buf[697 as i32]=0.08960212338715792;
p.buf[698 as i32]=-0.057899051625281577;
p.buf[699 as i32]=0.06046090722084046;
p.buf[700 as i32]=0.044729172531515364;
p.buf[701 as i32]=-0.015236407704651357;
p.buf[702 as i32]=0.018882921244949103;
p.buf[703 as i32]=0.06393686346709729;
p.buf[704 as i32]=-0.046573443245142704;
p.buf[705 as i32]=-0.033156090043485166;
p.buf[706 as i32]=-0.027577442396432162;
p.buf[707 as i32]=0.09742892608046533;
p.buf[708 as i32]=0.033772723469883206;
p.buf[709 as i32]=0.014186563156545163;
p.buf[710 as i32]=-0.08259594226256013;
p.buf[711 as i32]=-0.0618737455457449;
p.buf[712 as i32]=-0.07497918782755733;
p.buf[713 as i32]=-0.025426789931952954;
p.buf[714 as i32]=0.07867855308577419;
p.buf[715 as i32]=-0.01530524641275406;
p.buf[716 as i32]=0.05504548335447908;
p.buf[717 as i32]=0.05006254743784666;
p.buf[718 as i32]=-0.0987993703223765;
p.buf[719 as i32]=0.052858128771185876;
p.buf[720 as i32]=-0.07882212055847049;
p.buf[721 as i32]=-0.07949894722551108;
p.buf[722 as i32]=-0.024800773430615666;
p.buf[723 as i32]=0.0315258152782917;
p.buf[724 as i32]=-0.029350039269775155;
p.buf[725 as i32]=0.024455601535737517;
p.buf[726 as i32]=-0.07966709071770312;
p.buf[727 as i32]=0.06821778304874897;
p.buf[728 as i32]=-0.025601783674210312;
p.buf[729 as i32]=0.01631795931607485;
p.buf[730 as i32]=0.07257951823994517;
p.buf[731 as i32]=0.05253621637821198;
p.buf[732 as i32]=0.0879767500795424;
p.buf[733 as i32]=-0.0816688509657979;
p.buf[734 as i32]=-0.0823898077942431;
p.buf[735 as i32]=0.06643406860530376;
p.buf[736 as i32]=0.09332974152639509;
p.buf[737 as i32]=-0.013712306879460812;
p.buf[738 as i32]=-0.08560223327949644;
p.buf[739 as i32]=-0.029969508200883867;
p.buf[740 as i32]=0.015173281822353602;
p.buf[741 as i32]=0.007649730704724789;
p.buf[742 as i32]=0.05280954753980041;
p.buf[743 as i32]=-0.008276858553290368;
p.buf[744 as i32]=0.005736584682017565;
p.buf[745 as i32]=0.05084100980311632;
p.buf[746 as i32]=-0.011065540928393604;
p.buf[747 as i32]=0.09134735614061357;
p.buf[748 as i32]=0.09161257231608033;
p.buf[749 as i32]=-0.015539245493710042;
p.buf[750 as i32]=-0.09810543218627572;
p.buf[751 as i32]=-0.03486778773367405;
p.buf[752 as i32]=0.07646783636882902;
p.buf[753 as i32]=-0.014830592833459378;
p.buf[754 as i32]=-0.08410901920869947;
p.buf[755 as i32]=0.061203453689813614;
p.buf[756 as i32]=-0.006638026144355536;
p.buf[757 as i32]=-0.047003754414618015;
p.buf[758 as i32]=0.0312341189943254;
p.buf[759 as i32]=0.0743832964450121;
p.buf[760 as i32]=0.00042629810050129894;
p.buf[761 as i32]=0.05281887520104647;
p.buf[762 as i32]=0.008108365815132856;
p.buf[763 as i32]=0.08903710842132569;
p.buf[764 as i32]=-0.08634807532653213;
p.buf[765 as i32]=-0.09923540372401476;
p.buf[766 as i32]=-0.053178909514099364;
p.buf[767 as i32]=0.038716964051127435;
p.buf[768 as i32]=0.9988049575196852;
p.buf[769 as i32]=0.9984757851362381;
p.buf[770 as i32]=1.0133492280225433;
p.buf[771 as i32]=0.9963207605764004;
p.buf[772 as i32]=1.0006431800855462;
p.buf[773 as i32]=0.9979953779966393;
p.buf[774 as i32]=0.9823431274487993;
p.buf[775 as i32]=0.9890943542200467;
p.buf[776 as i32]=1.014620201825873;
p.buf[777 as i32]=1.0041563901277726;
p.buf[778 as i32]=0.9992597266780973;
p.buf[779 as i32]=0.9955273269522011;
p.buf[780 as i32]=0.9893072470426689;
p.buf[781 as i32]=0.9885425969728882;
p.buf[782 as i32]=1.0011141566188368;
p.buf[783 as i32]=0.9920180647595258;
p.buf[784 as i32]=0.0005388727047404455;
p.buf[785 as i32]=0.00023978041324639913;
p.buf[786 as i32]=0.0026306284614454655;
p.buf[787 as i32]=-0.0019566287913418932;
p.buf[788 as i32]=0.0003113316896626692;
p.buf[789 as i32]=-0.007691800422768525;
p.buf[790 as i32]=-0.009628195408694896;
p.buf[791 as i32]=-0.005193052290971553;
p.buf[792 as i32]=-0.0012825625149015477;
p.buf[793 as i32]=-0.002710876840561754;
p.buf[794 as i32]=-0.0003220203213160772;
p.buf[795 as i32]=0.005294781818500945;
p.buf[796 as i32]=-0.012644817977969618;
p.buf[797 as i32]=0.015381271323154155;
p.buf[798 as i32]=0.004773294109168263;
p.buf[799 as i32]=-0.008981111354498425;
p.buf[800 as i32]=-0.07699673660780457;
p.buf[801 as i32]=-0.0841620404008463;
p.buf[802 as i32]=-0.003064702394993269;
p.buf[803 as i32]=-0.029441739731142925;
p.buf[804 as i32]=0.08750101614975828;
p.buf[805 as i32]=0.09897132129524668;
p.buf[806 as i32]=-0.0872223468343062;
p.buf[807 as i32]=0.03651010030100607;
p.buf[808 as i32]=0.09618223053854699;
p.buf[809 as i32]=-0.037304840057542296;
p.buf[810 as i32]=-0.03583329649815459;
p.buf[811 as i32]=-0.05831020700561974;
p.buf[812 as i32]=0.07524888666321153;
p.buf[813 as i32]=-0.00711308623103522;
p.buf[814 as i32]=0.08777389997013975;
p.buf[815 as i32]=-0.02944492922056295;
p.buf[816 as i32]=0.0959241777608078;
p.buf[817 as i32]=0.07141513592147385;
p.buf[818 as i32]=-0.08052932675786323;
p.buf[819 as i32]=-0.020865137168308467;
p.buf[820 as i32]=0.0024059752346656336;
p.buf[821 as i32]=0.06705682717976462;
p.buf[822 as i32]=-0.06307235535957118;
p.buf[823 as i32]=0.031721517749031654;
p.buf[824 as i32]=0.0016702207175658752;
p.buf[825 as i32]=0.05766869145851024;
p.buf[826 as i32]=0.05827655807163699;
p.buf[827 as i32]=0.0759446998452292;
p.buf[828 as i32]=0.050375665525550575;
p.buf[829 as i32]=0.04732899031015849;
p.buf[830 as i32]=-0.055071643285623965;
p.buf[831 as i32]=0.044773001973461866;
p.buf[832 as i32]=-0.05823742849515199;
p.buf[833 as i32]=-0.07992977512134157;
p.buf[834 as i32]=-0.041127727802911976;
p.buf[835 as i32]=0.043042223062381965;
p.buf[836 as i32]=0.07212151149845507;
p.buf[837 as i32]=0.0067901686778007245;
p.buf[838 as i32]=0.08913717960510643;
p.buf[839 as i32]=0.051431218409232794;
p.buf[840 as i32]=-0.06038241041260054;
p.buf[841 as i32]=-0.0071547252331614665;
p.buf[842 as i32]=-0.03887996888979663;
p.buf[843 as i32]=0.09331783496201565;
p.buf[844 as i32]=-0.020737132535982333;
p.buf[845 as i32]=-0.07600295150576761;
p.buf[846 as i32]=0.03215829950744819;
p.buf[847 as i32]=0.02621196629358471;
p.buf[848 as i32]=0.0921295277754713;
p.buf[849 as i32]=-0.036196540142159256;
p.buf[850 as i32]=-0.04246601059385912;
p.buf[851 as i32]=0.057955789920389716;
p.buf[852 as i32]=0.04212405911603629;
p.buf[853 as i32]=0.06982196663680827;
p.buf[854 as i32]=-0.055757020703422346;
p.buf[855 as i32]=-0.099324390648023;
p.buf[856 as i32]=-0.07319653638320756;
p.buf[857 as i32]=-0.023734591214960417;
p.buf[858 as i32]=-0.08484222318484132;
p.buf[859 as i32]=-0.08205593957744241;
p.buf[860 as i32]=0.003673801044314767;
p.buf[861 as i32]=-0.09854339346649922;
p.buf[862 as i32]=0.09703396005046132;
p.buf[863 as i32]=0.03374970971333467;
p.buf[864 as i32]=-0.08061023347203228;
p.buf[865 as i32]=-0.06291632861355605;
p.buf[866 as i32]=0.05769406597818614;
p.buf[867 as i32]=-0.07616226659203423;
p.buf[868 as i32]=-0.0868326475320872;
p.buf[869 as i32]=-0.03663411964144986;
p.buf[870 as i32]=0.04504595693369439;
p.buf[871 as i32]=0.02722372738511424;
p.buf[872 as i32]=0.04673101464360065;
p.buf[873 as i32]=0.01936038350159283;
p.buf[874 as i32]=-0.08351949937433194;
p.buf[875 as i32]=-0.07783635692525358;
p.buf[876 as i32]=0.02344831612006855;
p.buf[877 as i32]=-0.013353686457505577;
p.buf[878 as i32]=-0.07971877246802171;
p.buf[879 as i32]=-0.09702649309533035;
p.buf[880 as i32]=-0.01440089741720864;
p.buf[881 as i32]=-0.0892460475143193;
p.buf[882 as i32]=0.05010913956983729;
p.buf[883 as i32]=0.04696929953048849;
p.buf[884 as i32]=-0.0313473770499441;
p.buf[885 as i32]=0.09071878363341931;
p.buf[886 as i32]=0.02882958745447655;
p.buf[887 as i32]=-0.0871787994004478;
p.buf[888 as i32]=0.0919947472134704;
p.buf[889 as i32]=0.07315921973662422;
p.buf[890 as i32]=0.035437634052503615;
p.buf[891 as i32]=-0.061400270772305386;
p.buf[892 as i32]=-0.004693872870275488;
p.buf[893 as i32]=0.07638953408355485;
p.buf[894 as i32]=0.02071229722541934;
p.buf[895 as i32]=0.019124110413474435;
p.buf[896 as i32]=-0.09388576641203693;
p.buf[897 as i32]=-0.08072552867607119;
p.buf[898 as i32]=-0.01882027475142103;
p.buf[899 as i32]=-0.0027101194775195955;
p.buf[900 as i32]=0.09302796702001957;
p.buf[901 as i32]=-0.051167952143932514;
p.buf[902 as i32]=0.08332220852106419;
p.buf[903 as i32]=0.07050351459003298;
p.buf[904 as i32]=0.0680645068713744;
p.buf[905 as i32]=0.024358596889435917;
p.buf[906 as i32]=0.04399620007793971;
p.buf[907 as i32]=-0.007860673563001947;
p.buf[908 as i32]=-0.013281108393261297;
p.buf[909 as i32]=-0.05868015179255797;
p.buf[910 as i32]=0.08796047069680589;
p.buf[911 as i32]=0.0634421677128433;
p.buf[912 as i32]=0.03319631523687971;
p.buf[913 as i32]=0.08993700681564101;
p.buf[914 as i32]=0.07081819434847246;
p.buf[915 as i32]=0.026091146325918052;
p.buf[916 as i32]=0.011988267106903813;
p.buf[917 as i32]=0.07608564177324767;
p.buf[918 as i32]=0.039816022724330234;
p.buf[919 as i32]=0.014275739579904991;
p.buf[920 as i32]=0.060435436716042304;
p.buf[921 as i32]=0.05968130002327497;
p.buf[922 as i32]=-0.0850349423281783;
p.buf[923 as i32]=-0.09486205537934048;
p.buf[924 as i32]=0.05843697850573135;
p.buf[925 as i32]=0.015048065582821133;
p.buf[926 as i32]=0.08078529619664132;
p.buf[927 as i32]=0.007838377496403022;
p.buf[928 as i32]=-0.06571700359745761;
p.buf[929 as i32]=0.05674676580410919;
p.buf[930 as i32]=-0.024499400770756217;
p.buf[931 as i32]=0.06288710987707322;
p.buf[932 as i32]=-0.008842272583345967;
p.buf[933 as i32]=0.05819478202838458;
p.buf[934 as i32]=0.02632109886233448;
p.buf[935 as i32]=0.013363963520481355;
p.buf[936 as i32]=0.09148825330225903;
p.buf[937 as i32]=0.037495843422840305;
p.buf[938 as i32]=-0.09886981481506743;
p.buf[939 as i32]=0.0579834839094081;
p.buf[940 as i32]=-0.051359602512430054;
p.buf[941 as i32]=-0.07042261810056291;
p.buf[942 as i32]=-0.08989107647907059;
p.buf[943 as i32]=0.07975283163543115;
p.buf[944 as i32]=0.07053912414899029;
p.buf[945 as i32]=0.09857042938649806;
p.buf[946 as i32]=0.06704383154086113;
p.buf[947 as i32]=0.08012876603177033;
p.buf[948 as i32]=-0.0897597433514494;
p.buf[949 as i32]=0.08774070464906453;
p.buf[950 as i32]=-0.06358360852714103;
p.buf[951 as i32]=0.09256349579810456;
p.buf[952 as i32]=0.018005697020469225;
p.buf[953 as i32]=0.07082867188699962;
p.buf[954 as i32]=0.008876392844296964;
p.buf[955 as i32]=-0.02957786213727604;
p.buf[956 as i32]=-0.05912553898000274;
p.buf[957 as i32]=-0.08151151789002228;
p.buf[958 as i32]=0.09844283538477601;
p.buf[959 as i32]=-0.06646321115028217;
p.buf[960 as i32]=0.0644573688115742;
p.buf[961 as i32]=-0.041397706502258005;
p.buf[962 as i32]=0.09075647277830946;
p.buf[963 as i32]=0.08452369603188299;
p.buf[964 as i32]=-0.07909918853414728;
p.buf[965 as i32]=-0.056185399189132075;
p.buf[966 as i32]=-0.06850316275667369;
p.buf[967 as i32]=-0.017246479050605584;
p.buf[968 as i32]=-0.004768838854267385;
p.buf[969 as i32]=-0.09535193819594266;
p.buf[970 as i32]=0.05587142191450591;
p.buf[971 as i32]=0.07058854489680834;
p.buf[972 as i32]=-0.06612197200882036;
p.buf[973 as i32]=-0.006230199674640099;
p.buf[974 as i32]=0.06031343686397392;
p.buf[975 as i32]=0.028555067249495733;
p.buf[976 as i32]=-0.020946652176239554;
p.buf[977 as i32]=-0.019976254668566052;
p.buf[978 as i32]=0.0576923691269362;
p.buf[979 as i32]=0.07686033518088155;
p.buf[980 as i32]=-0.0614604194041695;
p.buf[981 as i32]=-0.04134099100885435;
p.buf[982 as i32]=-0.10081343426634003;
p.buf[983 as i32]=-0.08679070125192993;
p.buf[984 as i32]=-0.039730800269309814;
p.buf[985 as i32]=0.08739096907755131;
p.buf[986 as i32]=-0.039599120241266404;
p.buf[987 as i32]=0.08004996442566131;
p.buf[988 as i32]=-0.07911601951097127;
p.buf[989 as i32]=-0.09027782243658689;
p.buf[990 as i32]=-0.023715961770053525;
p.buf[991 as i32]=0.0061348035832778855;
p.buf[992 as i32]=-0.02283101300981964;
p.buf[993 as i32]=-0.09935908366588647;
p.buf[994 as i32]=-0.08457678099546606;
p.buf[995 as i32]=0.03613526171562426;
p.buf[996 as i32]=-0.09184369372116856;
p.buf[997 as i32]=-0.0007669813624586779;
p.buf[998 as i32]=-0.059067351883466776;
p.buf[999 as i32]=-0.008686258269533871;
p.buf[1000 as i32]=0.09343359534193903;
p.buf[1001 as i32]=-0.06264141298324462;
p.buf[1002 as i32]=0.014998381510724024;
p.buf[1003 as i32]=-0.02445860536693253;
p.buf[1004 as i32]=0.06871478969783765;
p.buf[1005 as i32]=-0.0593538388167489;
p.buf[1006 as i32]=0.06796313734663974;
p.buf[1007 as i32]=0.07113612159739421;
p.buf[1008 as i32]=0.039352298529366656;
p.buf[1009 as i32]=0.021336420216706797;
p.buf[1010 as i32]=0.02106720955533595;
p.buf[1011 as i32]=0.08439259882973986;
p.buf[1012 as i32]=0.08269378953134816;
p.buf[1013 as i32]=0.04913818208674975;
p.buf[1014 as i32]=0.012033560360097437;
p.buf[1015 as i32]=-0.05548190678348642;
p.buf[1016 as i32]=-0.09022590412358952;
p.buf[1017 as i32]=-0.06254896247154537;
p.buf[1018 as i32]=-0.032136762718129264;
p.buf[1019 as i32]=-0.02293553121521758;
p.buf[1020 as i32]=-0.013183470609223672;
p.buf[1021 as i32]=0.06399988311694539;
p.buf[1022 as i32]=0.07568955039581143;
p.buf[1023 as i32]=-0.05945272304413638;
p.buf[1024 as i32]=-0.027821932953768055;
p.buf[1025 as i32]=0.0028837120330940983;
p.buf[1026 as i32]=0.017657486576903653;
p.buf[1027 as i32]=0.08631362952435556;
p.buf[1028 as i32]=0.09566131724953225;
p.buf[1029 as i32]=-0.035229710977784295;
p.buf[1030 as i32]=0.06514700213849796;
p.buf[1031 as i32]=-0.06116474971367473;
p.buf[1032 as i32]=-0.08764566703571795;
p.buf[1033 as i32]=0.08452727003297457;
p.buf[1034 as i32]=0.06115170992291859;
p.buf[1035 as i32]=-0.09366610280766008;
p.buf[1036 as i32]=0.004207885612726836;
p.buf[1037 as i32]=-0.0759535452855009;
p.buf[1038 as i32]=-0.07048688220895441;
p.buf[1039 as i32]=0.05967562234408598;
p.buf[1040 as i32]=-0.042016988468889974;
p.buf[1041 as i32]=-0.018308707147723032;
p.buf[1042 as i32]=-0.09336138989671006;
p.buf[1043 as i32]=-0.022796095851929616;
p.buf[1044 as i32]=0.04419594952905578;
p.buf[1045 as i32]=0.07039479916662889;
p.buf[1046 as i32]=0.02932831398601804;
p.buf[1047 as i32]=-0.07281381747245745;
p.buf[1048 as i32]=-0.10010110835296315;
p.buf[1049 as i32]=0.09198792567124696;
p.buf[1050 as i32]=-0.020248933315142475;
p.buf[1051 as i32]=-0.009415848747888762;
p.buf[1052 as i32]=0.04464685755922722;
p.buf[1053 as i32]=0.009717336714725437;
p.buf[1054 as i32]=0.029204467633941168;
p.buf[1055 as i32]=-0.0647033178495845;
p.buf[1056 as i32]=0.0026393071623331374;
p.buf[1057 as i32]=0.00318580569929603;
p.buf[1058 as i32]=-0.00803955956161865;
p.buf[1059 as i32]=-0.0034819421075495795;
p.buf[1060 as i32]=-0.002112514940942553;
p.buf[1061 as i32]=0.004267175495610661;
p.buf[1062 as i32]=0.007810713570395794;
p.buf[1063 as i32]=0.0031692314457937567;
p.buf[1064 as i32]=-0.0015517521227161391;
p.buf[1065 as i32]=-0.0008399659841252597;
p.buf[1066 as i32]=-0.0005427623512049545;
p.buf[1067 as i32]=-0.0034275180736629577;
p.buf[1068 as i32]=0.0012934964189968768;
p.buf[1069 as i32]=0.0008437392362423092;
p.buf[1070 as i32]=-0.0007111255531000385;
p.buf[1071 as i32]=-0.0023858675978579423;
p.buf[1072 as i32]=0.03120954957374345;
p.buf[1073 as i32]=0.0175378125284854;
p.buf[1074 as i32]=-0.006015661168022862;
p.buf[1075 as i32]=-0.057389923472122795;
p.buf[1076 as i32]=0.05874366323226213;
p.buf[1077 as i32]=0.029848881082340416;
p.buf[1078 as i32]=-0.048709896914381635;
p.buf[1079 as i32]=-0.03732462587716855;
p.buf[1080 as i32]=-0.0763270077080718;
p.buf[1081 as i32]=-0.060355906600008655;
p.buf[1082 as i32]=-0.09996252924902924;
p.buf[1083 as i32]=0.04978242361354393;
p.buf[1084 as i32]=0.09840475440296845;
p.buf[1085 as i32]=0.0019042186700433676;
p.buf[1086 as i32]=-0.041061743757232504;
p.buf[1087 as i32]=-0.07543636449820233;
p.buf[1088 as i32]=0.05111161826666569;
p.buf[1089 as i32]=0.04041500581606279;
p.buf[1090 as i32]=-0.021469863554240444;
p.buf[1091 as i32]=0.0281825431439654;
p.buf[1092 as i32]=0.04378478721243855;
p.buf[1093 as i32]=0.04717435350124854;
p.buf[1094 as i32]=-0.07670295188886128;
p.buf[1095 as i32]=-0.04763774153267388;
p.buf[1096 as i32]=0.07549279046000909;
p.buf[1097 as i32]=-0.021782204822219656;
p.buf[1098 as i32]=0.06920172918743632;
p.buf[1099 as i32]=0.015541760102810545;
p.buf[1100 as i32]=0.021695286352967;
p.buf[1101 as i32]=-0.030353402477705505;
p.buf[1102 as i32]=-0.07464648382569031;
p.buf[1103 as i32]=0.06353631572470424;
p.buf[1104 as i32]=-0.09363998263841107;
p.buf[1105 as i32]=-0.07156739347413095;
p.buf[1106 as i32]=0.06653977119458972;
p.buf[1107 as i32]=0.04265290944694604;
p.buf[1108 as i32]=0.041620510095052;
p.buf[1109 as i32]=-0.005586715055532892;
p.buf[1110 as i32]=0.09301161736756029;
p.buf[1111 as i32]=0.09036581082170304;
p.buf[1112 as i32]=0.07990655055843363;
p.buf[1113 as i32]=0.020653780657944095;
p.buf[1114 as i32]=-0.030379624999662885;
p.buf[1115 as i32]=-0.047865867449736456;
p.buf[1116 as i32]=-0.0526533709450594;
p.buf[1117 as i32]=-0.026498254595302768;
p.buf[1118 as i32]=-0.04079954889935158;
p.buf[1119 as i32]=-0.010421056914702149;
p.buf[1120 as i32]=-0.06672722735291582;
p.buf[1121 as i32]=-0.031870263250004034;
p.buf[1122 as i32]=-0.031705242195632276;
p.buf[1123 as i32]=-0.013566876821651535;
p.buf[1124 as i32]=-0.054129658527677704;
p.buf[1125 as i32]=0.09657104411292596;
p.buf[1126 as i32]=-0.01107150441172017;
p.buf[1127 as i32]=-0.04479459885544341;
p.buf[1128 as i32]=-0.08873519707933826;
p.buf[1129 as i32]=0.05682407917521249;
p.buf[1130 as i32]=-0.09706120565017899;
p.buf[1131 as i32]=0.0951388067786519;
p.buf[1132 as i32]=-0.06918599535997519;
p.buf[1133 as i32]=0.06731367934329249;
p.buf[1134 as i32]=-0.0091329012046081;
p.buf[1135 as i32]=0.0258080716374321;
p.buf[1136 as i32]=0.05801822938108114;
p.buf[1137 as i32]=0.0801118571280418;
p.buf[1138 as i32]=0.06103840572723914;
p.buf[1139 as i32]=0.09152986627559857;
p.buf[1140 as i32]=-0.014085923769454823;
p.buf[1141 as i32]=-0.044373425254475005;
p.buf[1142 as i32]=-0.044272917508452296;
p.buf[1143 as i32]=0.030021216578390613;
p.buf[1144 as i32]=0.09302365994118565;
p.buf[1145 as i32]=-0.09549480255462646;
p.buf[1146 as i32]=-0.028323168279467723;
p.buf[1147 as i32]=0.07012001232190172;
p.buf[1148 as i32]=0.017291380346051457;
p.buf[1149 as i32]=-0.08068732508975592;
p.buf[1150 as i32]=-0.04749983069921645;
p.buf[1151 as i32]=-0.052325380306431656;
p.buf[1152 as i32]=0.07248311191599702;
p.buf[1153 as i32]=0.015776339430142602;
p.buf[1154 as i32]=-0.027367349328411887;
p.buf[1155 as i32]=-0.07203061496446642;
p.buf[1156 as i32]=-0.00664191547471212;
p.buf[1157 as i32]=0.015171240928494865;
p.buf[1158 as i32]=-0.004697452083967059;
p.buf[1159 as i32]=-0.08407377850987843;
p.buf[1160 as i32]=0.01569586843809072;
p.buf[1161 as i32]=-0.07649140474784576;
p.buf[1162 as i32]=-0.029588843850675388;
p.buf[1163 as i32]=-0.04870505831655326;
p.buf[1164 as i32]=-0.026180983063198403;
p.buf[1165 as i32]=0.07351136264101246;
p.buf[1166 as i32]=0.05908911649477551;
p.buf[1167 as i32]=-0.023103044915941093;
p.buf[1168 as i32]=0.08789237761720524;
p.buf[1169 as i32]=-0.07859910960085384;
p.buf[1170 as i32]=-0.05946407860172448;
p.buf[1171 as i32]=0.0586749167936093;
p.buf[1172 as i32]=0.08704215896230015;
p.buf[1173 as i32]=0.046643054650295473;
p.buf[1174 as i32]=-0.09407186764069082;
p.buf[1175 as i32]=0.07643355356782365;
p.buf[1176 as i32]=-0.034142563759488403;
p.buf[1177 as i32]=0.04420671009465956;
p.buf[1178 as i32]=0.027849702709382602;
p.buf[1179 as i32]=-0.03955854606792476;
p.buf[1180 as i32]=0.0984778028902332;
p.buf[1181 as i32]=0.041340734909821104;
p.buf[1182 as i32]=0.06086196564436008;
p.buf[1183 as i32]=-0.05573424920919158;
p.buf[1184 as i32]=0.027247560963123172;
p.buf[1185 as i32]=-0.043380457709476634;
p.buf[1186 as i32]=0.0008368999413894986;
p.buf[1187 as i32]=-0.060846892937442214;
p.buf[1188 as i32]=-0.08176972808854947;
p.buf[1189 as i32]=0.018091241783650375;
p.buf[1190 as i32]=-0.08744405154668802;
p.buf[1191 as i32]=0.011948640238545713;
p.buf[1192 as i32]=0.055430821828702084;
p.buf[1193 as i32]=0.0725979419884976;
p.buf[1194 as i32]=-0.07404632469067855;
p.buf[1195 as i32]=-0.059097413200994584;
p.buf[1196 as i32]=-0.042437388487742554;
p.buf[1197 as i32]=-0.02803887415514998;
p.buf[1198 as i32]=-0.06317802873596434;
p.buf[1199 as i32]=0.0417134883065039;
p.buf[1200 as i32]=-0.09234357897340559;
p.buf[1201 as i32]=-0.012849196210867919;
p.buf[1202 as i32]=-0.04811781702727533;
p.buf[1203 as i32]=-0.04743008180491657;
p.buf[1204 as i32]=-0.00751942269609581;
p.buf[1205 as i32]=-0.02785722363786531;
p.buf[1206 as i32]=-0.046897495201351266;
p.buf[1207 as i32]=0.05350067929791997;
p.buf[1208 as i32]=0.034671968564971664;
p.buf[1209 as i32]=-0.04483918156837264;
p.buf[1210 as i32]=-0.07705032257786996;
p.buf[1211 as i32]=0.006625325914203117;
p.buf[1212 as i32]=0.010267349474800798;
p.buf[1213 as i32]=-0.08836318675139168;
p.buf[1214 as i32]=-0.028078335812555633;
p.buf[1215 as i32]=0.058922777222387736;
p.buf[1216 as i32]=-0.09626809895733467;
p.buf[1217 as i32]=0.05837379649807598;
p.buf[1218 as i32]=-0.04922254964906238;
p.buf[1219 as i32]=-0.07501144743071574;
p.buf[1220 as i32]=0.0797418202274993;
p.buf[1221 as i32]=0.09769506746969897;
p.buf[1222 as i32]=-0.07688040126597319;
p.buf[1223 as i32]=-0.0908685595918706;
p.buf[1224 as i32]=0.0432743330542472;
p.buf[1225 as i32]=0.0510129555198775;
p.buf[1226 as i32]=-0.08292619457102886;
p.buf[1227 as i32]=0.05627626461884879;
p.buf[1228 as i32]=-0.06506420687067896;
p.buf[1229 as i32]=-0.0838674916527044;
p.buf[1230 as i32]=0.029742295153127287;
p.buf[1231 as i32]=0.048317763592823235;
p.buf[1232 as i32]=0.008406289013410036;
p.buf[1233 as i32]=0.07069449363236102;
p.buf[1234 as i32]=0.05048426829295545;
p.buf[1235 as i32]=-0.023274236779765832;
p.buf[1236 as i32]=-0.02268500448349506;
p.buf[1237 as i32]=0.005727996003244839;
p.buf[1238 as i32]=0.038998661067395156;
p.buf[1239 as i32]=0.08585353465928379;
p.buf[1240 as i32]=-0.008040368385914938;
p.buf[1241 as i32]=0.019610844220504405;
p.buf[1242 as i32]=-0.01885447811288277;
p.buf[1243 as i32]=0.006835624090546584;
p.buf[1244 as i32]=0.03463668781136215;
p.buf[1245 as i32]=0.07816879328246762;
p.buf[1246 as i32]=0.000438936862661163;
p.buf[1247 as i32]=0.058310974789567954;
p.buf[1248 as i32]=-0.051115508380431045;
p.buf[1249 as i32]=0.05116692821708503;
p.buf[1250 as i32]=0.010698058108759746;
p.buf[1251 as i32]=0.01223568528073251;
p.buf[1252 as i32]=0.08797662369356685;
p.buf[1253 as i32]=0.006236688338964107;
p.buf[1254 as i32]=0.0023977354236205113;
p.buf[1255 as i32]=0.004582506992825066;
p.buf[1256 as i32]=-0.06087289966318488;
p.buf[1257 as i32]=0.08323099404563289;
p.buf[1258 as i32]=-0.01839423556554209;
p.buf[1259 as i32]=0.10025258744272027;
p.buf[1260 as i32]=-0.0023378850897684328;
p.buf[1261 as i32]=0.03203489686922889;
p.buf[1262 as i32]=-0.06870479352029535;
p.buf[1263 as i32]=-0.04998236394009143;
p.buf[1264 as i32]=0.0032972319990435687;
p.buf[1265 as i32]=0.035057760525074276;
p.buf[1266 as i32]=0.06010855252939153;
p.buf[1267 as i32]=-0.0264450956661585;
p.buf[1268 as i32]=-0.019282096067503213;
p.buf[1269 as i32]=-0.014199242597887211;
p.buf[1270 as i32]=-0.041253542709437;
p.buf[1271 as i32]=0.04193760983747221;
p.buf[1272 as i32]=0.06329691328903889;
p.buf[1273 as i32]=-0.09900534989470494;
p.buf[1274 as i32]=-0.044530321354736446;
p.buf[1275 as i32]=-0.03213289911477222;
p.buf[1276 as i32]=0.08360426489495404;
p.buf[1277 as i32]=0.03219384316501233;
p.buf[1278 as i32]=0.03658973023994884;
p.buf[1279 as i32]=0.08274576465444311;
p.buf[1280 as i32]=-0.051529898171630006;
p.buf[1281 as i32]=-0.06887716345654223;
p.buf[1282 as i32]=0.06654275800737416;
p.buf[1283 as i32]=-0.05394900354567591;
p.buf[1284 as i32]=-0.003567621772716129;
p.buf[1285 as i32]=0.07064515230045418;
p.buf[1286 as i32]=-0.08072663879121846;
p.buf[1287 as i32]=0.021463248390194062;
p.buf[1288 as i32]=0.04140955332524973;
p.buf[1289 as i32]=0.05762841755791777;
p.buf[1290 as i32]=0.04869092131692068;
p.buf[1291 as i32]=0.09786671906123494;
p.buf[1292 as i32]=0.08280266833652773;
p.buf[1293 as i32]=0.011961331259963334;
p.buf[1294 as i32]=0.028854513985190157;
p.buf[1295 as i32]=0.020026670511377777;
p.buf[1296 as i32]=0.05617289980665776;
p.buf[1297 as i32]=0.012177041366562773;
p.buf[1298 as i32]=-0.08184177244633899;
p.buf[1299 as i32]=-0.0021795431336135646;
p.buf[1300 as i32]=-0.02357212429507756;
p.buf[1301 as i32]=-0.07887930812227836;
p.buf[1302 as i32]=0.07304401787135356;
p.buf[1303 as i32]=0.08777366153547099;
p.buf[1304 as i32]=0.023547473766561883;
p.buf[1305 as i32]=-0.07958319944007773;
p.buf[1306 as i32]=-0.062369263995486375;
p.buf[1307 as i32]=-0.07472434335569343;
p.buf[1308 as i32]=-0.0842702081654365;
p.buf[1309 as i32]=0.06112341270850071;
p.buf[1310 as i32]=-0.04065272519715051;
p.buf[1311 as i32]=-0.0466892500214775;
p.buf[1312 as i32]=0.040894531554922085;
p.buf[1313 as i32]=-0.03432752331963878;
p.buf[1314 as i32]=-0.09856326284034607;
p.buf[1315 as i32]=0.08714138052557203;
p.buf[1316 as i32]=0.0965178937477149;
p.buf[1317 as i32]=-0.013614365511865515;
p.buf[1318 as i32]=0.02238060795748743;
p.buf[1319 as i32]=-0.012791547020543552;
p.buf[1320 as i32]=-0.0008573776845024943;
p.buf[1321 as i32]=-0.06770183911063421;
p.buf[1322 as i32]=-0.04129988002160483;
p.buf[1323 as i32]=0.09330259842036007;
p.buf[1324 as i32]=-0.022725506498620478;
p.buf[1325 as i32]=-0.08563335114372783;
p.buf[1326 as i32]=-0.08834288587891287;
p.buf[1327 as i32]=0.035885838047290675;
p.buf[1328 as i32]=-2.5537612447945817e-19;
p.buf[1329 as i32]=2.506966920486759e-19;
p.buf[1330 as i32]=9.97575003354477e-20;
p.buf[1331 as i32]=7.788299809872791e-20;
p.buf[1332 as i32]=-1.2344635116572239e-19;
p.buf[1333 as i32]=3.288569395090222e-20;
p.buf[1334 as i32]=-1.454169527017564e-19;
p.buf[1335 as i32]=-2.474131004139863e-19;
p.buf[1336 as i32]=-8.957735507690028e-20;
p.buf[1337 as i32]=-2.19083988009768e-19;
p.buf[1338 as i32]=-4.0456170553179483e-20;
p.buf[1339 as i32]=-3.59126364133224e-20;
p.buf[1340 as i32]=-3.565954203683357e-20;
p.buf[1341 as i32]=-1.945827751367494e-20;
p.buf[1342 as i32]=-1.045362575316215e-19;
p.buf[1343 as i32]=4.2634290853136716e-20;
p.buf[1344 as i32]=-0.06711711380139548;
p.buf[1345 as i32]=-0.058949671225548485;
p.buf[1346 as i32]=0.007660980582293281;
p.buf[1347 as i32]=-0.08523510787161674;
p.buf[1348 as i32]=0.01419335042510632;
p.buf[1349 as i32]=-0.03172442963825106;
p.buf[1350 as i32]=0.0020171960941992237;
p.buf[1351 as i32]=0.06746795170077168;
p.buf[1352 as i32]=-0.052874257269542556;
p.buf[1353 as i32]=-0.08869862983842364;
p.buf[1354 as i32]=0.04413627502576928;
p.buf[1355 as i32]=-0.04648062173478647;
p.buf[1356 as i32]=-0.054768691913187104;
p.buf[1357 as i32]=-0.0012740854364157808;
p.buf[1358 as i32]=0.02141939857411897;
p.buf[1359 as i32]=0.06673811791286752;
p.buf[1360 as i32]=0.02203682553118088;
p.buf[1361 as i32]=0.02364986279774035;
p.buf[1362 as i32]=0.03133678378733361;
p.buf[1363 as i32]=0.08044119790162;
p.buf[1364 as i32]=0.11234781144052845;
p.buf[1365 as i32]=0.07075043064877011;
p.buf[1366 as i32]=-0.13742329156520322;
p.buf[1367 as i32]=0.04010302881873321;
p.buf[1368 as i32]=-0.06792341301752837;
p.buf[1369 as i32]=0.11863796196294656;
p.buf[1370 as i32]=0.1166470958024836;
p.buf[1371 as i32]=-0.049861935730014496;
p.buf[1372 as i32]=-0.0008282104844854317;
p.buf[1373 as i32]=0.057096032405544464;
p.buf[1374 as i32]=-0.09356270824918898;
p.buf[1375 as i32]=0.05799446059963493;
p.buf[1376 as i32]=0.08360587214230575;
p.buf[1377 as i32]=-0.0595820487465518;
p.buf[1378 as i32]=-0.07308332442144579;
p.buf[1379 as i32]=0.041711982212970206;
p.buf[1380 as i32]=-0.017725218601277848;
p.buf[1381 as i32]=-0.03325960705868932;
p.buf[1382 as i32]=-0.02890061068724709;
p.buf[1383 as i32]=-0.05862307590067734;
p.buf[1384 as i32]=0.04655376418517236;
p.buf[1385 as i32]=0.02626719868980417;
p.buf[1386 as i32]=-0.07992326304410727;
p.buf[1387 as i32]=-0.028148358578134514;
p.buf[1388 as i32]=-0.05915435250742735;
p.buf[1389 as i32]=0.041419721390247945;
p.buf[1390 as i32]=0.07040299286619114;
p.buf[1391 as i32]=0.00740181680376467;
p.buf[1392 as i32]=-0.005214907843109542;
p.buf[1393 as i32]=-0.029785647183149386;
p.buf[1394 as i32]=0.009934116343172447;
p.buf[1395 as i32]=-0.11317387671687025;
p.buf[1396 as i32]=0.021740879086179835;
p.buf[1397 as i32]=-0.07977974174285654;
p.buf[1398 as i32]=0.016835162903753198;
p.buf[1399 as i32]=-0.005200510279242249;
p.buf[1400 as i32]=-0.10326960120777338;
p.buf[1401 as i32]=-0.0759290553233819;
p.buf[1402 as i32]=0.1015979292796225;
p.buf[1403 as i32]=0.06955726380677425;
p.buf[1404 as i32]=0.09176620421093107;
p.buf[1405 as i32]=0.018416848724805698;
p.buf[1406 as i32]=0.12252256356296434;
p.buf[1407 as i32]=0.006721599151140502;
p.buf[1408 as i32]=0.0006539523695372795;
p.buf[1409 as i32]=0.04127972480158289;
p.buf[1410 as i32]=0.0870860554630903;
p.buf[1411 as i32]=0.027660483825427126;
p.buf[1412 as i32]=0.047650431289813756;
p.buf[1413 as i32]=-0.035912503625101615;
p.buf[1414 as i32]=0.06034073066480401;
p.buf[1415 as i32]=0.022466548850153194;
p.buf[1416 as i32]=-0.10142350035997554;
p.buf[1417 as i32]=-0.0040029817782424116;
p.buf[1418 as i32]=0.03852183528807289;
p.buf[1419 as i32]=0.026928721441078603;
p.buf[1420 as i32]=0.011597888807405587;
p.buf[1421 as i32]=0.0630254319757963;
p.buf[1422 as i32]=-0.013463683104228755;
p.buf[1423 as i32]=-0.009021735206382775;
p.buf[1424 as i32]=-0.018605861563964717;
p.buf[1425 as i32]=-0.10343607561783344;
p.buf[1426 as i32]=0.08186460495323725;
p.buf[1427 as i32]=-0.029477770901368796;
p.buf[1428 as i32]=0.04069959338405225;
p.buf[1429 as i32]=-0.01653560954496115;
p.buf[1430 as i32]=-0.0343838316074445;
p.buf[1431 as i32]=-0.11855536218124144;
p.buf[1432 as i32]=-0.12872215035370146;
p.buf[1433 as i32]=0.006733318154829957;
p.buf[1434 as i32]=-0.053908349433931045;
p.buf[1435 as i32]=-0.04516719233572232;
p.buf[1436 as i32]=-0.0468007863915319;
p.buf[1437 as i32]=0.06395333712792448;
p.buf[1438 as i32]=-0.13235848238345496;
p.buf[1439 as i32]=-0.004143530673894689;
p.buf[1440 as i32]=0.05887643086067704;
p.buf[1441 as i32]=-0.08516322965462554;
p.buf[1442 as i32]=-0.14005132361877365;
p.buf[1443 as i32]=-0.04087019650911804;
p.buf[1444 as i32]=0.1364855896816179;
p.buf[1445 as i32]=0.0023327188225385855;
p.buf[1446 as i32]=-0.06625382274725687;
p.buf[1447 as i32]=0.05245606457464076;
p.buf[1448 as i32]=0.03823721435342572;
p.buf[1449 as i32]=0.10319659016935623;
p.buf[1450 as i32]=0.031070144885148056;
p.buf[1451 as i32]=-0.07938874516390115;
p.buf[1452 as i32]=0.0007535527037266196;
p.buf[1453 as i32]=-0.09449732295672798;
p.buf[1454 as i32]=-0.039323130646152414;
p.buf[1455 as i32]=0.050426473695611075;
p.buf[1456 as i32]=0.045995067276282074;
p.buf[1457 as i32]=0.029678185253802922;
p.buf[1458 as i32]=-0.11053985039699896;
p.buf[1459 as i32]=0.06382367057124641;
p.buf[1460 as i32]=0.04076679548128511;
p.buf[1461 as i32]=-0.0038894637767780457;
p.buf[1462 as i32]=-0.03765861035229094;
p.buf[1463 as i32]=-0.004317006930860724;
p.buf[1464 as i32]=0.03388339478702315;
p.buf[1465 as i32]=0.12106363731145246;
p.buf[1466 as i32]=-0.06498865686276316;
p.buf[1467 as i32]=-0.03421173478182915;
p.buf[1468 as i32]=0.045838014480372676;
p.buf[1469 as i32]=-0.0706410203910862;
p.buf[1470 as i32]=-0.01383781644358055;
p.buf[1471 as i32]=0.07044721367415752;
p.buf[1472 as i32]=0.07463538590567634;
p.buf[1473 as i32]=-0.05513282459162361;
p.buf[1474 as i32]=-0.08839307856707188;
p.buf[1475 as i32]=0.06495074292797061;
p.buf[1476 as i32]=0.020107907613596158;
p.buf[1477 as i32]=0.09360642981515452;
p.buf[1478 as i32]=0.03923780978855118;
p.buf[1479 as i32]=0.08804798629850363;
p.buf[1480 as i32]=-0.012080990145629045;
p.buf[1481 as i32]=0.07621032596768781;
p.buf[1482 as i32]=-0.04347170765657789;
p.buf[1483 as i32]=-0.04558558757343655;
p.buf[1484 as i32]=0.05601534590517096;
p.buf[1485 as i32]=-0.10151382018424675;
p.buf[1486 as i32]=0.04175521591648291;
p.buf[1487 as i32]=0.002263467473686441;
p.buf[1488 as i32]=-0.05918899314274387;
p.buf[1489 as i32]=0.01699896620175566;
p.buf[1490 as i32]=0.03975739653796537;
p.buf[1491 as i32]=-0.03742302271406436;
p.buf[1492 as i32]=0.022962931290328066;
p.buf[1493 as i32]=-0.09472720992651339;
p.buf[1494 as i32]=-0.06070099542378252;
p.buf[1495 as i32]=-0.0827018645302226;
p.buf[1496 as i32]=0.07365023240429486;
p.buf[1497 as i32]=0.023749361260062954;
p.buf[1498 as i32]=0.007935362525740624;
p.buf[1499 as i32]=-0.052527211922533276;
p.buf[1500 as i32]=-0.058582292484170656;
p.buf[1501 as i32]=-0.07262268307705769;
p.buf[1502 as i32]=-0.04395182561502262;
p.buf[1503 as i32]=-0.03692867694576765;
p.buf[1504 as i32]=-0.0445516627259006;
p.buf[1505 as i32]=-0.009631482266490186;
p.buf[1506 as i32]=0.0004956581627932703;
p.buf[1507 as i32]=0.07384727397967498;
p.buf[1508 as i32]=0.029388724912508914;
p.buf[1509 as i32]=0.07351977440284328;
p.buf[1510 as i32]=-0.05309742292456522;
p.buf[1511 as i32]=-0.0076196834350521865;
p.buf[1512 as i32]=-0.013260448987751363;
p.buf[1513 as i32]=-0.045453668157608935;
p.buf[1514 as i32]=0.08872887984958758;
p.buf[1515 as i32]=-0.07219796174037336;
p.buf[1516 as i32]=-0.05311908040217589;
p.buf[1517 as i32]=-0.04760666838195536;
p.buf[1518 as i32]=-0.061573739985220886;
p.buf[1519 as i32]=0.09289739568550068;
p.buf[1520 as i32]=-0.06429990797945685;
p.buf[1521 as i32]=-0.07217427439709874;
p.buf[1522 as i32]=-0.08761047964788739;
p.buf[1523 as i32]=-0.06147264349699919;
p.buf[1524 as i32]=0.05621042840609694;
p.buf[1525 as i32]=0.09885358173814934;
p.buf[1526 as i32]=-0.06261146259113412;
p.buf[1527 as i32]=0.043480545608120154;
p.buf[1528 as i32]=-0.11784271617268614;
p.buf[1529 as i32]=0.10531770812267875;
p.buf[1530 as i32]=0.017900700890719556;
p.buf[1531 as i32]=-0.05767020710208636;
p.buf[1532 as i32]=0.04209260871430618;
p.buf[1533 as i32]=-0.017754569728177395;
p.buf[1534 as i32]=0.03442578836044957;
p.buf[1535 as i32]=0.11810768768445429;
p.buf[1536 as i32]=0.03076516231828245;
p.buf[1537 as i32]=-0.038312307526876255;
p.buf[1538 as i32]=-0.004523323805925952;
p.buf[1539 as i32]=-0.07582475949036196;
p.buf[1540 as i32]=0.03700229535160746;
p.buf[1541 as i32]=-0.03356685947295053;
p.buf[1542 as i32]=0.003347494559594169;
p.buf[1543 as i32]=0.09075822263107272;
p.buf[1544 as i32]=0.05516612747931998;
p.buf[1545 as i32]=0.06782280663147068;
p.buf[1546 as i32]=0.07701190882880139;
p.buf[1547 as i32]=-0.022770198025289796;
p.buf[1548 as i32]=0.09192527493587749;
p.buf[1549 as i32]=-0.05613730917431825;
p.buf[1550 as i32]=-0.013495972243831334;
p.buf[1551 as i32]=-0.12410576393813091;
p.buf[1552 as i32]=0.04738728545647917;
p.buf[1553 as i32]=0.046504243634258015;
p.buf[1554 as i32]=-0.09872463686061321;
p.buf[1555 as i32]=0.03057097718229385;
p.buf[1556 as i32]=-0.09556525652028994;
p.buf[1557 as i32]=0.08084055993435159;
p.buf[1558 as i32]=0.038250788426935335;
p.buf[1559 as i32]=0.11073067324945464;
p.buf[1560 as i32]=-0.0006495564359787374;
p.buf[1561 as i32]=-0.008342138286108901;
p.buf[1562 as i32]=-0.09121929295626027;
p.buf[1563 as i32]=-0.004759908775991689;
p.buf[1564 as i32]=-0.00038981571664768787;
p.buf[1565 as i32]=-0.04997024282648843;
p.buf[1566 as i32]=-0.039650194288900896;
p.buf[1567 as i32]=0.10028515510340269;
p.buf[1568 as i32]=-0.0652896902360582;
p.buf[1569 as i32]=0.037962032010638976;
p.buf[1570 as i32]=0.012371517649177363;
p.buf[1571 as i32]=-0.0774485285286443;
p.buf[1572 as i32]=0.08157433277368849;
p.buf[1573 as i32]=0.1076636325217746;
p.buf[1574 as i32]=0.06550918334783223;
p.buf[1575 as i32]=0.012933181593245805;
p.buf[1576 as i32]=-0.09836517505348201;
p.buf[1577 as i32]=-0.0226101445463137;
p.buf[1578 as i32]=0.028583055849516988;
p.buf[1579 as i32]=-0.039869415057252784;
p.buf[1580 as i32]=-0.00028624227207332755;
p.buf[1581 as i32]=0.010199053070912347;
p.buf[1582 as i32]=-0.028789599768278704;
p.buf[1583 as i32]=0.029009916159590157;
p.buf[1584 as i32]=-0.08123048510022676;
p.buf[1585 as i32]=-0.05320237536554992;
p.buf[1586 as i32]=0.10362020563093889;
p.buf[1587 as i32]=-0.0008562226714763135;
p.buf[1588 as i32]=-0.03191955413422566;
p.buf[1589 as i32]=-0.07972099205490409;
p.buf[1590 as i32]=-0.0026859905674971466;
p.buf[1591 as i32]=0.04495208947129759;
p.buf[1592 as i32]=-0.12739791818792986;
p.buf[1593 as i32]=-0.039768754391669645;
p.buf[1594 as i32]=-0.0339547652235564;
p.buf[1595 as i32]=0.009203665563566884;
p.buf[1596 as i32]=-0.11347336025666942;
p.buf[1597 as i32]=0.002005166251298411;
p.buf[1598 as i32]=0.005913439816397399;
p.buf[1599 as i32]=-0.05734508731969728;
p.buf[1600 as i32]=0.011163205196598604;
p.buf[1601 as i32]=0.0008450769361776686;
p.buf[1602 as i32]=0.02190989766555522;
p.buf[1603 as i32]=0.01907474563225165;
p.buf[1604 as i32]=-0.006415652538280625;
p.buf[1605 as i32]=0.018652541862721375;
p.buf[1606 as i32]=0.012148791134984516;
p.buf[1607 as i32]=-0.018826830424578087;
p.buf[1608 as i32]=-0.020342356034430888;
p.buf[1609 as i32]=0.0007786739922404738;
p.buf[1610 as i32]=0.004778112642605819;
p.buf[1611 as i32]=-0.010965948114984931;
p.buf[1612 as i32]=-0.010648178763862707;
p.buf[1613 as i32]=0.0024982892335095757;
p.buf[1614 as i32]=-0.029496796725129518;
p.buf[1615 as i32]=0.006701524497867252;
p.buf[1616 as i32]=0.03841085505686754;
p.buf[1617 as i32]=0.08578478560137179;
p.buf[1618 as i32]=0.007646595808040048;
p.buf[1619 as i32]=0.1168009856114545;
p.buf[1620 as i32]=-0.0173222895453559;
p.buf[1621 as i32]=0.10236041530017283;
p.buf[1622 as i32]=0.06027226398021789;
p.buf[1623 as i32]=-0.004821784670095606;
p.buf[1624 as i32]=-0.009715847712697226;
p.buf[1625 as i32]=0.07197380884696508;
p.buf[1626 as i32]=0.010140443679585855;
p.buf[1627 as i32]=0.1556845158552124;
p.buf[1628 as i32]=-0.055074865094615344;
p.buf[1629 as i32]=0.026902755541026845;
p.buf[1630 as i32]=0.12697612581610218;
p.buf[1631 as i32]=0.00849569335168522;
p.buf[1632 as i32]=-0.023885116245545537;
p.buf[1633 as i32]=0.038583240348982986;
p.buf[1634 as i32]=-0.0913431495533018;
p.buf[1635 as i32]=-0.07871412955584482;
p.buf[1636 as i32]=-0.05487547681534297;
p.buf[1637 as i32]=0.025394966683027338;
p.buf[1638 as i32]=0.07410828454174616;
p.buf[1639 as i32]=-0.023715744764095187;
p.buf[1640 as i32]=0.017072271685282643;
p.buf[1641 as i32]=0.02901286750246793;
p.buf[1642 as i32]=-0.03638068837666261;
p.buf[1643 as i32]=0.08866595231695601;
p.buf[1644 as i32]=-0.04300077197704945;
p.buf[1645 as i32]=0.0030411254905095527;
p.buf[1646 as i32]=0.10887296221483743;
p.buf[1647 as i32]=0.07033653923777823;
p.buf[1648 as i32]=0.006059461751214487;
p.buf[1649 as i32]=-0.10466936062239444;
p.buf[1650 as i32]=0.05059164083868808;
p.buf[1651 as i32]=0.032336895936180624;
p.buf[1652 as i32]=0.00036188407765735963;
p.buf[1653 as i32]=-0.02844057068145401;
p.buf[1654 as i32]=-0.135873843085708;
p.buf[1655 as i32]=-0.03200342432234904;
p.buf[1656 as i32]=-0.03897104236014743;
p.buf[1657 as i32]=0.07044747349264051;
p.buf[1658 as i32]=-0.08261357482028554;
p.buf[1659 as i32]=-0.021422115607430663;
p.buf[1660 as i32]=0.059298459298590366;
p.buf[1661 as i32]=0.06741723359984082;
p.buf[1662 as i32]=-0.03777754918252901;
p.buf[1663 as i32]=-0.06461640490113761;
p.buf[1664 as i32]=0.038867510691383306;
p.buf[1665 as i32]=0.014267266177012038;
p.buf[1666 as i32]=0.004820894496791761;
p.buf[1667 as i32]=0.012000812918446018;
p.buf[1668 as i32]=-0.06536439368154635;
p.buf[1669 as i32]=-0.07088614176766313;
p.buf[1670 as i32]=0.12300427928826978;
p.buf[1671 as i32]=0.06283853235190304;
p.buf[1672 as i32]=0.10328247639968202;
p.buf[1673 as i32]=0.03685004295611393;
p.buf[1674 as i32]=0.1123230401146436;
p.buf[1675 as i32]=0.08263557542105816;
p.buf[1676 as i32]=0.004434510016911415;
p.buf[1677 as i32]=0.021422772342953394;
p.buf[1678 as i32]=-0.022345610241876854;
p.buf[1679 as i32]=-0.037294505519955314;
p.buf[1680 as i32]=-0.0632511826553213;
p.buf[1681 as i32]=-0.062028416138787026;
p.buf[1682 as i32]=0.05438013223777649;
p.buf[1683 as i32]=0.01678604692638652;
p.buf[1684 as i32]=-0.05878170329479951;
p.buf[1685 as i32]=-0.08081531967673157;
p.buf[1686 as i32]=-0.006378952762438558;
p.buf[1687 as i32]=0.07604105692462458;
p.buf[1688 as i32]=0.019900510912425205;
p.buf[1689 as i32]=0.06289524791155585;
p.buf[1690 as i32]=0.05701897667826479;
p.buf[1691 as i32]=-0.03107207647209034;
p.buf[1692 as i32]=-0.010023117076285183;
p.buf[1693 as i32]=0.02043476910304834;
p.buf[1694 as i32]=-0.0027549820816542554;
p.buf[1695 as i32]=0.05976205103014714;
p.buf[1696 as i32]=0.06613145808700002;
p.buf[1697 as i32]=0.044261405845115676;
p.buf[1698 as i32]=0.0419270850990034;
p.buf[1699 as i32]=0.1114649112512012;
p.buf[1700 as i32]=0.019631612764353327;
p.buf[1701 as i32]=0.05204252881544248;
p.buf[1702 as i32]=-0.011736519617910638;
p.buf[1703 as i32]=-0.053431312743904724;
p.buf[1704 as i32]=0.06408820948045897;
p.buf[1705 as i32]=0.034748665995804146;
p.buf[1706 as i32]=0.061802239484225564;
p.buf[1707 as i32]=0.05162814182916059;
p.buf[1708 as i32]=-0.03372625506101416;
p.buf[1709 as i32]=0.07188173939322405;
p.buf[1710 as i32]=-0.039529106288546126;
p.buf[1711 as i32]=-0.11543824613846078;
p.buf[1712 as i32]=0.023557457858885647;
p.buf[1713 as i32]=-0.08498394421104441;
p.buf[1714 as i32]=0.007191012331723855;
p.buf[1715 as i32]=-0.015201530299305136;
p.buf[1716 as i32]=0.10125595779737494;
p.buf[1717 as i32]=0.05101685836152084;
p.buf[1718 as i32]=-0.08936461577857409;
p.buf[1719 as i32]=-0.09837634694362833;
p.buf[1720 as i32]=-0.06677489397662761;
p.buf[1721 as i32]=0.04797552492155613;
p.buf[1722 as i32]=-0.01295394922587878;
p.buf[1723 as i32]=0.04409060528780058;
p.buf[1724 as i32]=-0.11376297363982384;
p.buf[1725 as i32]=0.04308917805800964;
p.buf[1726 as i32]=0.031666763541670154;
p.buf[1727 as i32]=-0.06028319325933457;
p.buf[1728 as i32]=0.010847500093012523;
p.buf[1729 as i32]=0.055167022762887055;
p.buf[1730 as i32]=0.06885701698502368;
p.buf[1731 as i32]=-0.07471713711281737;
p.buf[1732 as i32]=-0.07321114476128796;
p.buf[1733 as i32]=-0.09121272363638484;
p.buf[1734 as i32]=0.0673889129554487;
p.buf[1735 as i32]=0.03587657994762344;
p.buf[1736 as i32]=0.046232192044373406;
p.buf[1737 as i32]=0.10295401165660165;
p.buf[1738 as i32]=-0.05851527942349672;
p.buf[1739 as i32]=-0.009876265096650948;
p.buf[1740 as i32]=-0.03117726219468763;
p.buf[1741 as i32]=0.0842968915886405;
p.buf[1742 as i32]=0.0372268120660848;
p.buf[1743 as i32]=-0.1013256597369324;
p.buf[1744 as i32]=0.06883908126173069;
p.buf[1745 as i32]=0.04615239072538888;
p.buf[1746 as i32]=-0.09234723240595401;
p.buf[1747 as i32]=-0.07295665259076957;
p.buf[1748 as i32]=-0.004067231901799964;
p.buf[1749 as i32]=0.00873464842078306;
p.buf[1750 as i32]=0.011166473305720424;
p.buf[1751 as i32]=-0.06545046236783433;
p.buf[1752 as i32]=-0.08130689452822247;
p.buf[1753 as i32]=-0.00726537284531141;
p.buf[1754 as i32]=-0.02502134559016417;
p.buf[1755 as i32]=-0.07760196261572251;
p.buf[1756 as i32]=-0.06157107199849566;
p.buf[1757 as i32]=0.0879407078211068;
p.buf[1758 as i32]=0.08982641548549035;
p.buf[1759 as i32]=0.025015328437338974;
p.buf[1760 as i32]=0.006978075190908974;
p.buf[1761 as i32]=-0.06248737762477166;
p.buf[1762 as i32]=-0.0404113521722447;
p.buf[1763 as i32]=0.05726737726969786;
p.buf[1764 as i32]=0.025849756033552735;
p.buf[1765 as i32]=-0.07764330027581118;
p.buf[1766 as i32]=-0.11962542145856932;
p.buf[1767 as i32]=-0.10724716107202112;
p.buf[1768 as i32]=0.013712140604472463;
p.buf[1769 as i32]=0.039502417780202664;
p.buf[1770 as i32]=-0.0900098571593921;
p.buf[1771 as i32]=-0.0021888311341614103;
p.buf[1772 as i32]=-0.06679646843090944;
p.buf[1773 as i32]=-0.10500574209491448;
p.buf[1774 as i32]=0.06381838940214933;
p.buf[1775 as i32]=0.09677342527751884;
p.buf[1776 as i32]=0.058417713900790924;
p.buf[1777 as i32]=0.13013778050434915;
p.buf[1778 as i32]=-0.029106823997714915;
p.buf[1779 as i32]=-0.054100194040907684;
p.buf[1780 as i32]=0.07338120153519463;
p.buf[1781 as i32]=-0.06692293124905188;
p.buf[1782 as i32]=0.0817661195371287;
p.buf[1783 as i32]=0.1022986477843427;
p.buf[1784 as i32]=0.002958585472871159;
p.buf[1785 as i32]=0.057298915926885595;
p.buf[1786 as i32]=0.02841478971590565;
p.buf[1787 as i32]=0.10677796788234045;
p.buf[1788 as i32]=0.038806767298654295;
p.buf[1789 as i32]=0.03617973437516744;
p.buf[1790 as i32]=0.08375762030677793;
p.buf[1791 as i32]=-0.08126047059319702;
p.buf[1792 as i32]=0.06643489760136412;
p.buf[1793 as i32]=-0.0261399852740192;
p.buf[1794 as i32]=-0.11923112871137509;
p.buf[1795 as i32]=0.06051570288694308;
p.buf[1796 as i32]=-0.013265090922797476;
p.buf[1797 as i32]=-0.07631893587784588;
p.buf[1798 as i32]=-0.033569177820245946;
p.buf[1799 as i32]=-0.01740847928379258;
p.buf[1800 as i32]=0.09590183744393355;
p.buf[1801 as i32]=0.06792019111007633;
p.buf[1802 as i32]=0.010833502498472777;
p.buf[1803 as i32]=-0.08647412130467197;
p.buf[1804 as i32]=-0.06151444634066225;
p.buf[1805 as i32]=0.07085462142650108;
p.buf[1806 as i32]=0.0549422350913619;
p.buf[1807 as i32]=0.0548756801553632;
p.buf[1808 as i32]=0.083499946651194;
p.buf[1809 as i32]=-0.12684161698432153;
p.buf[1810 as i32]=-0.05243084449941964;
p.buf[1811 as i32]=0.06567366662457672;
p.buf[1812 as i32]=-0.06766484982324011;
p.buf[1813 as i32]=-0.06307711068730219;
p.buf[1814 as i32]=0.02698387191447734;
p.buf[1815 as i32]=-0.04104643657778919;
p.buf[1816 as i32]=0.010209907662255798;
p.buf[1817 as i32]=0.026259491399634877;
p.buf[1818 as i32]=0.009889399810742694;
p.buf[1819 as i32]=-0.03393104786264626;
p.buf[1820 as i32]=-0.08486042701538923;
p.buf[1821 as i32]=0.0327616615043051;
p.buf[1822 as i32]=-0.040298631848814645;
p.buf[1823 as i32]=-0.07148657908717038;
p.buf[1824 as i32]=-0.001394516117439583;
p.buf[1825 as i32]=-0.06130198567298744;
p.buf[1826 as i32]=-0.01876763559988709;
p.buf[1827 as i32]=0.09107427701682459;
p.buf[1828 as i32]=0.015463283535213458;
p.buf[1829 as i32]=-0.048430849462480476;
p.buf[1830 as i32]=-0.08940550201177191;
p.buf[1831 as i32]=-0.07275240731569357;
p.buf[1832 as i32]=-0.13083702543112305;
p.buf[1833 as i32]=0.0960037819856358;
p.buf[1834 as i32]=0.006721554740495456;
p.buf[1835 as i32]=-0.06246298011107061;
p.buf[1836 as i32]=0.09149783318964083;
p.buf[1837 as i32]=-0.12134700956345712;
p.buf[1838 as i32]=-0.06277495231898189;
p.buf[1839 as i32]=-0.004358072166358195;
p.buf[1840 as i32]=-0.028972214268700138;
p.buf[1841 as i32]=0.05378915829453431;
p.buf[1842 as i32]=-0.09135551064940926;
p.buf[1843 as i32]=0.010514210414896153;
p.buf[1844 as i32]=-0.061222614359963685;
p.buf[1845 as i32]=0.034563192877030656;
p.buf[1846 as i32]=0.05866410249957876;
p.buf[1847 as i32]=-0.014371878459042104;
p.buf[1848 as i32]=0.0569204050021005;
p.buf[1849 as i32]=-0.0012043850514705863;
p.buf[1850 as i32]=0.10363644605905128;
p.buf[1851 as i32]=-0.06270737463652017;
p.buf[1852 as i32]=-0.053241768032084254;
p.buf[1853 as i32]=-0.08809985764166271;
p.buf[1854 as i32]=0.009457435260142578;
p.buf[1855 as i32]=-0.08620249484181926;
p.buf[1856 as i32]=0.011501857323627572;
p.buf[1857 as i32]=-0.04669287535183763;
p.buf[1858 as i32]=0.07306251506468574;
p.buf[1859 as i32]=-0.07398726076451617;
p.buf[1860 as i32]=-0.004292254297319281;
p.buf[1861 as i32]=0.0051994218788499625;
p.buf[1862 as i32]=0.003959911745125042;
p.buf[1863 as i32]=0.10070089628439634;
p.buf[1864 as i32]=0.009997173158906483;
p.buf[1865 as i32]=-0.016873240654368692;
p.buf[1866 as i32]=-0.09249837190920568;
p.buf[1867 as i32]=0.09696112355396348;
p.buf[1868 as i32]=0.02222987560093955;
p.buf[1869 as i32]=-0.04656419568943908;
p.buf[1870 as i32]=0.09903560508398035;
p.buf[1871 as i32]=0.024280728201097695;
p.buf[1872 as i32]=-0.024111468723806193;
p.buf[1873 as i32]=0.03505800632039306;
p.buf[1874 as i32]=0.026161746389970642;
p.buf[1875 as i32]=0.021809156725835617;
p.buf[1876 as i32]=0.007520746557519279;
p.buf[1877 as i32]=0.004980578182526328;
p.buf[1878 as i32]=0.02896294303973213;
p.buf[1879 as i32]=-0.04625790515718833;
p.buf[1880 as i32]=-0.02937258007359076;
p.buf[1881 as i32]=-0.12201900726746923;
p.buf[1882 as i32]=-0.024131703803806262;
p.buf[1883 as i32]=0.0668654365583555;
p.buf[1884 as i32]=0.044309771438876315;
p.buf[1885 as i32]=-0.02189867492696149;
p.buf[1886 as i32]=0.07581453438710832;
p.buf[1887 as i32]=-0.043691579647494656;
p.buf[1888 as i32]=1.0084918765061595;
p.buf[1889 as i32]=1.003053018667885;
p.buf[1890 as i32]=0.9840506940537993;
p.buf[1891 as i32]=1.0046761536769693;
p.buf[1892 as i32]=0.9898734759097065;
p.buf[1893 as i32]=0.9986717084892215;
p.buf[1894 as i32]=0.9742693564652946;
p.buf[1895 as i32]=1.0011974248951765;
p.buf[1896 as i32]=1.0195222690236359;
p.buf[1897 as i32]=1.0022739989302036;
p.buf[1898 as i32]=0.9871695234193074;
p.buf[1899 as i32]=1.0012758241808186;
p.buf[1900 as i32]=0.9871195000467354;
p.buf[1901 as i32]=0.9913481610051191;
p.buf[1902 as i32]=0.9851522847425164;
p.buf[1903 as i32]=1.0278563720527139;
p.buf[1904 as i32]=-0.007743029980428623;
p.buf[1905 as i32]=0.003004808361311787;
p.buf[1906 as i32]=-0.0021202507873630135;
p.buf[1907 as i32]=-0.006201731883582395;
p.buf[1908 as i32]=0.0029655602895011356;
p.buf[1909 as i32]=0.007528603919701983;
p.buf[1910 as i32]=-0.008154562673846842;
p.buf[1911 as i32]=-0.007448630758475071;
p.buf[1912 as i32]=-0.008855333711594101;
p.buf[1913 as i32]=-0.005172163581958735;
p.buf[1914 as i32]=-0.009395847685784692;
p.buf[1915 as i32]=0.0026243513270790553;
p.buf[1916 as i32]=0.005692966144955797;
p.buf[1917 as i32]=0.010389664462855254;
p.buf[1918 as i32]=-0.008351272410823616;
p.buf[1919 as i32]=-0.004719083811035614;
p.buf[1920 as i32]=-0.0552716138543245;
p.buf[1921 as i32]=-0.10526709623364625;
p.buf[1922 as i32]=0.04370800121453919;
p.buf[1923 as i32]=0.057885840622291046;
p.buf[1924 as i32]=0.003161433966731088;
p.buf[1925 as i32]=-0.0011653840015031479;
p.buf[1926 as i32]=0.009303385256540082;
p.buf[1927 as i32]=-0.0163478768114966;
p.buf[1928 as i32]=0.005981340507367768;
p.buf[1929 as i32]=0.07308425127067007;
p.buf[1930 as i32]=-0.09181508217876568;
p.buf[1931 as i32]=-0.04439977795649061;
p.buf[1932 as i32]=-0.022249272855385197;
p.buf[1933 as i32]=0.029543990165388823;
p.buf[1934 as i32]=-0.01313223155809268;
p.buf[1935 as i32]=-0.03236003216167502;
p.buf[1936 as i32]=-0.13568976421470832;
p.buf[1937 as i32]=0.0026156326874698832;
p.buf[1938 as i32]=-0.013123374474498533;
p.buf[1939 as i32]=0.02929791042615463;
p.buf[1940 as i32]=0.0005910307933225245;
p.buf[1941 as i32]=-0.05053672577580148;
p.buf[1942 as i32]=0.06596469713703573;
p.buf[1943 as i32]=-0.09608842711775281;
p.buf[1944 as i32]=0.12279981534413487;
p.buf[1945 as i32]=-0.07156470356521039;
p.buf[1946 as i32]=-0.08609836194623592;
p.buf[1947 as i32]=0.0370385494444943;
p.buf[1948 as i32]=-0.05670392058988452;
p.buf[1949 as i32]=-0.10904003283567193;
p.buf[1950 as i32]=0.07683421880220447;
p.buf[1951 as i32]=-0.13655349205834277;
p.buf[1952 as i32]=0.021686494010135518;
p.buf[1953 as i32]=-0.04410186107799899;
p.buf[1954 as i32]=-0.029012063293279645;
p.buf[1955 as i32]=0.03176326531215127;
p.buf[1956 as i32]=-0.02994319722443037;
p.buf[1957 as i32]=-0.029670707254001304;
p.buf[1958 as i32]=-0.07400783498031141;
p.buf[1959 as i32]=0.0008691972162447948;
p.buf[1960 as i32]=0.09931788137625457;
p.buf[1961 as i32]=-0.07577008215979246;
p.buf[1962 as i32]=-0.0444960419617037;
p.buf[1963 as i32]=-0.05393791036902464;
p.buf[1964 as i32]=0.00440204126424941;
p.buf[1965 as i32]=-0.04771999423555113;
p.buf[1966 as i32]=-0.08714737878392949;
p.buf[1967 as i32]=0.08404197573419737;
p.buf[1968 as i32]=0.07897020619359306;
p.buf[1969 as i32]=-0.025665429178286576;
p.buf[1970 as i32]=0.031224883524982067;
p.buf[1971 as i32]=-0.027916680945161074;
p.buf[1972 as i32]=0.04519854936036576;
p.buf[1973 as i32]=-0.037518253174209946;
p.buf[1974 as i32]=-0.1032371911595762;
p.buf[1975 as i32]=0.08490792029678121;
p.buf[1976 as i32]=0.0703623308452176;
p.buf[1977 as i32]=0.08957123126611605;
p.buf[1978 as i32]=0.140155238522833;
p.buf[1979 as i32]=0.0424277965337603;
p.buf[1980 as i32]=-0.07063484717482613;
p.buf[1981 as i32]=-0.07061347313572913;
p.buf[1982 as i32]=0.07585371528809551;
p.buf[1983 as i32]=-0.02881272187026412;
p.buf[1984 as i32]=0.09952352072298747;
p.buf[1985 as i32]=0.0005950385847389619;
p.buf[1986 as i32]=0.005890193249138838;
p.buf[1987 as i32]=0.009101955672214234;
p.buf[1988 as i32]=0.047193904722125236;
p.buf[1989 as i32]=-0.0749765105108327;
p.buf[1990 as i32]=0.05049912829186121;
p.buf[1991 as i32]=0.14716718249800675;
p.buf[1992 as i32]=0.06941057492539043;
p.buf[1993 as i32]=-0.011942335708042845;
p.buf[1994 as i32]=-0.07506778757307302;
p.buf[1995 as i32]=-0.14990393613591388;
p.buf[1996 as i32]=-0.00843843264781729;
p.buf[1997 as i32]=-0.06293325477261795;
p.buf[1998 as i32]=-0.01585526444322586;
p.buf[1999 as i32]=0.1723119220667455;
p.buf[2000 as i32]=-0.06520200684982333;
p.buf[2001 as i32]=-0.08346652726083284;
p.buf[2002 as i32]=-0.05606404177547145;
p.buf[2003 as i32]=-0.02986843472460751;
p.buf[2004 as i32]=0.04445567253593514;
p.buf[2005 as i32]=-0.030959044302455736;
p.buf[2006 as i32]=0.11948570954115943;
p.buf[2007 as i32]=-0.032676455021556534;
p.buf[2008 as i32]=-0.010291937824077065;
p.buf[2009 as i32]=0.03621897126585333;
p.buf[2010 as i32]=-0.0407906410071519;
p.buf[2011 as i32]=-0.03255044873724335;
p.buf[2012 as i32]=-0.08658108100272267;
p.buf[2013 as i32]=0.08648522551692651;
p.buf[2014 as i32]=-0.028596327834050604;
p.buf[2015 as i32]=0.0868546710917069;
p.buf[2016 as i32]=0.00593681748801954;
p.buf[2017 as i32]=-0.07388751197383336;
p.buf[2018 as i32]=0.027770541276417284;
p.buf[2019 as i32]=0.04742698399697264;
p.buf[2020 as i32]=0.07346930364736037;
p.buf[2021 as i32]=-0.05893957765840688;
p.buf[2022 as i32]=-0.02531272387965436;
p.buf[2023 as i32]=-0.05882808940092864;
p.buf[2024 as i32]=0.03317346864181922;
p.buf[2025 as i32]=0.11093778397346452;
p.buf[2026 as i32]=-0.032816715610547637;
p.buf[2027 as i32]=0.06028315384247121;
p.buf[2028 as i32]=0.03701958939063973;
p.buf[2029 as i32]=-0.09162196750243794;
p.buf[2030 as i32]=-0.01920700313286843;
p.buf[2031 as i32]=0.012796801249700094;
p.buf[2032 as i32]=-0.03410373038327013;
p.buf[2033 as i32]=-0.039843652421982075;
p.buf[2034 as i32]=0.03365677423871553;
p.buf[2035 as i32]=0.08811539992820645;
p.buf[2036 as i32]=0.06077296497010534;
p.buf[2037 as i32]=0.022717970999169175;
p.buf[2038 as i32]=-0.09027316980534819;
p.buf[2039 as i32]=-0.013031816123536944;
p.buf[2040 as i32]=0.055381678754916834;
p.buf[2041 as i32]=-0.10691910573933008;
p.buf[2042 as i32]=-0.034492945980538495;
p.buf[2043 as i32]=0.06941677051652419;
p.buf[2044 as i32]=0.09393176989007955;
p.buf[2045 as i32]=0.010037226477939577;
p.buf[2046 as i32]=-0.06276891986093967;
p.buf[2047 as i32]=-0.09617164776432788;
p.buf[2048 as i32]=-0.04769618758073892;
p.buf[2049 as i32]=-0.0293812330071626;
p.buf[2050 as i32]=0.0911682413633513;
p.buf[2051 as i32]=0.0664444468226024;
p.buf[2052 as i32]=0.023364070347901986;
p.buf[2053 as i32]=-0.11900621991190675;
p.buf[2054 as i32]=-0.08275864086415056;
p.buf[2055 as i32]=0.01698080428663084;
p.buf[2056 as i32]=0.11096256342135277;
p.buf[2057 as i32]=-0.10329972800501562;
p.buf[2058 as i32]=0.021955125931679045;
p.buf[2059 as i32]=0.07146234930519743;
p.buf[2060 as i32]=0.015776716628891452;
p.buf[2061 as i32]=0.014795363859469801;
p.buf[2062 as i32]=-0.050644632521197504;
p.buf[2063 as i32]=-0.053213289132647515;
p.buf[2064 as i32]=0.036696701992063104;
p.buf[2065 as i32]=-0.0917748769255404;
p.buf[2066 as i32]=0.01906714490480586;
p.buf[2067 as i32]=0.03622527720479493;
p.buf[2068 as i32]=0.0016468763570640491;
p.buf[2069 as i32]=-0.08507866300332748;
p.buf[2070 as i32]=-0.018956146375727116;
p.buf[2071 as i32]=-0.06064007575219105;
p.buf[2072 as i32]=-0.051522352140563714;
p.buf[2073 as i32]=0.10354581646052526;
p.buf[2074 as i32]=0.049470973514879446;
p.buf[2075 as i32]=-0.10686816417268803;
p.buf[2076 as i32]=-0.07351199612291277;
p.buf[2077 as i32]=-0.060027291869744356;
p.buf[2078 as i32]=0.010346428411669379;
p.buf[2079 as i32]=-0.03895992177722888;
p.buf[2080 as i32]=0.07333436247633525;
p.buf[2081 as i32]=-0.0009553157687751176;
p.buf[2082 as i32]=-0.0386779279170871;
p.buf[2083 as i32]=0.04850580279147757;
p.buf[2084 as i32]=0.005712499245807771;
p.buf[2085 as i32]=-0.013010607102974876;
p.buf[2086 as i32]=-0.10333173564897659;
p.buf[2087 as i32]=-0.01727110259582907;
p.buf[2088 as i32]=-0.030580737566844075;
p.buf[2089 as i32]=-0.04842246539140574;
p.buf[2090 as i32]=-0.042280568092014165;
p.buf[2091 as i32]=-0.01888172753787915;
p.buf[2092 as i32]=-0.04618176992458247;
p.buf[2093 as i32]=-0.08282718425823009;
p.buf[2094 as i32]=0.055187685518019454;
p.buf[2095 as i32]=-0.06013472724120514;
p.buf[2096 as i32]=0.08582910271978156;
p.buf[2097 as i32]=0.05971676497116134;
p.buf[2098 as i32]=0.05111214369049658;
p.buf[2099 as i32]=0.00313516013755116;
p.buf[2100 as i32]=-0.05347612009028994;
p.buf[2101 as i32]=-0.027821685012210353;
p.buf[2102 as i32]=-0.06393098619690683;
p.buf[2103 as i32]=0.06798023938729998;
p.buf[2104 as i32]=0.09070545519496054;
p.buf[2105 as i32]=0.08926893615376395;
p.buf[2106 as i32]=-0.02930568871776577;
p.buf[2107 as i32]=-0.03547671691682258;
p.buf[2108 as i32]=0.00967986005372864;
p.buf[2109 as i32]=0.030403211706588842;
p.buf[2110 as i32]=-0.02601687004066636;
p.buf[2111 as i32]=-0.006942503456014735;
p.buf[2112 as i32]=0.10667295984582116;
p.buf[2113 as i32]=0.007750807161440839;
p.buf[2114 as i32]=0.10745370085264173;
p.buf[2115 as i32]=-0.029625764680040696;
p.buf[2116 as i32]=-0.013363199054283256;
p.buf[2117 as i32]=-0.07141897333982351;
p.buf[2118 as i32]=-0.017796154918448517;
p.buf[2119 as i32]=0.040737299235809495;
p.buf[2120 as i32]=-0.04090389541615865;
p.buf[2121 as i32]=-0.0025537329989749977;
p.buf[2122 as i32]=-0.04632124307918019;
p.buf[2123 as i32]=-0.08672570980407612;
p.buf[2124 as i32]=-0.05744767836281646;
p.buf[2125 as i32]=-0.09165396670035084;
p.buf[2126 as i32]=-0.0370876404295328;
p.buf[2127 as i32]=-0.03684922197148914;
p.buf[2128 as i32]=0.09688843784560407;
p.buf[2129 as i32]=0.04049046873023455;
p.buf[2130 as i32]=0.002683056293618429;
p.buf[2131 as i32]=-0.0876059152613289;
p.buf[2132 as i32]=-0.06618873368295874;
p.buf[2133 as i32]=-0.05885553334831475;
p.buf[2134 as i32]=0.00868372322595726;
p.buf[2135 as i32]=0.04734835866035152;
p.buf[2136 as i32]=0.04985861795413953;
p.buf[2137 as i32]=0.01767985250533476;
p.buf[2138 as i32]=-0.08246460927175508;
p.buf[2139 as i32]=0.06149919426472672;
p.buf[2140 as i32]=-0.011240304461809549;
p.buf[2141 as i32]=0.04742554275641719;
p.buf[2142 as i32]=-0.09376735537664184;
p.buf[2143 as i32]=0.04369893980195965;
p.buf[2144 as i32]=0.10663082857689754;
p.buf[2145 as i32]=0.047026097758716266;
p.buf[2146 as i32]=-0.0016767295017150598;
p.buf[2147 as i32]=-0.0636931156925772;
p.buf[2148 as i32]=0.023614776777194223;
p.buf[2149 as i32]=0.004130690799265732;
p.buf[2150 as i32]=0.06791110760503014;
p.buf[2151 as i32]=-0.06753369560347176;
p.buf[2152 as i32]=-0.03722349392950537;
p.buf[2153 as i32]=0.07390947392668357;
p.buf[2154 as i32]=-0.029103816877201545;
p.buf[2155 as i32]=-0.04740030801000634;
p.buf[2156 as i32]=0.061919889151883394;
p.buf[2157 as i32]=0.08786650992210002;
p.buf[2158 as i32]=0.02458754485897825;
p.buf[2159 as i32]=0.03020127243280769;
p.buf[2160 as i32]=0.1050834298415271;
p.buf[2161 as i32]=-0.049428520368187956;
p.buf[2162 as i32]=0.0762320975477124;
p.buf[2163 as i32]=0.010400956932559297;
p.buf[2164 as i32]=0.0353129501157824;
p.buf[2165 as i32]=-0.058839466445369075;
p.buf[2166 as i32]=0.023907373982232964;
p.buf[2167 as i32]=-0.05398709557804323;
p.buf[2168 as i32]=0.10709422323154273;
p.buf[2169 as i32]=0.06775193125505984;
p.buf[2170 as i32]=0.03096801357044985;
p.buf[2171 as i32]=-0.007256088924626479;
p.buf[2172 as i32]=-0.03389086506060632;
p.buf[2173 as i32]=0.06574859949662631;
p.buf[2174 as i32]=-0.033943158187166936;
p.buf[2175 as i32]=-0.07082539257789851;
p.buf[2176 as i32]=0.008400348192653435;
p.buf[2177 as i32]=-0.006506277361481794;
p.buf[2178 as i32]=0.030104695792573247;
p.buf[2179 as i32]=-0.11484593400141074;
p.buf[2180 as i32]=0.0770985800153748;
p.buf[2181 as i32]=0.05235163965237853;
p.buf[2182 as i32]=0.020555140025427215;
p.buf[2183 as i32]=-0.04749624078953217;
p.buf[2184 as i32]=-0.11711969167987804;
p.buf[2185 as i32]=-0.026339058525271134;
p.buf[2186 as i32]=0.048810992616488705;
p.buf[2187 as i32]=-0.07092448693312521;
p.buf[2188 as i32]=0.038904557732842536;
p.buf[2189 as i32]=-0.043097943098149606;
p.buf[2190 as i32]=0.12223092122062851;
p.buf[2191 as i32]=0.038207576784320185;
p.buf[2192 as i32]=-0.027399434051568312;
p.buf[2193 as i32]=-0.1238674660181648;
p.buf[2194 as i32]=0.07423354204806792;
p.buf[2195 as i32]=-0.1057436980398801;
p.buf[2196 as i32]=0.004395829374772678;
p.buf[2197 as i32]=-0.020796959950672735;
p.buf[2198 as i32]=0.08218994936830491;
p.buf[2199 as i32]=0.07993628182863281;
p.buf[2200 as i32]=0.0531111011116573;
p.buf[2201 as i32]=-0.07584331945368751;
p.buf[2202 as i32]=0.003945061465899257;
p.buf[2203 as i32]=0.039151583502808125;
p.buf[2204 as i32]=0.033445420964876536;
p.buf[2205 as i32]=-0.010634289331152404;
p.buf[2206 as i32]=-0.012728699033133534;
p.buf[2207 as i32]=-0.021087398427918774;
p.buf[2208 as i32]=0.05614300729540613;
p.buf[2209 as i32]=-0.07257144248933894;
p.buf[2210 as i32]=0.059039576174512394;
p.buf[2211 as i32]=0.058079418998613165;
p.buf[2212 as i32]=0.07280883129523809;
p.buf[2213 as i32]=-0.09489236844291053;
p.buf[2214 as i32]=0.05870045276040639;
p.buf[2215 as i32]=-0.06997108336289805;
p.buf[2216 as i32]=0.10967732752607667;
p.buf[2217 as i32]=0.034037907213089635;
p.buf[2218 as i32]=-0.1198219170964279;
p.buf[2219 as i32]=-0.09576157284124401;
p.buf[2220 as i32]=0.0008767402894662914;
p.buf[2221 as i32]=0.0424844731979446;
p.buf[2222 as i32]=0.07848107018145714;
p.buf[2223 as i32]=-0.012745496129857729;
p.buf[2224 as i32]=0.055586619573101854;
p.buf[2225 as i32]=0.010983942909241713;
p.buf[2226 as i32]=0.05901364057050216;
p.buf[2227 as i32]=0.014168866357466049;
p.buf[2228 as i32]=0.015053297551473475;
p.buf[2229 as i32]=-0.05340920274580004;
p.buf[2230 as i32]=-0.02269039222626932;
p.buf[2231 as i32]=-0.025890840269967897;
p.buf[2232 as i32]=-0.09517704432456803;
p.buf[2233 as i32]=0.0018016647010659155;
p.buf[2234 as i32]=0.10191858175742172;
p.buf[2235 as i32]=0.09673410432178954;
p.buf[2236 as i32]=-0.005289192291226626;
p.buf[2237 as i32]=-0.08552654469395735;
p.buf[2238 as i32]=-0.07247389261753218;
p.buf[2239 as i32]=-0.07285153130938361;
p.buf[2240 as i32]=-0.11072603756255102;
p.buf[2241 as i32]=0.14042530722028812;
p.buf[2242 as i32]=0.014489963485844356;
p.buf[2243 as i32]=0.12005668249250497;
p.buf[2244 as i32]=-0.07770947878434112;
p.buf[2245 as i32]=0.04712243559068495;
p.buf[2246 as i32]=0.009376115708584992;
p.buf[2247 as i32]=0.010916978083989205;
p.buf[2248 as i32]=0.05721982814758678;
p.buf[2249 as i32]=-0.014675722071024756;
p.buf[2250 as i32]=-0.018148644776669574;
p.buf[2251 as i32]=-0.05373388119326062;
p.buf[2252 as i32]=0.0903665314639403;
p.buf[2253 as i32]=0.01646561796141647;
p.buf[2254 as i32]=0.00545907039689029;
p.buf[2255 as i32]=-0.1963633381776692;
p.buf[2256 as i32]=0.057988968731988985;
p.buf[2257 as i32]=0.03671752622055186;
p.buf[2258 as i32]=-0.023221101703388158;
p.buf[2259 as i32]=-0.08764098388970477;
p.buf[2260 as i32]=-0.04422508241545197;
p.buf[2261 as i32]=0.0670911758447307;
p.buf[2262 as i32]=0.03666678199470418;
p.buf[2263 as i32]=0.04956323006518646;
p.buf[2264 as i32]=0.03779217011326619;
p.buf[2265 as i32]=0.03602892368637951;
p.buf[2266 as i32]=-0.047070231630572425;
p.buf[2267 as i32]=0.007586612853203693;
p.buf[2268 as i32]=-0.08810407802891707;
p.buf[2269 as i32]=-0.09325148518994521;
p.buf[2270 as i32]=-0.0628739073686157;
p.buf[2271 as i32]=-0.08952552347529757;
p.buf[2272 as i32]=-0.025072991912386218;
p.buf[2273 as i32]=0.032419064745873624;
p.buf[2274 as i32]=0.02507279631863692;
p.buf[2275 as i32]=0.021815919484544127;
p.buf[2276 as i32]=-0.04697535428082368;
p.buf[2277 as i32]=0.03807641163704601;
p.buf[2278 as i32]=0.012823954509717971;
p.buf[2279 as i32]=0.019442316980361876;
p.buf[2280 as i32]=0.058910427921161884;
p.buf[2281 as i32]=0.06665370657965328;
p.buf[2282 as i32]=-0.11534377432291759;
p.buf[2283 as i32]=0.030157717966960696;
p.buf[2284 as i32]=0.07260593395035811;
p.buf[2285 as i32]=0.033162388755825604;
p.buf[2286 as i32]=0.12308308307847508;
p.buf[2287 as i32]=0.059756281320302716;
p.buf[2288 as i32]=0.0786721901577839;
p.buf[2289 as i32]=0.05788933761450942;
p.buf[2290 as i32]=-0.04599434377297922;
p.buf[2291 as i32]=0.014301654280461552;
p.buf[2292 as i32]=0.031025359537371726;
p.buf[2293 as i32]=0.05197665308169737;
p.buf[2294 as i32]=-0.054217636685307734;
p.buf[2295 as i32]=0.1086075186591361;
p.buf[2296 as i32]=0.06521155996933302;
p.buf[2297 as i32]=-0.09556572433775459;
p.buf[2298 as i32]=0.009027759719590786;
p.buf[2299 as i32]=-0.04694435434397876;
p.buf[2300 as i32]=0.05072429410467538;
p.buf[2301 as i32]=-0.018773910774131503;
p.buf[2302 as i32]=-0.07123059227869576;
p.buf[2303 as i32]=0.08683138950821764;
p.buf[2304 as i32]=-0.015747320009761485;
p.buf[2305 as i32]=0.05915763488760547;
p.buf[2306 as i32]=0.03732837990038761;
p.buf[2307 as i32]=-0.08209912533455394;
p.buf[2308 as i32]=-0.02916138269428432;
p.buf[2309 as i32]=-0.0414581507949107;
p.buf[2310 as i32]=-0.017396908999295572;
p.buf[2311 as i32]=0.01675787210534019;
p.buf[2312 as i32]=-0.09962197362287585;
p.buf[2313 as i32]=-0.10171079249272524;
p.buf[2314 as i32]=0.01720145013107272;
p.buf[2315 as i32]=0.0884310035635222;
p.buf[2316 as i32]=-0.11308201134424395;
p.buf[2317 as i32]=0.015434961086340506;
p.buf[2318 as i32]=0.09496809996767046;
p.buf[2319 as i32]=0.052528538547574936;
p.buf[2320 as i32]=0.03380681488859649;
p.buf[2321 as i32]=0.14467925356250047;
p.buf[2322 as i32]=0.015787665426581266;
p.buf[2323 as i32]=-0.06393473780800697;
p.buf[2324 as i32]=0.0651144408632536;
p.buf[2325 as i32]=-0.028600531314216356;
p.buf[2326 as i32]=-0.008818035435981097;
p.buf[2327 as i32]=-0.16881630533805395;
p.buf[2328 as i32]=-0.1263688325426033;
p.buf[2329 as i32]=-0.10148920683494758;
p.buf[2330 as i32]=-0.08580145249447055;
p.buf[2331 as i32]=0.013604540406132392;
p.buf[2332 as i32]=-0.03513250533079903;
p.buf[2333 as i32]=-0.0951883990503423;
p.buf[2334 as i32]=-0.07344118734428975;
p.buf[2335 as i32]=0.051748096976492464;
p.buf[2336 as i32]=-0.06685703182709797;
p.buf[2337 as i32]=-0.026869454664260217;
p.buf[2338 as i32]=-0.009506332403917758;
p.buf[2339 as i32]=-0.045777170463193705;
p.buf[2340 as i32]=0.07753727969775637;
p.buf[2341 as i32]=0.011009749968390352;
p.buf[2342 as i32]=0.011417902665907068;
p.buf[2343 as i32]=0.025682624020442787;
p.buf[2344 as i32]=-0.07695972994438897;
p.buf[2345 as i32]=0.09294933526658399;
p.buf[2346 as i32]=-0.032336444209732654;
p.buf[2347 as i32]=-0.08722262921565879;
p.buf[2348 as i32]=0.030949101139557268;
p.buf[2349 as i32]=0.09228181991721844;
p.buf[2350 as i32]=-0.0913846098415678;
p.buf[2351 as i32]=-0.05809899470883967;
p.buf[2352 as i32]=0.03868778324943724;
p.buf[2353 as i32]=-0.08338590202980546;
p.buf[2354 as i32]=-0.014316845843372472;
p.buf[2355 as i32]=-0.035820265403243096;
p.buf[2356 as i32]=0.04683053343598512;
p.buf[2357 as i32]=0.048357187895039185;
p.buf[2358 as i32]=0.10056821502577948;
p.buf[2359 as i32]=0.013344031150151857;
p.buf[2360 as i32]=-0.07701571328450763;
p.buf[2361 as i32]=-0.005025540616066529;
p.buf[2362 as i32]=-0.055248528126851534;
p.buf[2363 as i32]=0.03178776693575328;
p.buf[2364 as i32]=0.011013806715862256;
p.buf[2365 as i32]=0.06879790427117545;
p.buf[2366 as i32]=-0.0009032213065367407;
p.buf[2367 as i32]=0.08503250279770594;
p.buf[2368 as i32]=0.0006538257657879731;
p.buf[2369 as i32]=0.0859541366553965;
p.buf[2370 as i32]=0.05923044406518875;
p.buf[2371 as i32]=0.09646138183900906;
p.buf[2372 as i32]=-0.11001664796350596;
p.buf[2373 as i32]=-0.02146826316739708;
p.buf[2374 as i32]=-0.00071789656092058;
p.buf[2375 as i32]=-0.07131319152533859;
p.buf[2376 as i32]=0.02491770518607612;
p.buf[2377 as i32]=0.12635528815511624;
p.buf[2378 as i32]=-0.07253678081194007;
p.buf[2379 as i32]=-0.07629261176044179;
p.buf[2380 as i32]=0.09474110607191;
p.buf[2381 as i32]=0.07318732034749009;
p.buf[2382 as i32]=0.039649938600368285;
p.buf[2383 as i32]=-0.06461548580258866;
p.buf[2384 as i32]=0.003532692112892992;
p.buf[2385 as i32]=-0.04701818399394706;
p.buf[2386 as i32]=-0.038408680888367686;
p.buf[2387 as i32]=-0.1238323914761227;
p.buf[2388 as i32]=-0.02853433896934559;
p.buf[2389 as i32]=0.12127333241241328;
p.buf[2390 as i32]=-0.13261082378670946;
p.buf[2391 as i32]=-0.1307396268848662;
p.buf[2392 as i32]=-0.0054143503313124584;
p.buf[2393 as i32]=-0.016791191126625624;
p.buf[2394 as i32]=-0.05123680883379588;
p.buf[2395 as i32]=0.09231782689382038;
p.buf[2396 as i32]=-0.024728579887684402;
p.buf[2397 as i32]=0.04494078507610308;
p.buf[2398 as i32]=0.07502156860032463;
p.buf[2399 as i32]=0.12145782256159308;
p.buf[2400 as i32]=0.049017350256335794;
p.buf[2401 as i32]=0.04740563159924435;
p.buf[2402 as i32]=-0.03915459937921304;
p.buf[2403 as i32]=-0.022295627049920018;
p.buf[2404 as i32]=0.04879413084049816;
p.buf[2405 as i32]=0.033669776680348526;
p.buf[2406 as i32]=-0.020090070416951433;
p.buf[2407 as i32]=0.036079187169959344;
p.buf[2408 as i32]=0.013690227763389256;
p.buf[2409 as i32]=0.04613317001195076;
p.buf[2410 as i32]=0.01782381000915545;
p.buf[2411 as i32]=-0.05085117423728894;
p.buf[2412 as i32]=0.055932775920831096;
p.buf[2413 as i32]=0.016961813054042336;
p.buf[2414 as i32]=0.0550643073069742;
p.buf[2415 as i32]=-0.009712851093149148;
p.buf[2416 as i32]=0.07265834345848586;
p.buf[2417 as i32]=-0.024776875128736917;
p.buf[2418 as i32]=-0.056162631860825575;
p.buf[2419 as i32]=0.034727743058069874;
p.buf[2420 as i32]=0.09843247445877394;
p.buf[2421 as i32]=0.08132360062495482;
p.buf[2422 as i32]=0.007465485511464782;
p.buf[2423 as i32]=-0.044214116997766985;
p.buf[2424 as i32]=0.052182341224690336;
p.buf[2425 as i32]=0.1242872905096213;
p.buf[2426 as i32]=-0.028311144229848883;
p.buf[2427 as i32]=0.05930890475086909;
p.buf[2428 as i32]=-0.03856368923186298;
p.buf[2429 as i32]=-0.010821027045697536;
p.buf[2430 as i32]=-0.05305360648141503;
p.buf[2431 as i32]=-0.04516257605649781;
p.buf[2432 as i32]=-0.04973219519224142;
p.buf[2433 as i32]=-0.00581863272003844;
p.buf[2434 as i32]=-0.030295039673742856;
p.buf[2435 as i32]=-0.0036877867644138818;
p.buf[2436 as i32]=-0.032251390804398185;
p.buf[2437 as i32]=-0.004005801627671264;
p.buf[2438 as i32]=-0.006657027426544564;
p.buf[2439 as i32]=0.021393185051934428;
p.buf[2440 as i32]=0.01583712971417746;
p.buf[2441 as i32]=-0.03317436567894542;
p.buf[2442 as i32]=-0.008541545914541253;
p.buf[2443 as i32]=-0.028358170253121283;
p.buf[2444 as i32]=0.007752741890029237;
p.buf[2445 as i32]=-0.003812012951356212;
p.buf[2446 as i32]=-0.018658933836572925;
p.buf[2447 as i32]=-0.02609255307725373;
p.buf[2448 as i32]=0.021949292292794458;
p.buf[2449 as i32]=0.0016045172010534746;
p.buf[2450 as i32]=-0.0037678968497086096;
p.buf[2451 as i32]=0.0017977480940230982;
p.buf[2452 as i32]=0.03864202057328358;
p.buf[2453 as i32]=-0.018970623496812857;
p.buf[2454 as i32]=-0.005010992999412952;
p.buf[2455 as i32]=-0.03953587159277757;
p.buf[2456 as i32]=-0.02373890883950551;
p.buf[2457 as i32]=0.042731623152166213;
p.buf[2458 as i32]=-0.013133034303112185;
p.buf[2459 as i32]=0.0025466044584031376;
p.buf[2460 as i32]=-0.014401154973278273;
p.buf[2461 as i32]=-0.004747705254262576;
p.buf[2462 as i32]=-0.03971567738127603;
p.buf[2463 as i32]=-0.027595673804589247;
p.buf[2464 as i32]=0.028513850903617438;
p.buf[2465 as i32]=-0.04947045132717766;
p.buf[2466 as i32]=-0.0019827904832965372;
p.buf[2467 as i32]=0.0042907275696331265;
p.buf[2468 as i32]=-0.09351073801576859;
p.buf[2469 as i32]=-0.044049721533236;
p.buf[2470 as i32]=-0.11712889421321086;
p.buf[2471 as i32]=0.029904052588959538;
p.buf[2472 as i32]=-0.040683099061980955;
p.buf[2473 as i32]=0.033757287313911845;
p.buf[2474 as i32]=0.0817502438632623;
p.buf[2475 as i32]=-0.0896124407945591;
p.buf[2476 as i32]=-0.01862507152960347;
p.buf[2477 as i32]=0.05807266525782847;
p.buf[2478 as i32]=0.06353178789312225;
p.buf[2479 as i32]=-0.08032264533797473;
p.buf[2480 as i32]=0.14345723792786488;
p.buf[2481 as i32]=-0.12957465390247674;
p.buf[2482 as i32]=-0.007627627838711008;
p.buf[2483 as i32]=0.036564062669110914;
p.buf[2484 as i32]=-0.016154237247421824;
p.buf[2485 as i32]=-0.0172600404331978;
p.buf[2486 as i32]=0.018929483398039845;
p.buf[2487 as i32]=0.044780678906173696;
p.buf[2488 as i32]=-0.01541113186448021;
p.buf[2489 as i32]=0.11601649659572204;
p.buf[2490 as i32]=-0.05590836063423909;
p.buf[2491 as i32]=-0.014411033669343255;
p.buf[2492 as i32]=-0.09517320480744915;
p.buf[2493 as i32]=0.11754582052751679;
p.buf[2494 as i32]=0.10209059091727547;
p.buf[2495 as i32]=-0.06010177449866089;
p.buf[2496 as i32]=-0.03523217167734694;
p.buf[2497 as i32]=0.013866213109529383;
p.buf[2498 as i32]=0.06882815221464113;
p.buf[2499 as i32]=0.025069972695574726;
p.buf[2500 as i32]=-0.10772873602286528;
p.buf[2501 as i32]=-0.03645372309881299;
p.buf[2502 as i32]=-0.07364521681484447;
p.buf[2503 as i32]=0.05375871146922537;
p.buf[2504 as i32]=0.010050993916159759;
p.buf[2505 as i32]=-0.03197278930573775;
p.buf[2506 as i32]=-0.01804671892009479;
p.buf[2507 as i32]=-0.007516229117632938;
p.buf[2508 as i32]=-0.0018253425605182186;
p.buf[2509 as i32]=-0.036555207820952056;
p.buf[2510 as i32]=0.009314346886579516;
p.buf[2511 as i32]=0.04311087407039447;
p.buf[2512 as i32]=-0.09353245364721556;
p.buf[2513 as i32]=0.01702418823567129;
p.buf[2514 as i32]=0.00024360512537931553;
p.buf[2515 as i32]=0.08673864120261268;
p.buf[2516 as i32]=-0.06883005460897997;
p.buf[2517 as i32]=0.030674218407504453;
p.buf[2518 as i32]=-0.035707454102668075;
p.buf[2519 as i32]=-0.05082884760065665;
p.buf[2520 as i32]=0.04012068844132406;
p.buf[2521 as i32]=-0.05495869927757089;
p.buf[2522 as i32]=0.07672533666888219;
p.buf[2523 as i32]=0.005574770231305656;
p.buf[2524 as i32]=-0.006018070791720771;
p.buf[2525 as i32]=-0.028866592278324922;
p.buf[2526 as i32]=-0.0437298185123669;
p.buf[2527 as i32]=-0.01483857431413549;
p.buf[2528 as i32]=0.0012181736528313607;
p.buf[2529 as i32]=0.0762248874678384;
p.buf[2530 as i32]=0.07090000198959855;
p.buf[2531 as i32]=0.044386427619144936;
p.buf[2532 as i32]=0.05100968480572532;
p.buf[2533 as i32]=-0.07710901123227996;
p.buf[2534 as i32]=0.06902973829933906;
p.buf[2535 as i32]=0.10036740558030599;
p.buf[2536 as i32]=0.14614010192735055;
p.buf[2537 as i32]=0.021594937894174035;
p.buf[2538 as i32]=-0.042103424107393254;
p.buf[2539 as i32]=0.053102220875350874;
p.buf[2540 as i32]=-0.030021255641051934;
p.buf[2541 as i32]=0.04752426118757516;
p.buf[2542 as i32]=0.047407020162530185;
p.buf[2543 as i32]=-0.04978790888279435;
p.buf[2544 as i32]=0.015751358199568903;
p.buf[2545 as i32]=0.0413642516561907;
p.buf[2546 as i32]=0.09166800133036955;
p.buf[2547 as i32]=0.04946632241767327;
p.buf[2548 as i32]=0.10102675548296686;
p.buf[2549 as i32]=0.08935362753026553;
p.buf[2550 as i32]=0.0936541691183718;
p.buf[2551 as i32]=-0.04700294212484415;
p.buf[2552 as i32]=-0.07474966375465923;
p.buf[2553 as i32]=-0.16767956772097634;
p.buf[2554 as i32]=-0.08696176197295087;
p.buf[2555 as i32]=-0.023201569288827828;
p.buf[2556 as i32]=0.10273625858503711;
p.buf[2557 as i32]=0.02013961287910684;
p.buf[2558 as i32]=0.01759751936175755;
p.buf[2559 as i32]=0.017643986216973304;
p.buf[2560 as i32]=-0.010190695782342156;
p.buf[2561 as i32]=-0.07506151740061683;
p.buf[2562 as i32]=0.011581197411875074;
p.buf[2563 as i32]=-0.08687050807745673;
p.buf[2564 as i32]=0.12653124526734466;
p.buf[2565 as i32]=0.08873182429440774;
p.buf[2566 as i32]=-0.0026532515385474338;
p.buf[2567 as i32]=-0.05446985103057783;
p.buf[2568 as i32]=-0.08346018688511374;
p.buf[2569 as i32]=-0.06598647592438785;
p.buf[2570 as i32]=-0.021552282135165947;
p.buf[2571 as i32]=0.030540346246750814;
p.buf[2572 as i32]=-0.07120277357770685;
p.buf[2573 as i32]=0.038741074588095385;
p.buf[2574 as i32]=-0.10107583186426017;
p.buf[2575 as i32]=0.0853019666746668;
p.buf[2576 as i32]=-0.02355071308761665;
p.buf[2577 as i32]=0.04225840349081643;
p.buf[2578 as i32]=-0.07297618960861553;
p.buf[2579 as i32]=-0.03326822691808215;
p.buf[2580 as i32]=-0.07738830749359513;
p.buf[2581 as i32]=0.006778765851649839;
p.buf[2582 as i32]=-0.010932115451872022;
p.buf[2583 as i32]=0.032277521360623763;
p.buf[2584 as i32]=0.010909650829976294;
p.buf[2585 as i32]=-0.10289473633499005;
p.buf[2586 as i32]=-0.025231312865960327;
p.buf[2587 as i32]=0.08500102982007447;
p.buf[2588 as i32]=-0.052986142919985414;
p.buf[2589 as i32]=-0.020637451690947654;
p.buf[2590 as i32]=0.007741954345224782;
p.buf[2591 as i32]=-0.016096343267772976;
p.buf[2592 as i32]=0.00996365657968064;
p.buf[2593 as i32]=-0.061545496324576995;
p.buf[2594 as i32]=0.09113084125719997;
p.buf[2595 as i32]=-0.03608776515513772;
p.buf[2596 as i32]=0.026206138131861716;
p.buf[2597 as i32]=0.02058869314039978;
p.buf[2598 as i32]=0.055040739008588996;
p.buf[2599 as i32]=0.02800464665784315;
p.buf[2600 as i32]=0.057192385973910694;
p.buf[2601 as i32]=0.015485665467061985;
p.buf[2602 as i32]=0.0348275903851922;
p.buf[2603 as i32]=0.006271840527761616;
p.buf[2604 as i32]=0.03686603072486826;
p.buf[2605 as i32]=0.06718676178999963;
p.buf[2606 as i32]=-0.01968086590218256;
p.buf[2607 as i32]=-0.051757946299383795;
p.buf[2608 as i32]=-0.004664822140112503;
p.buf[2609 as i32]=-0.07212332194919464;
p.buf[2610 as i32]=0.07993203448688332;
p.buf[2611 as i32]=-0.09544462513873828;
p.buf[2612 as i32]=-0.0012616675170530423;
p.buf[2613 as i32]=-0.054575903286306154;
p.buf[2614 as i32]=0.11304367507711617;
p.buf[2615 as i32]=-0.0029308063993575256;
p.buf[2616 as i32]=-0.03341830095239514;
p.buf[2617 as i32]=-0.10626343331016096;
p.buf[2618 as i32]=-0.07690338497646275;
p.buf[2619 as i32]=-0.035848460409533434;
p.buf[2620 as i32]=-0.05977138267261261;
p.buf[2621 as i32]=-0.14443375842818895;
p.buf[2622 as i32]=-0.02773128175337549;
p.buf[2623 as i32]=-0.08631336409672018;
p.buf[2624 as i32]=-0.03156092340458135;
p.buf[2625 as i32]=-0.1356009178144149;
p.buf[2626 as i32]=0.06919756901769199;
p.buf[2627 as i32]=-0.048595049576429426;
p.buf[2628 as i32]=0.018652671994244672;
p.buf[2629 as i32]=0.05126471254281493;
p.buf[2630 as i32]=0.05390400778778551;
p.buf[2631 as i32]=-0.12176642853462505;
p.buf[2632 as i32]=-0.058855974884964905;
p.buf[2633 as i32]=0.10684156775579129;
p.buf[2634 as i32]=0.05239155860986247;
p.buf[2635 as i32]=-0.058724946611794865;
p.buf[2636 as i32]=0.04236331275718919;
p.buf[2637 as i32]=0.009530618863466097;
p.buf[2638 as i32]=-0.014600970992216898;
p.buf[2639 as i32]=0.006970517739327913;
p.buf[2640 as i32]=0.06680420753252136;
p.buf[2641 as i32]=-0.08589403811983633;
p.buf[2642 as i32]=-0.003024115141427212;
p.buf[2643 as i32]=-0.044571870411290605;
p.buf[2644 as i32]=0.043557744156006564;
p.buf[2645 as i32]=-0.0011372687167607138;
p.buf[2646 as i32]=-0.022843521041841595;
p.buf[2647 as i32]=-0.051782290637705786;
p.buf[2648 as i32]=0.06196889257674922;
p.buf[2649 as i32]=0.12899879022218966;
p.buf[2650 as i32]=0.05361422458138816;
p.buf[2651 as i32]=-0.015578177021759551;
p.buf[2652 as i32]=-0.10650108217938703;
p.buf[2653 as i32]=-0.03091360322547595;
p.buf[2654 as i32]=-0.014281727329222994;
p.buf[2655 as i32]=-0.07669231947620465;
p.buf[2656 as i32]=-0.06421648576588429;
p.buf[2657 as i32]=0.014886603778999858;
p.buf[2658 as i32]=0.057855046557102635;
p.buf[2659 as i32]=-0.1952285813158005;
p.buf[2660 as i32]=0.13757226462723796;
p.buf[2661 as i32]=-0.038506497634760994;
p.buf[2662 as i32]=0.031361174935999374;
p.buf[2663 as i32]=0.06322638342836542;
p.buf[2664 as i32]=-0.1097797468963132;
p.buf[2665 as i32]=-0.07894992370514016;
p.buf[2666 as i32]=-0.0970880241198558;
p.buf[2667 as i32]=-0.06534671397950727;
p.buf[2668 as i32]=-0.0741386581107283;
p.buf[2669 as i32]=0.023883841591427455;
p.buf[2670 as i32]=0.10813381663142153;
p.buf[2671 as i32]=-0.04900557396530786;
p.buf[2672 as i32]=-0.011773923926583772;
p.buf[2673 as i32]=-0.022558212274942264;
p.buf[2674 as i32]=0.03343755666642188;
p.buf[2675 as i32]=-0.10900171825974574;
p.buf[2676 as i32]=0.09744646993704215;
p.buf[2677 as i32]=0.0172409626681201;
p.buf[2678 as i32]=-0.09126613600500594;
p.buf[2679 as i32]=-0.024650815690450762;
p.buf[2680 as i32]=-0.0529694354413514;
p.buf[2681 as i32]=-0.05816658405802852;
p.buf[2682 as i32]=0.03892720835806401;
p.buf[2683 as i32]=0.0012424409539262347;
p.buf[2684 as i32]=0.08919864885605967;
p.buf[2685 as i32]=0.01159613262364593;
p.buf[2686 as i32]=-0.014862446632257685;
p.buf[2687 as i32]=-0.04425674472996734;
p.buf[2688 as i32]=-0.0073712824881515225;
p.buf[2689 as i32]=0.08351918467168341;
p.buf[2690 as i32]=-0.03607764687046637;
p.buf[2691 as i32]=0.05745665915506672;
p.buf[2692 as i32]=-0.06382087368849955;
p.buf[2693 as i32]=-0.019069573125596314;
p.buf[2694 as i32]=-0.06045230034821946;
p.buf[2695 as i32]=0.10691862349068888;
p.buf[2696 as i32]=0.08337128609388028;
p.buf[2697 as i32]=0.06377763068095323;
p.buf[2698 as i32]=0.03192213211773352;
p.buf[2699 as i32]=0.00048434729844969415;
p.buf[2700 as i32]=-0.03106700985384118;
p.buf[2701 as i32]=0.025393866234349905;
p.buf[2702 as i32]=0.04635278326651624;
p.buf[2703 as i32]=-0.07020162763079915;
p.buf[2704 as i32]=-0.04681626221950248;
p.buf[2705 as i32]=-0.04814023528212541;
p.buf[2706 as i32]=0.10144903666203701;
p.buf[2707 as i32]=-0.07091492810481975;
p.buf[2708 as i32]=0.11669689166875333;
p.buf[2709 as i32]=0.034469180575983666;
p.buf[2710 as i32]=0.02603927734482951;
p.buf[2711 as i32]=0.014509931670389073;
p.buf[2712 as i32]=-0.07585502447882378;
p.buf[2713 as i32]=0.04032105231117747;
p.buf[2714 as i32]=0.06625037486659176;
p.buf[2715 as i32]=-0.09801642848375525;
p.buf[2716 as i32]=-0.07028378119637577;
p.buf[2717 as i32]=-0.10910404225705685;
p.buf[2718 as i32]=0.056044919178896105;
p.buf[2719 as i32]=0.005878184376838433;
p.buf[2720 as i32]=0.06839539478142809;
p.buf[2721 as i32]=-0.02636017339305027;
p.buf[2722 as i32]=-0.054317202257904575;
p.buf[2723 as i32]=0.06457777017149302;
p.buf[2724 as i32]=-0.06917473643382631;
p.buf[2725 as i32]=0.07307385010781099;
p.buf[2726 as i32]=-0.0834466998525988;
p.buf[2727 as i32]=0.05622924031944713;
p.buf[2728 as i32]=-0.07250937530932922;
p.buf[2729 as i32]=-0.001413090561811627;
p.buf[2730 as i32]=-0.049016788841065195;
p.buf[2731 as i32]=0.053317610040972255;
p.buf[2732 as i32]=0.06650986767712516;
p.buf[2733 as i32]=-0.06957264723382943;
p.buf[2734 as i32]=-0.01439253227528981;
p.buf[2735 as i32]=0.04495496403344443;
p.buf[2736 as i32]=0.016412815482319286;
p.buf[2737 as i32]=0.03882202665748216;
p.buf[2738 as i32]=-0.05413215995243579;
p.buf[2739 as i32]=-0.053781596139559025;
p.buf[2740 as i32]=0.06173019112585909;
p.buf[2741 as i32]=-0.02942596816615259;
p.buf[2742 as i32]=0.017520805983895136;
p.buf[2743 as i32]=-0.028176398878005104;
p.buf[2744 as i32]=0.0745010797944917;
p.buf[2745 as i32]=0.01079113523370705;
p.buf[2746 as i32]=0.07245719503713914;
p.buf[2747 as i32]=-0.08567061152474988;
p.buf[2748 as i32]=0.014138329406281906;
p.buf[2749 as i32]=0.05235995615640756;
p.buf[2750 as i32]=-0.01633614493087234;
p.buf[2751 as i32]=0.002785743416716494;
p.buf[2752 as i32]=0.057018628318352485;
p.buf[2753 as i32]=0.12742155277209166;
p.buf[2754 as i32]=0.032313052922685985;
p.buf[2755 as i32]=-0.0642842846706057;
p.buf[2756 as i32]=0.04463851969549701;
p.buf[2757 as i32]=-0.05104783420303747;
p.buf[2758 as i32]=-0.10324813561812624;
p.buf[2759 as i32]=0.0827663593911587;
p.buf[2760 as i32]=0.006034426608503948;
p.buf[2761 as i32]=-0.06476805391401934;
p.buf[2762 as i32]=0.01475807602632195;
p.buf[2763 as i32]=-0.02394498268630934;
p.buf[2764 as i32]=-0.06852383364706202;
p.buf[2765 as i32]=0.0414718103542519;
p.buf[2766 as i32]=-0.08859069435875813;
p.buf[2767 as i32]=-0.07770544851897783;
p.buf[2768 as i32]=0.055309937854068215;
p.buf[2769 as i32]=0.012369397881454133;
p.buf[2770 as i32]=0.015296454977653773;
p.buf[2771 as i32]=0.0009331123513449398;
p.buf[2772 as i32]=0.045164310749356104;
p.buf[2773 as i32]=0.04689667332344655;
p.buf[2774 as i32]=-0.029321557999281416;
p.buf[2775 as i32]=-0.042728238501808645;
p.buf[2776 as i32]=0.07033706327769332;
p.buf[2777 as i32]=-0.025815894941375383;
p.buf[2778 as i32]=0.07733581764589342;
p.buf[2779 as i32]=-0.06737613959005373;
p.buf[2780 as i32]=-0.07559358538464307;
p.buf[2781 as i32]=-0.06378429453687906;
p.buf[2782 as i32]=0.013539113476552235;
p.buf[2783 as i32]=0.0015066910539350761;
p.buf[2784 as i32]=-0.05539021097881832;
p.buf[2785 as i32]=0.01727160846444416;
p.buf[2786 as i32]=-0.10615606667323989;
p.buf[2787 as i32]=0.0346039808167274;
p.buf[2788 as i32]=-0.12626749548968952;
p.buf[2789 as i32]=-0.08872552888375354;
p.buf[2790 as i32]=0.10074673960818128;
p.buf[2791 as i32]=0.046566615833631586;
p.buf[2792 as i32]=-0.08184074500169612;
p.buf[2793 as i32]=-0.05598986450366938;
p.buf[2794 as i32]=0.01107002521395619;
p.buf[2795 as i32]=-0.020859960888570412;
p.buf[2796 as i32]=-0.009593004162035795;
p.buf[2797 as i32]=-0.01606385567098561;
p.buf[2798 as i32]=-0.0964030912895348;
p.buf[2799 as i32]=-0.0940011237204303;
p.buf[2800 as i32]=-0.02474410500110713;
p.buf[2801 as i32]=-0.15595982825100477;
p.buf[2802 as i32]=0.029869488805484852;
p.buf[2803 as i32]=0.03738829754647864;
p.buf[2804 as i32]=0.06215056042182662;
p.buf[2805 as i32]=0.03423481908156152;
p.buf[2806 as i32]=-0.014652991853760023;
p.buf[2807 as i32]=-0.022355212186260187;
p.buf[2808 as i32]=0.04391321013096206;
p.buf[2809 as i32]=0.09247434071835128;
p.buf[2810 as i32]=-0.03297850560275915;
p.buf[2811 as i32]=-0.050793125485250654;
p.buf[2812 as i32]=0.03227777817353892;
p.buf[2813 as i32]=-0.08139173316530168;
p.buf[2814 as i32]=-0.0496347395969135;
p.buf[2815 as i32]=0.07073848568370258;
p.buf[2816 as i32]=0.08291353404673253;
p.buf[2817 as i32]=-0.015292295458672153;
p.buf[2818 as i32]=-0.05163855455201938;
p.buf[2819 as i32]=-0.04865683999188387;
p.buf[2820 as i32]=-0.06994338528209015;
p.buf[2821 as i32]=-0.12140132802833506;
p.buf[2822 as i32]=0.06506634277993673;
p.buf[2823 as i32]=0.058689496890561986;
p.buf[2824 as i32]=0.048880046534495354;
p.buf[2825 as i32]=-0.02039429831064901;
p.buf[2826 as i32]=0.028887257374243983;
p.buf[2827 as i32]=0.03911827117008981;
p.buf[2828 as i32]=-0.0002018616869789909;
p.buf[2829 as i32]=0.0011766842256723947;
p.buf[2830 as i32]=0.014180028507657925;
p.buf[2831 as i32]=-0.018260999753067105;
p.buf[2832 as i32]=-0.04127768450121986;
p.buf[2833 as i32]=0.011197333545933389;
p.buf[2834 as i32]=-0.03270411302492079;
p.buf[2835 as i32]=-0.002773969820443565;
p.buf[2836 as i32]=0.044273730909391185;
p.buf[2837 as i32]=-0.0940125649965364;
p.buf[2838 as i32]=0.08015653206494384;
p.buf[2839 as i32]=0.0271241941527723;
p.buf[2840 as i32]=0.01979880667359797;
p.buf[2841 as i32]=-0.018014550874171472;
p.buf[2842 as i32]=-0.07646860191291255;
p.buf[2843 as i32]=-0.01945187029581386;
p.buf[2844 as i32]=0.09778010394490087;
p.buf[2845 as i32]=-0.043773811341611936;
p.buf[2846 as i32]=-0.13929097349272423;
p.buf[2847 as i32]=-0.04932152709307983;
p.buf[2848 as i32]=-0.09458909938562035;
p.buf[2849 as i32]=-0.13776594945517173;
p.buf[2850 as i32]=0.059800974609301616;
p.buf[2851 as i32]=-0.04322684474931567;
p.buf[2852 as i32]=0.15453197655855289;
p.buf[2853 as i32]=-0.03847691824471669;
p.buf[2854 as i32]=0.03633159540273488;
p.buf[2855 as i32]=0.04039561506055597;
p.buf[2856 as i32]=-0.06553774039485391;
p.buf[2857 as i32]=-0.05363457624289855;
p.buf[2858 as i32]=0.0114636007332333;
p.buf[2859 as i32]=0.03213317106926092;
p.buf[2860 as i32]=0.09138441254985352;
p.buf[2861 as i32]=0.052071935082653724;
p.buf[2862 as i32]=-0.030974966087457693;
p.buf[2863 as i32]=-0.007960580820898486;
p.buf[2864 as i32]=0.06774591239060379;
p.buf[2865 as i32]=0.06067510661645102;
p.buf[2866 as i32]=0.036085672810640734;
p.buf[2867 as i32]=0.019561005964038296;
p.buf[2868 as i32]=-0.12118011528717235;
p.buf[2869 as i32]=-0.10394032984021738;
p.buf[2870 as i32]=-0.055269823655191536;
p.buf[2871 as i32]=0.10235896264274617;
p.buf[2872 as i32]=0.04456437189931442;
p.buf[2873 as i32]=-0.07041004827589242;
p.buf[2874 as i32]=-0.040410576393454294;
p.buf[2875 as i32]=0.10715893088741657;
p.buf[2876 as i32]=-0.0704088406097348;
p.buf[2877 as i32]=0.10780775694149886;
p.buf[2878 as i32]=-0.05500466811418026;
p.buf[2879 as i32]=0.06313505190741539;
p.buf[2880 as i32]=0.05874884030611494;
p.buf[2881 as i32]=-0.1366018804354531;
p.buf[2882 as i32]=0.006030830267963326;
p.buf[2883 as i32]=0.07697562390726849;
p.buf[2884 as i32]=-0.08215704374310623;
p.buf[2885 as i32]=0.027414220196948;
p.buf[2886 as i32]=0.02210221769095696;
p.buf[2887 as i32]=-0.030927302231512518;
p.buf[2888 as i32]=-0.010501391728993557;
p.buf[2889 as i32]=-0.017752511352936526;
p.buf[2890 as i32]=-0.056861429168663664;
p.buf[2891 as i32]=-0.06352790471948372;
p.buf[2892 as i32]=-0.03503560768367492;
p.buf[2893 as i32]=0.07946508643026064;
p.buf[2894 as i32]=0.081306677859736;
p.buf[2895 as i32]=-0.05003103835552535;
p.buf[2896 as i32]=-0.06238108638999235;
p.buf[2897 as i32]=0.05898543656299788;
p.buf[2898 as i32]=0.053679318460402865;
p.buf[2899 as i32]=0.09502813564706043;
p.buf[2900 as i32]=-0.16831139213542176;
p.buf[2901 as i32]=0.05848872540104014;
p.buf[2902 as i32]=-0.0667555488816109;
p.buf[2903 as i32]=-0.09969243329616045;
p.buf[2904 as i32]=0.004928139028352965;
p.buf[2905 as i32]=-0.06585210417910942;
p.buf[2906 as i32]=-0.027049189101548243;
p.buf[2907 as i32]=0.06289110468168026;
p.buf[2908 as i32]=0.026926567796823453;
p.buf[2909 as i32]=0.038702494298624865;
p.buf[2910 as i32]=0.02999142350350329;
p.buf[2911 as i32]=-0.06586971330112898;
p.buf[2912 as i32]=-0.026966744402195462;
p.buf[2913 as i32]=-0.06929779164291687;
p.buf[2914 as i32]=0.007410627104551982;
p.buf[2915 as i32]=0.036538812401844284;
p.buf[2916 as i32]=-0.05351581066617234;
p.buf[2917 as i32]=-0.037846090422617794;
p.buf[2918 as i32]=0.04674371663955667;
p.buf[2919 as i32]=0.10423501861678945;
p.buf[2920 as i32]=-0.03181692110972787;
p.buf[2921 as i32]=-0.020137597920408246;
p.buf[2922 as i32]=0.06326811940182998;
p.buf[2923 as i32]=-0.07242376268911992;
p.buf[2924 as i32]=-0.01655760923396445;
p.buf[2925 as i32]=-0.013608555785742372;
p.buf[2926 as i32]=0.08529833365108414;
p.buf[2927 as i32]=-0.03028547978594292;
p.buf[2928 as i32]=0.09005797270241812;
p.buf[2929 as i32]=-0.06200036326532922;
p.buf[2930 as i32]=-0.027088414243500683;
p.buf[2931 as i32]=0.06238269419427124;
p.buf[2932 as i32]=0.0713336506510917;
p.buf[2933 as i32]=-0.05762247470663758;
p.buf[2934 as i32]=-0.009666984526272628;
p.buf[2935 as i32]=-0.029194653091965592;
p.buf[2936 as i32]=0.04062029896061415;
p.buf[2937 as i32]=0.0813585659628099;
p.buf[2938 as i32]=-0.018771188779495702;
p.buf[2939 as i32]=-0.11733149967825249;
p.buf[2940 as i32]=-0.007207153294623;
p.buf[2941 as i32]=0.006984675774916761;
p.buf[2942 as i32]=-0.04486549284557347;
p.buf[2943 as i32]=8.806259485854206e-05;
p.buf[2944 as i32]=-0.060214664357919376;
p.buf[2945 as i32]=-0.09272082444143055;
p.buf[2946 as i32]=0.02947073306210737;
p.buf[2947 as i32]=-0.08939576246413229;
p.buf[2948 as i32]=0.006648610434462256;
p.buf[2949 as i32]=0.008530339597894865;
p.buf[2950 as i32]=-0.06616682826763517;
p.buf[2951 as i32]=0.0977502968848093;
p.buf[2952 as i32]=-0.006778876764073812;
p.buf[2953 as i32]=-0.06638476198067694;
p.buf[2954 as i32]=-0.013174054816328109;
p.buf[2955 as i32]=-0.04884130685894521;
p.buf[2956 as i32]=-0.08831388730309275;
p.buf[2957 as i32]=-0.02756043423071354;
p.buf[2958 as i32]=-0.02081275497604456;
p.buf[2959 as i32]=0.027702599302238177;
p.buf[2960 as i32]=0.042474112378806335;
p.buf[2961 as i32]=0.025634586522912426;
p.buf[2962 as i32]=-0.07236163840716851;
p.buf[2963 as i32]=-0.08840417898629585;
p.buf[2964 as i32]=0.04164544442758047;
p.buf[2965 as i32]=0.0325729333986897;
p.buf[2966 as i32]=0.0856161041927413;
p.buf[2967 as i32]=0.006769033337878466;
p.buf[2968 as i32]=-0.09442596519401729;
p.buf[2969 as i32]=0.07414884729950301;
p.buf[2970 as i32]=-0.05623103414735857;
p.buf[2971 as i32]=-0.04288407245461604;
p.buf[2972 as i32]=-0.019924745700090087;
p.buf[2973 as i32]=0.08156460097623511;
p.buf[2974 as i32]=-0.053867228208485475;
p.buf[2975 as i32]=0.0817140345298017;
p.buf[2976 as i32]=0.03605885809963351;
p.buf[2977 as i32]=0.015221318184331681;
p.buf[2978 as i32]=0.043458708499056586;
p.buf[2979 as i32]=-0.018179368785932244;
p.buf[2980 as i32]=0.020728711286714455;
p.buf[2981 as i32]=-0.0619477383840597;
p.buf[2982 as i32]=0.07849276186751784;
p.buf[2983 as i32]=0.00876046417854994;
p.buf[2984 as i32]=0.012441093843540153;
p.buf[2985 as i32]=-0.09900558721472373;
p.buf[2986 as i32]=0.05655049943876477;
p.buf[2987 as i32]=-0.03511128484128225;
p.buf[2988 as i32]=-0.01483102580807499;
p.buf[2989 as i32]=-0.13250628675030965;
p.buf[2990 as i32]=0.06484530892138411;
p.buf[2991 as i32]=0.025023567464889523;
p.buf[2992 as i32]=1.3310207409941728;
p.buf[2993 as i32]=1.2190083611405593;
p.buf[2994 as i32]=1.496760822172037;
p.buf[2995 as i32]=1.2646253780600012;
p.buf[2996 as i32]=1.2052910381643118;
p.buf[2997 as i32]=1.2073533581334261;
p.buf[2998 as i32]=1.8139129045158338;
p.buf[2999 as i32]=1.3404720949974411;
p.buf[3000 as i32]=1.112019831830483;
p.buf[3001 as i32]=1.4247031520821662;
p.buf[3002 as i32]=1.5393454244844997;
p.buf[3003 as i32]=1.2016099300435978;
p.buf[3004 as i32]=1.2871648211571083;
p.buf[3005 as i32]=1.687772934118609;
p.buf[3006 as i32]=1.4742743729178416;
p.buf[3007 as i32]=1.2542334860970283;
p.buf[3008 as i32]=0.019607097251206212;
p.buf[3009 as i32]=0.09098835574093454;
p.buf[3010 as i32]=0.24959008981988443;
p.buf[3011 as i32]=-0.1260531963743721;
p.buf[3012 as i32]=-0.13167821238590122;
p.buf[3013 as i32]=-0.1275808681988908;
p.buf[3014 as i32]=0.19097364451523674;
p.buf[3015 as i32]=0.06621238381951856;
p.buf[3016 as i32]=-0.1414110588269533;
p.buf[3017 as i32]=-0.3883383514229957;
p.buf[3018 as i32]=0.17740214234699572;
p.buf[3019 as i32]=0.10752302569399125;
p.buf[3020 as i32]=-0.04040815682093323;
p.buf[3021 as i32]=-0.3026624365004278;
p.buf[3022 as i32]=0.25819550086547344;
p.buf[3023 as i32]=-0.026349398254616487;
p.buf[3024 as i32]=-0.06207974556704955;
p.buf[3025 as i32]=-0.08462788882729483;
p.buf[3026 as i32]=-0.06724158059345993;
p.buf[3027 as i32]=0.02675842039002116;
p.buf[3028 as i32]=0.12974711121346508;
p.buf[3029 as i32]=0.11434621473555735;
p.buf[3030 as i32]=-0.08932866979797684;
p.buf[3031 as i32]=-0.0429131285716553;
p.buf[3032 as i32]=0.08735834817887458;
p.buf[3033 as i32]=0.11470086943438126;
p.buf[3034 as i32]=-0.0373931888327733;
p.buf[3035 as i32]=-0.007761054415461262;
p.buf[3036 as i32]=0.006358271607407473;
p.buf[3037 as i32]=0.17024872604394764;
p.buf[3038 as i32]=0.022717033990077934;
p.buf[3039 as i32]=0.06358627634806975;
p.buf[3040 as i32]=0.02913292715256843;
p.buf[3041 as i32]=0.047260936011755905;
p.buf[3042 as i32]=-0.007767270615191662;
p.buf[3043 as i32]=0.09602660358271678;
p.buf[3044 as i32]=0.07784495170214326;
p.buf[3045 as i32]=-0.009349955213396795;
p.buf[3046 as i32]=-0.03806347574470109;
p.buf[3047 as i32]=-0.0855789126948511;
p.buf[3048 as i32]=0.09295231133306117;
p.buf[3049 as i32]=0.10591784745956512;
p.buf[3050 as i32]=-0.10659994523379356;
p.buf[3051 as i32]=-0.12183279753307309;
p.buf[3052 as i32]=0.09725805216376844;
p.buf[3053 as i32]=0.10406413566314024;
p.buf[3054 as i32]=-0.047614653354242274;
p.buf[3055 as i32]=-0.05439933060106428;
p.buf[3056 as i32]=-0.07357978964435259;
p.buf[3057 as i32]=-0.030226618690941957;
p.buf[3058 as i32]=-0.09202975588884242;
p.buf[3059 as i32]=0.09212599815893735;
p.buf[3060 as i32]=-0.04334148603777806;
p.buf[3061 as i32]=-0.013213826374120411;
p.buf[3062 as i32]=-0.1423510819524158;
p.buf[3063 as i32]=0.035968944735321126;
p.buf[3064 as i32]=0.020451877477539054;
p.buf[3065 as i32]=0.09550554009370396;
p.buf[3066 as i32]=-0.09008429967346931;
p.buf[3067 as i32]=0.016385825684834047;
p.buf[3068 as i32]=-0.01793086722337571;
p.buf[3069 as i32]=0.13379022344368646;
p.buf[3070 as i32]=-0.11225629186271555;
p.buf[3071 as i32]=-0.0026116329634278553;
p.buf[3072 as i32]=-0.037464475585165184;
p.buf[3073 as i32]=-0.012021377363086288;
p.buf[3074 as i32]=-0.06232451994911091;
p.buf[3075 as i32]=0.04403126886051503;
p.buf[3076 as i32]=0.0708039369196195;
p.buf[3077 as i32]=0.07402249168610849;
p.buf[3078 as i32]=-0.05146232500395654;
p.buf[3079 as i32]=-0.07717236475348326;
p.buf[3080 as i32]=0.10112447746049717;
p.buf[3081 as i32]=0.18514993043452024;
p.buf[3082 as i32]=-0.02039265215335485;
p.buf[3083 as i32]=-0.026125071335313128;
p.buf[3084 as i32]=-0.013899040435069433;
p.buf[3085 as i32]=0.041759432554059714;
p.buf[3086 as i32]=-0.017172516908216313;
p.buf[3087 as i32]=-0.05447884372516593;
p.buf[3088 as i32]=-0.6869630534782057;
p.buf[3089 as i32]=-0.0683413749241319;
p.buf[3090 as i32]=1.1877987971136756;
p.buf[3091 as i32]=-0.33911108062320633;
p.buf[3092 as i32]=0.04847290437299513;
p.buf[3093 as i32]=-0.8205362288961239;
p.buf[3094 as i32]=0.3920791743498622;
p.buf[3095 as i32]=0.39302567810285555;
p.buf[3096 as i32]=0.10742938088576454;
p.buf[3097 as i32]=-0.4871429384362205;
p.buf[3098 as i32]=-0.17185929712514153;
p.buf[3099 as i32]=0.5666305224463505;
p.buf[3100 as i32]=0.007354823329156998;
p.buf[3101 as i32]=-0.5062432168228277;
p.buf[3102 as i32]=0.41878153360005305;
p.buf[3103 as i32]=-0.3174678627182809;
p.buf[3104 as i32]=0.617807286134843;
p.buf[3105 as i32]=-0.1495127797718915;
p.buf[3106 as i32]=0.5933850539247203;
p.buf[3107 as i32]=-0.7663455385518947;
p.buf[3108 as i32]=-0.4959700092554989;
p.buf[3109 as i32]=0.08762970054330739;
p.buf[3110 as i32]=0.05656494855210621;
p.buf[3111 as i32]=-0.7221256892253439;
p.buf[3112 as i32]=-0.2939073370737043;
p.buf[3113 as i32]=-0.580795994474767;
p.buf[3114 as i32]=0.1610639636126384;
p.buf[3115 as i32]=0.2736185808825743;
p.buf[3116 as i32]=0.40172450081175837;
p.buf[3117 as i32]=0.24033316761666873;
p.buf[3118 as i32]=0.7956680249794454;
p.buf[3119 as i32]=-0.041969049713515935;
p.buf[3120 as i32]=-0.3527115211299083;
p.buf[3121 as i32]=-0.14819533818070296;
p.buf[3122 as i32]=0.04521645123180621;
p.buf[3123 as i32]=0.09939530025604709;
p.buf[3124 as i32]=-0.05484928872443216;
p.buf[3125 as i32]=-0.13735419665022408;
p.buf[3126 as i32]=1.2972604138965405;
p.buf[3127 as i32]=0.0055255566079294265;
p.buf[3128 as i32]=0.07670800881443884;
p.buf[3129 as i32]=-0.6275986405331334;
p.buf[3130 as i32]=-0.45232443782058385;
p.buf[3131 as i32]=-0.08336526556029923;
p.buf[3132 as i32]=0.0776865719080329;
p.buf[3133 as i32]=-0.011062385171831753;
p.buf[3134 as i32]=-0.5270220886708906;
p.buf[3135 as i32]=0.385959350141114;
p.buf[3136 as i32]=0.22681267912891637;
p.buf[3137 as i32]=-0.020304921449217896;
p.buf[3138 as i32]=-0.07924490859658397;
p.buf[3139 as i32]=0.4216890254909644;
p.buf[3140 as i32]=0.3390977416043301;
p.buf[3141 as i32]=0.03441763808934931;
p.buf[3142 as i32]=0.19954488951261143;
p.buf[3143 as i32]=0.5588260245259244;
p.buf[3144 as i32]=-0.5509859752114094;
p.buf[3145 as i32]=-0.780035510855526;
p.buf[3146 as i32]=0.028365480926656306;
p.buf[3147 as i32]=-0.4496736631071381;
p.buf[3148 as i32]=0.42355951993100466;
p.buf[3149 as i32]=-1.5402753075630267;
p.buf[3150 as i32]=0.6072393765464553;
p.buf[3151 as i32]=0.6807215515254702;
p.buf[3152 as i32]=0.3866960623744918;
p.buf[3153 as i32]=0.3231297070631665;
p.buf[3154 as i32]=0.41989608557385916;
p.buf[3155 as i32]=-0.07498072747211311;
p.buf[3156 as i32]=-0.14227739772621623;
p.buf[3157 as i32]=-0.2917257715430054;
p.buf[3158 as i32]=-1.0299454288208167;
p.buf[3159 as i32]=0.5730989084637611;
p.buf[3160 as i32]=-0.2684845297748785;
p.buf[3161 as i32]=-0.5859270517833308;
p.buf[3162 as i32]=1.1483252641767958;
p.buf[3163 as i32]=-0.07599317651320427;
p.buf[3164 as i32]=-0.3318676157663811;
p.buf[3165 as i32]=-0.30739374552820975;
p.buf[3166 as i32]=0.6852824689994284;
p.buf[3167 as i32]=-0.5823540328587742;
p.buf[3168 as i32]=-0.07937116792927497;
p.buf[3169 as i32]=0.9182137168302477;
p.buf[3170 as i32]=-0.18821344730978737;
p.buf[3171 as i32]=-0.09024956912331375;
p.buf[3172 as i32]=-0.7277962251350227;
p.buf[3173 as i32]=-0.01155624378192991;
p.buf[3174 as i32]=0.8616112090471056;
p.buf[3175 as i32]=0.09697292385259344;
p.buf[3176 as i32]=-0.3335198465582809;
p.buf[3177 as i32]=-0.45744591379885624;
p.buf[3178 as i32]=0.8781447071026166;
p.buf[3179 as i32]=0.4499318938644857;
p.buf[3180 as i32]=-0.8137818454260382;
p.buf[3181 as i32]=-0.8446454247445542;
p.buf[3182 as i32]=0.4128062039003384;
p.buf[3183 as i32]=-0.1456703277399625;
p.buf[3184 as i32]=-0.07621627543019986;
p.buf[3185 as i32]=-0.0013253817571173508;
p.buf[3186 as i32]=-0.05710640172652413;
p.buf[3187 as i32]=0.07452890781804285;
p.buf[3188 as i32]=0.10256101570216994;
p.buf[3189 as i32]=-0.039871852560187604;
p.buf[3190 as i32]=-0.06554973627379111;
p.buf[3191 as i32]=-0.025057048222631988;
p.buf[3192 as i32]=0.012793191769867325;
p.buf[3193 as i32]=0.13596645065105586;
p.buf[3194 as i32]=-0.08916614723740134;
p.buf[3195 as i32]=0.040808100154975574;
p.buf[3196 as i32]=-0.050330182242128395;
p.buf[3197 as i32]=0.2000056729088702;
p.buf[3198 as i32]=0.011881370873503976;
p.buf[3199 as i32]=0.03977663441524921;
p.buf[3200 as i32]=0.017848397179250963;
p.buf[3201 as i32]=-0.01113804980890092;
p.buf[3202 as i32]=-0.08830031894919875;
p.buf[3203 as i32]=0.09643408850310793;
p.buf[3204 as i32]=0.05897394323345672;
p.buf[3205 as i32]=0.07763482072140826;
p.buf[3206 as i32]=-0.1279906404875559;
p.buf[3207 as i32]=0.01918870681276865;
p.buf[3208 as i32]=0.06281028883407151;
p.buf[3209 as i32]=0.15624685430625318;
p.buf[3210 as i32]=0.020147861562933266;
p.buf[3211 as i32]=-0.020540572943628422;
p.buf[3212 as i32]=-0.010626247415940449;
p.buf[3213 as i32]=0.13670637148480047;
p.buf[3214 as i32]=-0.14276496046938952;
p.buf[3215 as i32]=0.07322496791313012;
p.buf[3216 as i32]=-0.07127462259736173;
p.buf[3217 as i32]=-0.13844219965559693;
p.buf[3218 as i32]=-0.10857179242588429;
p.buf[3219 as i32]=0.09395319055360979;
p.buf[3220 as i32]=0.0019208187674073418;
p.buf[3221 as i32]=-0.04405078393373713;
p.buf[3222 as i32]=-0.013053252807414373;
p.buf[3223 as i32]=0.050889252966566434;
p.buf[3224 as i32]=-0.03711003094858761;
p.buf[3225 as i32]=0.07251003099513531;
p.buf[3226 as i32]=-0.03530022497920603;
p.buf[3227 as i32]=-0.10891616029233171;
p.buf[3228 as i32]=-0.03187878517873296;
p.buf[3229 as i32]=0.21697736313795093;
p.buf[3230 as i32]=-0.03322766466436221;
p.buf[3231 as i32]=-0.03357500515174281;
p.buf[3232 as i32]=-0.07609368673681698;
p.buf[3233 as i32]=0.019616383649742494;
p.buf[3234 as i32]=0.013485033220166483;
p.buf[3235 as i32]=0.04954475842845838;
p.buf[3236 as i32]=-0.006933269167575848;
p.buf[3237 as i32]=0.02637249375690121;
p.buf[3238 as i32]=-0.07334375798049246;
p.buf[3239 as i32]=-0.03762889579532146;
p.buf[3240 as i32]=-0.03877019267859879;
p.buf[3241 as i32]=0.18676901844256735;
p.buf[3242 as i32]=-0.1524971450619488;
p.buf[3243 as i32]=-0.11417378060482626;
p.buf[3244 as i32]=-0.01369849771672739;
p.buf[3245 as i32]=0.06715767679057964;
p.buf[3246 as i32]=-0.06912290317524275;
p.buf[3247 as i32]=-0.010452949742679844;
p.buf[3248 as i32]=0.04982573982868834;
p.buf[3249 as i32]=0.034022238309057526;
p.buf[3250 as i32]=-0.04553333672091929;
p.buf[3251 as i32]=-0.005085953360445317;
p.buf[3252 as i32]=0.02488490981454872;
p.buf[3253 as i32]=-0.05745063405775106;
p.buf[3254 as i32]=-0.13905546440137695;
p.buf[3255 as i32]=-0.0076165385807964595;
p.buf[3256 as i32]=0.0172505985373443;
p.buf[3257 as i32]=0.2187337280154257;
p.buf[3258 as i32]=-0.1426870254282852;
p.buf[3259 as i32]=-0.017639795598406102;
p.buf[3260 as i32]=0.08388756501790764;
p.buf[3261 as i32]=0.0757066668235856;
p.buf[3262 as i32]=-0.00036989194318352424;
p.buf[3263 as i32]=0.022528173269994945;
p.buf[3264 as i32]=0.05659597785314727;
p.buf[3265 as i32]=-0.11074857465031658;
p.buf[3266 as i32]=-0.015155128778616264;
p.buf[3267 as i32]=0.08016515002420738;
p.buf[3268 as i32]=-0.012973354292828043;
p.buf[3269 as i32]=0.008055422664207638;
p.buf[3270 as i32]=-0.07027528269929514;
p.buf[3271 as i32]=0.025782927444490154;
p.buf[3272 as i32]=0.14211909712881926;
p.buf[3273 as i32]=0.0534265050004582;
p.buf[3274 as i32]=-0.019418677910611363;
p.buf[3275 as i32]=-0.02899563192896517;
p.buf[3276 as i32]=0.05026454770786754;
p.buf[3277 as i32]=0.15482434464678413;
p.buf[3278 as i32]=-0.1535864578583306;
p.buf[3279 as i32]=-0.07437010829972272;
p.buf[3280 as i32]=-0.030318974620011197;
p.buf[3281 as i32]=-0.0756514174251721;
p.buf[3282 as i32]=-0.02139141584340422;
p.buf[3283 as i32]=0.01787012440521074;
p.buf[3284 as i32]=-0.01151053641453444;
p.buf[3285 as i32]=0.009956534589799032;
p.buf[3286 as i32]=-0.021741920917370625;
p.buf[3287 as i32]=-0.08777621356308545;
p.buf[3288 as i32]=-0.0280638613473312;
p.buf[3289 as i32]=0.08967166902778048;
p.buf[3290 as i32]=-0.07206998100623761;
p.buf[3291 as i32]=-0.044635834061144256;
p.buf[3292 as i32]=0.10198131096663056;
p.buf[3293 as i32]=0.056275271160499796;
p.buf[3294 as i32]=-0.17353071731787736;
p.buf[3295 as i32]=-0.07612661593354762;
p.buf[3296 as i32]=0.05276110044667626;
p.buf[3297 as i32]=-0.10837335361803403;
p.buf[3298 as i32]=-0.15615917513876884;
p.buf[3299 as i32]=-0.0064720346944255385;
p.buf[3300 as i32]=-0.02442627912633348;
p.buf[3301 as i32]=-0.06749014776388441;
p.buf[3302 as i32]=-0.10322740446055664;
p.buf[3303 as i32]=-0.11773129451378656;
p.buf[3304 as i32]=0.0831053747396407;
p.buf[3305 as i32]=0.1644904717342903;
p.buf[3306 as i32]=-0.10891571824273968;
p.buf[3307 as i32]=-0.028127969997929603;
p.buf[3308 as i32]=-0.009288386777684102;
p.buf[3309 as i32]=0.029418941170233474;
p.buf[3310 as i32]=-0.07580480897901076;
p.buf[3311 as i32]=0.018920789822844654;
p.buf[3312 as i32]=0.06965527041010697;
p.buf[3313 as i32]=-0.018614367788168225;
p.buf[3314 as i32]=-0.14300908461751452;
p.buf[3315 as i32]=-0.06970825934510377;
p.buf[3316 as i32]=0.11147736222259419;
p.buf[3317 as i32]=0.06753961868430734;
p.buf[3318 as i32]=-0.09297245569345235;
p.buf[3319 as i32]=0.04165996897900705;
p.buf[3320 as i32]=0.10865865587268028;
p.buf[3321 as i32]=0.08069540778583845;
p.buf[3322 as i32]=-0.08160798828609644;
p.buf[3323 as i32]=0.05135509212916575;
p.buf[3324 as i32]=0.05634844955976663;
p.buf[3325 as i32]=0.13637028564975767;
p.buf[3326 as i32]=-0.129820156804422;
p.buf[3327 as i32]=0.08075476756246554;
p.buf[3328 as i32]=-0.07693100337739633;
p.buf[3329 as i32]=-0.06712217110359217;
p.buf[3330 as i32]=-0.0954287370817193;
p.buf[3331 as i32]=-0.03144625957528692;
p.buf[3332 as i32]=-0.03930076030026792;
p.buf[3333 as i32]=0.029352539761393653;
p.buf[3334 as i32]=-0.08659121333570538;
p.buf[3335 as i32]=0.03938571738916381;
p.buf[3336 as i32]=-0.0008765678126047083;
p.buf[3337 as i32]=0.1538362999806389;
p.buf[3338 as i32]=-0.1008790815563998;
p.buf[3339 as i32]=-0.06238934005157677;
p.buf[3340 as i32]=0.10228198647321221;
p.buf[3341 as i32]=0.13099862099417317;
p.buf[3342 as i32]=-0.08158914522282515;
p.buf[3343 as i32]=-0.09747407211107904;
p.buf[3344 as i32]=-0.05064888489963681;
p.buf[3345 as i32]=-0.049775711223069403;
p.buf[3346 as i32]=-0.03608021763339706;
p.buf[3347 as i32]=0.09724746473035617;
p.buf[3348 as i32]=-0.022031479118451106;
p.buf[3349 as i32]=0.027600537942739103;
p.buf[3350 as i32]=-0.10107014201895359;
p.buf[3351 as i32]=-0.016958743577637613;
p.buf[3352 as i32]=0.008530942816389182;
p.buf[3353 as i32]=0.1840512580788395;
p.buf[3354 as i32]=-0.029770447807223672;
p.buf[3355 as i32]=-0.0355342418428227;
p.buf[3356 as i32]=0.07870653664969643;
p.buf[3357 as i32]=0.09433754074082289;
p.buf[3358 as i32]=-0.0193656703965348;
p.buf[3359 as i32]=-0.08061346106747296;
p.buf[3360 as i32]=0.019040224707440632;
p.buf[3361 as i32]=-0.07995997672957715;
p.buf[3362 as i32]=-0.12806060190149832;
p.buf[3363 as i32]=0.09644384090190868;
p.buf[3364 as i32]=-0.009813289889891063;
p.buf[3365 as i32]=-0.01756923767608687;
p.buf[3366 as i32]=-0.10755781548940703;
p.buf[3367 as i32]=-0.12955569799292171;
p.buf[3368 as i32]=0.08644362900482097;
p.buf[3369 as i32]=0.18164096929648907;
p.buf[3370 as i32]=-0.10476137884023624;
p.buf[3371 as i32]=-0.1059485585435991;
p.buf[3372 as i32]=-0.06536359049797072;
p.buf[3373 as i32]=0.026966220713677568;
p.buf[3374 as i32]=0.014265652227521176;
p.buf[3375 as i32]=0.006441351327588571;
p.buf[3376 as i32]=-0.023388552809776062;
p.buf[3377 as i32]=-0.10233996549695665;
p.buf[3378 as i32]=-0.16725322448196941;
p.buf[3379 as i32]=-0.02977329607178782;
p.buf[3380 as i32]=0.12009219974062467;
p.buf[3381 as i32]=-0.008027196279126618;
p.buf[3382 as i32]=-0.02398051822879774;
p.buf[3383 as i32]=-0.12686178385397032;
p.buf[3384 as i32]=0.0763500205460466;
p.buf[3385 as i32]=0.05850330509965683;
p.buf[3386 as i32]=-0.06937983245683628;
p.buf[3387 as i32]=0.00360543119798241;
p.buf[3388 as i32]=-0.06356603844318581;
p.buf[3389 as i32]=0.08661179525169171;
p.buf[3390 as i32]=-0.11356896788964294;
p.buf[3391 as i32]=0.07745551323585194;
p.buf[3392 as i32]=-0.09003079764490227;
p.buf[3393 as i32]=-0.035934834989749885;
p.buf[3394 as i32]=-0.08955460780882585;
p.buf[3395 as i32]=0.036814142376956314;
p.buf[3396 as i32]=-0.0027778108508686515;
p.buf[3397 as i32]=-0.006520023641450231;
p.buf[3398 as i32]=-0.07343398383621103;
p.buf[3399 as i32]=-0.010505769710090236;
p.buf[3400 as i32]=0.08116395754784586;
p.buf[3401 as i32]=0.03206578834435408;
p.buf[3402 as i32]=-0.10467455405844557;
p.buf[3403 as i32]=-0.01679168516148683;
p.buf[3404 as i32]=0.100207531618252;
p.buf[3405 as i32]=0.11894477339900487;
p.buf[3406 as i32]=-0.15635210578617095;
p.buf[3407 as i32]=0.03322921985902704;
p.buf[3408 as i32]=0.040653338203371435;
p.buf[3409 as i32]=-0.02731912404672543;
p.buf[3410 as i32]=-0.041760486538614666;
p.buf[3411 as i32]=-0.012932730631786352;
p.buf[3412 as i32]=0.052680877479576116;
p.buf[3413 as i32]=0.01822091898683621;
p.buf[3414 as i32]=-0.11531819445656223;
p.buf[3415 as i32]=0.00436266814176274;
p.buf[3416 as i32]=-0.005137955511571628;
p.buf[3417 as i32]=0.09533853670064917;
p.buf[3418 as i32]=-0.05285390452305316;
p.buf[3419 as i32]=-0.0056851571910277714;
p.buf[3420 as i32]=0.09889147219716604;
p.buf[3421 as i32]=0.15738537002631214;
p.buf[3422 as i32]=-0.10465496937165332;
p.buf[3423 as i32]=-0.06815365064392791;
p.buf[3424 as i32]=0.05454398873724459;
p.buf[3425 as i32]=-0.051787104597209;
p.buf[3426 as i32]=-0.026054008965426454;
p.buf[3427 as i32]=-0.027040757620466063;
p.buf[3428 as i32]=-0.013488011601359887;
p.buf[3429 as i32]=0.1229055755836143;
p.buf[3430 as i32]=-0.11902692880401691;
p.buf[3431 as i32]=0.047621799669845734;
p.buf[3432 as i32]=0.12233817190052264;
p.buf[3433 as i32]=0.20137904690632272;
p.buf[3434 as i32]=-0.02937659635850804;
p.buf[3435 as i32]=-0.06766868895010784;
p.buf[3436 as i32]=0.09918486161637015;
p.buf[3437 as i32]=0.13774993263843407;
p.buf[3438 as i32]=-0.0032760529831486343;
p.buf[3439 as i32]=-0.055958268997504106;
p.buf[3440 as i32]=0.07235590900382567;
p.buf[3441 as i32]=-0.004525470557842019;
p.buf[3442 as i32]=-0.13634154369974374;
p.buf[3443 as i32]=0.07854176207800194;
p.buf[3444 as i32]=0.07050053106075267;
p.buf[3445 as i32]=0.022057785263424806;
p.buf[3446 as i32]=-0.047131290269242176;
p.buf[3447 as i32]=-0.031429413949085785;
p.buf[3448 as i32]=-0.050563684148723684;
p.buf[3449 as i32]=0.048326918039125005;
p.buf[3450 as i32]=-0.11557596902726346;
p.buf[3451 as i32]=-0.0772728871993876;
p.buf[3452 as i32]=0.08288632232855557;
p.buf[3453 as i32]=0.1760401851398667;
p.buf[3454 as i32]=-0.07350538329238462;
p.buf[3455 as i32]=-0.02171908619184253;
p.buf[3456 as i32]=-0.015553415991127483;
p.buf[3457 as i32]=-0.03970488075489844;
p.buf[3458 as i32]=-0.13618722313174592;
p.buf[3459 as i32]=0.029388667821050124;
p.buf[3460 as i32]=0.009229374316235784;
p.buf[3461 as i32]=-0.023607921286173752;
p.buf[3462 as i32]=-0.04861746222312809;
p.buf[3463 as i32]=-0.0652445825086618;
p.buf[3464 as i32]=0.10020196509832668;
p.buf[3465 as i32]=0.1367434562079465;
p.buf[3466 as i32]=0.010745418004867734;
p.buf[3467 as i32]=-0.032614457974297045;
p.buf[3468 as i32]=0.08692153955992274;
p.buf[3469 as i32]=0.15291463903880556;
p.buf[3470 as i32]=-0.04781520507696156;
p.buf[3471 as i32]=0.072262752635259;
p.buf[3472 as i32]=-0.083691291583429;
p.buf[3473 as i32]=-0.06539759415754065;
p.buf[3474 as i32]=-0.10772590636760944;
p.buf[3475 as i32]=-0.018964927725601818;
p.buf[3476 as i32]=-0.0017457352672334391;
p.buf[3477 as i32]=0.04738709693294303;
p.buf[3478 as i32]=-0.07625100699795448;
p.buf[3479 as i32]=-0.027110466999576775;
p.buf[3480 as i32]=0.1272009865672317;
p.buf[3481 as i32]=0.09047999094962031;
p.buf[3482 as i32]=-0.028386732485842024;
p.buf[3483 as i32]=-0.1162701637302895;
p.buf[3484 as i32]=0.08802481287651938;
p.buf[3485 as i32]=0.12253933312522952;
p.buf[3486 as i32]=-0.02007735714861749;
p.buf[3487 as i32]=0.06649827698102465;
p.buf[3488 as i32]=-0.07852717734733841;
p.buf[3489 as i32]=-0.11662041422713475;
p.buf[3490 as i32]=-0.07454407332976867;
p.buf[3491 as i32]=0.08928313212568352;
p.buf[3492 as i32]=0.009594031764861987;
p.buf[3493 as i32]=0.016276996557703254;
p.buf[3494 as i32]=0.0037416254394988012;
p.buf[3495 as i32]=-0.01555426761168818;
p.buf[3496 as i32]=0.08262564038255615;
p.buf[3497 as i32]=0.15631367157852097;
p.buf[3498 as i32]=-0.058466647297951285;
p.buf[3499 as i32]=-0.11167140161609874;
p.buf[3500 as i32]=0.08440728501988484;
p.buf[3501 as i32]=0.08045067158411609;
p.buf[3502 as i32]=-0.0530302303633431;
p.buf[3503 as i32]=0.06808011679778021;
p.buf[3504 as i32]=-0.004029965711100929;
p.buf[3505 as i32]=-0.03306572527111071;
p.buf[3506 as i32]=-0.03371640365126381;
p.buf[3507 as i32]=-0.06423514528621616;
p.buf[3508 as i32]=0.08865611831748188;
p.buf[3509 as i32]=0.00580207670042655;
p.buf[3510 as i32]=-0.12202260843845554;
p.buf[3511 as i32]=-0.10308133360353326;
p.buf[3512 as i32]=0.07189839360520536;
p.buf[3513 as i32]=0.15870157890002512;
p.buf[3514 as i32]=-0.1403849255315306;
p.buf[3515 as i32]=-0.052097891363655925;
p.buf[3516 as i32]=-0.027240138441313358;
p.buf[3517 as i32]=0.049486037093675744;
p.buf[3518 as i32]=-0.05482468307658431;
p.buf[3519 as i32]=0.03064120126638073;
p.buf[3520 as i32]=0.0585228383782288;
p.buf[3521 as i32]=-0.02120047474805646;
p.buf[3522 as i32]=-0.1548930508191562;
p.buf[3523 as i32]=-0.008851247390526056;
p.buf[3524 as i32]=-0.00301974131319836;
p.buf[3525 as i32]=0.006352921707756692;
p.buf[3526 as i32]=-0.10309689764661904;
p.buf[3527 as i32]=0.0009480936851999406;
p.buf[3528 as i32]=0.08905703492437755;
p.buf[3529 as i32]=0.17924757371317288;
p.buf[3530 as i32]=0.006897041237250709;
p.buf[3531 as i32]=0.014532820712701757;
p.buf[3532 as i32]=0.008053836061722898;
p.buf[3533 as i32]=0.07757203478894593;
p.buf[3534 as i32]=-0.13713439669594535;
p.buf[3535 as i32]=0.03192270592055663;
p.buf[3536 as i32]=-0.07864944230971221;
p.buf[3537 as i32]=-0.09839245453949316;
p.buf[3538 as i32]=-0.08661260965411215;
p.buf[3539 as i32]=-0.09970024176704638;
p.buf[3540 as i32]=0.3778424499800555;
p.buf[3541 as i32]=0.31766637070500586;
p.buf[3542 as i32]=0.31914077691341863;
p.buf[3543 as i32]=0.45056685968161725;
p.buf[3544 as i32]=0.39903460909730937;
p.buf[3545 as i32]=0.4361523241333332;
p.buf[3546 as i32]=-0.09296391267060561;
p.buf[3547 as i32]=-0.06913619738527384;
p.buf[3548 as i32]=-0.10494975971563329;
p.buf[3549 as i32]=-0.09627223897116376;
p.buf[3550 as i32]=-0.09247490335001979;
p.buf[3551 as i32]=-0.09059755769679381;
p.buf[3552 as i32]=-0.1192050175554485;
p.buf[3553 as i32]=-0.07663529793947048;
p.buf[3554 as i32]=-0.0749180039184677;
p.buf[3555 as i32]=-0.07816174176867735;
p.buf[3556 as i32]=-0.09783133893512871;
p.buf[3557 as i32]=-0.08081565619080701;
p.buf[3558 as i32]=-0.0898518378628543;
p.buf[3559 as i32]=-0.091505421477429;
p.buf[3560 as i32]=-0.093859273718206;
p.buf[3561 as i32]=-0.07981980727661749;
p.buf[3562 as i32]=-0.08656779645647339;
p.buf[3563 as i32]=-0.08055739026142542;
p.buf[3564 as i32]=-0.08973323562007503;
p.buf[3565 as i32]=-0.08962628763514428;
p.buf[3566 as i32]=-0.08385786382269991;
p.buf[3567 as i32]=-0.07770810201195899;
}

fn argmax_logits(c: TFCache&, pos:i64, vocab:i64) -> i64 {
    var bi:i64=0; var bv:f64=-1000000000.0;
    for j in 0..vocab { let lv=c.buf[(c.o_logits+pos*vocab+j) as i32]; if lv>bv { bv=lv; bi=j; } }
    return bi;
}

fn main() {
    let cfg = TFConfig { vocab:32, seq:16, d_model:16, n_heads:2, d_ff:32 };
    var p = tf_init_params(cfg, 42);
    load_ckpt(p);
    // verify on a fixed input
    var tokens: i64[>..] = []; tokens.push(2); tokens.push(4); tokens.push(5); tokens.push(6); tokens.push(4); tokens.push(5); tokens.push(6);
    let c,ok = tf_forward(tokens, 7, cfg, p);
    print("ok=", ok);
    print("pred_last=", argmax_logits(c, 6, 32));
    // print logits for last pos
    for j in 0..32 { print("logit.", j, "=", c.buf[(c.o_logits+6*32+j) as i32]); }
    // greedy generate 3 more from prompt [3,7,8,9]
    var gtok: i64[>..] = []; gtok.push(3); gtok.push(7); gtok.push(8); gtok.push(9);
    for step in 0..3 {
        let cg,okg = tf_forward(gtok, gtok.len as i64, cfg, p);
        let nx = argmax_logits(cg, (gtok.len as i64)-1, 32);
        print("gen.", step, "=", nx);
        gtok.push(nx);
    }
    print("GEN_DONE");
}
