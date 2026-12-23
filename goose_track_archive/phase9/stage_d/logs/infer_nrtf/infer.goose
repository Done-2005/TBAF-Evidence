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
p.buf[32 as i32]=0.005979893356561661;
p.buf[33 as i32]=0.08244116315618158;
p.buf[34 as i32]=-0.041620167531073095;
p.buf[35 as i32]=0.030007979925721885;
p.buf[36 as i32]=-0.08031078390777112;
p.buf[37 as i32]=0.01987505527213216;
p.buf[38 as i32]=0.08801661003381014;
p.buf[39 as i32]=-0.01446939678862691;
p.buf[40 as i32]=0.05779731273651123;
p.buf[41 as i32]=-0.07522603934630752;
p.buf[42 as i32]=-0.03961902875453234;
p.buf[43 as i32]=-0.022718647215515378;
p.buf[44 as i32]=0.051903132721781736;
p.buf[45 as i32]=0.021745633054524663;
p.buf[46 as i32]=-0.0121549716219306;
p.buf[47 as i32]=-0.08734164284542204;
p.buf[48 as i32]=0.5146427119814025;
p.buf[49 as i32]=-0.3846070312227231;
p.buf[50 as i32]=-0.14733924160549014;
p.buf[51 as i32]=-0.16572452883955988;
p.buf[52 as i32]=0.09590793721332565;
p.buf[53 as i32]=-0.045678787280601596;
p.buf[54 as i32]=0.15791718550627817;
p.buf[55 as i32]=0.3133531143980621;
p.buf[56 as i32]=-0.27907399664097815;
p.buf[57 as i32]=0.04598595596391449;
p.buf[58 as i32]=-0.3904222290342209;
p.buf[59 as i32]=0.09167586725634724;
p.buf[60 as i32]=-0.0252080192223063;
p.buf[61 as i32]=-0.07598780655063643;
p.buf[62 as i32]=-0.15027972374506235;
p.buf[63 as i32]=0.19836201832519051;
p.buf[64 as i32]=0.13594034373976568;
p.buf[65 as i32]=0.05236352770212908;
p.buf[66 as i32]=0.07950742974093845;
p.buf[67 as i32]=-0.01656000835848482;
p.buf[68 as i32]=0.012734051633917127;
p.buf[69 as i32]=-0.07334089268405779;
p.buf[70 as i32]=0.011628143968796438;
p.buf[71 as i32]=-0.003880395510049092;
p.buf[72 as i32]=-0.10160512019115431;
p.buf[73 as i32]=0.005999365589430451;
p.buf[74 as i32]=-0.028500914417225385;
p.buf[75 as i32]=-0.09795279264971349;
p.buf[76 as i32]=0.12226006194527383;
p.buf[77 as i32]=-0.09933729724971509;
p.buf[78 as i32]=0.16534368019275464;
p.buf[79 as i32]=0.02185158927988978;
p.buf[80 as i32]=0.041957538973264756;
p.buf[81 as i32]=-0.053395657935029935;
p.buf[82 as i32]=0.01944534789208531;
p.buf[83 as i32]=0.07707240608585315;
p.buf[84 as i32]=-0.08144846536454549;
p.buf[85 as i32]=0.04806563657464572;
p.buf[86 as i32]=0.13607547892699728;
p.buf[87 as i32]=-0.0631996307633032;
p.buf[88 as i32]=0.08568521837361798;
p.buf[89 as i32]=0.006415007526815863;
p.buf[90 as i32]=0.03440694521400161;
p.buf[91 as i32]=-0.08744877575256468;
p.buf[92 as i32]=0.09295452852434173;
p.buf[93 as i32]=-0.0027868113590544174;
p.buf[94 as i32]=-0.07687951887350515;
p.buf[95 as i32]=0.053141549141084994;
p.buf[96 as i32]=-0.1493076125517472;
p.buf[97 as i32]=-0.045897071512666046;
p.buf[98 as i32]=-0.02026863662256883;
p.buf[99 as i32]=0.0865833256888921;
p.buf[100 as i32]=0.027771508789454363;
p.buf[101 as i32]=-0.006230511972783389;
p.buf[102 as i32]=-0.028409603256565965;
p.buf[103 as i32]=0.24290513164049446;
p.buf[104 as i32]=0.051878487929912225;
p.buf[105 as i32]=0.04732500752909441;
p.buf[106 as i32]=0.09752523719661627;
p.buf[107 as i32]=0.18012367548043118;
p.buf[108 as i32]=-0.18563246463567787;
p.buf[109 as i32]=0.055357286599161705;
p.buf[110 as i32]=-0.10420180497505048;
p.buf[111 as i32]=0.038054200782575;
p.buf[112 as i32]=0.04647740333025551;
p.buf[113 as i32]=0.0022489459150406427;
p.buf[114 as i32]=0.12047990599126504;
p.buf[115 as i32]=0.029233756101116712;
p.buf[116 as i32]=-0.10438477673645752;
p.buf[117 as i32]=-0.0028843518137581757;
p.buf[118 as i32]=0.03332421550248593;
p.buf[119 as i32]=-0.2161238445913364;
p.buf[120 as i32]=0.12448788928313949;
p.buf[121 as i32]=0.06451699597574599;
p.buf[122 as i32]=0.2085278497230506;
p.buf[123 as i32]=0.006571933667435019;
p.buf[124 as i32]=0.12032107134860194;
p.buf[125 as i32]=-0.16753839519559063;
p.buf[126 as i32]=-0.08944277418725864;
p.buf[127 as i32]=-0.15734631855664258;
p.buf[128 as i32]=-0.05352159914045406;
p.buf[129 as i32]=-0.07617123369046407;
p.buf[130 as i32]=0.11709385002181771;
p.buf[131 as i32]=-0.14655704938124242;
p.buf[132 as i32]=-0.061610433628719534;
p.buf[133 as i32]=0.1720051448874085;
p.buf[134 as i32]=-0.10239993415796764;
p.buf[135 as i32]=-0.0039742288936817595;
p.buf[136 as i32]=-0.005130884876444582;
p.buf[137 as i32]=0.034555002856461584;
p.buf[138 as i32]=-0.018719725954714016;
p.buf[139 as i32]=-0.06941699091324881;
p.buf[140 as i32]=0.19953321933037363;
p.buf[141 as i32]=0.1498290417418679;
p.buf[142 as i32]=-0.04374071429117808;
p.buf[143 as i32]=-0.15330996153254275;
p.buf[144 as i32]=0.014600984741576247;
p.buf[145 as i32]=-0.06838609679075276;
p.buf[146 as i32]=-0.057172146896832865;
p.buf[147 as i32]=-0.0025127750390671008;
p.buf[148 as i32]=0.03898271904255155;
p.buf[149 as i32]=0.01555207889918391;
p.buf[150 as i32]=-0.003016751307445117;
p.buf[151 as i32]=-0.043209774936388244;
p.buf[152 as i32]=-0.02128430341597367;
p.buf[153 as i32]=-0.11469805966819405;
p.buf[154 as i32]=-0.04374039911477676;
p.buf[155 as i32]=-0.17675130805038497;
p.buf[156 as i32]=0.11454919812834967;
p.buf[157 as i32]=-0.08294054097657956;
p.buf[158 as i32]=0.109385231317321;
p.buf[159 as i32]=0.1401727462875186;
p.buf[160 as i32]=0.01570206447380251;
p.buf[161 as i32]=-0.06750032147910778;
p.buf[162 as i32]=-0.051310082463218484;
p.buf[163 as i32]=0.09907363596008348;
p.buf[164 as i32]=0.06857107796908037;
p.buf[165 as i32]=0.04524582041651094;
p.buf[166 as i32]=-0.040117037343009365;
p.buf[167 as i32]=-0.20193800883065693;
p.buf[168 as i32]=0.020464504819292736;
p.buf[169 as i32]=0.14530380599190615;
p.buf[170 as i32]=0.059666365312679395;
p.buf[171 as i32]=-0.030258971709268386;
p.buf[172 as i32]=0.00575892687015051;
p.buf[173 as i32]=-0.13707499867444856;
p.buf[174 as i32]=-0.019793507737616844;
p.buf[175 as i32]=-0.02189921204058288;
p.buf[176 as i32]=-0.07418075421021625;
p.buf[177 as i32]=0.055989908047831126;
p.buf[178 as i32]=-0.07262111673339125;
p.buf[179 as i32]=0.09348451596898104;
p.buf[180 as i32]=-0.031950048635943064;
p.buf[181 as i32]=0.0637504313330764;
p.buf[182 as i32]=-0.004461752372178394;
p.buf[183 as i32]=0.17516334152592133;
p.buf[184 as i32]=0.006231301245225976;
p.buf[185 as i32]=0.07717379920918699;
p.buf[186 as i32]=-0.01931964654848562;
p.buf[187 as i32]=0.18830136644121204;
p.buf[188 as i32]=-0.18105626111604564;
p.buf[189 as i32]=0.07227489234682107;
p.buf[190 as i32]=-0.03552555137850068;
p.buf[191 as i32]=-0.07922848854975151;
p.buf[192 as i32]=-0.08946436374566508;
p.buf[193 as i32]=0.0181833426580635;
p.buf[194 as i32]=-0.0009490052787123302;
p.buf[195 as i32]=0.011432846654980292;
p.buf[196 as i32]=-0.04996155321874624;
p.buf[197 as i32]=0.0022646022030566823;
p.buf[198 as i32]=0.012122220106340995;
p.buf[199 as i32]=0.2711140248484757;
p.buf[200 as i32]=-0.07949880594668735;
p.buf[201 as i32]=-0.04769437347036888;
p.buf[202 as i32]=-0.12775242544092927;
p.buf[203 as i32]=0.053777734714756345;
p.buf[204 as i32]=-0.054820552536687606;
p.buf[205 as i32]=0.05485673851924674;
p.buf[206 as i32]=-0.056187050790982;
p.buf[207 as i32]=0.07522570430840538;
p.buf[208 as i32]=-0.017472686967546554;
p.buf[209 as i32]=-0.04146506466149984;
p.buf[210 as i32]=0.005593285064433661;
p.buf[211 as i32]=-0.16879683742259388;
p.buf[212 as i32]=0.07664055881022988;
p.buf[213 as i32]=0.10689727486020936;
p.buf[214 as i32]=-0.06123303131213372;
p.buf[215 as i32]=0.0726873903788;
p.buf[216 as i32]=-0.04287311156653208;
p.buf[217 as i32]=0.09144142519692973;
p.buf[218 as i32]=-0.08799635242785994;
p.buf[219 as i32]=-0.18892938291598085;
p.buf[220 as i32]=0.24233093810034537;
p.buf[221 as i32]=0.10623337415434646;
p.buf[222 as i32]=-0.004951032221542484;
p.buf[223 as i32]=-0.12537058825159805;
p.buf[224 as i32]=-0.12684834590939562;
p.buf[225 as i32]=0.010503555770903521;
p.buf[226 as i32]=0.06576231441689143;
p.buf[227 as i32]=-0.09739678703473006;
p.buf[228 as i32]=-0.0502794219132819;
p.buf[229 as i32]=0.15939622605400908;
p.buf[230 as i32]=-0.029969214400734547;
p.buf[231 as i32]=0.17582738293710037;
p.buf[232 as i32]=0.005479376425614068;
p.buf[233 as i32]=0.17758984935300476;
p.buf[234 as i32]=-0.11038085769384225;
p.buf[235 as i32]=-0.013208699320527179;
p.buf[236 as i32]=0.15412113786234338;
p.buf[237 as i32]=0.22876967713010732;
p.buf[238 as i32]=0.03362224174391068;
p.buf[239 as i32]=-0.18547861689725076;
p.buf[240 as i32]=0.12876235930306812;
p.buf[241 as i32]=0.05985708730166671;
p.buf[242 as i32]=0.019745006676486723;
p.buf[243 as i32]=-0.02833039110049926;
p.buf[244 as i32]=-0.007568734631963326;
p.buf[245 as i32]=-0.02618648997822897;
p.buf[246 as i32]=-0.044813114247841845;
p.buf[247 as i32]=-0.05681897850389821;
p.buf[248 as i32]=-0.12019795519131365;
p.buf[249 as i32]=-0.02844626323010479;
p.buf[250 as i32]=-0.06340369504546735;
p.buf[251 as i32]=-0.1474636632263663;
p.buf[252 as i32]=0.07110072428417177;
p.buf[253 as i32]=-0.10987561672539459;
p.buf[254 as i32]=0.20395862617135008;
p.buf[255 as i32]=-0.043876182902770934;
p.buf[256 as i32]=-0.01329504276341572;
p.buf[257 as i32]=0.03211882448336438;
p.buf[258 as i32]=0.13028645816368392;
p.buf[259 as i32]=-0.019509242957168993;
p.buf[260 as i32]=0.02852629826005723;
p.buf[261 as i32]=-0.007000086488372025;
p.buf[262 as i32]=0.13355151659775502;
p.buf[263 as i32]=-0.13007527182663237;
p.buf[264 as i32]=0.1159042728751026;
p.buf[265 as i32]=0.07463443153389548;
p.buf[266 as i32]=0.04154675881252696;
p.buf[267 as i32]=-0.0823065881757699;
p.buf[268 as i32]=0.11292795256141919;
p.buf[269 as i32]=-0.0468162535865171;
p.buf[270 as i32]=0.012335133163697424;
p.buf[271 as i32]=-0.02757164429930395;
p.buf[272 as i32]=-0.1461837499335202;
p.buf[273 as i32]=0.05979980307131247;
p.buf[274 as i32]=-0.07150083569427036;
p.buf[275 as i32]=0.04594084211618901;
p.buf[276 as i32]=-0.0105029865438637;
p.buf[277 as i32]=0.03768240305031388;
p.buf[278 as i32]=-0.002133957727387549;
p.buf[279 as i32]=0.20254683119164066;
p.buf[280 as i32]=0.0006944282375561037;
p.buf[281 as i32]=-0.012432302881990685;
p.buf[282 as i32]=0.06463929439592857;
p.buf[283 as i32]=0.20768662794587286;
p.buf[284 as i32]=-0.20767209945687148;
p.buf[285 as i32]=0.04359345801818841;
p.buf[286 as i32]=-0.14046846496156096;
p.buf[287 as i32]=-0.005762423849130146;
p.buf[288 as i32]=-0.07785197712597261;
p.buf[289 as i32]=-0.024797605165453887;
p.buf[290 as i32]=-0.004411588284201054;
p.buf[291 as i32]=-0.28444001566626986;
p.buf[292 as i32]=0.06907730904070378;
p.buf[293 as i32]=0.13177802409097095;
p.buf[294 as i32]=0.01161576094222177;
p.buf[295 as i32]=0.09585619331342764;
p.buf[296 as i32]=-0.0913924746946389;
p.buf[297 as i32]=0.020487729216144373;
p.buf[298 as i32]=-0.09204117860395916;
p.buf[299 as i32]=-0.15458523504822191;
p.buf[300 as i32]=0.2606815662872779;
p.buf[301 as i32]=0.09011373195863925;
p.buf[302 as i32]=-0.09513210111610546;
p.buf[303 as i32]=-0.038284712069415076;
p.buf[304 as i32]=0.11259868354189588;
p.buf[305 as i32]=0.1081371232778473;
p.buf[306 as i32]=-0.08771156194160322;
p.buf[307 as i32]=0.14231615909060516;
p.buf[308 as i32]=-0.07514474652389581;
p.buf[309 as i32]=-0.05814849617500405;
p.buf[310 as i32]=0.131835645444138;
p.buf[311 as i32]=-0.16251286231116763;
p.buf[312 as i32]=0.025018044046794745;
p.buf[313 as i32]=-0.010267772391486223;
p.buf[314 as i32]=0.2770934099508495;
p.buf[315 as i32]=0.019767341574888412;
p.buf[316 as i32]=0.022494276474270256;
p.buf[317 as i32]=-0.18007160735381977;
p.buf[318 as i32]=-0.1437601105599209;
p.buf[319 as i32]=0.02032632675015302;
p.buf[320 as i32]=-0.1411215635101718;
p.buf[321 as i32]=0.1157220438309401;
p.buf[322 as i32]=-0.09627267272202782;
p.buf[323 as i32]=0.042725310128328746;
p.buf[324 as i32]=0.14435523598801334;
p.buf[325 as i32]=-0.06468431287306156;
p.buf[326 as i32]=0.12623829195482383;
p.buf[327 as i32]=-0.25139631630759723;
p.buf[328 as i32]=0.10540525156535661;
p.buf[329 as i32]=-0.03531189156650786;
p.buf[330 as i32]=0.1518961208371754;
p.buf[331 as i32]=0.10601474901311832;
p.buf[332 as i32]=0.07572687291414178;
p.buf[333 as i32]=-0.20131543254690007;
p.buf[334 as i32]=-0.023106467874083415;
p.buf[335 as i32]=-0.02233641814495009;
p.buf[336 as i32]=0.12715272353762944;
p.buf[337 as i32]=-0.11993466123445959;
p.buf[338 as i32]=0.002352962271993093;
p.buf[339 as i32]=0.11475508227396218;
p.buf[340 as i32]=0.06717344246530431;
p.buf[341 as i32]=-0.14369113473037382;
p.buf[342 as i32]=-0.011941640086371198;
p.buf[343 as i32]=-0.09877561019946714;
p.buf[344 as i32]=-0.011725359707760714;
p.buf[345 as i32]=-0.1398687860948907;
p.buf[346 as i32]=-0.07493884457962519;
p.buf[347 as i32]=-0.1932420446815732;
p.buf[348 as i32]=0.09810858279896224;
p.buf[349 as i32]=-0.07736924227533383;
p.buf[350 as i32]=0.14294136991118037;
p.buf[351 as i32]=0.054356087032131364;
p.buf[352 as i32]=0.048569803796601536;
p.buf[353 as i32]=-0.0022359127156361073;
p.buf[354 as i32]=0.0014316519176828712;
p.buf[355 as i32]=-0.047028235348770625;
p.buf[356 as i32]=-0.021129137409939706;
p.buf[357 as i32]=-0.0037802137454887677;
p.buf[358 as i32]=0.0023342089291698617;
p.buf[359 as i32]=-0.11495070777428826;
p.buf[360 as i32]=0.07023160364259658;
p.buf[361 as i32]=0.06962215660290184;
p.buf[362 as i32]=0.09773331492203269;
p.buf[363 as i32]=0.06034376598612596;
p.buf[364 as i32]=0.05337407260450095;
p.buf[365 as i32]=0.04457083535855628;
p.buf[366 as i32]=0.037615930542051076;
p.buf[367 as i32]=0.05693174988057689;
p.buf[368 as i32]=-0.11046574286837647;
p.buf[369 as i32]=-0.02840285671804039;
p.buf[370 as i32]=-0.05324543637141956;
p.buf[371 as i32]=0.13025677999069965;
p.buf[372 as i32]=-0.08762627736271919;
p.buf[373 as i32]=-0.0003336526832464495;
p.buf[374 as i32]=-0.10732323876861616;
p.buf[375 as i32]=0.2581393649496746;
p.buf[376 as i32]=-0.053909465312936736;
p.buf[377 as i32]=-0.024052376901068817;
p.buf[378 as i32]=-0.01785942615407952;
p.buf[379 as i32]=0.0825215374379962;
p.buf[380 as i32]=-0.22731768005211248;
p.buf[381 as i32]=0.11459943284878644;
p.buf[382 as i32]=-0.01814811683514904;
p.buf[383 as i32]=-0.009975506800697226;
p.buf[384 as i32]=0.01036411378576174;
p.buf[385 as i32]=0.16128473540425317;
p.buf[386 as i32]=-0.09475542265192871;
p.buf[387 as i32]=0.13526333106917227;
p.buf[388 as i32]=-0.012140980578767672;
p.buf[389 as i32]=-0.039717288488615464;
p.buf[390 as i32]=0.13574251635841977;
p.buf[391 as i32]=-0.15801080054009406;
p.buf[392 as i32]=0.12991284726097357;
p.buf[393 as i32]=-0.017854287188130275;
p.buf[394 as i32]=0.2079795719990122;
p.buf[395 as i32]=0.07732281411184523;
p.buf[396 as i32]=-0.08468929309407831;
p.buf[397 as i32]=-0.18596975041760896;
p.buf[398 as i32]=-0.04895130403930113;
p.buf[399 as i32]=0.01496213359045958;
p.buf[400 as i32]=0.0418599804211381;
p.buf[401 as i32]=0.0463232634365568;
p.buf[402 as i32]=-0.03954260241587379;
p.buf[403 as i32]=0.005471930898343599;
p.buf[404 as i32]=0.08888002898718474;
p.buf[405 as i32]=-0.01783484124649382;
p.buf[406 as i32]=0.015092894885609349;
p.buf[407 as i32]=-0.08790973150153249;
p.buf[408 as i32]=-0.006295646247254209;
p.buf[409 as i32]=-0.08016479042586538;
p.buf[410 as i32]=0.016033022788929038;
p.buf[411 as i32]=-0.09039781856510189;
p.buf[412 as i32]=0.11570388773566162;
p.buf[413 as i32]=-0.04906843790009074;
p.buf[414 as i32]=0.20943634716774326;
p.buf[415 as i32]=0.009676849967753354;
p.buf[416 as i32]=0.053816270698125335;
p.buf[417 as i32]=0.013603375922785241;
p.buf[418 as i32]=-0.030602330366754988;
p.buf[419 as i32]=0.10767780098722382;
p.buf[420 as i32]=-0.01666525961628438;
p.buf[421 as i32]=0.0656448988037197;
p.buf[422 as i32]=0.033225363195365704;
p.buf[423 as i32]=-0.22407313146323804;
p.buf[424 as i32]=0.034371845574592774;
p.buf[425 as i32]=0.04349603861726158;
p.buf[426 as i32]=0.13288514476656574;
p.buf[427 as i32]=-0.032465803607073955;
p.buf[428 as i32]=-0.008527922377011743;
p.buf[429 as i32]=-0.10056182077128811;
p.buf[430 as i32]=-0.022084842204719183;
p.buf[431 as i32]=-0.035095429294570886;
p.buf[432 as i32]=-0.13759658920828646;
p.buf[433 as i32]=0.05672851994031978;
p.buf[434 as i32]=-0.1103727613687349;
p.buf[435 as i32]=0.12161423465177364;
p.buf[436 as i32]=0.02491363726464084;
p.buf[437 as i32]=0.04534660466494756;
p.buf[438 as i32]=-0.04095984049274674;
p.buf[439 as i32]=0.18006756541340183;
p.buf[440 as i32]=-0.04011057215182929;
p.buf[441 as i32]=0.0792731712832756;
p.buf[442 as i32]=-0.011747304333965253;
p.buf[443 as i32]=0.11910853925534629;
p.buf[444 as i32]=-0.19521193368812303;
p.buf[445 as i32]=0.04843427538047387;
p.buf[446 as i32]=-0.13087554277852934;
p.buf[447 as i32]=-0.08125682836661856;
p.buf[448 as i32]=0.012607125223720685;
p.buf[449 as i32]=0.10814565765062317;
p.buf[450 as i32]=-0.10131322893329506;
p.buf[451 as i32]=0.11692281134432446;
p.buf[452 as i32]=-0.020181421484171087;
p.buf[453 as i32]=-0.06258658243554024;
p.buf[454 as i32]=-0.01966232829388425;
p.buf[455 as i32]=-0.1990286067537299;
p.buf[456 as i32]=0.05591933585384725;
p.buf[457 as i32]=-0.09482499010115608;
p.buf[458 as i32]=0.10515332556756331;
p.buf[459 as i32]=0.02956737661648832;
p.buf[460 as i32]=-0.11279784357192532;
p.buf[461 as i32]=-0.25009065137362635;
p.buf[462 as i32]=-0.11861054205471058;
p.buf[463 as i32]=0.10690048678412031;
p.buf[464 as i32]=-0.10720346835722785;
p.buf[465 as i32]=-0.08236586453066262;
p.buf[466 as i32]=-0.076400738994724;
p.buf[467 as i32]=-0.01661360020664473;
p.buf[468 as i32]=0.036945858951038656;
p.buf[469 as i32]=-0.08732133371178859;
p.buf[470 as i32]=-0.08726237215758044;
p.buf[471 as i32]=0.16525050857660994;
p.buf[472 as i32]=-0.049433036174100664;
p.buf[473 as i32]=-0.08790752017291396;
p.buf[474 as i32]=-0.13273204942214414;
p.buf[475 as i32]=0.0878060623464826;
p.buf[476 as i32]=-0.03668139937570505;
p.buf[477 as i32]=0.08413746025294415;
p.buf[478 as i32]=0.014866693766678063;
p.buf[479 as i32]=-0.027174099955653744;
p.buf[480 as i32]=0.005226343853603662;
p.buf[481 as i32]=0.0018974970188161042;
p.buf[482 as i32]=-0.0675840087681673;
p.buf[483 as i32]=0.027894575171452243;
p.buf[484 as i32]=0.043866513397698384;
p.buf[485 as i32]=-0.060176858417154984;
p.buf[486 as i32]=-0.0397534492901599;
p.buf[487 as i32]=0.27349761871575035;
p.buf[488 as i32]=0.032633415853310636;
p.buf[489 as i32]=0.009153526537436748;
p.buf[490 as i32]=-0.0201935067766583;
p.buf[491 as i32]=0.08561651222480073;
p.buf[492 as i32]=-0.13792650777992688;
p.buf[493 as i32]=0.1665415829325476;
p.buf[494 as i32]=-0.046519818294378866;
p.buf[495 as i32]=-0.06822207427574706;
p.buf[496 as i32]=-0.09885367964813023;
p.buf[497 as i32]=-0.12549002075145038;
p.buf[498 as i32]=0.10586165086143548;
p.buf[499 as i32]=-0.1237489350490683;
p.buf[500 as i32]=0.05392679730631751;
p.buf[501 as i32]=0.1278878105834661;
p.buf[502 as i32]=-0.08939941722459403;
p.buf[503 as i32]=0.12187672708429946;
p.buf[504 as i32]=-0.11674465896307673;
p.buf[505 as i32]=0.1482050197418173;
p.buf[506 as i32]=-0.04038369104739114;
p.buf[507 as i32]=-0.14678388405987966;
p.buf[508 as i32]=0.10636172414257776;
p.buf[509 as i32]=0.09235815914336237;
p.buf[510 as i32]=0.08591782469528354;
p.buf[511 as i32]=-0.1112780627204735;
p.buf[512 as i32]=-0.06924263138423657;
p.buf[513 as i32]=0.12103870523135725;
p.buf[514 as i32]=-0.09354268048935659;
p.buf[515 as i32]=0.087411261715276;
p.buf[516 as i32]=0.13069228522141327;
p.buf[517 as i32]=-0.034596729903835034;
p.buf[518 as i32]=0.08689070874388158;
p.buf[519 as i32]=-0.19565648493250165;
p.buf[520 as i32]=0.02968329510878073;
p.buf[521 as i32]=-0.04262054521751598;
p.buf[522 as i32]=0.22127799060821615;
p.buf[523 as i32]=0.1252112757298809;
p.buf[524 as i32]=-0.125210332440778;
p.buf[525 as i32]=-0.27916675067980945;
p.buf[526 as i32]=-0.05718769127052013;
p.buf[527 as i32]=0.10993808701817138;
p.buf[528 as i32]=0.013318846739796976;
p.buf[529 as i32]=-0.06872096956932083;
p.buf[530 as i32]=-0.048967427223134435;
p.buf[531 as i32]=0.09116241598352288;
p.buf[532 as i32]=-0.03397145717303393;
p.buf[533 as i32]=-0.008032840064544761;
p.buf[534 as i32]=-0.10078971077012944;
p.buf[535 as i32]=0.21970251940474742;
p.buf[536 as i32]=-0.09520677133750016;
p.buf[537 as i32]=-0.12911880907706036;
p.buf[538 as i32]=-0.040488724843624035;
p.buf[539 as i32]=0.050552671732820915;
p.buf[540 as i32]=-0.12978600531514561;
p.buf[541 as i32]=0.12526682196924752;
p.buf[542 as i32]=0.016010114585785676;
p.buf[543 as i32]=-0.05738745979741949;
p.buf[544 as i32]=-0.047844821067495526;
p.buf[545 as i32]=-0.1449230209615789;
p.buf[546 as i32]=0.1455512653045392;
p.buf[547 as i32]=-0.20740336964331849;
p.buf[548 as i32]=-0.005438599655965845;
p.buf[549 as i32]=0.016640081630647383;
p.buf[550 as i32]=-0.1072823276584613;
p.buf[551 as i32]=-0.18643590591513648;
p.buf[552 as i32]=0.18817208122596954;
p.buf[553 as i32]=-0.03129241037531883;
p.buf[554 as i32]=-0.20338599644268027;
p.buf[555 as i32]=0.11175270252283712;
p.buf[556 as i32]=-0.36314705366286104;
p.buf[557 as i32]=0.43709304793566;
p.buf[558 as i32]=0.08537758577902041;
p.buf[559 as i32]=0.4463731178883917;
p.buf[560 as i32]=-0.03259313202508474;
p.buf[561 as i32]=0.027315675854200926;
p.buf[562 as i32]=0.0002109721959292782;
p.buf[563 as i32]=-0.04026327352261259;
p.buf[564 as i32]=0.09126738488822747;
p.buf[565 as i32]=-0.052597798875358835;
p.buf[566 as i32]=-0.07178216652459944;
p.buf[567 as i32]=0.1902939757110257;
p.buf[568 as i32]=0.006178159511986893;
p.buf[569 as i32]=0.005185748542324115;
p.buf[570 as i32]=-0.11410345307279923;
p.buf[571 as i32]=-0.02195871921891413;
p.buf[572 as i32]=-0.09496815298226803;
p.buf[573 as i32]=0.10434592999490307;
p.buf[574 as i32]=0.07066855601207009;
p.buf[575 as i32]=-0.027017802202884213;
p.buf[576 as i32]=0.11748878528491828;
p.buf[577 as i32]=0.1289754878317895;
p.buf[578 as i32]=-0.03891690277257926;
p.buf[579 as i32]=0.2591629595793548;
p.buf[580 as i32]=-0.04514312117398468;
p.buf[581 as i32]=-0.15016695065695365;
p.buf[582 as i32]=-0.00026817889306155726;
p.buf[583 as i32]=-0.1919412373639103;
p.buf[584 as i32]=-0.02893050051802061;
p.buf[585 as i32]=-0.1392454342444555;
p.buf[586 as i32]=0.11394269245538087;
p.buf[587 as i32]=0.07108220723389283;
p.buf[588 as i32]=-0.02220955471933181;
p.buf[589 as i32]=-0.3029313533602081;
p.buf[590 as i32]=-0.10513676759387079;
p.buf[591 as i32]=-0.052369677448260425;
p.buf[592 as i32]=0.008537502773282203;
p.buf[593 as i32]=0.27217038299843177;
p.buf[594 as i32]=0.18074521020035011;
p.buf[595 as i32]=-0.19903439117475444;
p.buf[596 as i32]=-0.23832613364303362;
p.buf[597 as i32]=-0.04235859088759432;
p.buf[598 as i32]=0.024553446952102122;
p.buf[599 as i32]=0.06485473131094179;
p.buf[600 as i32]=-0.011428179031339889;
p.buf[601 as i32]=0.08915154676542293;
p.buf[602 as i32]=0.016975111681014926;
p.buf[603 as i32]=0.14908575483484188;
p.buf[604 as i32]=-0.06705764967152572;
p.buf[605 as i32]=0.00956029680866654;
p.buf[606 as i32]=-0.01998714690202029;
p.buf[607 as i32]=-0.1555866637264462;
p.buf[608 as i32]=-0.06317322444693155;
p.buf[609 as i32]=0.012849428540056907;
p.buf[610 as i32]=0.11424187594854333;
p.buf[611 as i32]=-0.14737056161126771;
p.buf[612 as i32]=-0.0928372061190676;
p.buf[613 as i32]=0.14473809069040242;
p.buf[614 as i32]=-0.15191581673878563;
p.buf[615 as i32]=0.043314726904774656;
p.buf[616 as i32]=-0.1227474458853545;
p.buf[617 as i32]=-0.053737571646354815;
p.buf[618 as i32]=0.044469722611275644;
p.buf[619 as i32]=-0.05519618660005342;
p.buf[620 as i32]=0.1422698270825452;
p.buf[621 as i32]=0.02465180364117964;
p.buf[622 as i32]=-0.06094699702678894;
p.buf[623 as i32]=-0.19202393856285335;
p.buf[624 as i32]=-0.023883145024241503;
p.buf[625 as i32]=0.08549934531239255;
p.buf[626 as i32]=-0.059344467359292684;
p.buf[627 as i32]=-0.08260336686870348;
p.buf[628 as i32]=0.17250112335850512;
p.buf[629 as i32]=0.00815182414509756;
p.buf[630 as i32]=0.10146160600761;
p.buf[631 as i32]=-0.03611236125511044;
p.buf[632 as i32]=-0.057466707636839746;
p.buf[633 as i32]=0.1466499146158911;
p.buf[634 as i32]=0.08533614189453467;
p.buf[635 as i32]=-0.03435000949894282;
p.buf[636 as i32]=0.07552928444461081;
p.buf[637 as i32]=0.012065629256939004;
p.buf[638 as i32]=0.017492071376964194;
p.buf[639 as i32]=-0.002975452538081503;
p.buf[640 as i32]=0.27211230606520853;
p.buf[641 as i32]=-0.3814717241981757;
p.buf[642 as i32]=-0.16028309563827617;
p.buf[643 as i32]=0.024312407482097776;
p.buf[644 as i32]=0.0519828890194957;
p.buf[645 as i32]=0.07159018684473606;
p.buf[646 as i32]=0.10477339112704318;
p.buf[647 as i32]=-0.2103613561961406;
p.buf[648 as i32]=0.15629639613777443;
p.buf[649 as i32]=0.07592948638928305;
p.buf[650 as i32]=-0.04332773871012837;
p.buf[651 as i32]=-0.13373426650892864;
p.buf[652 as i32]=0.03178392375358778;
p.buf[653 as i32]=-0.19305256030615017;
p.buf[654 as i32]=0.17054535181901204;
p.buf[655 as i32]=0.13981137380793715;
p.buf[656 as i32]=-0.02747991043817218;
p.buf[657 as i32]=0.01822925243569028;
p.buf[658 as i32]=0.1094666761885082;
p.buf[659 as i32]=0.09472122312937359;
p.buf[660 as i32]=0.17405376449624815;
p.buf[661 as i32]=-0.23087488784207438;
p.buf[662 as i32]=0.023474262283667644;
p.buf[663 as i32]=0.0406969191684847;
p.buf[664 as i32]=-0.15346643811814034;
p.buf[665 as i32]=-0.40644043665487417;
p.buf[666 as i32]=-0.046464098820075767;
p.buf[667 as i32]=-0.12514037553134;
p.buf[668 as i32]=0.04809139093199719;
p.buf[669 as i32]=0.29278558778118824;
p.buf[670 as i32]=0.22750008554251666;
p.buf[671 as i32]=0.11650716544945311;
p.buf[672 as i32]=-0.0675987876992532;
p.buf[673 as i32]=0.053141803118378295;
p.buf[674 as i32]=0.008980839269172949;
p.buf[675 as i32]=0.15216108748035007;
p.buf[676 as i32]=-0.13405018191615092;
p.buf[677 as i32]=-0.0789967657114001;
p.buf[678 as i32]=0.03914004715821337;
p.buf[679 as i32]=0.072156508850501;
p.buf[680 as i32]=0.020614081444234572;
p.buf[681 as i32]=-0.07150046909053083;
p.buf[682 as i32]=0.13571991113873524;
p.buf[683 as i32]=-0.01935767477591941;
p.buf[684 as i32]=-0.06144867893006489;
p.buf[685 as i32]=-0.029947915330119635;
p.buf[686 as i32]=-0.00673063920763915;
p.buf[687 as i32]=0.02538492302504972;
p.buf[688 as i32]=-0.08410699391246541;
p.buf[689 as i32]=0.19558100051999397;
p.buf[690 as i32]=0.16157698327786268;
p.buf[691 as i32]=-0.2521327611397296;
p.buf[692 as i32]=0.008780683077249276;
p.buf[693 as i32]=0.05603849956513701;
p.buf[694 as i32]=0.02173785095781897;
p.buf[695 as i32]=0.11537522641507451;
p.buf[696 as i32]=-0.02589202050870021;
p.buf[697 as i32]=0.1067449283880953;
p.buf[698 as i32]=0.010549010407178094;
p.buf[699 as i32]=0.11813374043094667;
p.buf[700 as i32]=-0.045465303021445864;
p.buf[701 as i32]=0.04916712739374559;
p.buf[702 as i32]=-0.14703564237128294;
p.buf[703 as i32]=-0.14141460087778449;
p.buf[704 as i32]=-0.031491079903721256;
p.buf[705 as i32]=0.008250563556889589;
p.buf[706 as i32]=0.053887969455941;
p.buf[707 as i32]=-0.3073962358368459;
p.buf[708 as i32]=-0.08941171859557703;
p.buf[709 as i32]=0.10724987000510096;
p.buf[710 as i32]=-0.08331349766921739;
p.buf[711 as i32]=0.03152844776804654;
p.buf[712 as i32]=0.02198098493900579;
p.buf[713 as i32]=0.11040480181595468;
p.buf[714 as i32]=0.06735353979393201;
p.buf[715 as i32]=-0.07152072076788793;
p.buf[716 as i32]=0.2286281927356996;
p.buf[717 as i32]=0.1172641059615463;
p.buf[718 as i32]=0.020561161735842194;
p.buf[719 as i32]=-0.142450254407847;
p.buf[720 as i32]=-0.09260548773598141;
p.buf[721 as i32]=-0.029071248093525636;
p.buf[722 as i32]=-0.06190852238952565;
p.buf[723 as i32]=0.05966043073475666;
p.buf[724 as i32]=-0.047432273169634546;
p.buf[725 as i32]=-0.08166980648449725;
p.buf[726 as i32]=0.02170097769235776;
p.buf[727 as i32]=-0.16174032283953438;
p.buf[728 as i32]=0.07882925502807454;
p.buf[729 as i32]=-0.03599866456778206;
p.buf[730 as i32]=0.20623194775876702;
p.buf[731 as i32]=-0.04936425708883259;
p.buf[732 as i32]=-0.04570176537096525;
p.buf[733 as i32]=-0.1488732073424702;
p.buf[734 as i32]=-0.005981559427361276;
p.buf[735 as i32]=-0.09953517067478393;
p.buf[736 as i32]=-0.0713220184669619;
p.buf[737 as i32]=-0.3146226645355681;
p.buf[738 as i32]=-0.28408841319976813;
p.buf[739 as i32]=0.31234661517735973;
p.buf[740 as i32]=0.051128068457841305;
p.buf[741 as i32]=0.11937559262456388;
p.buf[742 as i32]=-0.12631421635465484;
p.buf[743 as i32]=0.1072504041084067;
p.buf[744 as i32]=0.04761008553936449;
p.buf[745 as i32]=0.18346594020904722;
p.buf[746 as i32]=-0.13782374272107462;
p.buf[747 as i32]=0.1219906671039162;
p.buf[748 as i32]=0.10006694676937145;
p.buf[749 as i32]=-0.14778679532040834;
p.buf[750 as i32]=-0.2796443831416041;
p.buf[751 as i32]=0.2795052599284621;
p.buf[752 as i32]=-0.12344533514667033;
p.buf[753 as i32]=0.06762572278250187;
p.buf[754 as i32]=-0.06654943299163833;
p.buf[755 as i32]=0.12813183708043133;
p.buf[756 as i32]=0.007400320168453344;
p.buf[757 as i32]=-0.03227253284747589;
p.buf[758 as i32]=-0.07007608889141723;
p.buf[759 as i32]=0.29806524082440217;
p.buf[760 as i32]=-0.06661020301561119;
p.buf[761 as i32]=-0.14608382847613868;
p.buf[762 as i32]=-0.029600307105858707;
p.buf[763 as i32]=0.0093842292295528;
p.buf[764 as i32]=-0.11299236232236587;
p.buf[765 as i32]=-0.012141324314475762;
p.buf[766 as i32]=-0.0020877596031672937;
p.buf[767 as i32]=0.0062760469140331005;
p.buf[768 as i32]=0.0018494551070034504;
p.buf[769 as i32]=-0.09447743650525808;
p.buf[770 as i32]=-0.09207066791132093;
p.buf[771 as i32]=-0.05747379884123802;
p.buf[772 as i32]=-0.009368342068046332;
p.buf[773 as i32]=-0.09246280435472727;
p.buf[774 as i32]=-0.00089277857914567;
p.buf[775 as i32]=0.027504463866353038;
p.buf[776 as i32]=-0.017926633637398482;
p.buf[777 as i32]=0.08960212338715792;
p.buf[778 as i32]=-0.057899051625281577;
p.buf[779 as i32]=0.06046090722084046;
p.buf[780 as i32]=0.044729172531515364;
p.buf[781 as i32]=-0.015236407704651357;
p.buf[782 as i32]=0.018882921244949103;
p.buf[783 as i32]=0.06393686346709729;
p.buf[784 as i32]=-0.046573443245142704;
p.buf[785 as i32]=-0.033156090043485166;
p.buf[786 as i32]=-0.027577442396432162;
p.buf[787 as i32]=0.09742892608046533;
p.buf[788 as i32]=0.033772723469883206;
p.buf[789 as i32]=0.014186563156545163;
p.buf[790 as i32]=-0.08259594226256013;
p.buf[791 as i32]=-0.0618737455457449;
p.buf[792 as i32]=-0.07497918782755733;
p.buf[793 as i32]=-0.025426789931952954;
p.buf[794 as i32]=0.07867855308577419;
p.buf[795 as i32]=-0.01530524641275406;
p.buf[796 as i32]=0.05504548335447908;
p.buf[797 as i32]=0.05006254743784666;
p.buf[798 as i32]=-0.0987993703223765;
p.buf[799 as i32]=0.052858128771185876;
p.buf[800 as i32]=-0.07882212055847049;
p.buf[801 as i32]=-0.07949894722551108;
p.buf[802 as i32]=-0.024800773430615666;
p.buf[803 as i32]=0.0315258152782917;
p.buf[804 as i32]=-0.029350039269775155;
p.buf[805 as i32]=0.024455601535737517;
p.buf[806 as i32]=-0.07966709071770312;
p.buf[807 as i32]=0.06821778304874897;
p.buf[808 as i32]=-0.025601783674210312;
p.buf[809 as i32]=0.01631795931607485;
p.buf[810 as i32]=0.07257951823994517;
p.buf[811 as i32]=0.05253621637821198;
p.buf[812 as i32]=0.0879767500795424;
p.buf[813 as i32]=-0.0816688509657979;
p.buf[814 as i32]=-0.0823898077942431;
p.buf[815 as i32]=0.06643406860530376;
p.buf[816 as i32]=0.09332974152639509;
p.buf[817 as i32]=-0.013712306879460812;
p.buf[818 as i32]=-0.08560223327949644;
p.buf[819 as i32]=-0.029969508200883867;
p.buf[820 as i32]=0.015173281822353602;
p.buf[821 as i32]=0.007649730704724789;
p.buf[822 as i32]=0.05280954753980041;
p.buf[823 as i32]=-0.008276858553290368;
p.buf[824 as i32]=0.005736584682017565;
p.buf[825 as i32]=0.05084100980311632;
p.buf[826 as i32]=-0.011065540928393604;
p.buf[827 as i32]=0.09134735614061357;
p.buf[828 as i32]=0.09161257231608033;
p.buf[829 as i32]=-0.015539245493710042;
p.buf[830 as i32]=-0.09810543218627572;
p.buf[831 as i32]=-0.03486778773367405;
p.buf[832 as i32]=0.07646783636882902;
p.buf[833 as i32]=-0.014830592833459378;
p.buf[834 as i32]=-0.08410901920869947;
p.buf[835 as i32]=0.061203453689813614;
p.buf[836 as i32]=-0.006638026144355536;
p.buf[837 as i32]=-0.047003754414618015;
p.buf[838 as i32]=0.0312341189943254;
p.buf[839 as i32]=0.0743832964450121;
p.buf[840 as i32]=0.00042629810050129894;
p.buf[841 as i32]=0.05281887520104647;
p.buf[842 as i32]=0.008108365815132856;
p.buf[843 as i32]=0.08903710842132569;
p.buf[844 as i32]=-0.08634807532653213;
p.buf[845 as i32]=-0.09923540372401476;
p.buf[846 as i32]=-0.053178909514099364;
p.buf[847 as i32]=0.038716964051127435;
p.buf[848 as i32]=0.0705372323282063;
p.buf[849 as i32]=0.01428364608436823;
p.buf[850 as i32]=0.008286046516150237;
p.buf[851 as i32]=0.05135207399725914;
p.buf[852 as i32]=-0.08165530106052757;
p.buf[853 as i32]=0.04464431609958411;
p.buf[854 as i32]=0.01849114513024688;
p.buf[855 as i32]=-0.051263910159468656;
p.buf[856 as i32]=0.020717112440615894;
p.buf[857 as i32]=0.010599944181740284;
p.buf[858 as i32]=0.0007006037048995495;
p.buf[859 as i32]=0.06906128376722336;
p.buf[860 as i32]=0.07640315676108003;
p.buf[861 as i32]=0.05197778176516295;
p.buf[862 as i32]=-0.020858530793339016;
p.buf[863 as i32]=0.08124960325658322;
p.buf[864 as i32]=0.04384237276390195;
p.buf[865 as i32]=-0.078060263954103;
p.buf[866 as i32]=0.09792451662942768;
p.buf[867 as i32]=-0.04016939923167229;
p.buf[868 as i32]=-0.03464050581678748;
p.buf[869 as i32]=-0.06333501283079386;
p.buf[870 as i32]=-0.0010504775680601596;
p.buf[871 as i32]=-0.010883761569857597;
p.buf[872 as i32]=-0.015281841438263655;
p.buf[873 as i32]=0.001204480417072773;
p.buf[874 as i32]=-0.09745508702471853;
p.buf[875 as i32]=-0.03457743227481842;
p.buf[876 as i32]=-0.04821600681170821;
p.buf[877 as i32]=0.030257293395698073;
p.buf[878 as i32]=-0.06540821203961969;
p.buf[879 as i32]=0.06608828417956829;
p.buf[880 as i32]=-0.09195292396470905;
p.buf[881 as i32]=-0.017381121776998045;
p.buf[882 as i32]=-0.05611768113449216;
p.buf[883 as i32]=-0.04595984295010567;
p.buf[884 as i32]=0.04675377169623971;
p.buf[885 as i32]=0.028051178716123105;
p.buf[886 as i32]=-0.046537477616220714;
p.buf[887 as i32]=-0.013344665989279747;
p.buf[888 as i32]=0.04139794232323766;
p.buf[889 as i32]=0.06532462257891894;
p.buf[890 as i32]=0.08970940886065365;
p.buf[891 as i32]=0.09767052084207535;
p.buf[892 as i32]=-0.06367846643552184;
p.buf[893 as i32]=-0.08981801141053439;
p.buf[894 as i32]=-0.06710749426856637;
p.buf[895 as i32]=0.020888036116957664;
p.buf[896 as i32]=0.09317453550174833;
p.buf[897 as i32]=-0.028025851212441923;
p.buf[898 as i32]=-0.06703024404123425;
p.buf[899 as i32]=0.024428740888834;
p.buf[900 as i32]=-0.01301568141207099;
p.buf[901 as i32]=-0.062282314337790017;
p.buf[902 as i32]=0.03436779147014022;
p.buf[903 as i32]=0.0242818433791399;
p.buf[904 as i32]=-0.05441565541550517;
p.buf[905 as i32]=0.08232438433915377;
p.buf[906 as i32]=-0.04650341840460897;
p.buf[907 as i32]=0.04590157866477967;
p.buf[908 as i32]=0.02615225249901414;
p.buf[909 as i32]=-0.07624740023165942;
p.buf[910 as i32]=0.052748456504195934;
p.buf[911 as i32]=-0.09739923663437366;
p.buf[912 as i32]=-0.07739268047735096;
p.buf[913 as i32]=0.041830498911440375;
p.buf[914 as i32]=0.054731505643576386;
p.buf[915 as i32]=0.05949122533202172;
p.buf[916 as i32]=0.09761729696765542;
p.buf[917 as i32]=-0.02049882207065821;
p.buf[918 as i32]=-0.05951264882460237;
p.buf[919 as i32]=-0.04827889166772366;
p.buf[920 as i32]=0.03296462120488286;
p.buf[921 as i32]=0.04523965436965227;
p.buf[922 as i32]=0.07544329641386867;
p.buf[923 as i32]=-0.07424094825983048;
p.buf[924 as i32]=-0.007978000398725272;
p.buf[925 as i32]=-0.06460826564580202;
p.buf[926 as i32]=-0.09315115073695779;
p.buf[927 as i32]=0.0724752452224493;
p.buf[928 as i32]=-0.011912628542631865;
p.buf[929 as i32]=-0.004815245233476162;
p.buf[930 as i32]=0.07644662065431476;
p.buf[931 as i32]=-0.07923064157366753;
p.buf[932 as i32]=-0.047671756055206065;
p.buf[933 as i32]=0.03716020043939352;
p.buf[934 as i32]=0.09212759798392654;
p.buf[935 as i32]=0.06049534566700459;
p.buf[936 as i32]=-0.00491459695622325;
p.buf[937 as i32]=-0.06422180365771056;
p.buf[938 as i32]=0.0023207935504615308;
p.buf[939 as i32]=0.06343312561511993;
p.buf[940 as i32]=-0.045714000519365076;
p.buf[941 as i32]=-0.08305612523108721;
p.buf[942 as i32]=0.01686726799234748;
p.buf[943 as i32]=-0.028942864015698434;
p.buf[944 as i32]=-0.07528399033471943;
p.buf[945 as i32]=-0.038794382475316525;
p.buf[946 as i32]=-0.08187147127464414;
p.buf[947 as i32]=-0.08214823678135873;
p.buf[948 as i32]=-0.03809792837128043;
p.buf[949 as i32]=0.03937517311424017;
p.buf[950 as i32]=0.00607930338010192;
p.buf[951 as i32]=-0.04107635281980038;
p.buf[952 as i32]=0.054352695960551506;
p.buf[953 as i32]=-0.0006803510710597038;
p.buf[954 as i32]=0.021134688239544633;
p.buf[955 as i32]=0.0706608608365059;
p.buf[956 as i32]=-0.04209114825353027;
p.buf[957 as i32]=0.02267537843436003;
p.buf[958 as i32]=-0.01153832832351327;
p.buf[959 as i32]=-0.006811035051941872;
p.buf[960 as i32]=-0.014046072494238615;
p.buf[961 as i32]=0.07023366335779428;
p.buf[962 as i32]=0.027525032591074708;
p.buf[963 as i32]=0.08337393775582314;
p.buf[964 as i32]=-0.050766932871192695;
p.buf[965 as i32]=0.03474839087575674;
p.buf[966 as i32]=0.07061761384829879;
p.buf[967 as i32]=0.04712197966873646;
p.buf[968 as i32]=-0.06096811918541789;
p.buf[969 as i32]=0.019915525801479816;
p.buf[970 as i32]=-0.06587502928450704;
p.buf[971 as i32]=-0.08027380704879761;
p.buf[972 as i32]=-0.05253546899184585;
p.buf[973 as i32]=0.06427447777241468;
p.buf[974 as i32]=0.08627439429983497;
p.buf[975 as i32]=-0.036989863589406015;
p.buf[976 as i32]=0.01862119333818555;
p.buf[977 as i32]=-0.07121865656226874;
p.buf[978 as i32]=-0.04488169001415372;
p.buf[979 as i32]=0.04801825508475304;
p.buf[980 as i32]=-0.07567510744556785;
p.buf[981 as i32]=0.06680402364581824;
p.buf[982 as i32]=-0.07949794912710786;
p.buf[983 as i32]=-0.007996815070509911;
p.buf[984 as i32]=0.05824771346524358;
p.buf[985 as i32]=-0.004710784368216992;
p.buf[986 as i32]=0.03376600621268153;
p.buf[987 as i32]=0.018459932506084444;
p.buf[988 as i32]=-0.05786361312493682;
p.buf[989 as i32]=-0.014148719795048238;
p.buf[990 as i32]=0.008932144846767187;
p.buf[991 as i32]=0.008956929668784142;
p.buf[992 as i32]=0.03789725052192808;
p.buf[993 as i32]=0.09453298393636943;
p.buf[994 as i32]=-0.07087508635595441;
p.buf[995 as i32]=-0.08448603674769402;
p.buf[996 as i32]=0.059290585014969116;
p.buf[997 as i32]=0.048988116346299654;
p.buf[998 as i32]=0.01197651093825698;
p.buf[999 as i32]=0.002276979759335518;
p.buf[1000 as i32]=0.07698432477191092;
p.buf[1001 as i32]=0.011835982091724873;
p.buf[1002 as i32]=0.07776653496548534;
p.buf[1003 as i32]=0.08523976504802705;
p.buf[1004 as i32]=0.010717143956571818;
p.buf[1005 as i32]=-0.06106223184615374;
p.buf[1006 as i32]=0.0640460073016584;
p.buf[1007 as i32]=0.0387624990195036;
p.buf[1008 as i32]=0.0023209174163639546;
p.buf[1009 as i32]=-0.04865521397441626;
p.buf[1010 as i32]=0.030495771300047637;
p.buf[1011 as i32]=-0.062362814694643026;
p.buf[1012 as i32]=0.06335255661979318;
p.buf[1013 as i32]=0.039668588899075985;
p.buf[1014 as i32]=-0.002230734471231699;
p.buf[1015 as i32]=-0.09655004404485226;
p.buf[1016 as i32]=0.0910852205939591;
p.buf[1017 as i32]=-0.0803770361468196;
p.buf[1018 as i32]=0.06406967220827937;
p.buf[1019 as i32]=0.023990251123905182;
p.buf[1020 as i32]=0.04660890186205507;
p.buf[1021 as i32]=-0.042512200959026816;
p.buf[1022 as i32]=-0.05678855935111642;
p.buf[1023 as i32]=0.014456873759627342;
p.buf[1024 as i32]=-0.011209612619131804;
p.buf[1025 as i32]=-0.01575517412275076;
p.buf[1026 as i32]=-0.03208381431177259;
p.buf[1027 as i32]=-0.01078908070921898;
p.buf[1028 as i32]=-0.04215740552172065;
p.buf[1029 as i32]=-0.08286476377397776;
p.buf[1030 as i32]=-0.09790703887119889;
p.buf[1031 as i32]=0.012825580313801765;
p.buf[1032 as i32]=0.0022532817907631396;
p.buf[1033 as i32]=0.007389174588024617;
p.buf[1034 as i32]=0.005852908175438643;
p.buf[1035 as i32]=-0.000817173719406128;
p.buf[1036 as i32]=-0.05717686479911208;
p.buf[1037 as i32]=0.03287710528820753;
p.buf[1038 as i32]=0.09700827887281777;
p.buf[1039 as i32]=0.02736695818603039;
p.buf[1040 as i32]=-0.0324367712251842;
p.buf[1041 as i32]=0.054433054663240915;
p.buf[1042 as i32]=0.05280583454295993;
p.buf[1043 as i32]=0.043105038255453115;
p.buf[1044 as i32]=0.05120186069980264;
p.buf[1045 as i32]=0.05459972824901343;
p.buf[1046 as i32]=0.0956446192227304;
p.buf[1047 as i32]=0.014504194632172585;
p.buf[1048 as i32]=0.09305076422169806;
p.buf[1049 as i32]=0.07754550296813251;
p.buf[1050 as i32]=-0.09347189189866185;
p.buf[1051 as i32]=-0.0891641989350319;
p.buf[1052 as i32]=-0.03301930641755462;
p.buf[1053 as i32]=-0.011096705682575703;
p.buf[1054 as i32]=-0.0899992690421641;
p.buf[1055 as i32]=-0.02688346840441227;
p.buf[1056 as i32]=-0.022743615042418244;
p.buf[1057 as i32]=0.07428129855543375;
p.buf[1058 as i32]=-0.025681229401379825;
p.buf[1059 as i32]=0.04523629024624825;
p.buf[1060 as i32]=-0.08601910760626197;
p.buf[1061 as i32]=-0.004804390110075474;
p.buf[1062 as i32]=0.07060563629493118;
p.buf[1063 as i32]=0.0343830157071352;
p.buf[1064 as i32]=0.0018992987461388111;
p.buf[1065 as i32]=-0.07882528733462096;
p.buf[1066 as i32]=-0.06525848777964711;
p.buf[1067 as i32]=0.06951436102390289;
p.buf[1068 as i32]=-0.06368819838389754;
p.buf[1069 as i32]=-0.04321415144950152;
p.buf[1070 as i32]=0.07573738088831306;
p.buf[1071 as i32]=0.026626248285174372;
p.buf[1072 as i32]=0.09984617428854109;
p.buf[1073 as i32]=0.08233325872570277;
p.buf[1074 as i32]=-0.025656578410416842;
p.buf[1075 as i32]=-0.010431701689958573;
p.buf[1076 as i32]=-0.04616039833053947;
p.buf[1077 as i32]=-0.07302169892936945;
p.buf[1078 as i32]=0.015641783829778433;
p.buf[1079 as i32]=-0.08484386466443539;
p.buf[1080 as i32]=0.09807989122346045;
p.buf[1081 as i32]=-0.00696855764836073;
p.buf[1082 as i32]=-0.0006262642331421376;
p.buf[1083 as i32]=0.07133056670427322;
p.buf[1084 as i32]=-0.00734394108876586;
p.buf[1085 as i32]=0.050166125409305096;
p.buf[1086 as i32]=-0.02824881235137582;
p.buf[1087 as i32]=-0.0828863624483347;
p.buf[1088 as i32]=0.03566829012706876;
p.buf[1089 as i32]=-0.08169548865407705;
p.buf[1090 as i32]=0.022502590250223876;
p.buf[1091 as i32]=-0.006888439506292344;
p.buf[1092 as i32]=-0.009452724363654852;
p.buf[1093 as i32]=-0.04207490328699351;
p.buf[1094 as i32]=-0.009096791688352824;
p.buf[1095 as i32]=0.09131452031433583;
p.buf[1096 as i32]=0.05673292251303792;
p.buf[1097 as i32]=0.08654220569878818;
p.buf[1098 as i32]=-0.07546023102477194;
p.buf[1099 as i32]=0.07294335365295411;
p.buf[1100 as i32]=-0.02253755992278457;
p.buf[1101 as i32]=0.04010735731571913;
p.buf[1102 as i32]=0.034559485223144296;
p.buf[1103 as i32]=0.0030931036919355395;
p.buf[1104 as i32]=0.0784178008325398;
p.buf[1105 as i32]=0.09808250758796931;
p.buf[1106 as i32]=-0.008846545685082674;
p.buf[1107 as i32]=-0.029076550155878067;
p.buf[1108 as i32]=0.030982576403766872;
p.buf[1109 as i32]=-0.009064833261072635;
p.buf[1110 as i32]=-0.0969755687750876;
p.buf[1111 as i32]=0.06414601244032384;
p.buf[1112 as i32]=0.033858148474246265;
p.buf[1113 as i32]=0.008805391378700733;
p.buf[1114 as i32]=0.024588977079838516;
p.buf[1115 as i32]=0.06655853241682053;
p.buf[1116 as i32]=0.006789294723421335;
p.buf[1117 as i32]=0.030094651691615584;
p.buf[1118 as i32]=-0.06533601740375161;
p.buf[1119 as i32]=-0.052624073997139934;
p.buf[1120 as i32]=0.0901491497643292;
p.buf[1121 as i32]=0.08872657362371683;
p.buf[1122 as i32]=0.030387566518038513;
p.buf[1123 as i32]=-0.08889178559184074;
p.buf[1124 as i32]=0.04413354108110071;
p.buf[1125 as i32]=-0.001170443929731846;
p.buf[1126 as i32]=0.08012434905394912;
p.buf[1127 as i32]=0.07673532851040364;
p.buf[1128 as i32]=0.04131469996646047;
p.buf[1129 as i32]=0.055591263063251975;
p.buf[1130 as i32]=0.0791051003150642;
p.buf[1131 as i32]=-0.04507121145725251;
p.buf[1132 as i32]=0.04630434745922685;
p.buf[1133 as i32]=-0.06896500904113055;
p.buf[1134 as i32]=-0.048449236247688536;
p.buf[1135 as i32]=-0.007929741218686105;
p.buf[1136 as i32]=0.07627615528181196;
p.buf[1137 as i32]=-0.01653208937495947;
p.buf[1138 as i32]=-0.05696914540603757;
p.buf[1139 as i32]=-0.05018302276730538;
p.buf[1140 as i32]=-0.06390241822227836;
p.buf[1141 as i32]=0.09935118462890387;
p.buf[1142 as i32]=0.04680623328313232;
p.buf[1143 as i32]=-0.011035939678549767;
p.buf[1144 as i32]=-0.07817891715094448;
p.buf[1145 as i32]=0.08634195942431688;
p.buf[1146 as i32]=-0.0920937460847199;
p.buf[1147 as i32]=0.02635368257761002;
p.buf[1148 as i32]=0.08628469789400697;
p.buf[1149 as i32]=-0.06374276746064425;
p.buf[1150 as i32]=-0.05130971232429147;
p.buf[1151 as i32]=0.03358113132417202;
p.buf[1152 as i32]=-0.03942798925563693;
p.buf[1153 as i32]=-0.0232904052361846;
p.buf[1154 as i32]=-0.04035637872293592;
p.buf[1155 as i32]=0.04624773636460305;
p.buf[1156 as i32]=-0.0749185143969953;
p.buf[1157 as i32]=0.030164847336709502;
p.buf[1158 as i32]=0.09915773039683701;
p.buf[1159 as i32]=-0.047489325329661373;
p.buf[1160 as i32]=-0.07604482201859356;
p.buf[1161 as i32]=-0.0008285058662295342;
p.buf[1162 as i32]=-0.053955071885138754;
p.buf[1163 as i32]=0.029679650068283082;
p.buf[1164 as i32]=-0.08338317936286331;
p.buf[1165 as i32]=-0.0034878911450505258;
p.buf[1166 as i32]=-0.05146261164918542;
p.buf[1167 as i32]=0.09761044792830945;
p.buf[1168 as i32]=-0.039830715488642456;
p.buf[1169 as i32]=0.03902657721191645;
p.buf[1170 as i32]=-0.08647945569828153;
p.buf[1171 as i32]=0.05764536485075951;
p.buf[1172 as i32]=-0.08359858533367515;
p.buf[1173 as i32]=0.023857214115560056;
p.buf[1174 as i32]=0.07975086187943817;
p.buf[1175 as i32]=0.08585051335394384;
p.buf[1176 as i32]=0.07715424122288823;
p.buf[1177 as i32]=0.005865755863487721;
p.buf[1178 as i32]=0.01880798814818263;
p.buf[1179 as i32]=0.049300001561641695;
p.buf[1180 as i32]=-0.09820343470200897;
p.buf[1181 as i32]=0.09497222732752562;
p.buf[1182 as i32]=-0.09246872523799539;
p.buf[1183 as i32]=0.014156987890601158;
p.buf[1184 as i32]=-0.03944008005782962;
p.buf[1185 as i32]=-0.007834315858781337;
p.buf[1186 as i32]=0.015690676402300596;
p.buf[1187 as i32]=0.014301610738039018;
p.buf[1188 as i32]=0.07748290607705713;
p.buf[1189 as i32]=0.08293682988733053;
p.buf[1190 as i32]=-0.04735797578468919;
p.buf[1191 as i32]=-0.05074420683085919;
p.buf[1192 as i32]=-0.03328509656712413;
p.buf[1193 as i32]=-0.09311749171465636;
p.buf[1194 as i32]=-0.08328332575038076;
p.buf[1195 as i32]=-0.01984507739543915;
p.buf[1196 as i32]=-0.04407084351405502;
p.buf[1197 as i32]=-0.07776792962104083;
p.buf[1198 as i32]=0.09109553089365363;
p.buf[1199 as i32]=0.09251640550792217;
p.buf[1200 as i32]=0.09059523539617659;
p.buf[1201 as i32]=-0.01595438327640295;
p.buf[1202 as i32]=0.029917445313185454;
p.buf[1203 as i32]=-0.005444902926683426;
p.buf[1204 as i32]=0.012860871944576503;
p.buf[1205 as i32]=0.054834114573895934;
p.buf[1206 as i32]=-0.021628011111170055;
p.buf[1207 as i32]=0.019795605912804604;
p.buf[1208 as i32]=-0.09120682952925563;
p.buf[1209 as i32]=-0.03364860992878676;
p.buf[1210 as i32]=-0.029473398346453905;
p.buf[1211 as i32]=0.002731473743915558;
p.buf[1212 as i32]=-0.08227080618962646;
p.buf[1213 as i32]=-0.04869200456887484;
p.buf[1214 as i32]=0.048638115730136634;
p.buf[1215 as i32]=-0.0037187699228525164;
p.buf[1216 as i32]=0.09748592423275114;
p.buf[1217 as i32]=-0.03624304886907339;
p.buf[1218 as i32]=0.047698653768748045;
p.buf[1219 as i32]=-0.00020867809653282168;
p.buf[1220 as i32]=-0.060820400621742016;
p.buf[1221 as i32]=-0.09309863690286875;
p.buf[1222 as i32]=0.08896590238437058;
p.buf[1223 as i32]=-0.03366408161818981;
p.buf[1224 as i32]=-0.07459557680413127;
p.buf[1225 as i32]=-0.012926085107028485;
p.buf[1226 as i32]=0.02622776059433818;
p.buf[1227 as i32]=0.05806359052658081;
p.buf[1228 as i32]=-0.0744793481193483;
p.buf[1229 as i32]=-0.08736176509410143;
p.buf[1230 as i32]=-0.011448636744171382;
p.buf[1231 as i32]=0.018340865895152093;
p.buf[1232 as i32]=-0.07819794518873097;
p.buf[1233 as i32]=-0.04343786146491766;
p.buf[1234 as i32]=0.06326647950336338;
p.buf[1235 as i32]=0.02944265827536583;
p.buf[1236 as i32]=0.06019275048747659;
p.buf[1237 as i32]=0.0014127453789114953;
p.buf[1238 as i32]=0.06293328618630767;
p.buf[1239 as i32]=-0.07546042762696743;
p.buf[1240 as i32]=-0.08057658253237605;
p.buf[1241 as i32]=-0.014476528577506543;
p.buf[1242 as i32]=0.020044516306370497;
p.buf[1243 as i32]=-0.0772679165005684;
p.buf[1244 as i32]=-0.007763119693845511;
p.buf[1245 as i32]=0.0690828962251544;
p.buf[1246 as i32]=-0.046788017544895415;
p.buf[1247 as i32]=-0.044118407741189004;
p.buf[1248 as i32]=0.07247307049110532;
p.buf[1249 as i32]=-0.06110449489206076;
p.buf[1250 as i32]=-0.05141252474859357;
p.buf[1251 as i32]=-0.04401164576411248;
p.buf[1252 as i32]=-0.058236637618392706;
p.buf[1253 as i32]=-0.029435693658888342;
p.buf[1254 as i32]=-0.09973196322098375;
p.buf[1255 as i32]=-0.028133715316653252;
p.buf[1256 as i32]=0.04958428414538503;
p.buf[1257 as i32]=0.06684532333165408;
p.buf[1258 as i32]=-0.04656439097598195;
p.buf[1259 as i32]=0.08386463820934296;
p.buf[1260 as i32]=-0.019579396303743127;
p.buf[1261 as i32]=0.09092396181076766;
p.buf[1262 as i32]=-0.006018942687660456;
p.buf[1263 as i32]=-0.014613436535000801;
p.buf[1264 as i32]=0.0017877896316349506;
p.buf[1265 as i32]=-0.08663674797862769;
p.buf[1266 as i32]=0.028362568747252227;
p.buf[1267 as i32]=-4.546716809272766e-05;
p.buf[1268 as i32]=0.08686384717002511;
p.buf[1269 as i32]=-0.008526034094393254;
p.buf[1270 as i32]=-0.0025515743531286717;
p.buf[1271 as i32]=0.002572647109627724;
p.buf[1272 as i32]=-0.09451947091147304;
p.buf[1273 as i32]=0.09985660929232837;
p.buf[1274 as i32]=0.06809415398165584;
p.buf[1275 as i32]=0.01413581520318985;
p.buf[1276 as i32]=-0.02277607833966613;
p.buf[1277 as i32]=-0.06913471091538669;
p.buf[1278 as i32]=-0.05379595318809152;
p.buf[1279 as i32]=-0.06236419118940831;
p.buf[1280 as i32]=0.08039440559223295;
p.buf[1281 as i32]=-0.016256544552743436;
p.buf[1282 as i32]=0.05502706272527576;
p.buf[1283 as i32]=0.004914192110300065;
p.buf[1284 as i32]=-0.08942400803789496;
p.buf[1285 as i32]=0.06118151899427176;
p.buf[1286 as i32]=-0.07756290072575212;
p.buf[1287 as i32]=0.002712126448750496;
p.buf[1288 as i32]=0.08256503315642477;
p.buf[1289 as i32]=-0.007953657023608686;
p.buf[1290 as i32]=0.02094764141365886;
p.buf[1291 as i32]=0.04676705002784729;
p.buf[1292 as i32]=0.06940830880776049;
p.buf[1293 as i32]=0.09903261046856643;
p.buf[1294 as i32]=0.0042107849381864074;
p.buf[1295 as i32]=-0.027293767407536508;
p.buf[1296 as i32]=-0.027699513267725708;
p.buf[1297 as i32]=0.029986066557466984;
p.buf[1298 as i32]=-0.016249365080147984;
p.buf[1299 as i32]=-0.0875127948820591;
p.buf[1300 as i32]=-0.08490904113277793;
p.buf[1301 as i32]=0.0716486355289817;
p.buf[1302 as i32]=-0.010318920854479075;
p.buf[1303 as i32]=-0.07486493550240994;
p.buf[1304 as i32]=-0.042849947791546585;
p.buf[1305 as i32]=-0.035424586944282056;
p.buf[1306 as i32]=0.059157936554402116;
p.buf[1307 as i32]=0.05052665323019028;
p.buf[1308 as i32]=-0.08165538525208832;
p.buf[1309 as i32]=-0.06202646661549807;
p.buf[1310 as i32]=0.09631548067554832;
p.buf[1311 as i32]=0.05497161410748959;
p.buf[1312 as i32]=0.009872976411134006;
p.buf[1313 as i32]=-0.016787088476121426;
p.buf[1314 as i32]=-0.052562661934643984;
p.buf[1315 as i32]=0.03734031990170479;
p.buf[1316 as i32]=0.06470928499475122;
p.buf[1317 as i32]=0.08475886043161154;
p.buf[1318 as i32]=0.03511176174506545;
p.buf[1319 as i32]=-0.03551132194697857;
p.buf[1320 as i32]=0.061407217103987936;
p.buf[1321 as i32]=0.02727658320218325;
p.buf[1322 as i32]=-0.004878720361739398;
p.buf[1323 as i32]=-0.09527018964290619;
p.buf[1324 as i32]=-0.06498693590983749;
p.buf[1325 as i32]=0.09765754025429488;
p.buf[1326 as i32]=0.05981671800836921;
p.buf[1327 as i32]=0.028102607652544978;
p.buf[1328 as i32]=-0.031161807011812925;
p.buf[1329 as i32]=-0.09928230848163366;
p.buf[1330 as i32]=0.03172559989616275;
p.buf[1331 as i32]=-0.057812840491533284;
p.buf[1332 as i32]=-0.039159117545932536;
p.buf[1333 as i32]=0.007317613624036313;
p.buf[1334 as i32]=-0.00885508144274354;
p.buf[1335 as i32]=0.032217058911919595;
p.buf[1336 as i32]=0.05836753370240331;
p.buf[1337 as i32]=0.05365449208766222;
p.buf[1338 as i32]=-0.018531714100390673;
p.buf[1339 as i32]=-0.025761418044567108;
p.buf[1340 as i32]=0.055003256443887955;
p.buf[1341 as i32]=0.010475988499820232;
p.buf[1342 as i32]=0.015997455921024084;
p.buf[1343 as i32]=0.09006674252450467;
p.buf[1344 as i32]=0.04328182982280851;
p.buf[1345 as i32]=0.04096598271280527;
p.buf[1346 as i32]=0.04998822314664722;
p.buf[1347 as i32]=-0.08721177801489831;
p.buf[1348 as i32]=0.017005038354545834;
p.buf[1349 as i32]=0.06605219002813101;
p.buf[1350 as i32]=0.061680696066468955;
p.buf[1351 as i32]=0.03156117387115955;
p.buf[1352 as i32]=-0.08307861713692546;
p.buf[1353 as i32]=0.05588565338402987;
p.buf[1354 as i32]=0.08606394557282329;
p.buf[1355 as i32]=-0.01553809642791748;
p.buf[1356 as i32]=-0.08648583358153701;
p.buf[1357 as i32]=-0.03375788945704699;
p.buf[1358 as i32]=-0.054874971602112056;
p.buf[1359 as i32]=0.06812842302024365;
p.buf[1360 as i32]=0.9811398386897204;
p.buf[1361 as i32]=0.9872465196001258;
p.buf[1362 as i32]=0.9939841457185986;
p.buf[1363 as i32]=0.9730103166688;
p.buf[1364 as i32]=1.0005368125632155;
p.buf[1365 as i32]=0.9840796929588362;
p.buf[1366 as i32]=0.9965767848447677;
p.buf[1367 as i32]=0.9774615260267889;
p.buf[1368 as i32]=0.9879912069033426;
p.buf[1369 as i32]=0.9862216772439166;
p.buf[1370 as i32]=0.9878121959426642;
p.buf[1371 as i32]=0.9940112187767997;
p.buf[1372 as i32]=1.0020703902221224;
p.buf[1373 as i32]=0.9854608689631921;
p.buf[1374 as i32]=1.0005706969795194;
p.buf[1375 as i32]=0.9653916887942726;
p.buf[1376 as i32]=-0.0008430779131084977;
p.buf[1377 as i32]=0.0033620980510327;
p.buf[1378 as i32]=-0.007530872188055059;
p.buf[1379 as i32]=0.021467440523012696;
p.buf[1380 as i32]=0.014742968259252162;
p.buf[1381 as i32]=-0.017494094937963466;
p.buf[1382 as i32]=-0.024952823651743207;
p.buf[1383 as i32]=0.023530352559170048;
p.buf[1384 as i32]=0.005350097395791383;
p.buf[1385 as i32]=-0.007631622268260375;
p.buf[1386 as i32]=0.0021249672914935482;
p.buf[1387 as i32]=-0.002056665762926659;
p.buf[1388 as i32]=-0.017422377573926517;
p.buf[1389 as i32]=0.005644633948137254;
p.buf[1390 as i32]=0.01684543216024901;
p.buf[1391 as i32]=-0.017344738201991207;
p.buf[1392 as i32]=-0.07262622297079498;
p.buf[1393 as i32]=-0.0863873352930051;
p.buf[1394 as i32]=-0.0021312241876906175;
p.buf[1395 as i32]=-0.03794271676148596;
p.buf[1396 as i32]=0.09260357701344069;
p.buf[1397 as i32]=0.10838896418107416;
p.buf[1398 as i32]=-0.08915209099895831;
p.buf[1399 as i32]=0.03704825791564326;
p.buf[1400 as i32]=0.09099801812109853;
p.buf[1401 as i32]=-0.030812694737225647;
p.buf[1402 as i32]=-0.04198212999378896;
p.buf[1403 as i32]=-0.06018937174889699;
p.buf[1404 as i32]=0.08581434907528306;
p.buf[1405 as i32]=-0.009419633009429834;
p.buf[1406 as i32]=0.08275292178313232;
p.buf[1407 as i32]=-0.0335152980922486;
p.buf[1408 as i32]=0.09477327652504558;
p.buf[1409 as i32]=0.07862893685043373;
p.buf[1410 as i32]=-0.08177614199119565;
p.buf[1411 as i32]=-0.01961787696005165;
p.buf[1412 as i32]=0.0028284363144616244;
p.buf[1413 as i32]=0.06761657634883576;
p.buf[1414 as i32]=-0.059035275625825966;
p.buf[1415 as i32]=0.014313607032284098;
p.buf[1416 as i32]=0.007694026284827696;
p.buf[1417 as i32]=0.0610470233938582;
p.buf[1418 as i32]=0.06804841421065258;
p.buf[1419 as i32]=0.07465422412144648;
p.buf[1420 as i32]=0.049006570575601614;
p.buf[1421 as i32]=0.04272243503071202;
p.buf[1422 as i32]=-0.05886743093463237;
p.buf[1423 as i32]=0.043034984131874704;
p.buf[1424 as i32]=-0.06265443093734997;
p.buf[1425 as i32]=-0.08770650594795822;
p.buf[1426 as i32]=-0.03616415863786164;
p.buf[1427 as i32]=0.04019133662420612;
p.buf[1428 as i32]=0.07093199660030056;
p.buf[1429 as i32]=0.002726209766094073;
p.buf[1430 as i32]=0.09413550378838063;
p.buf[1431 as i32]=0.06114469113335856;
p.buf[1432 as i32]=-0.06617333188995941;
p.buf[1433 as i32]=-0.01622495175953293;
p.buf[1434 as i32]=-0.038944016419870595;
p.buf[1435 as i32]=0.09402284238921794;
p.buf[1436 as i32]=-0.017082998511106888;
p.buf[1437 as i32]=-0.07518015447624603;
p.buf[1438 as i32]=0.03578130415359767;
p.buf[1439 as i32]=0.03281435142666316;
p.buf[1440 as i32]=0.0939108988331226;
p.buf[1441 as i32]=-0.04561599242708533;
p.buf[1442 as i32]=-0.03974844556448436;
p.buf[1443 as i32]=0.04995702034950953;
p.buf[1444 as i32]=0.04197901911405352;
p.buf[1445 as i32]=0.07185306514787779;
p.buf[1446 as i32]=-0.06376653292140887;
p.buf[1447 as i32]=-0.0792013030891916;
p.buf[1448 as i32]=-0.07832313635497527;
p.buf[1449 as i32]=-0.02030238316641946;
p.buf[1450 as i32]=-0.09908753288271228;
p.buf[1451 as i32]=-0.08315403357462153;
p.buf[1452 as i32]=0.007750935072064629;
p.buf[1453 as i32]=-0.0885245694749552;
p.buf[1454 as i32]=0.10048640747679875;
p.buf[1455 as i32]=0.03210984025190112;
p.buf[1456 as i32]=-0.08690201342346432;
p.buf[1457 as i32]=-0.05746901989345757;
p.buf[1458 as i32]=0.057560905590900824;
p.buf[1459 as i32]=-0.06333819883828347;
p.buf[1460 as i32]=-0.09003299450956394;
p.buf[1461 as i32]=-0.043784059271196156;
p.buf[1462 as i32]=0.0464744157404222;
p.buf[1463 as i32]=0.022305988639380662;
p.buf[1464 as i32]=0.052740771845817824;
p.buf[1465 as i32]=0.009774811516354053;
p.buf[1466 as i32]=-0.07143254464282278;
p.buf[1467 as i32]=-0.07425371327815802;
p.buf[1468 as i32]=0.010198100797646324;
p.buf[1469 as i32]=-0.017206486586778813;
p.buf[1470 as i32]=-0.07958579975849536;
p.buf[1471 as i32]=-0.09036118358452586;
p.buf[1472 as i32]=-0.010901388778787807;
p.buf[1473 as i32]=-0.08521987246776548;
p.buf[1474 as i32]=0.049034761396347125;
p.buf[1475 as i32]=0.043723310715317064;
p.buf[1476 as i32]=-0.03203991483170086;
p.buf[1477 as i32]=0.09507753839706512;
p.buf[1478 as i32]=0.023770325701722893;
p.buf[1479 as i32]=-0.08971928869042864;
p.buf[1480 as i32]=0.09218335916619151;
p.buf[1481 as i32]=0.08200526618600923;
p.buf[1482 as i32]=0.03401136035625126;
p.buf[1483 as i32]=-0.061628256986619404;
p.buf[1484 as i32]=-0.0018082330875354513;
p.buf[1485 as i32]=0.07609012112950829;
p.buf[1486 as i32]=0.020100828254651107;
p.buf[1487 as i32]=0.010706846279269376;
p.buf[1488 as i32]=-0.0884652646012317;
p.buf[1489 as i32]=-0.0812622393488854;
p.buf[1490 as i32]=-0.02000679925565324;
p.buf[1491 as i32]=-0.00809903814273729;
p.buf[1492 as i32]=0.09816100410278704;
p.buf[1493 as i32]=-0.04477881328973779;
p.buf[1494 as i32]=0.08237657735659254;
p.buf[1495 as i32]=0.07649417654835616;
p.buf[1496 as i32]=0.058896233848487384;
p.buf[1497 as i32]=0.028763689617707398;
p.buf[1498 as i32]=0.030686558362190204;
p.buf[1499 as i32]=-0.009327832123745553;
p.buf[1500 as i32]=-0.003967179331740238;
p.buf[1501 as i32]=-0.053251226400296565;
p.buf[1502 as i32]=0.08585866521361761;
p.buf[1503 as i32]=0.055848401445746904;
p.buf[1504 as i32]=0.03861506499157651;
p.buf[1505 as i32]=0.08443232412521309;
p.buf[1506 as i32]=0.07430827238413416;
p.buf[1507 as i32]=0.01790525530299088;
p.buf[1508 as i32]=0.006332792492235395;
p.buf[1509 as i32]=0.0765828370851917;
p.buf[1510 as i32]=0.033700318248454535;
p.buf[1511 as i32]=0.028541588642106836;
p.buf[1512 as i32]=0.05470174742601951;
p.buf[1513 as i32]=0.06508555539827994;
p.buf[1514 as i32]=-0.10175214879640372;
p.buf[1515 as i32]=-0.09371977330463643;
p.buf[1516 as i32]=0.05971560862620183;
p.buf[1517 as i32]=0.030302227814763785;
p.buf[1518 as i32]=0.08684436471338364;
p.buf[1519 as i32]=0.003052781773300606;
p.buf[1520 as i32]=-0.06573866299264013;
p.buf[1521 as i32]=0.05420135030675223;
p.buf[1522 as i32]=-0.019574370579269383;
p.buf[1523 as i32]=0.06038738737055885;
p.buf[1524 as i32]=-0.008734488152971417;
p.buf[1525 as i32]=0.05682817287197899;
p.buf[1526 as i32]=0.022994661074299802;
p.buf[1527 as i32]=0.016828879475849337;
p.buf[1528 as i32]=0.08979144865293073;
p.buf[1529 as i32]=0.03607562826930831;
p.buf[1530 as i32]=-0.09696252164494208;
p.buf[1531 as i32]=0.060070699008086786;
p.buf[1532 as i32]=-0.05069290272713049;
p.buf[1533 as i32]=-0.06781876182136905;
p.buf[1534 as i32]=-0.08979068249600375;
p.buf[1535 as i32]=0.0767622790201434;
p.buf[1536 as i32]=0.07592360714565387;
p.buf[1537 as i32]=0.09543930082081653;
p.buf[1538 as i32]=0.06946021821006429;
p.buf[1539 as i32]=0.0770087146551655;
p.buf[1540 as i32]=-0.08986586494694737;
p.buf[1541 as i32]=0.08633281080672071;
p.buf[1542 as i32]=-0.06366368743720857;
p.buf[1543 as i32]=0.08781456184822384;
p.buf[1544 as i32]=0.019124110294947715;
p.buf[1545 as i32]=0.07252295873959816;
p.buf[1546 as i32]=0.011277017905838054;
p.buf[1547 as i32]=-0.028741589586392176;
p.buf[1548 as i32]=-0.05931956788852668;
p.buf[1549 as i32]=-0.08459195577002285;
p.buf[1550 as i32]=0.09644266252025481;
p.buf[1551 as i32]=-0.06262697962663312;
p.buf[1552 as i32]=0.06347918034607296;
p.buf[1553 as i32]=-0.0441497605963847;
p.buf[1554 as i32]=0.09431476851644112;
p.buf[1555 as i32]=0.08046915003714727;
p.buf[1556 as i32]=-0.0793565945924263;
p.buf[1557 as i32]=-0.055735164093725205;
p.buf[1558 as i32]=-0.07337058994126051;
p.buf[1559 as i32]=-0.007662793471305559;
p.buf[1560 as i32]=-0.008093893087611308;
p.buf[1561 as i32]=-0.09533599892034858;
p.buf[1562 as i32]=0.05384697110567242;
p.buf[1563 as i32]=0.07358074827182992;
p.buf[1564 as i32]=-0.0647721374212402;
p.buf[1565 as i32]=-0.0012185155315032564;
p.buf[1566 as i32]=0.06084076097199693;
p.buf[1567 as i32]=0.023427967049516038;
p.buf[1568 as i32]=-0.0196962751131341;
p.buf[1569 as i32]=-0.024141701730678235;
p.buf[1570 as i32]=0.0566830486742027;
p.buf[1571 as i32]=0.07557898872643987;
p.buf[1572 as i32]=-0.05968936636442034;
p.buf[1573 as i32]=-0.04275997408854669;
p.buf[1574 as i32]=-0.09483974825870098;
p.buf[1575 as i32]=-0.08600645202082395;
p.buf[1576 as i32]=-0.03955322491585754;
p.buf[1577 as i32]=0.08766222403632541;
p.buf[1578 as i32]=-0.041066197389755636;
p.buf[1579 as i32]=0.07968217606683117;
p.buf[1580 as i32]=-0.0786946489848232;
p.buf[1581 as i32]=-0.09595590705453937;
p.buf[1582 as i32]=-0.026197453767080846;
p.buf[1583 as i32]=0.013158467732132481;
p.buf[1584 as i32]=-0.021844455002492116;
p.buf[1585 as i32]=-0.1012157789177128;
p.buf[1586 as i32]=-0.08162408501968989;
p.buf[1587 as i32]=0.034262485905732026;
p.buf[1588 as i32]=-0.09330270838961384;
p.buf[1589 as i32]=0.001006286568628665;
p.buf[1590 as i32]=-0.06478020249389982;
p.buf[1591 as i32]=-0.0024099367234423482;
p.buf[1592 as i32]=0.09037387320083354;
p.buf[1593 as i32]=-0.06222077212291381;
p.buf[1594 as i32]=0.012915182902606449;
p.buf[1595 as i32]=-0.023287203716493152;
p.buf[1596 as i32]=0.0709826025238894;
p.buf[1597 as i32]=-0.05436336741316008;
p.buf[1598 as i32]=0.06911957567333177;
p.buf[1599 as i32]=0.06531863607177388;
p.buf[1600 as i32]=0.04225462323849563;
p.buf[1601 as i32]=0.017129349372196803;
p.buf[1602 as i32]=0.02560613266282783;
p.buf[1603 as i32]=0.0756519077156469;
p.buf[1604 as i32]=0.08154538410433729;
p.buf[1605 as i32]=0.05437040149534184;
p.buf[1606 as i32]=0.011901574133319241;
p.buf[1607 as i32]=-0.04651625066975554;
p.buf[1608 as i32]=-0.09851835042157232;
p.buf[1609 as i32]=-0.05834955183725958;
p.buf[1610 as i32]=-0.045272337812289204;
p.buf[1611 as i32]=-0.02554561941303919;
p.buf[1612 as i32]=-0.0054008101430205015;
p.buf[1613 as i32]=0.07068486302995214;
p.buf[1614 as i32]=0.07544641677853044;
p.buf[1615 as i32]=-0.061257592528929185;
p.buf[1616 as i32]=-0.031980776238728276;
p.buf[1617 as i32]=0.00372638806930411;
p.buf[1618 as i32]=0.017261713171644297;
p.buf[1619 as i32]=0.08995990691420719;
p.buf[1620 as i32]=0.09597879721115758;
p.buf[1621 as i32]=-0.03806267753916054;
p.buf[1622 as i32]=0.06049489422905331;
p.buf[1623 as i32]=-0.05743099313637896;
p.buf[1624 as i32]=-0.08452430985788073;
p.buf[1625 as i32]=0.08139841979094482;
p.buf[1626 as i32]=0.06638060979628181;
p.buf[1627 as i32]=-0.08890005632990848;
p.buf[1628 as i32]=-0.0012615456069267864;
p.buf[1629 as i32]=-0.07307668685961612;
p.buf[1630 as i32]=-0.06999918465991979;
p.buf[1631 as i32]=0.05537665750076132;
p.buf[1632 as i32]=-0.048868046840254;
p.buf[1633 as i32]=-0.012696266501289681;
p.buf[1634 as i32]=-0.09347878301477137;
p.buf[1635 as i32]=-0.018633314698677725;
p.buf[1636 as i32]=0.046018207451694125;
p.buf[1637 as i32]=0.06578180743552316;
p.buf[1638 as i32]=0.030396017094888254;
p.buf[1639 as i32]=-0.07948055097468035;
p.buf[1640 as i32]=-0.09457678940466005;
p.buf[1641 as i32]=0.08929441875599015;
p.buf[1642 as i32]=-0.007376520878064363;
p.buf[1643 as i32]=-0.007073704005249478;
p.buf[1644 as i32]=0.04039826182731609;
p.buf[1645 as i32]=0.007239283558520378;
p.buf[1646 as i32]=0.027496827727842812;
p.buf[1647 as i32]=-0.06870302942575442;
p.buf[1648 as i32]=0.0058024062970882554;
p.buf[1649 as i32]=0.0013003288723394877;
p.buf[1650 as i32]=-0.0011123804442852853;
p.buf[1651 as i32]=-0.0025604624802876624;
p.buf[1652 as i32]=0.0004859041828575244;
p.buf[1653 as i32]=-0.0014144943414421453;
p.buf[1654 as i32]=0.005963676128224154;
p.buf[1655 as i32]=-0.0033260447635405197;
p.buf[1656 as i32]=-0.0015620079169802238;
p.buf[1657 as i32]=-0.0007762692946402307;
p.buf[1658 as i32]=-0.0008962629401929996;
p.buf[1659 as i32]=0.0024833761883450867;
p.buf[1660 as i32]=-0.0010120595916963762;
p.buf[1661 as i32]=0.005850220236917811;
p.buf[1662 as i32]=-0.00531807656781439;
p.buf[1663 as i32]=-0.006034931415003924;
p.buf[1664 as i32]=0.02680724984869656;
p.buf[1665 as i32]=0.005783527329142605;
p.buf[1666 as i32]=-6.690173994233024e-05;
p.buf[1667 as i32]=-0.06708362375346441;
p.buf[1668 as i32]=0.05759511430012365;
p.buf[1669 as i32]=0.03947048303430316;
p.buf[1670 as i32]=-0.05263311330109865;
p.buf[1671 as i32]=-0.0319485447540824;
p.buf[1672 as i32]=-0.07957104318543926;
p.buf[1673 as i32]=-0.05886540636248907;
p.buf[1674 as i32]=-0.10485943478814756;
p.buf[1675 as i32]=0.05136900659656769;
p.buf[1676 as i32]=0.10165946945309648;
p.buf[1677 as i32]=0.015334421763327544;
p.buf[1678 as i32]=-0.040656926222904316;
p.buf[1679 as i32]=-0.077559357003186;
p.buf[1680 as i32]=0.05084290972468515;
p.buf[1681 as i32]=0.03970341469438045;
p.buf[1682 as i32]=-0.018157308384474786;
p.buf[1683 as i32]=0.02009180015171214;
p.buf[1684 as i32]=0.04326061329251626;
p.buf[1685 as i32]=0.05312743579172399;
p.buf[1686 as i32]=-0.08305232333520376;
p.buf[1687 as i32]=-0.052756533032349825;
p.buf[1688 as i32]=0.07534437021502942;
p.buf[1689 as i32]=-0.02148562836488784;
p.buf[1690 as i32]=0.07338019354041085;
p.buf[1691 as i32]=0.012475012479923489;
p.buf[1692 as i32]=0.028895408088962383;
p.buf[1693 as i32]=-0.025239204426546206;
p.buf[1694 as i32]=-0.07136910030230383;
p.buf[1695 as i32]=0.05857590994317174;
p.buf[1696 as i32]=-0.09467087053504361;
p.buf[1697 as i32]=-0.07127496719109218;
p.buf[1698 as i32]=0.06293796826666245;
p.buf[1699 as i32]=0.0490323828961524;
p.buf[1700 as i32]=0.04643134346992712;
p.buf[1701 as i32]=-0.009879789623735351;
p.buf[1702 as i32]=0.098537903670156;
p.buf[1703 as i32]=0.10340839021105462;
p.buf[1704 as i32]=0.07299935613369825;
p.buf[1705 as i32]=0.018134771217276812;
p.buf[1706 as i32]=-0.04040496502653573;
p.buf[1707 as i32]=-0.046148863899301625;
p.buf[1708 as i32]=-0.05868078586346816;
p.buf[1709 as i32]=-0.028668909939394638;
p.buf[1710 as i32]=-0.042158651233341615;
p.buf[1711 as i32]=-0.004358758236008694;
p.buf[1712 as i32]=-0.06661289242208109;
p.buf[1713 as i32]=-0.031076418917632957;
p.buf[1714 as i32]=-0.035192351240922924;
p.buf[1715 as i32]=-0.01929080910361609;
p.buf[1716 as i32]=-0.05386703004143521;
p.buf[1717 as i32]=0.1045692119067206;
p.buf[1718 as i32]=-0.007233771364933775;
p.buf[1719 as i32]=-0.04764556504849165;
p.buf[1720 as i32]=-0.09029949911814929;
p.buf[1721 as i32]=0.06127813281922996;
p.buf[1722 as i32]=-0.09490760494759538;
p.buf[1723 as i32]=0.09122929414861866;
p.buf[1724 as i32]=-0.05929751356814206;
p.buf[1725 as i32]=0.06434123419401279;
p.buf[1726 as i32]=-0.008846491773612845;
p.buf[1727 as i32]=0.01657629509754199;
p.buf[1728 as i32]=0.054016047239605035;
p.buf[1729 as i32]=0.06956889505821298;
p.buf[1730 as i32]=0.06761620630932445;
p.buf[1731 as i32]=0.08386534381395869;
p.buf[1732 as i32]=-0.013083611694985422;
p.buf[1733 as i32]=-0.03870581763879618;
p.buf[1734 as i32]=-0.05080410703373448;
p.buf[1735 as i32]=0.03380218422867311;
p.buf[1736 as i32]=0.09253397895768635;
p.buf[1737 as i32]=-0.09578292053593017;
p.buf[1738 as i32]=-0.03370293058920238;
p.buf[1739 as i32]=0.0679011564663124;
p.buf[1740 as i32]=0.02037591489057997;
p.buf[1741 as i32]=-0.0701851316215231;
p.buf[1742 as i32]=-0.04723533128487097;
p.buf[1743 as i32]=-0.04615170379399943;
p.buf[1744 as i32]=0.07035309876557971;
p.buf[1745 as i32]=0.01992873679844161;
p.buf[1746 as i32]=-0.02788332503173109;
p.buf[1747 as i32]=-0.0741409219198104;
p.buf[1748 as i32]=-0.008303032599899169;
p.buf[1749 as i32]=0.018319449097332442;
p.buf[1750 as i32]=-0.002418545959243913;
p.buf[1751 as i32]=-0.09762689128699197;
p.buf[1752 as i32]=0.020983522530752696;
p.buf[1753 as i32]=-0.07319176462023415;
p.buf[1754 as i32]=-0.019247550531444578;
p.buf[1755 as i32]=-0.050682446991838055;
p.buf[1756 as i32]=-0.019127671214633234;
p.buf[1757 as i32]=0.0681991053254926;
p.buf[1758 as i32]=0.05626251896400063;
p.buf[1759 as i32]=-0.028412746109523167;
p.buf[1760 as i32]=0.08397178010046423;
p.buf[1761 as i32]=-0.07512155817762776;
p.buf[1762 as i32]=-0.06267318478397732;
p.buf[1763 as i32]=0.06832309410275987;
p.buf[1764 as i32]=0.08921428714706767;
p.buf[1765 as i32]=0.03982234559490443;
p.buf[1766 as i32]=-0.08508313800986374;
p.buf[1767 as i32]=0.08082398076010885;
p.buf[1768 as i32]=-0.036462193996374105;
p.buf[1769 as i32]=0.04203239995605008;
p.buf[1770 as i32]=0.025520474899923398;
p.buf[1771 as i32]=-0.03497017504909775;
p.buf[1772 as i32]=0.09013982948403688;
p.buf[1773 as i32]=0.037726915762734715;
p.buf[1774 as i32]=0.056228500977536254;
p.buf[1775 as i32]=-0.05166684266680048;
p.buf[1776 as i32]=0.02919224671582027;
p.buf[1777 as i32]=-0.0527753214605725;
p.buf[1778 as i32]=0.004044465680292184;
p.buf[1779 as i32]=-0.07080326361047831;
p.buf[1780 as i32]=-0.08276065467826359;
p.buf[1781 as i32]=0.026783456358200047;
p.buf[1782 as i32]=-0.09347124962241199;
p.buf[1783 as i32]=0.012284086627091186;
p.buf[1784 as i32]=0.05399900610696821;
p.buf[1785 as i32]=0.07551181126247844;
p.buf[1786 as i32]=-0.07774335497470453;
p.buf[1787 as i32]=-0.062480644273386815;
p.buf[1788 as i32]=-0.036135748803805254;
p.buf[1789 as i32]=-0.022614165148837566;
p.buf[1790 as i32]=-0.059675960570447564;
p.buf[1791 as i32]=0.04422762603426104;
p.buf[1792 as i32]=-0.09492248289759773;
p.buf[1793 as i32]=0.0016366654970124397;
p.buf[1794 as i32]=-0.04519703183212534;
p.buf[1795 as i32]=-0.04083010870311862;
p.buf[1796 as i32]=-0.016869634792182116;
p.buf[1797 as i32]=-0.03581956304793744;
p.buf[1798 as i32]=-0.047544744394657355;
p.buf[1799 as i32]=0.041390920695512694;
p.buf[1800 as i32]=0.043005497626082814;
p.buf[1801 as i32]=-0.04908350164737421;
p.buf[1802 as i32]=-0.062310197626772826;
p.buf[1803 as i32]=0.018557063771260478;
p.buf[1804 as i32]=-8.429769317127695e-05;
p.buf[1805 as i32]=-0.08851087877028878;
p.buf[1806 as i32]=-0.0322464918150147;
p.buf[1807 as i32]=0.05146975726921894;
p.buf[1808 as i32]=-0.09025605410819068;
p.buf[1809 as i32]=0.054347376991019186;
p.buf[1810 as i32]=-0.049752704955857666;
p.buf[1811 as i32]=-0.07588680461899872;
p.buf[1812 as i32]=0.07743040003397932;
p.buf[1813 as i32]=0.09688978978251195;
p.buf[1814 as i32]=-0.0801319304447677;
p.buf[1815 as i32]=-0.08742428441494769;
p.buf[1816 as i32]=0.041225739775979875;
p.buf[1817 as i32]=0.050089118134023745;
p.buf[1818 as i32]=-0.08745764077736494;
p.buf[1819 as i32]=0.05442403622368226;
p.buf[1820 as i32]=-0.06529066741982877;
p.buf[1821 as i32]=-0.0820148519789419;
p.buf[1822 as i32]=0.03483642969173917;
p.buf[1823 as i32]=0.053250534422862705;
p.buf[1824 as i32]=0.00860630297642872;
p.buf[1825 as i32]=0.07732143040767625;
p.buf[1826 as i32]=0.05104532301386464;
p.buf[1827 as i32]=-0.014606479223564865;
p.buf[1828 as i32]=-0.03166919351968152;
p.buf[1829 as i32]=-0.001355934165899269;
p.buf[1830 as i32]=0.03928529062322924;
p.buf[1831 as i32]=0.0837867353620286;
p.buf[1832 as i32]=-0.0023517184013465992;
p.buf[1833 as i32]=0.01741843817161457;
p.buf[1834 as i32]=-0.02070461700845538;
p.buf[1835 as i32]=0.013656681746757136;
p.buf[1836 as i32]=0.019760638312353907;
p.buf[1837 as i32]=0.07574639299334567;
p.buf[1838 as i32]=0.003955583481191377;
p.buf[1839 as i32]=0.06514083437245566;
p.buf[1840 as i32]=-0.05273371102393517;
p.buf[1841 as i32]=0.05991367753008888;
p.buf[1842 as i32]=0.009660038367414532;
p.buf[1843 as i32]=0.01744674411577823;
p.buf[1844 as i32]=0.08183001757694652;
p.buf[1845 as i32]=0.00014427935281150392;
p.buf[1846 as i32]=0.00444641191749684;
p.buf[1847 as i32]=-0.004404590581278937;
p.buf[1848 as i32]=-0.05420977681574937;
p.buf[1849 as i32]=0.08085309733742502;
p.buf[1850 as i32]=-0.013177603124994455;
p.buf[1851 as i32]=0.10628209260554965;
p.buf[1852 as i32]=-0.011554633759172527;
p.buf[1853 as i32]=0.030494707580740653;
p.buf[1854 as i32]=-0.0683510017753983;
p.buf[1855 as i32]=-0.04727852921529601;
p.buf[1856 as i32]=-0.005086451292960252;
p.buf[1857 as i32]=0.045857327375154744;
p.buf[1858 as i32]=0.061940568188609886;
p.buf[1859 as i32]=-0.01890973285218475;
p.buf[1860 as i32]=-0.02307832151676421;
p.buf[1861 as i32]=-0.01895683055972215;
p.buf[1862 as i32]=-0.038555490017188984;
p.buf[1863 as i32]=0.03116136430259927;
p.buf[1864 as i32]=0.06922523650392896;
p.buf[1865 as i32]=-0.10183255949367925;
p.buf[1866 as i32]=-0.03507039129366372;
p.buf[1867 as i32]=-0.030060239866119783;
p.buf[1868 as i32]=0.07763927703871999;
p.buf[1869 as i32]=0.032636089875893885;
p.buf[1870 as i32]=0.03496997324138482;
p.buf[1871 as i32]=0.08013681565891459;
p.buf[1872 as i32]=-0.0463895415656794;
p.buf[1873 as i32]=-0.07429755421658524;
p.buf[1874 as i32]=0.06550062316664437;
p.buf[1875 as i32]=-0.055853160305174884;
p.buf[1876 as i32]=-0.0015894924442722174;
p.buf[1877 as i32]=0.07390192661674658;
p.buf[1878 as i32]=-0.08485337477479123;
p.buf[1879 as i32]=0.027852211643467913;
p.buf[1880 as i32]=0.036689207638667905;
p.buf[1881 as i32]=0.05691839290388337;
p.buf[1882 as i32]=0.04750343303477239;
p.buf[1883 as i32]=0.09315094959477445;
p.buf[1884 as i32]=0.0881611790152058;
p.buf[1885 as i32]=0.010157559118037337;
p.buf[1886 as i32]=0.03389179724131611;
p.buf[1887 as i32]=0.01848577164370984;
p.buf[1888 as i32]=0.047420715969682725;
p.buf[1889 as i32]=0.02546394265970028;
p.buf[1890 as i32]=-0.08219284446566455;
p.buf[1891 as i32]=0.006068123741372584;
p.buf[1892 as i32]=-0.02049201786164531;
p.buf[1893 as i32]=-0.08320760719026228;
p.buf[1894 as i32]=0.0784479549369242;
p.buf[1895 as i32]=0.07221789879469959;
p.buf[1896 as i32]=0.028326071656472655;
p.buf[1897 as i32]=-0.0831875127896041;
p.buf[1898 as i32]=-0.045896010108489683;
p.buf[1899 as i32]=-0.07276372340580627;
p.buf[1900 as i32]=-0.08704861859988718;
p.buf[1901 as i32]=0.054961674182171946;
p.buf[1902 as i32]=-0.046831796739277204;
p.buf[1903 as i32]=-0.0520544924158723;
p.buf[1904 as i32]=0.04164367990381499;
p.buf[1905 as i32]=-0.040943535580136727;
p.buf[1906 as i32]=-0.10157672310046102;
p.buf[1907 as i32]=0.08057552350975555;
p.buf[1908 as i32]=0.10495578987270437;
p.buf[1909 as i32]=-0.007541877077151502;
p.buf[1910 as i32]=0.023256621124623636;
p.buf[1911 as i32]=-0.01114785730427729;
p.buf[1912 as i32]=-0.0059893337528095746;
p.buf[1913 as i32]=-0.06650350753768808;
p.buf[1914 as i32]=-0.04156481591773155;
p.buf[1915 as i32]=0.08429230132745127;
p.buf[1916 as i32]=-0.009392513732568294;
p.buf[1917 as i32]=-0.08468402138973996;
p.buf[1918 as i32]=-0.08844374046867882;
p.buf[1919 as i32]=0.03356459168695102;
p.buf[1920 as i32]=7.553219413011616e-19;
p.buf[1921 as i32]=-2.578663834788989e-19;
p.buf[1922 as i32]=5.235147422452944e-20;
p.buf[1923 as i32]=5.8173855798806e-20;
p.buf[1924 as i32]=5.546088514030023e-19;
p.buf[1925 as i32]=2.2824181528044267e-20;
p.buf[1926 as i32]=-1.7484191488095167e-21;
p.buf[1927 as i32]=1.981254113854397e-19;
p.buf[1928 as i32]=1.9469112554483055e-19;
p.buf[1929 as i32]=-1.0743917501330652e-19;
p.buf[1930 as i32]=-2.2020599030751113e-19;
p.buf[1931 as i32]=3.0982441617676694e-19;
p.buf[1932 as i32]=1.7447524527850093e-19;
p.buf[1933 as i32]=-4.170805196787352e-19;
p.buf[1934 as i32]=3.462992582185041e-19;
p.buf[1935 as i32]=6.266655913052081e-19;
p.buf[1936 as i32]=-0.06820972684967745;
p.buf[1937 as i32]=-0.037839969887831885;
p.buf[1938 as i32]=0.009790944748812556;
p.buf[1939 as i32]=-0.07762302681499332;
p.buf[1940 as i32]=0.03341900227248785;
p.buf[1941 as i32]=-0.08008118201118482;
p.buf[1942 as i32]=-0.0012729895933814817;
p.buf[1943 as i32]=0.09090666162852973;
p.buf[1944 as i32]=-0.057723712146434;
p.buf[1945 as i32]=-0.11354477080172366;
p.buf[1946 as i32]=0.03371843640868141;
p.buf[1947 as i32]=-0.008923521823121415;
p.buf[1948 as i32]=-0.10420655554931654;
p.buf[1949 as i32]=0.03337873431982586;
p.buf[1950 as i32]=0.027561543284283656;
p.buf[1951 as i32]=0.0558926924377718;
p.buf[1952 as i32]=0.003934671047448072;
p.buf[1953 as i32]=0.01876043385222788;
p.buf[1954 as i32]=0.040443574618028354;
p.buf[1955 as i32]=0.06330714757907518;
p.buf[1956 as i32]=0.0965572755191932;
p.buf[1957 as i32]=0.010769738627120298;
p.buf[1958 as i32]=-0.057176902059846574;
p.buf[1959 as i32]=0.06698609360254626;
p.buf[1960 as i32]=-0.058321816243198155;
p.buf[1961 as i32]=0.07353605458277446;
p.buf[1962 as i32]=0.05491563292920621;
p.buf[1963 as i32]=-0.031182218935185704;
p.buf[1964 as i32]=-0.009549731550143195;
p.buf[1965 as i32]=0.1213145710294828;
p.buf[1966 as i32]=-0.09408419762489899;
p.buf[1967 as i32]=0.08099982754432972;
p.buf[1968 as i32]=0.060955515470482474;
p.buf[1969 as i32]=-0.034650871445914846;
p.buf[1970 as i32]=-0.021056237543985022;
p.buf[1971 as i32]=0.05719125399799978;
p.buf[1972 as i32]=-0.015384497200232602;
p.buf[1973 as i32]=-0.004364123791840216;
p.buf[1974 as i32]=-0.1450613324718473;
p.buf[1975 as i32]=0.005675860338440923;
p.buf[1976 as i32]=-0.014104099534873267;
p.buf[1977 as i32]=0.05518650229933449;
p.buf[1978 as i32]=-0.05489483601977326;
p.buf[1979 as i32]=0.009891934018080997;
p.buf[1980 as i32]=-0.12365639093453747;
p.buf[1981 as i32]=0.031470919776949186;
p.buf[1982 as i32]=0.1059443378216237;
p.buf[1983 as i32]=-0.03157787979173309;
p.buf[1984 as i32]=-0.04978220673036506;
p.buf[1985 as i32]=-0.03910002613846407;
p.buf[1986 as i32]=-0.03071332930251962;
p.buf[1987 as i32]=-0.1129567874489403;
p.buf[1988 as i32]=0.033282059462261857;
p.buf[1989 as i32]=-0.030284320607817515;
p.buf[1990 as i32]=0.04506250983681556;
p.buf[1991 as i32]=0.026283501075115748;
p.buf[1992 as i32]=-0.08978948442044153;
p.buf[1993 as i32]=-0.029395560223705822;
p.buf[1994 as i32]=0.061871349745643546;
p.buf[1995 as i32]=0.043972727182613094;
p.buf[1996 as i32]=0.07988577608478194;
p.buf[1997 as i32]=0.037559471153510895;
p.buf[1998 as i32]=0.07027215981317855;
p.buf[1999 as i32]=0.03138109499471663;
p.buf[2000 as i32]=-0.020992713249608205;
p.buf[2001 as i32]=0.05288657679805692;
p.buf[2002 as i32]=0.06601238773990482;
p.buf[2003 as i32]=0.0727674693782974;
p.buf[2004 as i32]=0.04243028455054844;
p.buf[2005 as i32]=-0.05936735556867643;
p.buf[2006 as i32]=0.05464874528730011;
p.buf[2007 as i32]=-0.008429070419147084;
p.buf[2008 as i32]=-0.02615345339789603;
p.buf[2009 as i32]=0.002094479307671947;
p.buf[2010 as i32]=0.06433986561548302;
p.buf[2011 as i32]=0.050731528426841234;
p.buf[2012 as i32]=0.017897309637876415;
p.buf[2013 as i32]=0.016793878361679445;
p.buf[2014 as i32]=-0.040170108576362176;
p.buf[2015 as i32]=-0.022818182447696858;
p.buf[2016 as i32]=-0.0153851899741909;
p.buf[2017 as i32]=-0.040597226538299086;
p.buf[2018 as i32]=0.05307015482136432;
p.buf[2019 as i32]=0.026446222614905063;
p.buf[2020 as i32]=0.020282117870059475;
p.buf[2021 as i32]=-0.06603921597590058;
p.buf[2022 as i32]=-0.0054573817977086846;
p.buf[2023 as i32]=-0.11769475746970554;
p.buf[2024 as i32]=-0.06009234570256288;
p.buf[2025 as i32]=-0.007686313785085276;
p.buf[2026 as i32]=-0.02512517894253143;
p.buf[2027 as i32]=-0.04939098989003341;
p.buf[2028 as i32]=-0.0008228629015898855;
p.buf[2029 as i32]=-0.006359138911616039;
p.buf[2030 as i32]=-0.13751217172280594;
p.buf[2031 as i32]=-0.10551253302164723;
p.buf[2032 as i32]=0.05094729793988147;
p.buf[2033 as i32]=-0.016721335055717663;
p.buf[2034 as i32]=-0.11567938086240345;
p.buf[2035 as i32]=-0.04992305059289566;
p.buf[2036 as i32]=0.14133596467980475;
p.buf[2037 as i32]=-0.060434188297021005;
p.buf[2038 as i32]=-0.005844161211629191;
p.buf[2039 as i32]=0.05123128715847464;
p.buf[2040 as i32]=0.026735948750088747;
p.buf[2041 as i32]=0.006928170210589499;
p.buf[2042 as i32]=0.038696942068705574;
p.buf[2043 as i32]=-0.10382656153277695;
p.buf[2044 as i32]=0.05384302292419717;
p.buf[2045 as i32]=-0.0820016513683312;
p.buf[2046 as i32]=-0.012075321590287943;
p.buf[2047 as i32]=0.003930940106478303;
p.buf[2048 as i32]=0.01802434034656541;
p.buf[2049 as i32]=0.08242551474065486;
p.buf[2050 as i32]=-0.07768228021406394;
p.buf[2051 as i32]=0.05270165623362718;
p.buf[2052 as i32]=0.048857813422795375;
p.buf[2053 as i32]=-0.0375987564023695;
p.buf[2054 as i32]=-0.026459899581628518;
p.buf[2055 as i32]=0.014122228412065119;
p.buf[2056 as i32]=0.02394603219119586;
p.buf[2057 as i32]=0.05335102908536723;
p.buf[2058 as i32]=-0.041814781028277855;
p.buf[2059 as i32]=-0.029863747406870495;
p.buf[2060 as i32]=0.07395506689408327;
p.buf[2061 as i32]=-0.07174706115381244;
p.buf[2062 as i32]=-0.0009078296700978753;
p.buf[2063 as i32]=0.029317313554145085;
p.buf[2064 as i32]=0.09374934370863722;
p.buf[2065 as i32]=-0.07437648833175928;
p.buf[2066 as i32]=-0.06854479568742518;
p.buf[2067 as i32]=0.03774953574366967;
p.buf[2068 as i32]=0.031039100295925753;
p.buf[2069 as i32]=0.05258150096139904;
p.buf[2070 as i32]=0.10154044288290927;
p.buf[2071 as i32]=0.09074216911935953;
p.buf[2072 as i32]=-0.03215445460951296;
p.buf[2073 as i32]=0.038944842559053144;
p.buf[2074 as i32]=-0.054880118916233366;
p.buf[2075 as i32]=-0.04453691191877675;
p.buf[2076 as i32]=0.09037373464434444;
p.buf[2077 as i32]=-0.06807915733087;
p.buf[2078 as i32]=0.0025635745001312145;
p.buf[2079 as i32]=0.01321333891158253;
p.buf[2080 as i32]=-0.05292150210192356;
p.buf[2081 as i32]=0.008592317104600986;
p.buf[2082 as i32]=0.028219465187446127;
p.buf[2083 as i32]=-0.035330846724707134;
p.buf[2084 as i32]=0.02627741192335146;
p.buf[2085 as i32]=-0.07936749617133462;
p.buf[2086 as i32]=-0.09216914443825626;
p.buf[2087 as i32]=-0.024053687169489007;
p.buf[2088 as i32]=0.04886555353921268;
p.buf[2089 as i32]=0.05726644151812076;
p.buf[2090 as i32]=-0.02611489646216537;
p.buf[2091 as i32]=-0.05340833438387798;
p.buf[2092 as i32]=-0.08944569580741739;
p.buf[2093 as i32]=-0.09882048779251568;
p.buf[2094 as i32]=-0.024006599809740774;
p.buf[2095 as i32]=-0.00727161033164927;
p.buf[2096 as i32]=-0.08694056871669456;
p.buf[2097 as i32]=0.005914828143528177;
p.buf[2098 as i32]=-0.000709833766900987;
p.buf[2099 as i32]=0.021471399474576002;
p.buf[2100 as i32]=0.10572113922035137;
p.buf[2101 as i32]=0.10959234078380538;
p.buf[2102 as i32]=-0.02605037982481217;
p.buf[2103 as i32]=-0.03351418097457777;
p.buf[2104 as i32]=-0.026631844673668272;
p.buf[2105 as i32]=-0.05416404722862945;
p.buf[2106 as i32]=0.10867119132260171;
p.buf[2107 as i32]=-0.10468512315280468;
p.buf[2108 as i32]=0.02044505912439113;
p.buf[2109 as i32]=-0.05224542917963543;
p.buf[2110 as i32]=-0.07757652593628468;
p.buf[2111 as i32]=0.04075739632603478;
p.buf[2112 as i32]=-0.0050326803672839;
p.buf[2113 as i32]=0.013200177629869782;
p.buf[2114 as i32]=-0.060627270877362284;
p.buf[2115 as i32]=0.01758559311855243;
p.buf[2116 as i32]=0.05252895697937203;
p.buf[2117 as i32]=-0.025835231228386435;
p.buf[2118 as i32]=-0.0599029362619455;
p.buf[2119 as i32]=0.0493898930712774;
p.buf[2120 as i32]=-0.10021435061230086;
p.buf[2121 as i32]=0.01743615066374731;
p.buf[2122 as i32]=0.0326188668103841;
p.buf[2123 as i32]=-0.051419253071701074;
p.buf[2124 as i32]=0.07789303702046808;
p.buf[2125 as i32]=-0.10739805238199206;
p.buf[2126 as i32]=0.06160560712184974;
p.buf[2127 as i32]=0.06289740745731441;
p.buf[2128 as i32]=-0.024660292711560235;
p.buf[2129 as i32]=-0.041585021527233666;
p.buf[2130 as i32]=0.0230788439853827;
p.buf[2131 as i32]=-0.1009508241993097;
p.buf[2132 as i32]=0.03765098985720775;
p.buf[2133 as i32]=-0.0034825028442362457;
p.buf[2134 as i32]=-0.06588935581052265;
p.buf[2135 as i32]=0.1268588436610116;
p.buf[2136 as i32]=0.04948560543366338;
p.buf[2137 as i32]=0.052659494664546475;
p.buf[2138 as i32]=0.05653001170662929;
p.buf[2139 as i32]=-0.04398937369453704;
p.buf[2140 as i32]=0.047382532872548275;
p.buf[2141 as i32]=-0.013033329172636682;
p.buf[2142 as i32]=0.03846807612243853;
p.buf[2143 as i32]=-0.05356114160127246;
p.buf[2144 as i32]=0.06410883048039939;
p.buf[2145 as i32]=0.07805793283847907;
p.buf[2146 as i32]=-0.08265791273095079;
p.buf[2147 as i32]=0.027599018832753584;
p.buf[2148 as i32]=-0.07200951976078268;
p.buf[2149 as i32]=0.029394827186273467;
p.buf[2150 as i32]=0.03568471788515096;
p.buf[2151 as i32]=0.058418189525072;
p.buf[2152 as i32]=-0.02072188685648169;
p.buf[2153 as i32]=-0.05020712805488879;
p.buf[2154 as i32]=-0.06928411122836589;
p.buf[2155 as i32]=0.05843601652280296;
p.buf[2156 as i32]=-0.043255989007929076;
p.buf[2157 as i32]=-0.035033139579102215;
p.buf[2158 as i32]=-0.008264726161622778;
p.buf[2159 as i32]=0.0935700206943062;
p.buf[2160 as i32]=-0.027985652058332654;
p.buf[2161 as i32]=0.069355146264401;
p.buf[2162 as i32]=-0.0017117376686146821;
p.buf[2163 as i32]=-0.04013492664688386;
p.buf[2164 as i32]=0.05674235542343269;
p.buf[2165 as i32]=0.024610935378172268;
p.buf[2166 as i32]=0.11145605651005179;
p.buf[2167 as i32]=0.001134764683555885;
p.buf[2168 as i32]=-0.06550229856366734;
p.buf[2169 as i32]=-0.07595995129361524;
p.buf[2170 as i32]=0.05012400052479159;
p.buf[2171 as i32]=-0.01929917397175711;
p.buf[2172 as i32]=0.010095891296498303;
p.buf[2173 as i32]=-0.02242013225395773;
p.buf[2174 as i32]=-0.02833656275385645;
p.buf[2175 as i32]=0.009924440878902962;
p.buf[2176 as i32]=-0.05063819979242349;
p.buf[2177 as i32]=-0.04995959961777035;
p.buf[2178 as i32]=0.08544070640208812;
p.buf[2179 as i32]=0.047828545492591225;
p.buf[2180 as i32]=-0.10420047882173518;
p.buf[2181 as i32]=-0.1084833938342558;
p.buf[2182 as i32]=0.010893533403899543;
p.buf[2183 as i32]=0.046198057167836586;
p.buf[2184 as i32]=-0.09468164547967885;
p.buf[2185 as i32]=-0.06728126740073921;
p.buf[2186 as i32]=-0.04108740476355581;
p.buf[2187 as i32]=0.019146305877705373;
p.buf[2188 as i32]=-0.1333838275243969;
p.buf[2189 as i32]=0.02165201193457282;
p.buf[2190 as i32]=-0.013071500042682654;
p.buf[2191 as i32]=-0.022768755023640296;
p.buf[2192 as i32]=0.029114929365012157;
p.buf[2193 as i32]=0.018947279937416746;
p.buf[2194 as i32]=0.029228069215999016;
p.buf[2195 as i32]=-0.019535605906889453;
p.buf[2196 as i32]=0.005838975067036489;
p.buf[2197 as i32]=-0.02235882897554152;
p.buf[2198 as i32]=0.019846508489713182;
p.buf[2199 as i32]=0.006536298163460477;
p.buf[2200 as i32]=-0.014815069440903344;
p.buf[2201 as i32]=0.001418649796450624;
p.buf[2202 as i32]=0.013262018638766743;
p.buf[2203 as i32]=8.71393646760261e-06;
p.buf[2204 as i32]=0.02072672578748439;
p.buf[2205 as i32]=-0.004195421562217175;
p.buf[2206 as i32]=-0.03675019624397453;
p.buf[2207 as i32]=0.013676688436610438;
p.buf[2208 as i32]=-0.027979713502490046;
p.buf[2209 as i32]=0.014862957414954013;
p.buf[2210 as i32]=-0.08381573124858115;
p.buf[2211 as i32]=0.0706637107618876;
p.buf[2212 as i32]=0.017873329679699845;
p.buf[2213 as i32]=0.05692318750323894;
p.buf[2214 as i32]=0.07400132457211248;
p.buf[2215 as i32]=0.049641777139209295;
p.buf[2216 as i32]=0.05471851976669746;
p.buf[2217 as i32]=0.06463011071938571;
p.buf[2218 as i32]=0.005928623096871234;
p.buf[2219 as i32]=0.07858246519651237;
p.buf[2220 as i32]=-0.0413807163457396;
p.buf[2221 as i32]=0.07192119106788562;
p.buf[2222 as i32]=0.12179799193779091;
p.buf[2223 as i32]=-0.03937548871540147;
p.buf[2224 as i32]=-0.040196995981555864;
p.buf[2225 as i32]=-0.06375173827769046;
p.buf[2226 as i32]=-0.049993535556094794;
p.buf[2227 as i32]=-0.06665075129781156;
p.buf[2228 as i32]=-0.05111239245179456;
p.buf[2229 as i32]=0.027499833785692825;
p.buf[2230 as i32]=0.06555925962070693;
p.buf[2231 as i32]=0.021402365051754243;
p.buf[2232 as i32]=0.013963239582728122;
p.buf[2233 as i32]=0.007509513782713336;
p.buf[2234 as i32]=-0.1017595662386418;
p.buf[2235 as i32]=0.06141731665411443;
p.buf[2236 as i32]=-0.07363054607381604;
p.buf[2237 as i32]=0.014874859292844654;
p.buf[2238 as i32]=0.06690425128836734;
p.buf[2239 as i32]=0.09422813724046293;
p.buf[2240 as i32]=0.028669584390088577;
p.buf[2241 as i32]=-0.026941418878719953;
p.buf[2242 as i32]=0.04044423590677579;
p.buf[2243 as i32]=0.00984158333081165;
p.buf[2244 as i32]=0.016902917906573205;
p.buf[2245 as i32]=-0.043964527269129874;
p.buf[2246 as i32]=-0.06747211572601616;
p.buf[2247 as i32]=0.008356982887591489;
p.buf[2248 as i32]=-0.015126927884820559;
p.buf[2249 as i32]=0.07040201237520982;
p.buf[2250 as i32]=-0.05213607466679671;
p.buf[2251 as i32]=0.06926891236097481;
p.buf[2252 as i32]=0.026341805824130832;
p.buf[2253 as i32]=0.12096250444221684;
p.buf[2254 as i32]=0.031402588455582914;
p.buf[2255 as i32]=-0.04662901620338018;
p.buf[2256 as i32]=0.014840063671391047;
p.buf[2257 as i32]=-0.03749325956220696;
p.buf[2258 as i32]=-0.050355219290118075;
p.buf[2259 as i32]=0.07206312352485894;
p.buf[2260 as i32]=-0.030582875177595444;
p.buf[2261 as i32]=-0.03122025132414385;
p.buf[2262 as i32]=0.10979394389050488;
p.buf[2263 as i32]=0.051509479363601944;
p.buf[2264 as i32]=0.07386106346067481;
p.buf[2265 as i32]=0.022340864060641227;
p.buf[2266 as i32]=0.14302123469109335;
p.buf[2267 as i32]=0.07015555283251478;
p.buf[2268 as i32]=0.016316934425952133;
p.buf[2269 as i32]=-0.050454790430592804;
p.buf[2270 as i32]=0.013989364857117196;
p.buf[2271 as i32]=-0.06887815050272926;
p.buf[2272 as i32]=-0.04895376568621686;
p.buf[2273 as i32]=-0.007906822768836185;
p.buf[2274 as i32]=0.04576785914979608;
p.buf[2275 as i32]=0.03778098482927128;
p.buf[2276 as i32]=-0.08536509709332286;
p.buf[2277 as i32]=-0.07995378708076836;
p.buf[2278 as i32]=-0.04890340779383266;
p.buf[2279 as i32]=0.0034640700341391625;
p.buf[2280 as i32]=-0.019464315190359717;
p.buf[2281 as i32]=0.06714994913535445;
p.buf[2282 as i32]=0.07041462550971063;
p.buf[2283 as i32]=-0.0307928180428855;
p.buf[2284 as i32]=-0.00679431975678861;
p.buf[2285 as i32]=0.003167993567359619;
p.buf[2286 as i32]=0.0039042216128229393;
p.buf[2287 as i32]=0.04937399146574187;
p.buf[2288 as i32]=0.06869388205568283;
p.buf[2289 as i32]=0.008901495252169033;
p.buf[2290 as i32]=0.05261854451598376;
p.buf[2291 as i32]=0.09232594701822885;
p.buf[2292 as i32]=0.02013480979981693;
p.buf[2293 as i32]=0.05619824755639643;
p.buf[2294 as i32]=-0.07902139690050344;
p.buf[2295 as i32]=-0.07383808416084803;
p.buf[2296 as i32]=0.02138189279679918;
p.buf[2297 as i32]=0.03892048658682142;
p.buf[2298 as i32]=0.001605321025835944;
p.buf[2299 as i32]=-0.03857238126484898;
p.buf[2300 as i32]=-0.03599473597218572;
p.buf[2301 as i32]=0.03764329096045434;
p.buf[2302 as i32]=-0.07812736327318912;
p.buf[2303 as i32]=-0.07351032352657276;
p.buf[2304 as i32]=-0.025250777928920793;
p.buf[2305 as i32]=-0.08919948736857544;
p.buf[2306 as i32]=0.05699902313286637;
p.buf[2307 as i32]=-0.02681731858093309;
p.buf[2308 as i32]=0.09136960443516698;
p.buf[2309 as i32]=0.04209211508781508;
p.buf[2310 as i32]=-0.024668581666502407;
p.buf[2311 as i32]=-0.05169677158935724;
p.buf[2312 as i32]=-0.04457671452785661;
p.buf[2313 as i32]=0.10081436786472052;
p.buf[2314 as i32]=0.02543735622785156;
p.buf[2315 as i32]=0.07180335645320116;
p.buf[2316 as i32]=-0.08744049547664615;
p.buf[2317 as i32]=0.01945759299262026;
p.buf[2318 as i32]=-0.011279785829442794;
p.buf[2319 as i32]=-0.11151945918093958;
p.buf[2320 as i32]=0.08435086044548322;
p.buf[2321 as i32]=0.0616936206529441;
p.buf[2322 as i32]=0.10347293560992209;
p.buf[2323 as i32]=-0.03966207187120636;
p.buf[2324 as i32]=-0.03961221714918574;
p.buf[2325 as i32]=-0.040054123193542665;
p.buf[2326 as i32]=0.05927811799253011;
p.buf[2327 as i32]=0.018364747367474808;
p.buf[2328 as i32]=0.0496547966020706;
p.buf[2329 as i32]=0.04393060823216973;
p.buf[2330 as i32]=-0.09592595775100747;
p.buf[2331 as i32]=0.040364958821422575;
p.buf[2332 as i32]=-0.06359371672387194;
p.buf[2333 as i32]=0.10819528306393075;
p.buf[2334 as i32]=0.05489049282734521;
p.buf[2335 as i32]=-0.004564460764228213;
p.buf[2336 as i32]=0.0619720162153471;
p.buf[2337 as i32]=0.043852306115542763;
p.buf[2338 as i32]=-0.04209555487907589;
p.buf[2339 as i32]=-0.06548465083512388;
p.buf[2340 as i32]=-0.02631975311155777;
p.buf[2341 as i32]=-0.0019421742641692696;
p.buf[2342 as i32]=-0.07286660492736807;
p.buf[2343 as i32]=-0.10828409672683344;
p.buf[2344 as i32]=-0.1821317979857591;
p.buf[2345 as i32]=0.0312568337557812;
p.buf[2346 as i32]=-0.00977681945380461;
p.buf[2347 as i32]=-0.12990058079789152;
p.buf[2348 as i32]=-0.08394333315526596;
p.buf[2349 as i32]=0.02051936985473163;
p.buf[2350 as i32]=0.06114443040343851;
p.buf[2351 as i32]=0.02832555932829358;
p.buf[2352 as i32]=-0.038487826451539114;
p.buf[2353 as i32]=-0.04190610653571675;
p.buf[2354 as i32]=-0.047282415509207976;
p.buf[2355 as i32]=0.002173963947729375;
p.buf[2356 as i32]=0.005246319508455853;
p.buf[2357 as i32]=-0.07758040984880783;
p.buf[2358 as i32]=-0.0903576127777179;
p.buf[2359 as i32]=-0.03420166455119089;
p.buf[2360 as i32]=0.09548766853731014;
p.buf[2361 as i32]=0.02159550246318932;
p.buf[2362 as i32]=-0.08745234011363535;
p.buf[2363 as i32]=0.006481913223432205;
p.buf[2364 as i32]=-0.05114904541177483;
p.buf[2365 as i32]=-0.06686386652726503;
p.buf[2366 as i32]=0.06279635122198109;
p.buf[2367 as i32]=0.07310786492276715;
p.buf[2368 as i32]=0.04349735077842846;
p.buf[2369 as i32]=0.051145832999889194;
p.buf[2370 as i32]=-0.004244741556194625;
p.buf[2371 as i32]=-0.006692936179772623;
p.buf[2372 as i32]=0.07816985573438671;
p.buf[2373 as i32]=-0.05500478351479095;
p.buf[2374 as i32]=0.0017784601466994535;
p.buf[2375 as i32]=0.07178422635962332;
p.buf[2376 as i32]=-0.07385944106784492;
p.buf[2377 as i32]=0.08515453781113372;
p.buf[2378 as i32]=-0.005175469434262097;
p.buf[2379 as i32]=0.010668759265163018;
p.buf[2380 as i32]=0.054395291488013094;
p.buf[2381 as i32]=-0.012505474121379914;
p.buf[2382 as i32]=0.04719918672105217;
p.buf[2383 as i32]=-0.08461990858409732;
p.buf[2384 as i32]=0.12156908482762258;
p.buf[2385 as i32]=0.007637123719840857;
p.buf[2386 as i32]=-0.0843876068584849;
p.buf[2387 as i32]=0.061639004549753545;
p.buf[2388 as i32]=-0.0034393315320988683;
p.buf[2389 as i32]=-0.07691531848953725;
p.buf[2390 as i32]=0.011678141510685056;
p.buf[2391 as i32]=-0.021485841392341203;
p.buf[2392 as i32]=0.0845269681126121;
p.buf[2393 as i32]=0.06680160284647695;
p.buf[2394 as i32]=0.024480175404155844;
p.buf[2395 as i32]=-0.03237626215603857;
p.buf[2396 as i32]=-0.07732526962338822;
p.buf[2397 as i32]=0.09734538927005883;
p.buf[2398 as i32]=0.04790629569496631;
p.buf[2399 as i32]=0.05706610628868288;
p.buf[2400 as i32]=0.044681704510006914;
p.buf[2401 as i32]=-0.062597021541418;
p.buf[2402 as i32]=-0.06697385089833646;
p.buf[2403 as i32]=0.04638102769917183;
p.buf[2404 as i32]=-0.09384546351721376;
p.buf[2405 as i32]=-0.0595627569360475;
p.buf[2406 as i32]=0.03332743906124771;
p.buf[2407 as i32]=-0.06301315798943094;
p.buf[2408 as i32]=0.04657815229336443;
p.buf[2409 as i32]=0.03713774288911065;
p.buf[2410 as i32]=0.011717206744833945;
p.buf[2411 as i32]=-0.0006533690030617837;
p.buf[2412 as i32]=-0.035302557829609164;
p.buf[2413 as i32]=0.003960716448281711;
p.buf[2414 as i32]=-0.002278697545805037;
p.buf[2415 as i32]=-0.08171768210773142;
p.buf[2416 as i32]=0.05367205663577059;
p.buf[2417 as i32]=-0.016049440037298683;
p.buf[2418 as i32]=-0.011876943960151841;
p.buf[2419 as i32]=0.04308429697866971;
p.buf[2420 as i32]=-0.019914682106897782;
p.buf[2421 as i32]=-0.05953241169080083;
p.buf[2422 as i32]=-0.07916333799944301;
p.buf[2423 as i32]=-0.05877796177531693;
p.buf[2424 as i32]=-0.09103122112715215;
p.buf[2425 as i32]=0.07531836418863569;
p.buf[2426 as i32]=0.0025412359834528046;
p.buf[2427 as i32]=-0.007992102929966384;
p.buf[2428 as i32]=0.034728168334282376;
p.buf[2429 as i32]=-0.058809032316865774;
p.buf[2430 as i32]=-0.04357859267146435;
p.buf[2431 as i32]=0.03716100185199796;
p.buf[2432 as i32]=0.0017583105436255746;
p.buf[2433 as i32]=0.06197239772198518;
p.buf[2434 as i32]=-0.1322478613030394;
p.buf[2435 as i32]=0.04699473204755901;
p.buf[2436 as i32]=-0.06031938289327902;
p.buf[2437 as i32]=0.009264379344687894;
p.buf[2438 as i32]=0.10353507436656491;
p.buf[2439 as i32]=-0.01379523658452521;
p.buf[2440 as i32]=0.11491337488328539;
p.buf[2441 as i32]=-0.024983384711598656;
p.buf[2442 as i32]=0.10771978420047032;
p.buf[2443 as i32]=-0.032479664165293506;
p.buf[2444 as i32]=-0.008080396083920971;
p.buf[2445 as i32]=-0.04638510773944586;
p.buf[2446 as i32]=0.05265045762522774;
p.buf[2447 as i32]=-0.11481355586085171;
p.buf[2448 as i32]=0.019206951658248886;
p.buf[2449 as i32]=-0.011222950527384111;
p.buf[2450 as i32]=0.0474540780163676;
p.buf[2451 as i32]=-0.07288266343064753;
p.buf[2452 as i32]=-0.003308995691260348;
p.buf[2453 as i32]=0.009316929356009519;
p.buf[2454 as i32]=0.024861483862826522;
p.buf[2455 as i32]=0.0476994413390939;
p.buf[2456 as i32]=-0.016225252393804786;
p.buf[2457 as i32]=0.010520330935244801;
p.buf[2458 as i32]=-0.03785200894982528;
p.buf[2459 as i32]=0.1027310508581774;
p.buf[2460 as i32]=0.03437095092434934;
p.buf[2461 as i32]=-0.05782353456997484;
p.buf[2462 as i32]=0.07077833898040285;
p.buf[2463 as i32]=0.003639203794549194;
p.buf[2464 as i32]=-0.12523555732467057;
p.buf[2465 as i32]=0.08203420896496857;
p.buf[2466 as i32]=0.04191987840298596;
p.buf[2467 as i32]=0.035488893155723115;
p.buf[2468 as i32]=-0.020896428051456497;
p.buf[2469 as i32]=0.03146690015683804;
p.buf[2470 as i32]=-0.020567419721382055;
p.buf[2471 as i32]=-0.045539052251270605;
p.buf[2472 as i32]=0.035814872062984865;
p.buf[2473 as i32]=0.01185820407426392;
p.buf[2474 as i32]=0.11753283451281638;
p.buf[2475 as i32]=-0.027531144997462495;
p.buf[2476 as i32]=0.05005205302292377;
p.buf[2477 as i32]=0.01633632452186403;
p.buf[2478 as i32]=-0.039628625189498834;
p.buf[2479 as i32]=-0.14310594133962778;
p.buf[2480 as i32]=0.9995421776649843;
p.buf[2481 as i32]=0.9672739180387018;
p.buf[2482 as i32]=0.993301742565737;
p.buf[2483 as i32]=0.9897992935584518;
p.buf[2484 as i32]=0.9868144065660203;
p.buf[2485 as i32]=0.990133145212128;
p.buf[2486 as i32]=0.9795478851569394;
p.buf[2487 as i32]=1.0042369545128031;
p.buf[2488 as i32]=0.9736281750656466;
p.buf[2489 as i32]=0.9528992646919294;
p.buf[2490 as i32]=0.9731517789786588;
p.buf[2491 as i32]=1.0295061506448746;
p.buf[2492 as i32]=0.9946288761543675;
p.buf[2493 as i32]=1.0130598088733977;
p.buf[2494 as i32]=0.9900907821103797;
p.buf[2495 as i32]=0.9893581703039267;
p.buf[2496 as i32]=-0.0024633508313337614;
p.buf[2497 as i32]=-0.00011520196888488299;
p.buf[2498 as i32]=0.010933838877667492;
p.buf[2499 as i32]=0.0026444738918361813;
p.buf[2500 as i32]=0.006120429937798448;
p.buf[2501 as i32]=0.0013677022471450303;
p.buf[2502 as i32]=-0.013639476238378388;
p.buf[2503 as i32]=0.00837048887302007;
p.buf[2504 as i32]=-0.003484977567186756;
p.buf[2505 as i32]=0.0015527060519440433;
p.buf[2506 as i32]=0.007786736494040944;
p.buf[2507 as i32]=-0.002411209831944431;
p.buf[2508 as i32]=0.013863420806611893;
p.buf[2509 as i32]=0.01249104514798288;
p.buf[2510 as i32]=-0.0017721750786645982;
p.buf[2511 as i32]=-0.002706997547149616;
p.buf[2512 as i32]=-0.055743120079925955;
p.buf[2513 as i32]=-0.10779946644024399;
p.buf[2514 as i32]=0.04248186587758802;
p.buf[2515 as i32]=0.011827465199288527;
p.buf[2516 as i32]=-0.06688644820696409;
p.buf[2517 as i32]=0.05887271460864163;
p.buf[2518 as i32]=0.04187214935366171;
p.buf[2519 as i32]=-0.010754691317668241;
p.buf[2520 as i32]=0.006020039971663548;
p.buf[2521 as i32]=0.05111123039966261;
p.buf[2522 as i32]=-0.10447784847182237;
p.buf[2523 as i32]=0.0033362018755032845;
p.buf[2524 as i32]=-0.05899522396769561;
p.buf[2525 as i32]=0.032938806125640055;
p.buf[2526 as i32]=-0.007407513381196067;
p.buf[2527 as i32]=0.00461516847947981;
p.buf[2528 as i32]=-0.050089564576072144;
p.buf[2529 as i32]=0.019816418409143288;
p.buf[2530 as i32]=-0.08320588910236436;
p.buf[2531 as i32]=0.02231896494804802;
p.buf[2532 as i32]=-0.08767432309094254;
p.buf[2533 as i32]=-0.04483486187226037;
p.buf[2534 as i32]=0.14308085778372517;
p.buf[2535 as i32]=-0.17824590120545583;
p.buf[2536 as i32]=0.11030083916241795;
p.buf[2537 as i32]=-0.07187673146571295;
p.buf[2538 as i32]=0.024049766146422267;
p.buf[2539 as i32]=0.057629086286798095;
p.buf[2540 as i32]=-0.07921755680209804;
p.buf[2541 as i32]=-0.1809392907554411;
p.buf[2542 as i32]=0.044753657691712814;
p.buf[2543 as i32]=-0.06461779542782296;
p.buf[2544 as i32]=-0.013603893216765046;
p.buf[2545 as i32]=-0.03669248145607062;
p.buf[2546 as i32]=-0.012761654628611074;
p.buf[2547 as i32]=0.03310632812685929;
p.buf[2548 as i32]=-0.06321661370784308;
p.buf[2549 as i32]=-0.021529644383862158;
p.buf[2550 as i32]=-0.09963817836571742;
p.buf[2551 as i32]=-0.02155616135526083;
p.buf[2552 as i32]=0.1191386461420005;
p.buf[2553 as i32]=-0.11597127533630656;
p.buf[2554 as i32]=-0.024721389560714683;
p.buf[2555 as i32]=-0.08425069559631732;
p.buf[2556 as i32]=0.05924636837269927;
p.buf[2557 as i32]=-0.03364060019192151;
p.buf[2558 as i32]=-0.024324679220945725;
p.buf[2559 as i32]=0.06756291877006489;
p.buf[2560 as i32]=0.03705441130962998;
p.buf[2561 as i32]=0.020883756748385038;
p.buf[2562 as i32]=-0.02010154554237961;
p.buf[2563 as i32]=-0.020207912752110476;
p.buf[2564 as i32]=0.08230263154938741;
p.buf[2565 as i32]=-0.04911965591853751;
p.buf[2566 as i32]=-0.023563268450939166;
p.buf[2567 as i32]=0.15103874503161477;
p.buf[2568 as i32]=0.019213499834402008;
p.buf[2569 as i32]=0.026584819060660143;
p.buf[2570 as i32]=0.05258081421475436;
p.buf[2571 as i32]=0.09208567735099908;
p.buf[2572 as i32]=-0.11962877937576766;
p.buf[2573 as i32]=0.04911000914225359;
p.buf[2574 as i32]=0.05307155228421757;
p.buf[2575 as i32]=-0.05645505418235848;
p.buf[2576 as i32]=0.06961546805842725;
p.buf[2577 as i32]=0.09112580917894555;
p.buf[2578 as i32]=0.06974173366891119;
p.buf[2579 as i32]=-0.003975642258543538;
p.buf[2580 as i32]=0.008149467244018554;
p.buf[2581 as i32]=-0.06859920407154206;
p.buf[2582 as i32]=0.038344952635026616;
p.buf[2583 as i32]=0.0017116055914428712;
p.buf[2584 as i32]=0.08263275813568312;
p.buf[2585 as i32]=-0.09938383445332129;
p.buf[2586 as i32]=-0.0320360071731706;
p.buf[2587 as i32]=-0.1352694501824942;
p.buf[2588 as i32]=0.02523638895247918;
p.buf[2589 as i32]=-0.08033363180174528;
p.buf[2590 as i32]=0.1102310885237797;
p.buf[2591 as i32]=0.12302837892706116;
p.buf[2592 as i32]=-0.018708754806502106;
p.buf[2593 as i32]=-0.1246682522449706;
p.buf[2594 as i32]=-0.09680161465590224;
p.buf[2595 as i32]=0.02028377063975547;
p.buf[2596 as i32]=0.03215456166230059;
p.buf[2597 as i32]=-0.010182135711789298;
p.buf[2598 as i32]=0.08041493993883166;
p.buf[2599 as i32]=-0.02416945478704816;
p.buf[2600 as i32]=-0.005841901545125651;
p.buf[2601 as i32]=0.08220716768343413;
p.buf[2602 as i32]=-0.05261420646297327;
p.buf[2603 as i32]=-0.00749916281873043;
p.buf[2604 as i32]=-0.06500405672252808;
p.buf[2605 as i32]=-0.017625470871841416;
p.buf[2606 as i32]=0.002297062365592535;
p.buf[2607 as i32]=0.08303327884058914;
p.buf[2608 as i32]=0.02373938308784599;
p.buf[2609 as i32]=-0.006764468181369328;
p.buf[2610 as i32]=-0.01769323210561938;
p.buf[2611 as i32]=0.15943793339716505;
p.buf[2612 as i32]=0.0628268084522791;
p.buf[2613 as i32]=-0.07662027419682213;
p.buf[2614 as i32]=0.016536172740713926;
p.buf[2615 as i32]=-0.11301811546303617;
p.buf[2616 as i32]=0.04903042353526138;
p.buf[2617 as i32]=0.06430980373452347;
p.buf[2618 as i32]=0.02226857740585169;
p.buf[2619 as i32]=0.06616486641626264;
p.buf[2620 as i32]=0.026675585072989377;
p.buf[2621 as i32]=-0.1827391451377073;
p.buf[2622 as i32]=-0.0627261098230263;
p.buf[2623 as i32]=0.016185112474338854;
p.buf[2624 as i32]=0.03904363928783356;
p.buf[2625 as i32]=-0.07440050907339363;
p.buf[2626 as i32]=0.011461784449151293;
p.buf[2627 as i32]=0.032903201287515504;
p.buf[2628 as i32]=0.041821650000006955;
p.buf[2629 as i32]=0.07937302838189338;
p.buf[2630 as i32]=-0.0789863341434466;
p.buf[2631 as i32]=0.007373948882846204;
p.buf[2632 as i32]=0.03534216086073956;
p.buf[2633 as i32]=-0.06138901951034727;
p.buf[2634 as i32]=-0.04106280553409231;
p.buf[2635 as i32]=0.08419775148878329;
p.buf[2636 as i32]=-0.0043822658866498896;
p.buf[2637 as i32]=0.023608274451139073;
p.buf[2638 as i32]=-0.08946538454554162;
p.buf[2639 as i32]=-0.049094723355071125;
p.buf[2640 as i32]=-0.030325399713582186;
p.buf[2641 as i32]=-0.03290567589452139;
p.buf[2642 as i32]=0.09165034151547381;
p.buf[2643 as i32]=-0.007840018012484315;
p.buf[2644 as i32]=-0.004968389913845578;
p.buf[2645 as i32]=-0.0722959863957704;
p.buf[2646 as i32]=-0.0774924649565047;
p.buf[2647 as i32]=0.00353035575023203;
p.buf[2648 as i32]=0.08727760921019936;
p.buf[2649 as i32]=-0.0706032377811349;
p.buf[2650 as i32]=0.006150043401989276;
p.buf[2651 as i32]=0.07822441976517525;
p.buf[2652 as i32]=-0.07793513145082137;
p.buf[2653 as i32]=0.1319473371403609;
p.buf[2654 as i32]=-0.026956732791674577;
p.buf[2655 as i32]=-0.05000379178540517;
p.buf[2656 as i32]=0.06449524224046026;
p.buf[2657 as i32]=-0.09390652970349624;
p.buf[2658 as i32]=0.012341556984785434;
p.buf[2659 as i32]=0.0013659310465923822;
p.buf[2660 as i32]=0.016933071265582265;
p.buf[2661 as i32]=-0.11699519908639809;
p.buf[2662 as i32]=0.05610356093727434;
p.buf[2663 as i32]=-0.02171334602612199;
p.buf[2664 as i32]=-0.07210070401742452;
p.buf[2665 as i32]=-0.05648785609698502;
p.buf[2666 as i32]=-0.06546465434525725;
p.buf[2667 as i32]=-0.07270340488760671;
p.buf[2668 as i32]=-0.08181726430309705;
p.buf[2669 as i32]=-0.02677137662489258;
p.buf[2670 as i32]=0.05077695409803525;
p.buf[2671 as i32]=0.07498731290545872;
p.buf[2672 as i32]=0.08178500596055449;
p.buf[2673 as i32]=-0.05096755558507644;
p.buf[2674 as i32]=-0.0763353559752597;
p.buf[2675 as i32]=-0.03631937703428461;
p.buf[2676 as i32]=-0.06999366866838823;
p.buf[2677 as i32]=0.06974559704520433;
p.buf[2678 as i32]=-0.018095127431515333;
p.buf[2679 as i32]=0.004761424128168201;
p.buf[2680 as i32]=-0.009096812475570277;
p.buf[2681 as i32]=0.06600154437202772;
p.buf[2682 as i32]=-0.145103230331374;
p.buf[2683 as i32]=0.05295718623811382;
p.buf[2684 as i32]=-0.03253183796147279;
p.buf[2685 as i32]=-0.08010769867039012;
p.buf[2686 as i32]=-0.05580677854350786;
p.buf[2687 as i32]=-0.0218661628459876;
p.buf[2688 as i32]=0.06470856612463916;
p.buf[2689 as i32]=0.07148991547898444;
p.buf[2690 as i32]=0.0052364871972358455;
p.buf[2691 as i32]=-0.023377488418684828;
p.buf[2692 as i32]=-0.08672814192240563;
p.buf[2693 as i32]=-0.03552596695675144;
p.buf[2694 as i32]=-0.11979256881241611;
p.buf[2695 as i32]=0.06472182553886764;
p.buf[2696 as i32]=0.09649566954499243;
p.buf[2697 as i32]=0.06871913321280763;
p.buf[2698 as i32]=0.08080577869890158;
p.buf[2699 as i32]=-0.023584363101982184;
p.buf[2700 as i32]=0.019437213160463897;
p.buf[2701 as i32]=0.03022878043422261;
p.buf[2702 as i32]=0.06795426685789938;
p.buf[2703 as i32]=-0.03611127516975606;
p.buf[2704 as i32]=0.05124086740431699;
p.buf[2705 as i32]=0.002814484889097017;
p.buf[2706 as i32]=0.0554539609681723;
p.buf[2707 as i32]=-0.05937990964953356;
p.buf[2708 as i32]=-0.03236498951289739;
p.buf[2709 as i32]=-0.0023372924293056235;
p.buf[2710 as i32]=0.016605664325406815;
p.buf[2711 as i32]=0.010864674696073806;
p.buf[2712 as i32]=-0.0450330406393589;
p.buf[2713 as i32]=0.0939767559100796;
p.buf[2714 as i32]=-0.05617499351627495;
p.buf[2715 as i32]=-0.11905793414927544;
p.buf[2716 as i32]=-0.0017628413338114223;
p.buf[2717 as i32]=-0.03908835373046253;
p.buf[2718 as i32]=-0.024514442423950605;
p.buf[2719 as i32]=-0.12126302911639456;
p.buf[2720 as i32]=0.14165799088961764;
p.buf[2721 as i32]=0.0743690198665105;
p.buf[2722 as i32]=-0.026390494447851874;
p.buf[2723 as i32]=-0.060166963970196316;
p.buf[2724 as i32]=-0.11269681612253919;
p.buf[2725 as i32]=-0.09154043431839437;
p.buf[2726 as i32]=-0.007263530168123927;
p.buf[2727 as i32]=0.14519855665392453;
p.buf[2728 as i32]=-0.015323650568455725;
p.buf[2729 as i32]=0.0614047968591657;
p.buf[2730 as i32]=-0.047486020924950904;
p.buf[2731 as i32]=0.06890434250329097;
p.buf[2732 as i32]=-0.023927870526786854;
p.buf[2733 as i32]=-0.02548190095335144;
p.buf[2734 as i32]=-0.042937428548526384;
p.buf[2735 as i32]=-0.020849122287076593;
p.buf[2736 as i32]=0.12220009955462435;
p.buf[2737 as i32]=0.06821454005384263;
p.buf[2738 as i32]=0.05953930238203183;
p.buf[2739 as i32]=-0.06554236915897162;
p.buf[2740 as i32]=0.05802182651747047;
p.buf[2741 as i32]=-0.0654803039526737;
p.buf[2742 as i32]=0.0634372860788061;
p.buf[2743 as i32]=-0.006855143666088772;
p.buf[2744 as i32]=-0.11512837128662048;
p.buf[2745 as i32]=-0.0008131310634894274;
p.buf[2746 as i32]=-0.026261367520413244;
p.buf[2747 as i32]=-0.024924746641903993;
p.buf[2748 as i32]=0.0406470101434381;
p.buf[2749 as i32]=0.07143186750659428;
p.buf[2750 as i32]=0.07623667376678232;
p.buf[2751 as i32]=0.027166701029867582;
p.buf[2752 as i32]=0.09368839564898235;
p.buf[2753 as i32]=-0.00504657185511267;
p.buf[2754 as i32]=0.07761905770323749;
p.buf[2755 as i32]=0.03272859081688721;
p.buf[2756 as i32]=0.05742158472979174;
p.buf[2757 as i32]=-0.09255922116578691;
p.buf[2758 as i32]=0.036901737741732506;
p.buf[2759 as i32]=-0.032239319623104945;
p.buf[2760 as i32]=0.07724495012567187;
p.buf[2761 as i32]=-0.02300335189814543;
p.buf[2762 as i32]=0.12008790491948958;
p.buf[2763 as i32]=-0.012823567762203647;
p.buf[2764 as i32]=-0.007664692893893109;
p.buf[2765 as i32]=-0.003787611020256892;
p.buf[2766 as i32]=-0.04146415746576127;
p.buf[2767 as i32]=-0.06317144576255976;
p.buf[2768 as i32]=-0.09046213855425293;
p.buf[2769 as i32]=-0.0029354023370718246;
p.buf[2770 as i32]=0.013835565513307162;
p.buf[2771 as i32]=-0.07744942750604034;
p.buf[2772 as i32]=0.010851704551195976;
p.buf[2773 as i32]=0.059373777813349;
p.buf[2774 as i32]=-0.09245013735959717;
p.buf[2775 as i32]=0.044254328587747215;
p.buf[2776 as i32]=-0.015313108157941388;
p.buf[2777 as i32]=0.10584550905792658;
p.buf[2778 as i32]=0.12758500952291937;
p.buf[2779 as i32]=-0.10860072140736654;
p.buf[2780 as i32]=0.07124144181748798;
p.buf[2781 as i32]=-0.009767881348379923;
p.buf[2782 as i32]=0.1003623970853923;
p.buf[2783 as i32]=-0.12517736472015992;
p.buf[2784 as i32]=-0.04393369933352223;
p.buf[2785 as i32]=-0.05030652523093775;
p.buf[2786 as i32]=0.03089184672646347;
p.buf[2787 as i32]=-0.15015205858911132;
p.buf[2788 as i32]=-0.010295520565794098;
p.buf[2789 as i32]=0.053060163406839965;
p.buf[2790 as i32]=0.07111051152923961;
p.buf[2791 as i32]=0.040310121331398475;
p.buf[2792 as i32]=0.05509920310922127;
p.buf[2793 as i32]=-0.03069613733192519;
p.buf[2794 as i32]=0.011745419162108096;
p.buf[2795 as i32]=0.018987396022700637;
p.buf[2796 as i32]=-0.01702169506894193;
p.buf[2797 as i32]=0.02617184958485494;
p.buf[2798 as i32]=-0.015659351903487752;
p.buf[2799 as i32]=-0.018920686384854904;
p.buf[2800 as i32]=0.07739916218648576;
p.buf[2801 as i32]=-0.06825759062387918;
p.buf[2802 as i32]=0.08210797622856801;
p.buf[2803 as i32]=0.038040368157406565;
p.buf[2804 as i32]=0.09468138723456734;
p.buf[2805 as i32]=-0.09102892645647356;
p.buf[2806 as i32]=0.03234221097309769;
p.buf[2807 as i32]=-0.060218211727245105;
p.buf[2808 as i32]=0.06711262947361626;
p.buf[2809 as i32]=0.027156674930395867;
p.buf[2810 as i32]=-0.09948717266811168;
p.buf[2811 as i32]=-0.10264527825154411;
p.buf[2812 as i32]=0.008820062035810523;
p.buf[2813 as i32]=0.05942035472186544;
p.buf[2814 as i32]=0.06522529440044296;
p.buf[2815 as i32]=-0.026698938055745264;
p.buf[2816 as i32]=0.03981609780088148;
p.buf[2817 as i32]=0.055961703144575645;
p.buf[2818 as i32]=0.014109179679283433;
p.buf[2819 as i32]=-0.04791907132165396;
p.buf[2820 as i32]=0.04081607248419124;
p.buf[2821 as i32]=-0.042089560627652324;
p.buf[2822 as i32]=0.014645846077262655;
p.buf[2823 as i32]=0.07564159429165507;
p.buf[2824 as i32]=-0.0909969144911401;
p.buf[2825 as i32]=-0.024398289943110246;
p.buf[2826 as i32]=0.012815057344893261;
p.buf[2827 as i32]=0.09265570029830764;
p.buf[2828 as i32]=-0.04297092560836957;
p.buf[2829 as i32]=-0.03782508894880315;
p.buf[2830 as i32]=-0.07239069365463863;
p.buf[2831 as i32]=-0.06499087817394361;
p.buf[2832 as i32]=-0.06697243578388512;
p.buf[2833 as i32]=0.032382747092623655;
p.buf[2834 as i32]=-0.03820814324235557;
p.buf[2835 as i32]=0.051633161161746655;
p.buf[2836 as i32]=-0.024414918634197657;
p.buf[2837 as i32]=0.03858196108994049;
p.buf[2838 as i32]=0.09316939466345106;
p.buf[2839 as i32]=-0.001316831960341918;
p.buf[2840 as i32]=0.07535857220217003;
p.buf[2841 as i32]=-0.020332928897630533;
p.buf[2842 as i32]=-0.0796774726370757;
p.buf[2843 as i32]=-0.09818410911566715;
p.buf[2844 as i32]=0.12374472829820234;
p.buf[2845 as i32]=0.07723925620112396;
p.buf[2846 as i32]=-0.07448531129305161;
p.buf[2847 as i32]=-0.04474663613921144;
p.buf[2848 as i32]=0.013291215765093414;
p.buf[2849 as i32]=0.05329726838750111;
p.buf[2850 as i32]=-0.015285718959429512;
p.buf[2851 as i32]=-0.20230606335643633;
p.buf[2852 as i32]=-0.034831765892990765;
p.buf[2853 as i32]=0.07035291145087642;
p.buf[2854 as i32]=0.04687532061584888;
p.buf[2855 as i32]=0.07015813786316288;
p.buf[2856 as i32]=0.03219576619754272;
p.buf[2857 as i32]=0.05196792473036783;
p.buf[2858 as i32]=-0.055874147082409696;
p.buf[2859 as i32]=0.07011786431738114;
p.buf[2860 as i32]=-0.12075415769266622;
p.buf[2861 as i32]=0.019953061804297897;
p.buf[2862 as i32]=-0.09190571374871452;
p.buf[2863 as i32]=-0.11576213541482291;
p.buf[2864 as i32]=0.02990390976465736;
p.buf[2865 as i32]=-0.0629077815649661;
p.buf[2866 as i32]=-0.018453533909569313;
p.buf[2867 as i32]=0.09828146955733669;
p.buf[2868 as i32]=-0.06294821565836053;
p.buf[2869 as i32]=0.017705165851761132;
p.buf[2870 as i32]=-0.000785906044026629;
p.buf[2871 as i32]=0.054944323571930395;
p.buf[2872 as i32]=0.06751468324278707;
p.buf[2873 as i32]=0.05362961387077025;
p.buf[2874 as i32]=-0.13325723012529272;
p.buf[2875 as i32]=0.01091833825675787;
p.buf[2876 as i32]=0.011910382697127379;
p.buf[2877 as i32]=0.02864233013094192;
p.buf[2878 as i32]=0.17213328251151772;
p.buf[2879 as i32]=0.14118111951617388;
p.buf[2880 as i32]=0.04666491410939514;
p.buf[2881 as i32]=0.010073668720193427;
p.buf[2882 as i32]=-0.06983060530111533;
p.buf[2883 as i32]=0.008334380100628353;
p.buf[2884 as i32]=0.0337028755137614;
p.buf[2885 as i32]=0.1142571951689558;
p.buf[2886 as i32]=-0.028400730294200482;
p.buf[2887 as i32]=0.07914259155145788;
p.buf[2888 as i32]=0.0846931100004535;
p.buf[2889 as i32]=-0.03654760034611094;
p.buf[2890 as i32]=0.016304700345901632;
p.buf[2891 as i32]=-0.02682609690951018;
p.buf[2892 as i32]=0.045832129881824675;
p.buf[2893 as i32]=-0.022840713637478367;
p.buf[2894 as i32]=-0.12099493937323885;
p.buf[2895 as i32]=0.08694292224900661;
p.buf[2896 as i32]=-0.21984276492951485;
p.buf[2897 as i32]=-0.010185959238719107;
p.buf[2898 as i32]=-0.04728510510466499;
p.buf[2899 as i32]=-0.060104157296727335;
p.buf[2900 as i32]=0.007547023743786906;
p.buf[2901 as i32]=-0.019447891477863098;
p.buf[2902 as i32]=0.002078175006429244;
p.buf[2903 as i32]=0.17597417467852836;
p.buf[2904 as i32]=0.0008955739202691266;
p.buf[2905 as i32]=-0.09620077536994551;
p.buf[2906 as i32]=0.026627402392621013;
p.buf[2907 as i32]=0.1710205964518287;
p.buf[2908 as i32]=-0.1922706494211643;
p.buf[2909 as i32]=0.16699405359846498;
p.buf[2910 as i32]=-0.047723595198024785;
p.buf[2911 as i32]=0.0255241039655121;
p.buf[2912 as i32]=0.039075048431923054;
p.buf[2913 as i32]=0.11612794853375097;
p.buf[2914 as i32]=-0.0014529411727292726;
p.buf[2915 as i32]=-0.07832499721666751;
p.buf[2916 as i32]=0.037832004121836384;
p.buf[2917 as i32]=-0.03529794758540203;
p.buf[2918 as i32]=-0.04267877853337079;
p.buf[2919 as i32]=-0.13226475218954337;
p.buf[2920 as i32]=-0.09412416623058974;
p.buf[2921 as i32]=-0.004812409766795706;
p.buf[2922 as i32]=-0.03472651263999153;
p.buf[2923 as i32]=0.033674077165284116;
p.buf[2924 as i32]=-0.04660272527916433;
p.buf[2925 as i32]=-0.11912270786607285;
p.buf[2926 as i32]=-0.08585521902556767;
p.buf[2927 as i32]=-0.017428236636733402;
p.buf[2928 as i32]=-0.1743228670553517;
p.buf[2929 as i32]=0.0021628301831823245;
p.buf[2930 as i32]=0.04201884824637551;
p.buf[2931 as i32]=-0.10324742756087961;
p.buf[2932 as i32]=0.09956030220827192;
p.buf[2933 as i32]=0.012772316487274438;
p.buf[2934 as i32]=-0.016783404416254494;
p.buf[2935 as i32]=0.009678264534562142;
p.buf[2936 as i32]=-0.059870123787219176;
p.buf[2937 as i32]=0.09114559272957579;
p.buf[2938 as i32]=-0.045369970440009746;
p.buf[2939 as i32]=-0.11181013620745434;
p.buf[2940 as i32]=0.06344911455198046;
p.buf[2941 as i32]=0.19403184207277765;
p.buf[2942 as i32]=-0.03397852957739782;
p.buf[2943 as i32]=-0.12593593822909582;
p.buf[2944 as i32]=0.002278135377799269;
p.buf[2945 as i32]=-0.03348564916059596;
p.buf[2946 as i32]=0.02058963626756642;
p.buf[2947 as i32]=0.004166926511302665;
p.buf[2948 as i32]=0.049843852209844955;
p.buf[2949 as i32]=-0.002999906388879237;
p.buf[2950 as i32]=0.022905142996046495;
p.buf[2951 as i32]=-0.037035276940947395;
p.buf[2952 as i32]=-0.03534152738854654;
p.buf[2953 as i32]=-0.058665709644754566;
p.buf[2954 as i32]=-0.06678241949762168;
p.buf[2955 as i32]=0.03103239406465732;
p.buf[2956 as i32]=0.02908660818799041;
p.buf[2957 as i32]=0.04342017152307643;
p.buf[2958 as i32]=0.10724347471009013;
p.buf[2959 as i32]=0.0952924262390729;
p.buf[2960 as i32]=-0.0009145049404765933;
p.buf[2961 as i32]=0.07204451066303642;
p.buf[2962 as i32]=0.08677875141090285;
p.buf[2963 as i32]=0.0951391576473738;
p.buf[2964 as i32]=-0.08491136784025788;
p.buf[2965 as i32]=-0.05430873232850966;
p.buf[2966 as i32]=-0.006575172344463686;
p.buf[2967 as i32]=-0.10777104158968172;
p.buf[2968 as i32]=0.05200538940309578;
p.buf[2969 as i32]=-0.03590215010207917;
p.buf[2970 as i32]=-0.04775231431626003;
p.buf[2971 as i32]=-0.15061186840383983;
p.buf[2972 as i32]=0.06259799926881467;
p.buf[2973 as i32]=0.059434150889149794;
p.buf[2974 as i32]=0.13390583452591523;
p.buf[2975 as i32]=0.10965563575758137;
p.buf[2976 as i32]=-0.01969197098235587;
p.buf[2977 as i32]=-0.032312438431555665;
p.buf[2978 as i32]=-0.05998872569204967;
p.buf[2979 as i32]=-0.038092838382010906;
p.buf[2980 as i32]=-0.0053069482473815655;
p.buf[2981 as i32]=0.08226472876834036;
p.buf[2982 as i32]=-0.11533261199076189;
p.buf[2983 as i32]=-0.10519985740121043;
p.buf[2984 as i32]=0.022595666974124552;
p.buf[2985 as i32]=-0.043443503736892715;
p.buf[2986 as i32]=-0.042329971610799794;
p.buf[2987 as i32]=0.07430166613123473;
p.buf[2988 as i32]=-0.07909125782207353;
p.buf[2989 as i32]=0.030030426880527237;
p.buf[2990 as i32]=0.08326121098922659;
p.buf[2991 as i32]=0.10673278973007541;
p.buf[2992 as i32]=0.12729699893866822;
p.buf[2993 as i32]=0.06896268290145405;
p.buf[2994 as i32]=-0.037707905301706805;
p.buf[2995 as i32]=0.015464124292183959;
p.buf[2996 as i32]=0.044027086070908994;
p.buf[2997 as i32]=0.009172631335885683;
p.buf[2998 as i32]=-0.05395937566839506;
p.buf[2999 as i32]=0.14806764452925583;
p.buf[3000 as i32]=-0.03685800572830208;
p.buf[3001 as i32]=-0.022895087718404115;
p.buf[3002 as i32]=0.003728293694086207;
p.buf[3003 as i32]=-0.004375434872709236;
p.buf[3004 as i32]=0.047398633847331104;
p.buf[3005 as i32]=-0.09010940894191982;
p.buf[3006 as i32]=0.08264474158086256;
p.buf[3007 as i32]=-0.021977721241142476;
p.buf[3008 as i32]=0.10624619413090627;
p.buf[3009 as i32]=0.027750111677076406;
p.buf[3010 as i32]=-0.07656020272050383;
p.buf[3011 as i32]=0.14185028685899195;
p.buf[3012 as i32]=0.10120165446803304;
p.buf[3013 as i32]=0.08325444693868492;
p.buf[3014 as i32]=0.061929998207435576;
p.buf[3015 as i32]=-0.08550973621105779;
p.buf[3016 as i32]=0.010743757481271297;
p.buf[3017 as i32]=0.04482287948946524;
p.buf[3018 as i32]=-0.026498781939139987;
p.buf[3019 as i32]=0.08924878057865589;
p.buf[3020 as i32]=-0.13366384792566996;
p.buf[3021 as i32]=-0.08220384188687761;
p.buf[3022 as i32]=-0.044058552121661064;
p.buf[3023 as i32]=0.013064787257237465;
p.buf[3024 as i32]=-0.02348020068653159;
p.buf[3025 as i32]=-0.03956992619352064;
p.buf[3026 as i32]=-0.024748362751568068;
p.buf[3027 as i32]=0.0006612260180720876;
p.buf[3028 as i32]=-0.023749431252584902;
p.buf[3029 as i32]=-0.036803049450999194;
p.buf[3030 as i32]=0.023853285809578767;
p.buf[3031 as i32]=-0.04976016208850047;
p.buf[3032 as i32]=-0.025293479804795023;
p.buf[3033 as i32]=-0.09913183622541087;
p.buf[3034 as i32]=-0.07319014217467441;
p.buf[3035 as i32]=-0.04431204114104567;
p.buf[3036 as i32]=0.014991154758609147;
p.buf[3037 as i32]=-0.004029469681997637;
p.buf[3038 as i32]=-0.015764765848300548;
p.buf[3039 as i32]=-0.039786848814011816;
p.buf[3040 as i32]=-0.04791141705543118;
p.buf[3041 as i32]=-0.029820479021862006;
p.buf[3042 as i32]=-0.010244414765390576;
p.buf[3043 as i32]=-0.05701289732377754;
p.buf[3044 as i32]=-0.040934831302707864;
p.buf[3045 as i32]=0.011499386012506265;
p.buf[3046 as i32]=-0.06518980359167786;
p.buf[3047 as i32]=-0.04096635917723524;
p.buf[3048 as i32]=-0.08213758139377807;
p.buf[3049 as i32]=-0.05059589406217253;
p.buf[3050 as i32]=0.002331610154209863;
p.buf[3051 as i32]=-0.03176628512213696;
p.buf[3052 as i32]=-0.031494242817939666;
p.buf[3053 as i32]=-0.03014985036112295;
p.buf[3054 as i32]=-0.026238292626626043;
p.buf[3055 as i32]=-0.01821843700247086;
p.buf[3056 as i32]=0.051475333754430176;
p.buf[3057 as i32]=0.044529467158891806;
p.buf[3058 as i32]=-0.0069463984480186815;
p.buf[3059 as i32]=0.03958402223263515;
p.buf[3060 as i32]=-0.11638807353798344;
p.buf[3061 as i32]=-0.008654683481654839;
p.buf[3062 as i32]=-0.07251713675736489;
p.buf[3063 as i32]=0.027406005742273132;
p.buf[3064 as i32]=-0.005661159091020035;
p.buf[3065 as i32]=0.007068856115595309;
p.buf[3066 as i32]=0.1140163210414388;
p.buf[3067 as i32]=-0.09196464179934045;
p.buf[3068 as i32]=0.015669583467420967;
p.buf[3069 as i32]=0.07009340180575067;
p.buf[3070 as i32]=0.005222560115313066;
p.buf[3071 as i32]=-0.05281542044139548;
p.buf[3072 as i32]=0.04091576538514387;
p.buf[3073 as i32]=-0.09970241971585876;
p.buf[3074 as i32]=0.018087165953357773;
p.buf[3075 as i32]=0.0596884772341849;
p.buf[3076 as i32]=-0.0036728717128943276;
p.buf[3077 as i32]=-0.034719419281683685;
p.buf[3078 as i32]=0.11007710811311279;
p.buf[3079 as i32]=0.03171536777927163;
p.buf[3080 as i32]=-0.0848882825967122;
p.buf[3081 as i32]=0.03607255188052952;
p.buf[3082 as i32]=-0.12502106193165258;
p.buf[3083 as i32]=-0.03258603782825269;
p.buf[3084 as i32]=-0.10455352770486806;
p.buf[3085 as i32]=0.06127586995884138;
p.buf[3086 as i32]=0.05785434327978058;
p.buf[3087 as i32]=-0.05646440989197096;
p.buf[3088 as i32]=-0.06433268034705024;
p.buf[3089 as i32]=0.038363740173599205;
p.buf[3090 as i32]=0.09679643226738686;
p.buf[3091 as i32]=0.037749469407650456;
p.buf[3092 as i32]=-0.05980801399107967;
p.buf[3093 as i32]=-0.10096318153669258;
p.buf[3094 as i32]=-0.10817465155831305;
p.buf[3095 as i32]=0.06558495775887795;
p.buf[3096 as i32]=0.05766618154600886;
p.buf[3097 as i32]=-0.09098223224945111;
p.buf[3098 as i32]=-0.09225237192489362;
p.buf[3099 as i32]=-0.08187941643367258;
p.buf[3100 as i32]=-0.032465106711901885;
p.buf[3101 as i32]=-0.008249390456769527;
p.buf[3102 as i32]=0.07385140356648846;
p.buf[3103 as i32]=0.04905568168807998;
p.buf[3104 as i32]=-0.12989295312689114;
p.buf[3105 as i32]=0.07092797722068638;
p.buf[3106 as i32]=0.018182549980803313;
p.buf[3107 as i32]=0.10223013087305684;
p.buf[3108 as i32]=-0.0937984707221443;
p.buf[3109 as i32]=0.04316137538672225;
p.buf[3110 as i32]=-0.15253248323969226;
p.buf[3111 as i32]=-0.07960936423430988;
p.buf[3112 as i32]=0.10373924145041975;
p.buf[3113 as i32]=0.03435428901640787;
p.buf[3114 as i32]=0.051554382579719185;
p.buf[3115 as i32]=0.030522934239101168;
p.buf[3116 as i32]=0.09393437495947066;
p.buf[3117 as i32]=-0.038988515070530465;
p.buf[3118 as i32]=-0.03756430263941957;
p.buf[3119 as i32]=-0.07083060677811258;
p.buf[3120 as i32]=-0.05832964339294325;
p.buf[3121 as i32]=0.004878951662147987;
p.buf[3122 as i32]=0.06052799745782088;
p.buf[3123 as i32]=0.021805436228161824;
p.buf[3124 as i32]=0.07535934109900931;
p.buf[3125 as i32]=-0.1036946013449289;
p.buf[3126 as i32]=-0.09272072188568273;
p.buf[3127 as i32]=0.03475439342436839;
p.buf[3128 as i32]=0.05970657444688553;
p.buf[3129 as i32]=-0.007665860707595754;
p.buf[3130 as i32]=-0.052540793095668725;
p.buf[3131 as i32]=0.08165798406467542;
p.buf[3132 as i32]=-0.019707497452860143;
p.buf[3133 as i32]=0.08033971126902731;
p.buf[3134 as i32]=0.08118684695583754;
p.buf[3135 as i32]=-0.0543712517790778;
p.buf[3136 as i32]=0.03104632669593492;
p.buf[3137 as i32]=0.033105040052694816;
p.buf[3138 as i32]=0.04598953382596394;
p.buf[3139 as i32]=0.04653758229082619;
p.buf[3140 as i32]=0.09747393528087844;
p.buf[3141 as i32]=0.20096501837995492;
p.buf[3142 as i32]=-0.016031670104306308;
p.buf[3143 as i32]=-0.04335039144952228;
p.buf[3144 as i32]=-0.08076820030563123;
p.buf[3145 as i32]=-0.03907906365204023;
p.buf[3146 as i32]=-0.014843998153901201;
p.buf[3147 as i32]=-0.015470663391010237;
p.buf[3148 as i32]=0.09216977756936605;
p.buf[3149 as i32]=0.06833467666181167;
p.buf[3150 as i32]=0.036091741287653155;
p.buf[3151 as i32]=-0.023076400810111093;
p.buf[3152 as i32]=-0.03949128119534686;
p.buf[3153 as i32]=-0.09079608559361724;
p.buf[3154 as i32]=0.024776925130883823;
p.buf[3155 as i32]=-0.06639791852258575;
p.buf[3156 as i32]=0.14805363291731333;
p.buf[3157 as i32]=0.03806521552850515;
p.buf[3158 as i32]=0.08592443013633921;
p.buf[3159 as i32]=-0.006226469272197396;
p.buf[3160 as i32]=-0.09671193980050656;
p.buf[3161 as i32]=-0.05930496043584153;
p.buf[3162 as i32]=-0.011075566811143396;
p.buf[3163 as i32]=-0.011273169552301756;
p.buf[3164 as i32]=-0.08379567710520337;
p.buf[3165 as i32]=-0.05854064048477607;
p.buf[3166 as i32]=-0.025237610141543066;
p.buf[3167 as i32]=0.07882378862050782;
p.buf[3168 as i32]=0.0020239663053923983;
p.buf[3169 as i32]=-0.01783634921581356;
p.buf[3170 as i32]=-0.035388977471237225;
p.buf[3171 as i32]=-0.03870858325281716;
p.buf[3172 as i32]=-0.10978074229075926;
p.buf[3173 as i32]=-0.10925814992337472;
p.buf[3174 as i32]=-0.017630484454004395;
p.buf[3175 as i32]=0.04287903965032449;
p.buf[3176 as i32]=0.09717341366067997;
p.buf[3177 as i32]=-0.10092165218384518;
p.buf[3178 as i32]=-0.08308785304568665;
p.buf[3179 as i32]=0.09124645507916203;
p.buf[3180 as i32]=0.007710715692759996;
p.buf[3181 as i32]=-0.044121545855739464;
p.buf[3182 as i32]=0.015337890762543088;
p.buf[3183 as i32]=-0.0016962049980439708;
p.buf[3184 as i32]=0.024631357382010104;
p.buf[3185 as i32]=-0.11416400065349608;
p.buf[3186 as i32]=0.054383432814243425;
p.buf[3187 as i32]=-0.08714165155655236;
p.buf[3188 as i32]=0.013727063725859924;
p.buf[3189 as i32]=0.06281240174890768;
p.buf[3190 as i32]=0.032927969021745475;
p.buf[3191 as i32]=-0.007298547585068429;
p.buf[3192 as i32]=0.02078914992185581;
p.buf[3193 as i32]=0.05698491500530478;
p.buf[3194 as i32]=0.06388882711775377;
p.buf[3195 as i32]=0.05523358356702699;
p.buf[3196 as i32]=0.038019941964377066;
p.buf[3197 as i32]=0.06446342734484618;
p.buf[3198 as i32]=0.0027939330915448743;
p.buf[3199 as i32]=-0.059280378276111476;
p.buf[3200 as i32]=0.017657976291438816;
p.buf[3201 as i32]=-0.12427518779619662;
p.buf[3202 as i32]=0.0936227494777662;
p.buf[3203 as i32]=-0.10936650996489489;
p.buf[3204 as i32]=-0.025894343882034786;
p.buf[3205 as i32]=-0.09269493903935318;
p.buf[3206 as i32]=0.1537590925532524;
p.buf[3207 as i32]=-0.042712532371148276;
p.buf[3208 as i32]=-0.05569453892968011;
p.buf[3209 as i32]=-0.08183323309011495;
p.buf[3210 as i32]=-0.09518296512151084;
p.buf[3211 as i32]=0.01973299190554722;
p.buf[3212 as i32]=-0.02403143923114692;
p.buf[3213 as i32]=-0.05646511351539184;
p.buf[3214 as i32]=0.01811242604688343;
p.buf[3215 as i32]=-0.08927642505263524;
p.buf[3216 as i32]=-0.057203009829405654;
p.buf[3217 as i32]=-0.07007500742448346;
p.buf[3218 as i32]=0.051077128096943245;
p.buf[3219 as i32]=-0.022882491359756174;
p.buf[3220 as i32]=-0.048399704126611716;
p.buf[3221 as i32]=0.06130219591818377;
p.buf[3222 as i32]=0.0748244014146894;
p.buf[3223 as i32]=-0.09338429522631068;
p.buf[3224 as i32]=-0.028225018967920863;
p.buf[3225 as i32]=0.07027796229335195;
p.buf[3226 as i32]=-0.052911692429235525;
p.buf[3227 as i32]=-0.03788955756342745;
p.buf[3228 as i32]=0.003951378211468385;
p.buf[3229 as i32]=-2.514890178200715e-05;
p.buf[3230 as i32]=-0.061315228136612006;
p.buf[3231 as i32]=-0.004470723269994776;
p.buf[3232 as i32]=0.10903201802628726;
p.buf[3233 as i32]=-0.01399373779965047;
p.buf[3234 as i32]=-0.017719675007725293;
p.buf[3235 as i32]=-0.08136580331113757;
p.buf[3236 as i32]=0.12293512157691085;
p.buf[3237 as i32]=0.016000570494457866;
p.buf[3238 as i32]=-0.0061506823134378505;
p.buf[3239 as i32]=-0.05612123620922517;
p.buf[3240 as i32]=0.0701473075877816;
p.buf[3241 as i32]=0.05297883730452406;
p.buf[3242 as i32]=0.18829360772030287;
p.buf[3243 as i32]=-0.0487108725713155;
p.buf[3244 as i32]=-0.17114454465864992;
p.buf[3245 as i32]=-0.10149006816116966;
p.buf[3246 as i32]=-0.10097859703243968;
p.buf[3247 as i32]=-0.12287995421219654;
p.buf[3248 as i32]=-0.06634491953558674;
p.buf[3249 as i32]=-0.03512066120295863;
p.buf[3250 as i32]=0.046998767726733955;
p.buf[3251 as i32]=-0.07566890902581558;
p.buf[3252 as i32]=0.10292317979647111;
p.buf[3253 as i32]=-0.038882258201692915;
p.buf[3254 as i32]=0.09779987711677657;
p.buf[3255 as i32]=0.05291777534095117;
p.buf[3256 as i32]=-0.01625562373348945;
p.buf[3257 as i32]=0.03137304191927774;
p.buf[3258 as i32]=-0.07294307778350241;
p.buf[3259 as i32]=-0.0367754529320123;
p.buf[3260 as i32]=-0.06160887811278989;
p.buf[3261 as i32]=0.009642670437647178;
p.buf[3262 as i32]=0.08501733839699896;
p.buf[3263 as i32]=0.005969442548177713;
p.buf[3264 as i32]=0.0215309923555484;
p.buf[3265 as i32]=-0.06510536693337864;
p.buf[3266 as i32]=0.041047028097422646;
p.buf[3267 as i32]=-0.0016724339331318303;
p.buf[3268 as i32]=-0.049609281575461586;
p.buf[3269 as i32]=-0.09370878714450255;
p.buf[3270 as i32]=-0.04583533406848904;
p.buf[3271 as i32]=-0.06728614108526099;
p.buf[3272 as i32]=-0.04741468823748979;
p.buf[3273 as i32]=-0.031882546416338135;
p.buf[3274 as i32]=-0.11524051034328758;
p.buf[3275 as i32]=0.017357161820536725;
p.buf[3276 as i32]=0.0814311158180018;
p.buf[3277 as i32]=0.03535817896257196;
p.buf[3278 as i32]=0.13906974573732728;
p.buf[3279 as i32]=-0.06283248414846097;
p.buf[3280 as i32]=-0.06345810859749172;
p.buf[3281 as i32]=-0.04546423636473683;
p.buf[3282 as i32]=-0.09788289983958241;
p.buf[3283 as i32]=0.09315134195074874;
p.buf[3284 as i32]=-0.11884845662591603;
p.buf[3285 as i32]=-0.07789836794686975;
p.buf[3286 as i32]=-0.12711889541371335;
p.buf[3287 as i32]=0.07245839744357373;
p.buf[3288 as i32]=0.06316521339988347;
p.buf[3289 as i32]=-0.009985280108862767;
p.buf[3290 as i32]=0.14334391732256427;
p.buf[3291 as i32]=-0.02078012970339749;
p.buf[3292 as i32]=0.04466776843917784;
p.buf[3293 as i32]=0.07339845153415003;
p.buf[3294 as i32]=0.08956129886684479;
p.buf[3295 as i32]=-0.1296044568071223;
p.buf[3296 as i32]=-0.035717495060121444;
p.buf[3297 as i32]=-0.0730979826313661;
p.buf[3298 as i32]=0.05511777668761677;
p.buf[3299 as i32]=-0.01974599323029312;
p.buf[3300 as i32]=0.07584535498014197;
p.buf[3301 as i32]=0.04387727777533108;
p.buf[3302 as i32]=-0.048657627828466374;
p.buf[3303 as i32]=0.006273322575098626;
p.buf[3304 as i32]=0.1915498709585276;
p.buf[3305 as i32]=0.08393563940956493;
p.buf[3306 as i32]=0.08842311400824683;
p.buf[3307 as i32]=-0.12133754678273187;
p.buf[3308 as i32]=-0.16474616367234657;
p.buf[3309 as i32]=-0.1045797715775575;
p.buf[3310 as i32]=0.0023741377998026353;
p.buf[3311 as i32]=-0.010148116535913713;
p.buf[3312 as i32]=0.10612535581324824;
p.buf[3313 as i32]=0.006709988191807317;
p.buf[3314 as i32]=-0.05790675039358814;
p.buf[3315 as i32]=0.005914995244290631;
p.buf[3316 as i32]=-0.052800825057263336;
p.buf[3317 as i32]=0.10510268752571292;
p.buf[3318 as i32]=0.01335765125246874;
p.buf[3319 as i32]=0.08008337127454515;
p.buf[3320 as i32]=-0.052328176152464795;
p.buf[3321 as i32]=0.05358358885821916;
p.buf[3322 as i32]=-0.08269831141682017;
p.buf[3323 as i32]=0.01874275718650805;
p.buf[3324 as i32]=-0.048036028333308424;
p.buf[3325 as i32]=-0.15706744128374414;
p.buf[3326 as i32]=-0.013423038714998265;
p.buf[3327 as i32]=0.03451963844475745;
p.buf[3328 as i32]=-0.002937042484948953;
p.buf[3329 as i32]=0.03975105512052938;
p.buf[3330 as i32]=-0.05774464063214665;
p.buf[3331 as i32]=-0.11667205594403922;
p.buf[3332 as i32]=0.03920707964834829;
p.buf[3333 as i32]=-0.0653567192126291;
p.buf[3334 as i32]=-0.0009527578168242168;
p.buf[3335 as i32]=-0.03103881398794587;
p.buf[3336 as i32]=0.034011680827985974;
p.buf[3337 as i32]=0.01118080659287176;
p.buf[3338 as i32]=0.08855905235246474;
p.buf[3339 as i32]=-0.1003852948974386;
p.buf[3340 as i32]=0.006690691790000239;
p.buf[3341 as i32]=0.02425573924339137;
p.buf[3342 as i32]=-0.029250926824507636;
p.buf[3343 as i32]=0.0383485487413461;
p.buf[3344 as i32]=0.07639293879543381;
p.buf[3345 as i32]=0.1569579729275975;
p.buf[3346 as i32]=0.07668016339572488;
p.buf[3347 as i32]=-0.06795083389638398;
p.buf[3348 as i32]=-0.05331976121353493;
p.buf[3349 as i32]=-0.007680545814349375;
p.buf[3350 as i32]=-0.01682916688446007;
p.buf[3351 as i32]=0.12445999719112746;
p.buf[3352 as i32]=0.014247328383812683;
p.buf[3353 as i32]=-0.17360733650652294;
p.buf[3354 as i32]=0.009772317230097935;
p.buf[3355 as i32]=-0.08180929401433382;
p.buf[3356 as i32]=-0.08572472263198051;
p.buf[3357 as i32]=0.10035195806415527;
p.buf[3358 as i32]=-0.17619258201545024;
p.buf[3359 as i32]=-0.024457371489482457;
p.buf[3360 as i32]=0.03362483255165052;
p.buf[3361 as i32]=0.026266023951422798;
p.buf[3362 as i32]=-0.09016697740011924;
p.buf[3363 as i32]=-0.01417912651818582;
p.buf[3364 as i32]=0.09698618018648333;
p.buf[3365 as i32]=0.10387148556573259;
p.buf[3366 as i32]=-0.03999914763185246;
p.buf[3367 as i32]=0.04242653368982122;
p.buf[3368 as i32]=0.046723292881770184;
p.buf[3369 as i32]=-0.03914577064750486;
p.buf[3370 as i32]=0.10544333612127216;
p.buf[3371 as i32]=-0.15597265506809635;
p.buf[3372 as i32]=-0.15289906049361288;
p.buf[3373 as i32]=-0.10651633672723053;
p.buf[3374 as i32]=-0.0714920207575739;
p.buf[3375 as i32]=0.06333503631349698;
p.buf[3376 as i32]=-0.022498641192029545;
p.buf[3377 as i32]=0.12925940179871753;
p.buf[3378 as i32]=-0.06710112975550064;
p.buf[3379 as i32]=-0.1105872796216433;
p.buf[3380 as i32]=-0.05191363959329238;
p.buf[3381 as i32]=-0.07234483661087619;
p.buf[3382 as i32]=0.2157455067263927;
p.buf[3383 as i32]=0.0853316964446217;
p.buf[3384 as i32]=-0.08438659166359562;
p.buf[3385 as i32]=-0.019029968880291823;
p.buf[3386 as i32]=-0.04191479079912016;
p.buf[3387 as i32]=-0.10014081371439133;
p.buf[3388 as i32]=-0.023177961450242052;
p.buf[3389 as i32]=-0.05141388938816737;
p.buf[3390 as i32]=-0.08317228606251359;
p.buf[3391 as i32]=-0.03859724922233818;
p.buf[3392 as i32]=-0.016290225562223724;
p.buf[3393 as i32]=-0.09655807421091103;
p.buf[3394 as i32]=0.04084984652618172;
p.buf[3395 as i32]=-0.0543992849153866;
p.buf[3396 as i32]=0.0673549777118752;
p.buf[3397 as i32]=-0.023495380140371523;
p.buf[3398 as i32]=0.006487032415685045;
p.buf[3399 as i32]=-0.026756408850320195;
p.buf[3400 as i32]=-0.04365047905326969;
p.buf[3401 as i32]=0.06898356734559263;
p.buf[3402 as i32]=-0.08663093298108535;
p.buf[3403 as i32]=-0.024563210691162483;
p.buf[3404 as i32]=0.021604327916640475;
p.buf[3405 as i32]=-0.08809007224635669;
p.buf[3406 as i32]=-0.12748384521504255;
p.buf[3407 as i32]=0.14147271361358857;
p.buf[3408 as i32]=0.061492089186828955;
p.buf[3409 as i32]=-0.035346778515566946;
p.buf[3410 as i32]=-0.035013271768584944;
p.buf[3411 as i32]=-0.02022891999345347;
p.buf[3412 as i32]=-0.10533455957175884;
p.buf[3413 as i32]=-0.11155783628088797;
p.buf[3414 as i32]=0.0326255964506468;
p.buf[3415 as i32]=0.055452592967221076;
p.buf[3416 as i32]=0.06470076452188342;
p.buf[3417 as i32]=-0.01591628507381888;
p.buf[3418 as i32]=0.03216986543354791;
p.buf[3419 as i32]=0.003986752321225491;
p.buf[3420 as i32]=-0.018179223080558454;
p.buf[3421 as i32]=0.006075207545173671;
p.buf[3422 as i32]=0.01608095310784961;
p.buf[3423 as i32]=-0.00226245877103611;
p.buf[3424 as i32]=-0.09935709280701861;
p.buf[3425 as i32]=0.0200431062741949;
p.buf[3426 as i32]=-0.041887182409517616;
p.buf[3427 as i32]=0.04002915659588717;
p.buf[3428 as i32]=-0.0005987700299806089;
p.buf[3429 as i32]=-0.11431576031481468;
p.buf[3430 as i32]=0.021142818685274477;
p.buf[3431 as i32]=0.05907528179288724;
p.buf[3432 as i32]=0.10198000144537261;
p.buf[3433 as i32]=0.0014568604639237923;
p.buf[3434 as i32]=-0.12327132563707968;
p.buf[3435 as i32]=-0.0159974069291636;
p.buf[3436 as i32]=0.03777142270911366;
p.buf[3437 as i32]=-0.03131371674746442;
p.buf[3438 as i32]=-0.12087088550952133;
p.buf[3439 as i32]=-0.07752932003386265;
p.buf[3440 as i32]=-0.11539434606519103;
p.buf[3441 as i32]=-0.16131510275637953;
p.buf[3442 as i32]=0.004982087219700864;
p.buf[3443 as i32]=-0.058336019223124556;
p.buf[3444 as i32]=0.10951786716158587;
p.buf[3445 as i32]=-0.010506547827048301;
p.buf[3446 as i32]=0.023198350217743472;
p.buf[3447 as i32]=0.04320679528563747;
p.buf[3448 as i32]=-0.14374718147562424;
p.buf[3449 as i32]=-0.01704659823486049;
p.buf[3450 as i32]=0.044892291026881234;
p.buf[3451 as i32]=0.12629612518647473;
p.buf[3452 as i32]=0.133664394592778;
p.buf[3453 as i32]=0.05076334635017376;
p.buf[3454 as i32]=-0.05391342820238564;
p.buf[3455 as i32]=-0.029137729487542695;
p.buf[3456 as i32]=0.2115040400445926;
p.buf[3457 as i32]=0.005905214989458158;
p.buf[3458 as i32]=0.0006218402654902772;
p.buf[3459 as i32]=-0.037485635398769965;
p.buf[3460 as i32]=0.013715575758513347;
p.buf[3461 as i32]=0.002289663102681205;
p.buf[3462 as i32]=-0.050914002597122275;
p.buf[3463 as i32]=0.08291280609596755;
p.buf[3464 as i32]=-0.14760090902015308;
p.buf[3465 as i32]=-0.11246728182790984;
p.buf[3466 as i32]=0.09266671122310195;
p.buf[3467 as i32]=0.09758001671640856;
p.buf[3468 as i32]=-0.051002037054129125;
p.buf[3469 as i32]=0.0028695214954800757;
p.buf[3470 as i32]=-0.07681675110767412;
p.buf[3471 as i32]=0.12506000565511166;
p.buf[3472 as i32]=0.07712984228956357;
p.buf[3473 as i32]=-0.18975733897002348;
p.buf[3474 as i32]=0.05003071195012377;
p.buf[3475 as i32]=0.033691266110606216;
p.buf[3476 as i32]=0.04249282047722694;
p.buf[3477 as i32]=-0.030043232482805226;
p.buf[3478 as i32]=-0.10575912118992101;
p.buf[3479 as i32]=-0.020264086407360275;
p.buf[3480 as i32]=0.01926690542533835;
p.buf[3481 as i32]=0.0433214870745196;
p.buf[3482 as i32]=-0.09181514560966168;
p.buf[3483 as i32]=0.001521227519280097;
p.buf[3484 as i32]=-0.04511941858800068;
p.buf[3485 as i32]=0.052393626849131375;
p.buf[3486 as i32]=0.08210251838568358;
p.buf[3487 as i32]=-0.11712734553101517;
p.buf[3488 as i32]=-0.04067903983170979;
p.buf[3489 as i32]=0.08233411408372875;
p.buf[3490 as i32]=0.09856051762000177;
p.buf[3491 as i32]=0.05721713058143383;
p.buf[3492 as i32]=-0.0959812676227187;
p.buf[3493 as i32]=0.10286098363751016;
p.buf[3494 as i32]=-0.04247581090128967;
p.buf[3495 as i32]=-0.059240989628077986;
p.buf[3496 as i32]=0.033366557889298654;
p.buf[3497 as i32]=-0.13986964316228762;
p.buf[3498 as i32]=0.036915714987949766;
p.buf[3499 as i32]=0.04334072857226309;
p.buf[3500 as i32]=0.05619959924896365;
p.buf[3501 as i32]=0.105656740391967;
p.buf[3502 as i32]=0.0904661191016253;
p.buf[3503 as i32]=-0.14919543525156398;
p.buf[3504 as i32]=-0.0037891243863174906;
p.buf[3505 as i32]=-0.07595090295260933;
p.buf[3506 as i32]=0.02686828333854046;
p.buf[3507 as i32]=0.008030963188123972;
p.buf[3508 as i32]=0.06638254709582711;
p.buf[3509 as i32]=-0.0015770529575027743;
p.buf[3510 as i32]=-0.011551598552140148;
p.buf[3511 as i32]=0.0760548920093636;
p.buf[3512 as i32]=-0.09262984901577052;
p.buf[3513 as i32]=-0.0102376336033814;
p.buf[3514 as i32]=0.08577100236048614;
p.buf[3515 as i32]=-0.0784377219295188;
p.buf[3516 as i32]=0.03015487021348425;
p.buf[3517 as i32]=0.028831592125979102;
p.buf[3518 as i32]=0.07662985484961853;
p.buf[3519 as i32]=-0.05593498084097528;
p.buf[3520 as i32]=0.06555509007646385;
p.buf[3521 as i32]=-0.03204495336459369;
p.buf[3522 as i32]=0.051182540383296414;
p.buf[3523 as i32]=0.06289694986616128;
p.buf[3524 as i32]=0.12174359982317522;
p.buf[3525 as i32]=-0.0285947019131515;
p.buf[3526 as i32]=0.03684595303546299;
p.buf[3527 as i32]=-0.007429121062903577;
p.buf[3528 as i32]=-0.054416928037734465;
p.buf[3529 as i32]=0.07489301674389835;
p.buf[3530 as i32]=0.04430300373110142;
p.buf[3531 as i32]=-0.04652840285150894;
p.buf[3532 as i32]=0.1010407645447633;
p.buf[3533 as i32]=0.024471463630716055;
p.buf[3534 as i32]=-0.030104342531575276;
p.buf[3535 as i32]=0.04721081867959878;
p.buf[3536 as i32]=0.01463463766574513;
p.buf[3537 as i32]=-0.02923665490778448;
p.buf[3538 as i32]=0.02607528638496557;
p.buf[3539 as i32]=0.0008208671730890213;
p.buf[3540 as i32]=-0.0519711263829446;
p.buf[3541 as i32]=0.013438057237128499;
p.buf[3542 as i32]=-0.06814754459531026;
p.buf[3543 as i32]=0.07111140802400241;
p.buf[3544 as i32]=0.010308605271977833;
p.buf[3545 as i32]=-0.09476055007608489;
p.buf[3546 as i32]=0.03679308995434457;
p.buf[3547 as i32]=0.0176813266799181;
p.buf[3548 as i32]=-0.05629571470308434;
p.buf[3549 as i32]=0.020101022052562287;
p.buf[3550 as i32]=-0.03019944694977296;
p.buf[3551 as i32]=0.028411363363538823;
p.buf[3552 as i32]=-0.018744655304718357;
p.buf[3553 as i32]=-0.023638381899946537;
p.buf[3554 as i32]=-0.0486071847886611;
p.buf[3555 as i32]=-0.005102842759278652;
p.buf[3556 as i32]=-0.024026101890102434;
p.buf[3557 as i32]=0.04185283871994379;
p.buf[3558 as i32]=0.19141190981513048;
p.buf[3559 as i32]=-0.023259669041288213;
p.buf[3560 as i32]=-0.09942466059381712;
p.buf[3561 as i32]=0.05539723159391298;
p.buf[3562 as i32]=-0.16448403473913822;
p.buf[3563 as i32]=-0.046922908649891445;
p.buf[3564 as i32]=-0.030986320228305806;
p.buf[3565 as i32]=0.16313871281082712;
p.buf[3566 as i32]=0.0026562669693758465;
p.buf[3567 as i32]=0.07850211371230008;
p.buf[3568 as i32]=-0.051406308995717395;
p.buf[3569 as i32]=0.0374697304773264;
p.buf[3570 as i32]=-0.03157075451909122;
p.buf[3571 as i32]=0.0685018189254392;
p.buf[3572 as i32]=-0.002210955037330367;
p.buf[3573 as i32]=0.002125362602277674;
p.buf[3574 as i32]=0.026806530868660496;
p.buf[3575 as i32]=-0.014782876115229517;
p.buf[3576 as i32]=0.03600156256742605;
p.buf[3577 as i32]=-0.060272953192672285;
p.buf[3578 as i32]=0.05616090229413595;
p.buf[3579 as i32]=-0.047235345643941745;
p.buf[3580 as i32]=-0.002349649871456128;
p.buf[3581 as i32]=-0.05619592251117296;
p.buf[3582 as i32]=0.07605728375552356;
p.buf[3583 as i32]=-0.03709842560417838;
p.buf[3584 as i32]=1.4831489393574855;
p.buf[3585 as i32]=1.5400374195462465;
p.buf[3586 as i32]=1.1682393746155768;
p.buf[3587 as i32]=1.4937504673670137;
p.buf[3588 as i32]=1.143692696779359;
p.buf[3589 as i32]=1.1858023758750864;
p.buf[3590 as i32]=1.1879801557749399;
p.buf[3591 as i32]=1.5215687122442476;
p.buf[3592 as i32]=1.5333673365408993;
p.buf[3593 as i32]=1.4651241672409274;
p.buf[3594 as i32]=1.2648640962705915;
p.buf[3595 as i32]=1.1402900462303789;
p.buf[3596 as i32]=1.4702760953825162;
p.buf[3597 as i32]=1.4263033995664844;
p.buf[3598 as i32]=1.2341730072498662;
p.buf[3599 as i32]=1.4521327970952642;
p.buf[3600 as i32]=-0.008252951016190238;
p.buf[3601 as i32]=0.026393949027416166;
p.buf[3602 as i32]=-0.007416023903204272;
p.buf[3603 as i32]=0.03030812151662085;
p.buf[3604 as i32]=-0.10619787277177994;
p.buf[3605 as i32]=0.00823011525403491;
p.buf[3606 as i32]=-0.12890948702224267;
p.buf[3607 as i32]=0.1419519008744183;
p.buf[3608 as i32]=0.012524605271795806;
p.buf[3609 as i32]=0.03797155416204127;
p.buf[3610 as i32]=-0.055136702065045264;
p.buf[3611 as i32]=0.06595158933071035;
p.buf[3612 as i32]=-0.07313145354998443;
p.buf[3613 as i32]=-0.013280913458116102;
p.buf[3614 as i32]=-0.03912800385005268;
p.buf[3615 as i32]=-0.0009208387960014232;
p.buf[3616 as i32]=-0.0808640302835679;
p.buf[3617 as i32]=-0.05945686193591461;
p.buf[3618 as i32]=-0.015608111930696054;
p.buf[3619 as i32]=-0.05153807253800081;
p.buf[3620 as i32]=0.19294907111905577;
p.buf[3621 as i32]=0.05368466505678745;
p.buf[3622 as i32]=0.04559272063350979;
p.buf[3623 as i32]=-0.047623222161242686;
p.buf[3624 as i32]=0.017214239189710698;
p.buf[3625 as i32]=-0.050206068185568394;
p.buf[3626 as i32]=0.014317278478467081;
p.buf[3627 as i32]=0.013721597350530114;
p.buf[3628 as i32]=0.013289691463791357;
p.buf[3629 as i32]=0.15536957610608643;
p.buf[3630 as i32]=0.08666904123212428;
p.buf[3631 as i32]=0.08103097301716419;
p.buf[3632 as i32]=-0.0026006720664867662;
p.buf[3633 as i32]=0.04006638006177522;
p.buf[3634 as i32]=0.05422222260956976;
p.buf[3635 as i32]=-0.022209036566841832;
p.buf[3636 as i32]=0.12963137495715268;
p.buf[3637 as i32]=-0.05160405546372052;
p.buf[3638 as i32]=0.09449348358349105;
p.buf[3639 as i32]=-0.10567742375525223;
p.buf[3640 as i32]=0.0686066895136404;
p.buf[3641 as i32]=-0.0510531150066338;
p.buf[3642 as i32]=-0.06460920950978784;
p.buf[3643 as i32]=-0.06767202048442422;
p.buf[3644 as i32]=0.06167054952033759;
p.buf[3645 as i32]=0.10094810130110604;
p.buf[3646 as i32]=0.001042244771739159;
p.buf[3647 as i32]=0.020938618612813643;
p.buf[3648 as i32]=-0.4495968110215937;
p.buf[3649 as i32]=0.5593356313552187;
p.buf[3650 as i32]=-0.3204332111065373;
p.buf[3651 as i32]=0.7487442154279206;
p.buf[3652 as i32]=-0.29810613476425624;
p.buf[3653 as i32]=-0.11709745049492483;
p.buf[3654 as i32]=-0.3733678216674836;
p.buf[3655 as i32]=0.9586949494670042;
p.buf[3656 as i32]=-0.11253061733387655;
p.buf[3657 as i32]=-0.15467654321193677;
p.buf[3658 as i32]=0.14826752225332174;
p.buf[3659 as i32]=0.2605404612473406;
p.buf[3660 as i32]=-0.5859740165742509;
p.buf[3661 as i32]=-0.03341618495373103;
p.buf[3662 as i32]=0.034036652042649114;
p.buf[3663 as i32]=-0.40823501580631916;
p.buf[3664 as i32]=-0.20066183629218529;
p.buf[3665 as i32]=0.5070582843236344;
p.buf[3666 as i32]=-0.20779030763911044;
p.buf[3667 as i32]=0.37902576125248144;
p.buf[3668 as i32]=-0.18471185905476525;
p.buf[3669 as i32]=-0.02850933050697745;
p.buf[3670 as i32]=0.1987909546549565;
p.buf[3671 as i32]=-0.4924388134711877;
p.buf[3672 as i32]=0.32887231529303407;
p.buf[3673 as i32]=0.2627559481223287;
p.buf[3674 as i32]=0.8937065357018408;
p.buf[3675 as i32]=0.06798685220131236;
p.buf[3676 as i32]=-0.08564580145485856;
p.buf[3677 as i32]=-0.8992303233943365;
p.buf[3678 as i32]=-0.05321657231092512;
p.buf[3679 as i32]=-0.30449651633760955;
p.buf[3680 as i32]=0.36399709824074006;
p.buf[3681 as i32]=-0.4461416699134227;
p.buf[3682 as i32]=-0.10800858887139854;
p.buf[3683 as i32]=-0.033156049336301376;
p.buf[3684 as i32]=0.11675114136503448;
p.buf[3685 as i32]=-0.08543105705609201;
p.buf[3686 as i32]=0.13266671496910074;
p.buf[3687 as i32]=0.008937218864751831;
p.buf[3688 as i32]=-0.048297874900924805;
p.buf[3689 as i32]=-0.045102782682171404;
p.buf[3690 as i32]=-0.09522956983882454;
p.buf[3691 as i32]=-0.0512140834215069;
p.buf[3692 as i32]=0.13923327881466335;
p.buf[3693 as i32]=-0.3003850540457364;
p.buf[3694 as i32]=0.10507722472142461;
p.buf[3695 as i32]=0.07268472330720262;
p.buf[3696 as i32]=0.27896803121510044;
p.buf[3697 as i32]=-0.1445758970903556;
p.buf[3698 as i32]=0.007434400761191543;
p.buf[3699 as i32]=-0.007481124974862678;
p.buf[3700 as i32]=0.09834593066317034;
p.buf[3701 as i32]=-0.1603117329863538;
p.buf[3702 as i32]=0.2196692982882123;
p.buf[3703 as i32]=0.14119913499852144;
p.buf[3704 as i32]=-0.25061600984844723;
p.buf[3705 as i32]=-0.4005693534726845;
p.buf[3706 as i32]=-0.10747404765114316;
p.buf[3707 as i32]=-0.05982413133231928;
p.buf[3708 as i32]=0.13366983312540168;
p.buf[3709 as i32]=0.20610969335896787;
p.buf[3710 as i32]=0.11416143976814819;
p.buf[3711 as i32]=0.02928006026009465;
p.buf[3712 as i32]=0.3761356750720388;
p.buf[3713 as i32]=-0.3990511470562273;
p.buf[3714 as i32]=-0.30581690814038215;
p.buf[3715 as i32]=0.18628955312026355;
p.buf[3716 as i32]=0.12987030385737947;
p.buf[3717 as i32]=-0.0038820399425680214;
p.buf[3718 as i32]=0.057773003653608046;
p.buf[3719 as i32]=0.16928876066239115;
p.buf[3720 as i32]=-0.19275214390115822;
p.buf[3721 as i32]=0.09156675451798935;
p.buf[3722 as i32]=-0.19845830920414817;
p.buf[3723 as i32]=0.059337124264714325;
p.buf[3724 as i32]=0.04033089151402571;
p.buf[3725 as i32]=-0.42831721921519045;
p.buf[3726 as i32]=-0.1538865956634374;
p.buf[3727 as i32]=0.16082008445879653;
p.buf[3728 as i32]=-0.14443998468605948;
p.buf[3729 as i32]=0.38147142426437974;
p.buf[3730 as i32]=0.15198638094845682;
p.buf[3731 as i32]=0.28627673353946087;
p.buf[3732 as i32]=0.054210733394173136;
p.buf[3733 as i32]=-0.2863890354197503;
p.buf[3734 as i32]=0.03977340959673738;
p.buf[3735 as i32]=-0.08435881932898848;
p.buf[3736 as i32]=-0.12614521891220104;
p.buf[3737 as i32]=-0.49853675731845903;
p.buf[3738 as i32]=0.12114151168088196;
p.buf[3739 as i32]=-0.25089154557509014;
p.buf[3740 as i32]=0.14224953911551194;
p.buf[3741 as i32]=0.026716598862042206;
p.buf[3742 as i32]=0.51613677445421;
p.buf[3743 as i32]=-0.16801845447634903;
p.buf[3744 as i32]=0.34270981524722377;
p.buf[3745 as i32]=0.2186357919887097;
p.buf[3746 as i32]=0.09213092495691076;
p.buf[3747 as i32]=-0.3600980245492265;
p.buf[3748 as i32]=-0.13392931875176728;
p.buf[3749 as i32]=-0.10313014839568083;
p.buf[3750 as i32]=-0.10190185371810641;
p.buf[3751 as i32]=0.5603843189132313;
p.buf[3752 as i32]=-0.539758499025727;
p.buf[3753 as i32]=0.31645497552727386;
p.buf[3754 as i32]=-0.24645607531335934;
p.buf[3755 as i32]=0.10807513663528806;
p.buf[3756 as i32]=0.009401671425102218;
p.buf[3757 as i32]=-0.22931159730359815;
p.buf[3758 as i32]=-0.010641523034706446;
p.buf[3759 as i32]=-0.06264687453807607;
p.buf[3760 as i32]=0.14418008178224587;
p.buf[3761 as i32]=-0.36145555714323346;
p.buf[3762 as i32]=0.021590067836300273;
p.buf[3763 as i32]=-0.07724398680992699;
p.buf[3764 as i32]=0.02227284097456173;
p.buf[3765 as i32]=0.021325405591238113;
p.buf[3766 as i32]=0.025617922540973538;
p.buf[3767 as i32]=-0.4417423585278987;
p.buf[3768 as i32]=0.303732731731132;
p.buf[3769 as i32]=-0.09351309264727978;
p.buf[3770 as i32]=-0.13328234437687697;
p.buf[3771 as i32]=0.055427251769560475;
p.buf[3772 as i32]=-0.23329692153744838;
p.buf[3773 as i32]=0.10995172510479147;
p.buf[3774 as i32]=0.10846493543544215;
p.buf[3775 as i32]=0.44757504274402765;
p.buf[3776 as i32]=-0.21117028114441116;
p.buf[3777 as i32]=0.0076316826468998036;
p.buf[3778 as i32]=0.07341831495672939;
p.buf[3779 as i32]=0.05541343871750189;
p.buf[3780 as i32]=0.14769318753437913;
p.buf[3781 as i32]=-0.15414032994203417;
p.buf[3782 as i32]=-0.0061214535997598275;
p.buf[3783 as i32]=-0.11256953154311225;
p.buf[3784 as i32]=0.05594445951632401;
p.buf[3785 as i32]=-0.2268976484943708;
p.buf[3786 as i32]=-0.06529998953567936;
p.buf[3787 as i32]=0.08293512495951437;
p.buf[3788 as i32]=-0.19585053708789973;
p.buf[3789 as i32]=0.41426246982814324;
p.buf[3790 as i32]=0.12718176142097554;
p.buf[3791 as i32]=0.23835512513910415;
p.buf[3792 as i32]=-0.06445770144150953;
p.buf[3793 as i32]=-0.3483142440258519;
p.buf[3794 as i32]=-0.03933841466887608;
p.buf[3795 as i32]=0.2549689075990746;
p.buf[3796 as i32]=-0.033812075375445845;
p.buf[3797 as i32]=0.0967055262962922;
p.buf[3798 as i32]=-0.2215453840576874;
p.buf[3799 as i32]=-0.21716046818006107;
p.buf[3800 as i32]=0.4156958799489266;
p.buf[3801 as i32]=0.040127395142952944;
p.buf[3802 as i32]=-0.09734104043713512;
p.buf[3803 as i32]=0.18477762032942752;
p.buf[3804 as i32]=-0.2380543569551525;
p.buf[3805 as i32]=0.18387049595588373;
p.buf[3806 as i32]=-0.1650435848938172;
p.buf[3807 as i32]=0.5841060462948254;
p.buf[3808 as i32]=-0.11249470219804432;
p.buf[3809 as i32]=0.06868191521238311;
p.buf[3810 as i32]=0.1138020938770649;
p.buf[3811 as i32]=0.1459245856448158;
p.buf[3812 as i32]=0.06037013949772285;
p.buf[3813 as i32]=-0.24637248769273698;
p.buf[3814 as i32]=0.11205297250065475;
p.buf[3815 as i32]=-0.041277851643990275;
p.buf[3816 as i32]=-0.1472935426224186;
p.buf[3817 as i32]=-0.32508909095536487;
p.buf[3818 as i32]=0.0056816280960886555;
p.buf[3819 as i32]=-0.21018198940364807;
p.buf[3820 as i32]=0.07066469395567444;
p.buf[3821 as i32]=0.12737241454972942;
p.buf[3822 as i32]=0.2532247974771109;
p.buf[3823 as i32]=-0.09889820551621609;
p.buf[3824 as i32]=-0.35238349542288694;
p.buf[3825 as i32]=0.1826216729670295;
p.buf[3826 as i32]=0.2281101207057563;
p.buf[3827 as i32]=-0.26012413910972987;
p.buf[3828 as i32]=-0.31068921745788747;
p.buf[3829 as i32]=0.17642838027117286;
p.buf[3830 as i32]=-0.2775587002130271;
p.buf[3831 as i32]=-0.1481964252867542;
p.buf[3832 as i32]=0.4875597198364927;
p.buf[3833 as i32]=0.28527185356128504;
p.buf[3834 as i32]=-0.10633048143531182;
p.buf[3835 as i32]=0.17854269424153876;
p.buf[3836 as i32]=-0.4916403919553419;
p.buf[3837 as i32]=0.32535671036771924;
p.buf[3838 as i32]=-0.24325293952486365;
p.buf[3839 as i32]=0.11449965210322371;
p.buf[3840 as i32]=0.4991199991550284;
p.buf[3841 as i32]=0.20851643766551037;
p.buf[3842 as i32]=0.19125818588734475;
p.buf[3843 as i32]=-0.5110181604862403;
p.buf[3844 as i32]=-0.09428890716388345;
p.buf[3845 as i32]=-0.11105019191777708;
p.buf[3846 as i32]=-0.05002931572751214;
p.buf[3847 as i32]=0.6386438804919791;
p.buf[3848 as i32]=-0.6557269247604004;
p.buf[3849 as i32]=0.30543355627095853;
p.buf[3850 as i32]=-0.31181100385228727;
p.buf[3851 as i32]=0.10394591371685316;
p.buf[3852 as i32]=0.0686815858460944;
p.buf[3853 as i32]=-0.17167196789090858;
p.buf[3854 as i32]=0.050337920543344475;
p.buf[3855 as i32]=-0.11157013659653502;
p.buf[3856 as i32]=0.42983330215315635;
p.buf[3857 as i32]=-0.3679282197799729;
p.buf[3858 as i32]=-0.1075558983030347;
p.buf[3859 as i32]=0.051067725741109835;
p.buf[3860 as i32]=0.0964980430469259;
p.buf[3861 as i32]=-0.03845663224161371;
p.buf[3862 as i32]=0.21738980491079163;
p.buf[3863 as i32]=-0.05493186601335156;
p.buf[3864 as i32]=-0.0006309568398467171;
p.buf[3865 as i32]=-0.07080703732992336;
p.buf[3866 as i32]=-0.026464881277580378;
p.buf[3867 as i32]=-0.04030332215660353;
p.buf[3868 as i32]=0.16725091152412777;
p.buf[3869 as i32]=-0.21939149927907806;
p.buf[3870 as i32]=-0.010197495683075868;
p.buf[3871 as i32]=0.020937522453749143;
p.buf[3872 as i32]=0.18110167711577346;
p.buf[3873 as i32]=-0.03217805672813211;
p.buf[3874 as i32]=0.06360511771728598;
p.buf[3875 as i32]=0.12455351718438451;
p.buf[3876 as i32]=0.11531474650468117;
p.buf[3877 as i32]=-0.2518111888825822;
p.buf[3878 as i32]=0.22699400476656256;
p.buf[3879 as i32]=0.20300519268672113;
p.buf[3880 as i32]=-0.39451330675721313;
p.buf[3881 as i32]=-0.4195006072338406;
p.buf[3882 as i32]=-0.19459070331377454;
p.buf[3883 as i32]=-0.09891341539503118;
p.buf[3884 as i32]=0.05709127559493887;
p.buf[3885 as i32]=0.013052369073413101;
p.buf[3886 as i32]=0.047254248545089896;
p.buf[3887 as i32]=0.006414976653526757;
p.buf[3888 as i32]=0.3561651720019564;
p.buf[3889 as i32]=-0.5140300254821462;
p.buf[3890 as i32]=-0.33463341853361633;
p.buf[3891 as i32]=0.12750596625471247;
p.buf[3892 as i32]=0.10176321396514097;
p.buf[3893 as i32]=-0.06949308632360857;
p.buf[3894 as i32]=0.0051943718944142524;
p.buf[3895 as i32]=0.1818308773241514;
p.buf[3896 as i32]=-0.16280617858648744;
p.buf[3897 as i32]=0.1894261286786644;
p.buf[3898 as i32]=-0.23275366921769106;
p.buf[3899 as i32]=0.006027645124566718;
p.buf[3900 as i32]=0.14892588420133634;
p.buf[3901 as i32]=-0.3282465267925304;
p.buf[3902 as i32]=-0.11695681429059589;
p.buf[3903 as i32]=0.21248847197451992;
p.buf[3904 as i32]=-0.39342151918698;
p.buf[3905 as i32]=0.2600515485651824;
p.buf[3906 as i32]=0.28395062541805766;
p.buf[3907 as i32]=-0.4252818632727212;
p.buf[3908 as i32]=-0.3189148874579343;
p.buf[3909 as i32]=0.24026844971277198;
p.buf[3910 as i32]=-0.28241474104876524;
p.buf[3911 as i32]=0.008292715397704018;
p.buf[3912 as i32]=0.608400397423643;
p.buf[3913 as i32]=0.31068087868492944;
p.buf[3914 as i32]=-0.12514124952690456;
p.buf[3915 as i32]=0.2303569066266782;
p.buf[3916 as i32]=-0.47465261905606904;
p.buf[3917 as i32]=0.515939376969123;
p.buf[3918 as i32]=-0.25260906476184114;
p.buf[3919 as i32]=0.06453885504193589;
p.buf[3920 as i32]=-0.26113822377634716;
p.buf[3921 as i32]=0.06938117615425579;
p.buf[3922 as i32]=0.07523356974050377;
p.buf[3923 as i32]=-0.3241838851036102;
p.buf[3924 as i32]=-0.2022473535239504;
p.buf[3925 as i32]=0.2786763114683899;
p.buf[3926 as i32]=-0.2399417097126593;
p.buf[3927 as i32]=0.12328452130745314;
p.buf[3928 as i32]=0.010308849239148848;
p.buf[3929 as i32]=0.3514275317016408;
p.buf[3930 as i32]=0.10032131831684003;
p.buf[3931 as i32]=-0.15503367009373326;
p.buf[3932 as i32]=0.4065983081945415;
p.buf[3933 as i32]=0.033122393842377244;
p.buf[3934 as i32]=-0.028829065458892716;
p.buf[3935 as i32]=-0.5157680931376292;
p.buf[3936 as i32]=-0.27827299715557036;
p.buf[3937 as i32]=0.21170873988891858;
p.buf[3938 as i32]=0.07520611305168046;
p.buf[3939 as i32]=-0.2800587621980364;
p.buf[3940 as i32]=-0.1897338166243155;
p.buf[3941 as i32]=0.26913114991942133;
p.buf[3942 as i32]=-0.19630724056971882;
p.buf[3943 as i32]=0.10721511404580321;
p.buf[3944 as i32]=0.04055432628853935;
p.buf[3945 as i32]=0.4033969332661073;
p.buf[3946 as i32]=0.08829865938635424;
p.buf[3947 as i32]=-0.1625929933798549;
p.buf[3948 as i32]=0.43260485105570273;
p.buf[3949 as i32]=-0.013550592226949373;
p.buf[3950 as i32]=0.01194557618667394;
p.buf[3951 as i32]=-0.5011346368922581;
p.buf[3952 as i32]=0.15284052012267432;
p.buf[3953 as i32]=-0.4056912379659867;
p.buf[3954 as i32]=-0.07590270336919104;
p.buf[3955 as i32]=0.04865259754217951;
p.buf[3956 as i32]=-0.03774538011268068;
p.buf[3957 as i32]=-0.026928703197532374;
p.buf[3958 as i32]=-0.12141887523584888;
p.buf[3959 as i32]=-0.5036302427235712;
p.buf[3960 as i32]=0.37091944666421556;
p.buf[3961 as i32]=0.08584933300689875;
p.buf[3962 as i32]=-0.035349319958595866;
p.buf[3963 as i32]=-0.06490160151646909;
p.buf[3964 as i32]=-0.32764308599108966;
p.buf[3965 as i32]=0.009957089644687072;
p.buf[3966 as i32]=0.12646362130969696;
p.buf[3967 as i32]=0.4769289799010761;
p.buf[3968 as i32]=-0.22289415917258282;
p.buf[3969 as i32]=0.011425024042957338;
p.buf[3970 as i32]=0.014141239287645909;
p.buf[3971 as i32]=-0.027210945588146702;
p.buf[3972 as i32]=0.14704950343236667;
p.buf[3973 as i32]=-0.12826099410750025;
p.buf[3974 as i32]=0.07946086302938395;
p.buf[3975 as i32]=-0.20613751743118575;
p.buf[3976 as i32]=0.09318027676304261;
p.buf[3977 as i32]=-0.36368632090014896;
p.buf[3978 as i32]=-0.09126425054570352;
p.buf[3979 as i32]=0.043589733848766576;
p.buf[3980 as i32]=-0.2788190594836574;
p.buf[3981 as i32]=0.3568620934434987;
p.buf[3982 as i32]=0.019990174190152376;
p.buf[3983 as i32]=0.24271101097252662;
p.buf[3984 as i32]=-0.09969264104326753;
p.buf[3985 as i32]=-0.37721642855750936;
p.buf[3986 as i32]=-0.20022032144728938;
p.buf[3987 as i32]=0.21500215361682268;
p.buf[3988 as i32]=-0.003650473342150152;
p.buf[3989 as i32]=0.018782508860428905;
p.buf[3990 as i32]=-0.259051239725201;
p.buf[3991 as i32]=-0.27470329895994705;
p.buf[3992 as i32]=0.33239505526066704;
p.buf[3993 as i32]=0.09281211423102667;
p.buf[3994 as i32]=-0.04654256055100873;
p.buf[3995 as i32]=0.22991434118841064;
p.buf[3996 as i32]=-0.25981160487428057;
p.buf[3997 as i32]=0.04815455751774888;
p.buf[3998 as i32]=-0.22445378898302054;
p.buf[3999 as i32]=0.6580336038514756;
p.buf[4000 as i32]=-0.22851777822365646;
p.buf[4001 as i32]=0.151953007157563;
p.buf[4002 as i32]=0.09140381437685198;
p.buf[4003 as i32]=-0.32199405485858296;
p.buf[4004 as i32]=-0.2165287340726474;
p.buf[4005 as i32]=0.3495334387129645;
p.buf[4006 as i32]=-0.27427216879188493;
p.buf[4007 as i32]=0.18455752253684668;
p.buf[4008 as i32]=0.031935793590491396;
p.buf[4009 as i32]=0.3112698519163018;
p.buf[4010 as i32]=0.09234765036621358;
p.buf[4011 as i32]=-0.14711484016302312;
p.buf[4012 as i32]=0.5830363068420671;
p.buf[4013 as i32]=0.004991591282193623;
p.buf[4014 as i32]=-0.08313528257234912;
p.buf[4015 as i32]=-0.4990444926009958;
p.buf[4016 as i32]=0.532542098392679;
p.buf[4017 as i32]=-0.4295875524399603;
p.buf[4018 as i32]=-0.1431955845215579;
p.buf[4019 as i32]=0.011495490060666214;
p.buf[4020 as i32]=0.1714969655671304;
p.buf[4021 as i32]=0.0365290096743804;
p.buf[4022 as i32]=0.15678729577919762;
p.buf[4023 as i32]=0.013589084695467695;
p.buf[4024 as i32]=-0.1321041116400922;
p.buf[4025 as i32]=0.0772076414366252;
p.buf[4026 as i32]=-0.09766609910663099;
p.buf[4027 as i32]=-0.1010049403194285;
p.buf[4028 as i32]=0.1825990923612022;
p.buf[4029 as i32]=-0.22108274163815697;
p.buf[4030 as i32]=0.15900515987033043;
p.buf[4031 as i32]=0.13606811934212262;
p.buf[4032 as i32]=0.2116282855319359;
p.buf[4033 as i32]=-0.022043934304236186;
p.buf[4034 as i32]=-0.049617653964608925;
p.buf[4035 as i32]=0.07475698687069278;
p.buf[4036 as i32]=0.17085187187953996;
p.buf[4037 as i32]=-0.12865370417584318;
p.buf[4038 as i32]=0.18806277404932528;
p.buf[4039 as i32]=0.11552875293089247;
p.buf[4040 as i32]=-0.2820527900184053;
p.buf[4041 as i32]=-0.3234280542233627;
p.buf[4042 as i32]=-0.20016309822599693;
p.buf[4043 as i32]=-0.09653947923622978;
p.buf[4044 as i32]=0.1092910502304268;
p.buf[4045 as i32]=0.18487090361693753;
p.buf[4046 as i32]=0.02884717842467098;
p.buf[4047 as i32]=0.01696527027905875;
p.buf[4048 as i32]=0.47115482899116984;
p.buf[4049 as i32]=-0.5461207901420316;
p.buf[4050 as i32]=-0.3051849079396154;
p.buf[4051 as i32]=0.15446632182040024;
p.buf[4052 as i32]=0.15547927086491994;
p.buf[4053 as i32]=-0.006039777492035464;
p.buf[4054 as i32]=0.049940673451137216;
p.buf[4055 as i32]=0.16784365255746977;
p.buf[4056 as i32]=-0.07119195867703099;
p.buf[4057 as i32]=0.22540553715675496;
p.buf[4058 as i32]=-0.17919836669067896;
p.buf[4059 as i32]=0.10033927691972808;
p.buf[4060 as i32]=0.20522464850787994;
p.buf[4061 as i32]=-0.32456650052385877;
p.buf[4062 as i32]=-0.12530007426631504;
p.buf[4063 as i32]=0.20891024082382167;
p.buf[4064 as i32]=-0.2767132256205196;
p.buf[4065 as i32]=0.10817500157033641;
p.buf[4066 as i32]=0.08138687726862887;
p.buf[4067 as i32]=-0.4289900472702844;
p.buf[4068 as i32]=-0.11476868617353805;
p.buf[4069 as i32]=0.35298854588754813;
p.buf[4070 as i32]=-0.14916747225127874;
p.buf[4071 as i32]=0.08353250226324621;
p.buf[4072 as i32]=0.04103432354419084;
p.buf[4073 as i32]=0.3207090122514931;
p.buf[4074 as i32]=0.08685861447398674;
p.buf[4075 as i32]=-0.21929765341663515;
p.buf[4076 as i32]=0.5086792118061155;
p.buf[4077 as i32]=0.0586203324406709;
p.buf[4078 as i32]=-0.06398013824186513;
p.buf[4079 as i32]=-0.4531313190001712;
p.buf[4080 as i32]=-0.2720249095183387;
p.buf[4081 as i32]=0.008051089247141032;
p.buf[4082 as i32]=0.05143206913954721;
p.buf[4083 as i32]=0.1704424582949746;
p.buf[4084 as i32]=0.11383512921209595;
p.buf[4085 as i32]=-0.13736512028880055;
p.buf[4086 as i32]=0.2182612021217371;
p.buf[4087 as i32]=-0.06744248836439388;
p.buf[4088 as i32]=-0.003645063865247272;
p.buf[4089 as i32]=-0.2671791894114711;
p.buf[4090 as i32]=0.024093861873638295;
p.buf[4091 as i32]=-0.18506039943171831;
p.buf[4092 as i32]=0.15095724012783804;
p.buf[4093 as i32]=0.09672242191288785;
p.buf[4094 as i32]=0.11927438548221811;
p.buf[4095 as i32]=0.08475524500660751;
p.buf[4096 as i32]=-0.1986322917505111;
p.buf[4097 as i32]=0.11662926890719844;
p.buf[4098 as i32]=0.050957822835833756;
p.buf[4099 as i32]=0.12403795447695525;
p.buf[4100 as i32]=0.20999796013457783;
p.buf[4101 as i32]=-0.19869416153544944;
p.buf[4102 as i32]=0.09522158069729734;
p.buf[4103 as i32]=-0.1695542032056818;
p.buf[4104 as i32]=-0.1745494134100129;
p.buf[4105 as i32]=-0.40739008725227827;
p.buf[4106 as i32]=0.020949922137277782;
p.buf[4107 as i32]=-0.168641231309385;
p.buf[4108 as i32]=0.12572970190611493;
p.buf[4109 as i32]=0.13166622353458166;
p.buf[4110 as i32]=0.25278322976001083;
p.buf[4111 as i32]=-0.058055981836239605;
p.buf[4112 as i32]=-0.2619320999042527;
p.buf[4113 as i32]=0.20805831204202363;
p.buf[4114 as i32]=0.1136541429001533;
p.buf[4115 as i32]=-0.2917570016074882;
p.buf[4116 as i32]=-0.2530689096220706;
p.buf[4117 as i32]=0.10229882905610023;
p.buf[4118 as i32]=-0.2666292540792064;
p.buf[4119 as i32]=-0.03607207611566945;
p.buf[4120 as i32]=0.4639154807332975;
p.buf[4121 as i32]=0.32488451094042353;
p.buf[4122 as i32]=-0.052885084574267216;
p.buf[4123 as i32]=0.2582467176516526;
p.buf[4124 as i32]=-0.4458536803428863;
p.buf[4125 as i32]=0.31016304130607614;
p.buf[4126 as i32]=-0.2692108228726686;
p.buf[4127 as i32]=0.13441655575366998;
p.buf[4128 as i32]=-0.26145254212238755;
p.buf[4129 as i32]=0.1691869056189546;
p.buf[4130 as i32]=0.06082623420515354;
p.buf[4131 as i32]=-0.3941285697474542;
p.buf[4132 as i32]=-0.1328330234765728;
p.buf[4133 as i32]=0.24073873918038693;
p.buf[4134 as i32]=-0.09214533780823715;
p.buf[4135 as i32]=0.17590005389960395;
p.buf[4136 as i32]=0.002613264260949846;
p.buf[4137 as i32]=0.3777846938571303;
p.buf[4138 as i32]=0.009843390623703816;
p.buf[4139 as i32]=-0.10490326966063657;
p.buf[4140 as i32]=0.39720439193500034;
p.buf[4141 as i32]=0.13547222192127348;
p.buf[4142 as i32]=-0.009177751010375766;
p.buf[4143 as i32]=-0.4384465672703264;
p.buf[4144 as i32]=-0.050334431966332416;
p.buf[4145 as i32]=0.12719521497216277;
p.buf[4146 as i32]=0.17479916883767618;
p.buf[4147 as i32]=0.3492589254318511;
p.buf[4148 as i32]=0.14632774698729037;
p.buf[4149 as i32]=-0.25914477386633994;
p.buf[4150 as i32]=0.10082980866484788;
p.buf[4151 as i32]=-0.10369880996751682;
p.buf[4152 as i32]=-0.08208208975989796;
p.buf[4153 as i32]=-0.4239145465645056;
p.buf[4154 as i32]=-0.03462175064266235;
p.buf[4155 as i32]=-0.1620816080311714;
p.buf[4156 as i32]=0.13196226702072716;
p.buf[4157 as i32]=0.13062566156147842;
p.buf[4158 as i32]=0.3557222763757578;
p.buf[4159 as i32]=-0.06279686058340489;
p.buf[4160 as i32]=-0.07170729041992692;
p.buf[4161 as i32]=0.5130981481216793;
p.buf[4162 as i32]=-0.048484569331383516;
p.buf[4163 as i32]=0.38047414533772994;
p.buf[4164 as i32]=-0.3589266691274737;
p.buf[4165 as i32]=-0.0632169597446637;
p.buf[4166 as i32]=0.17104093265169026;
p.buf[4167 as i32]=-0.3390752329578575;
p.buf[4168 as i32]=0.20258611299451212;
p.buf[4169 as i32]=0.23257408289118567;
p.buf[4170 as i32]=0.8435048979950616;
p.buf[4171 as i32]=0.09033133852985532;
p.buf[4172 as i32]=-0.07166655671184703;
p.buf[4173 as i32]=-0.7356556032274252;
p.buf[4174 as i32]=-0.1861262618601338;
p.buf[4175 as i32]=-0.33658673910668985;
p.buf[4176 as i32]=-0.12504458204479152;
p.buf[4177 as i32]=0.10152265938849574;
p.buf[4178 as i32]=0.022388464875226256;
p.buf[4179 as i32]=0.15014380221885776;
p.buf[4180 as i32]=0.1653423568251534;
p.buf[4181 as i32]=-0.2051700168387479;
p.buf[4182 as i32]=0.1786743790076596;
p.buf[4183 as i32]=-0.07671015943751273;
p.buf[4184 as i32]=-0.1453208401992861;
p.buf[4185 as i32]=-0.2930972594397152;
p.buf[4186 as i32]=0.014102451620937624;
p.buf[4187 as i32]=-0.12031182888962559;
p.buf[4188 as i32]=0.1686034575428397;
p.buf[4189 as i32]=0.13926081393919146;
p.buf[4190 as i32]=0.15992479150579542;
p.buf[4191 as i32]=0.037534865501652845;
p.buf[4192 as i32]=-0.09977140942947506;
p.buf[4193 as i32]=-0.048628492744526734;
p.buf[4194 as i32]=0.006708140036284466;
p.buf[4195 as i32]=-0.11226653927323767;
p.buf[4196 as i32]=0.21143487253924917;
p.buf[4197 as i32]=-0.0002671732727796048;
p.buf[4198 as i32]=0.11869645749422644;
p.buf[4199 as i32]=-0.04629957298294318;
p.buf[4200 as i32]=0.04156439724352174;
p.buf[4201 as i32]=-0.0306973501414566;
p.buf[4202 as i32]=-0.027746618061049326;
p.buf[4203 as i32]=-0.05584546357233967;
p.buf[4204 as i32]=-0.016610475576686694;
p.buf[4205 as i32]=0.08856658613293267;
p.buf[4206 as i32]=-0.031637506763397;
p.buf[4207 as i32]=0.10119782095457566;
p.buf[4208 as i32]=-0.21420708367404268;
p.buf[4209 as i32]=-0.22838257805240578;
p.buf[4210 as i32]=0.17378503136493637;
p.buf[4211 as i32]=0.19474623647079378;
p.buf[4212 as i32]=-0.043492642975927615;
p.buf[4213 as i32]=-0.09752894691700656;
p.buf[4214 as i32]=0.05993204794388939;
p.buf[4215 as i32]=0.09469914586898968;
p.buf[4216 as i32]=0.0747930576914273;
p.buf[4217 as i32]=-0.04889280047489881;
p.buf[4218 as i32]=-0.12479752884505527;
p.buf[4219 as i32]=-0.024758568473826018;
p.buf[4220 as i32]=-0.07352816571256808;
p.buf[4221 as i32]=0.0926333846062145;
p.buf[4222 as i32]=0.022172544434289402;
p.buf[4223 as i32]=-0.040013531117036344;
p.buf[4224 as i32]=-0.042237034092287525;
p.buf[4225 as i32]=0.007195036882475759;
p.buf[4226 as i32]=0.12354843684973693;
p.buf[4227 as i32]=0.08910763053361664;
p.buf[4228 as i32]=0.09165512713269967;
p.buf[4229 as i32]=-0.007194449100026877;
p.buf[4230 as i32]=-0.0945484323675864;
p.buf[4231 as i32]=0.06469406204394709;
p.buf[4232 as i32]=0.12491339684682284;
p.buf[4233 as i32]=-0.050012718842793916;
p.buf[4234 as i32]=-0.10273668197368495;
p.buf[4235 as i32]=0.05594235303448735;
p.buf[4236 as i32]=0.11842639269881544;
p.buf[4237 as i32]=-0.13173008962658675;
p.buf[4238 as i32]=-0.03625977156677307;
p.buf[4239 as i32]=0.05760639522009351;
p.buf[4240 as i32]=0.06231599234657755;
p.buf[4241 as i32]=-0.03386400167492383;
p.buf[4242 as i32]=0.19531597909175824;
p.buf[4243 as i32]=-0.0873055443135987;
p.buf[4244 as i32]=-0.22199168126054256;
}

fn argmax_logits(c: TFCache&, pos:i64, vocab:i64) -> i64 {
    var bi:i64=0; var bv:f64=-1000000000.0;
    for j in 0..vocab { let lv=c.buf[(c.o_logits+pos*vocab+j) as i32]; if lv>bv { bv=lv; bi=j; } }
    return bi;
}
fn main() {
    let cfg = TFConfig { vocab:37, seq:48, d_model:16, n_heads:2, d_ff:32 };
    var p = tf_init_params(cfg, 42);
    load_ckpt(p);
    var tokens:i64[>..]=[];
tokens.push(3);
tokens.push(14);
tokens.push(32);
tokens.push(3);
tokens.push(17);
tokens.push(2);
    let c,ok = tf_forward(tokens, tokens.len as i64, cfg, p);
    print("ok=", ok);
    print("pred=", argmax_logits(c, (tokens.len as i64)-1, 37));
    for step in 0..4 {
        let cg,okg = tf_forward(tokens, tokens.len as i64, cfg, p);
        let nx = argmax_logits(cg, (tokens.len as i64)-1, 37);
        print("gen.", step, "=", nx);
        tokens.push(nx);
    }
    print("GEN_DONE");
}
