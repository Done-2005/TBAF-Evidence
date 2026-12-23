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
p.buf[48 as i32]=-0.0032672382891178135;
p.buf[49 as i32]=-0.061088074650615456;
p.buf[50 as i32]=-0.06465105209499598;
p.buf[51 as i32]=0.007883902546018362;
p.buf[52 as i32]=0.04962672628462315;
p.buf[53 as i32]=0.014525000471621752;
p.buf[54 as i32]=0.05406794268637896;
p.buf[55 as i32]=0.020206581335514784;
p.buf[56 as i32]=-0.0469258263707161;
p.buf[57 as i32]=0.015692917350679635;
p.buf[58 as i32]=-0.06499886084347964;
p.buf[59 as i32]=-0.048412184510380034;
p.buf[60 as i32]=-0.05095607377588749;
p.buf[61 as i32]=-0.037035408150404694;
p.buf[62 as i32]=-0.09876768048852683;
p.buf[63 as i32]=0.0676227550022304;
p.buf[64 as i32]=0.11827049916055495;
p.buf[65 as i32]=0.013773197064252481;
p.buf[66 as i32]=0.014419018638044814;
p.buf[67 as i32]=0.048997562726876484;
p.buf[68 as i32]=-0.046237763369264794;
p.buf[69 as i32]=-0.010792000310776038;
p.buf[70 as i32]=0.014596471922267639;
p.buf[71 as i32]=-0.05520603840944601;
p.buf[72 as i32]=-0.05822957765428776;
p.buf[73 as i32]=-0.03517153784704732;
p.buf[74 as i32]=0.021255409909780344;
p.buf[75 as i32]=0.05805844348761849;
p.buf[76 as i32]=0.055601318265103984;
p.buf[77 as i32]=-0.004534127514614306;
p.buf[78 as i32]=0.1106125030723984;
p.buf[79 as i32]=-0.05896260640896507;
p.buf[80 as i32]=0.1381281163786937;
p.buf[81 as i32]=0.14441180083561803;
p.buf[82 as i32]=0.21015349310842393;
p.buf[83 as i32]=0.18091145730042202;
p.buf[84 as i32]=-0.1006515307913248;
p.buf[85 as i32]=-0.012004224640294955;
p.buf[86 as i32]=0.2958762582508248;
p.buf[87 as i32]=0.030023181897139394;
p.buf[88 as i32]=0.1950787245018883;
p.buf[89 as i32]=-0.14249188153413614;
p.buf[90 as i32]=-0.3551637949959984;
p.buf[91 as i32]=-0.3590768327848292;
p.buf[92 as i32]=0.07182235622591386;
p.buf[93 as i32]=-0.12340645350094634;
p.buf[94 as i32]=-0.16344021158257668;
p.buf[95 as i32]=0.21989033851588882;
p.buf[96 as i32]=-0.025899072611978588;
p.buf[97 as i32]=-0.1169722493084259;
p.buf[98 as i32]=0.09774579413294499;
p.buf[99 as i32]=0.07020396720093694;
p.buf[100 as i32]=0.18115097068631092;
p.buf[101 as i32]=0.07208795474356931;
p.buf[102 as i32]=-0.12168898694901137;
p.buf[103 as i32]=0.02545745494817178;
p.buf[104 as i32]=0.10366296034325526;
p.buf[105 as i32]=0.1396481286979949;
p.buf[106 as i32]=0.09132891703727053;
p.buf[107 as i32]=0.007913125557219671;
p.buf[108 as i32]=-0.13215971068362978;
p.buf[109 as i32]=-0.06199893551411851;
p.buf[110 as i32]=-0.2880520522458041;
p.buf[111 as i32]=0.24514789007486507;
p.buf[112 as i32]=0.22676174711878877;
p.buf[113 as i32]=0.16071600631152375;
p.buf[114 as i32]=-0.01978402945262273;
p.buf[115 as i32]=-0.10694840682743649;
p.buf[116 as i32]=0.09289022697924373;
p.buf[117 as i32]=-0.12760775542867173;
p.buf[118 as i32]=0.21591262276389397;
p.buf[119 as i32]=-0.19250144707751024;
p.buf[120 as i32]=-0.025011626151877353;
p.buf[121 as i32]=-0.0864795385098477;
p.buf[122 as i32]=-0.22347378002522972;
p.buf[123 as i32]=0.23797490505701221;
p.buf[124 as i32]=-0.15057091055695032;
p.buf[125 as i32]=-0.022975179776595092;
p.buf[126 as i32]=0.11635438909359197;
p.buf[127 as i32]=-0.07678771776021949;
p.buf[128 as i32]=-0.06285043552345201;
p.buf[129 as i32]=-0.07128106660690764;
p.buf[130 as i32]=-0.053996767799942474;
p.buf[131 as i32]=0.14555184506743407;
p.buf[132 as i32]=-0.06030176937775099;
p.buf[133 as i32]=-0.011662778405589684;
p.buf[134 as i32]=-0.0257577553727185;
p.buf[135 as i32]=0.0203436418131687;
p.buf[136 as i32]=-0.029133854234575325;
p.buf[137 as i32]=-0.0250750353014589;
p.buf[138 as i32]=0.15308755936075893;
p.buf[139 as i32]=-0.033169524580481606;
p.buf[140 as i32]=0.012676649260702876;
p.buf[141 as i32]=0.036252403086318434;
p.buf[142 as i32]=0.04519291899608469;
p.buf[143 as i32]=-0.10141252800431938;
p.buf[144 as i32]=0.03975923859499327;
p.buf[145 as i32]=0.30211383666413705;
p.buf[146 as i32]=0.03155571018847194;
p.buf[147 as i32]=-0.1661157060846128;
p.buf[148 as i32]=-0.010305065026349019;
p.buf[149 as i32]=0.16207468204724074;
p.buf[150 as i32]=-0.2256721289158894;
p.buf[151 as i32]=0.04111013017727574;
p.buf[152 as i32]=0.05879863368463356;
p.buf[153 as i32]=-0.011104589179782104;
p.buf[154 as i32]=-0.019821923173549947;
p.buf[155 as i32]=0.02311207711231746;
p.buf[156 as i32]=-0.30379538848159926;
p.buf[157 as i32]=-0.337818750065693;
p.buf[158 as i32]=0.21054317175599402;
p.buf[159 as i32]=0.025096872922517426;
p.buf[160 as i32]=0.025946679172949783;
p.buf[161 as i32]=-0.17524432025155912;
p.buf[162 as i32]=0.0635547875533223;
p.buf[163 as i32]=0.13889261565261526;
p.buf[164 as i32]=0.17446172715673786;
p.buf[165 as i32]=-0.09920309381390358;
p.buf[166 as i32]=-0.05833077615938345;
p.buf[167 as i32]=-0.19028311029204037;
p.buf[168 as i32]=0.16036040989531947;
p.buf[169 as i32]=-0.008361385587731588;
p.buf[170 as i32]=-0.15644014369481873;
p.buf[171 as i32]=0.09821822566351729;
p.buf[172 as i32]=-0.03436780149421677;
p.buf[173 as i32]=0.09878151379181226;
p.buf[174 as i32]=-0.0032052252566544936;
p.buf[175 as i32]=-0.1448860408003689;
p.buf[176 as i32]=0.14701337465850847;
p.buf[177 as i32]=0.18616092001513984;
p.buf[178 as i32]=-0.04878742302852987;
p.buf[179 as i32]=-0.00844030869221607;
p.buf[180 as i32]=-0.13601609457625588;
p.buf[181 as i32]=-0.0464265915746836;
p.buf[182 as i32]=0.15467795838058437;
p.buf[183 as i32]=-0.07938467993996268;
p.buf[184 as i32]=-0.031011493580174975;
p.buf[185 as i32]=0.02278294091714556;
p.buf[186 as i32]=-0.10494541574755346;
p.buf[187 as i32]=0.207475123026568;
p.buf[188 as i32]=-0.15126356063965588;
p.buf[189 as i32]=0.02022663009541184;
p.buf[190 as i32]=0.20452472732722043;
p.buf[191 as i32]=-0.10256017006780217;
p.buf[192 as i32]=0.0020301832939768898;
p.buf[193 as i32]=0.27194268846632463;
p.buf[194 as i32]=0.149403600104725;
p.buf[195 as i32]=-0.3921399670047503;
p.buf[196 as i32]=-0.2701692154195105;
p.buf[197 as i32]=0.19231602759227115;
p.buf[198 as i32]=-0.007826873760326;
p.buf[199 as i32]=-0.010639352777702461;
p.buf[200 as i32]=0.15020536279604116;
p.buf[201 as i32]=0.4874069738928344;
p.buf[202 as i32]=-0.4039279391031242;
p.buf[203 as i32]=-0.04099563453192781;
p.buf[204 as i32]=0.22719918424173927;
p.buf[205 as i32]=-0.2019626451839265;
p.buf[206 as i32]=-0.2566417441866882;
p.buf[207 as i32]=0.09644843516458973;
p.buf[208 as i32]=-0.05173540774938234;
p.buf[209 as i32]=-0.09697719865327153;
p.buf[210 as i32]=-0.13167138832295508;
p.buf[211 as i32]=0.013230745716374712;
p.buf[212 as i32]=0.11498753148376369;
p.buf[213 as i32]=-0.060485657180619094;
p.buf[214 as i32]=-0.053590766988757234;
p.buf[215 as i32]=0.13054132203722046;
p.buf[216 as i32]=-0.0061506917092003935;
p.buf[217 as i32]=0.003006576002555374;
p.buf[218 as i32]=0.12047587768172517;
p.buf[219 as i32]=-0.1063581506993931;
p.buf[220 as i32]=0.03555007403565953;
p.buf[221 as i32]=0.03941429956790093;
p.buf[222 as i32]=-0.0030230074781103;
p.buf[223 as i32]=0.015522001074495412;
p.buf[224 as i32]=-0.0508814073507995;
p.buf[225 as i32]=-0.08913385442375481;
p.buf[226 as i32]=-0.027717374231294414;
p.buf[227 as i32]=0.06944552746215668;
p.buf[228 as i32]=-0.013995039140453601;
p.buf[229 as i32]=0.05683109669019183;
p.buf[230 as i32]=0.019073571695224986;
p.buf[231 as i32]=0.08737427633257165;
p.buf[232 as i32]=0.027240659532068324;
p.buf[233 as i32]=-0.002763512515590078;
p.buf[234 as i32]=0.01524993558529852;
p.buf[235 as i32]=0.05497340210673736;
p.buf[236 as i32]=-0.0105502162246966;
p.buf[237 as i32]=0.10611448147445052;
p.buf[238 as i32]=0.08405829156413036;
p.buf[239 as i32]=0.07218997996788125;
p.buf[240 as i32]=0.04773643584124092;
p.buf[241 as i32]=0.02680348929033742;
p.buf[242 as i32]=-0.03452873605674071;
p.buf[243 as i32]=0.02394091542509189;
p.buf[244 as i32]=-0.0892687461904185;
p.buf[245 as i32]=-0.015137935824577741;
p.buf[246 as i32]=0.04005567587660367;
p.buf[247 as i32]=-0.10866252737788105;
p.buf[248 as i32]=-0.05057487625118834;
p.buf[249 as i32]=-0.03992163866633889;
p.buf[250 as i32]=0.05175969953432838;
p.buf[251 as i32]=0.08813744656841699;
p.buf[252 as i32]=-0.04592871149540886;
p.buf[253 as i32]=-0.03721995646150599;
p.buf[254 as i32]=0.10604036484793802;
p.buf[255 as i32]=-0.15678818010700316;
p.buf[256 as i32]=-0.03990066455340455;
p.buf[257 as i32]=-0.04962061960575486;
p.buf[258 as i32]=0.05413757634236249;
p.buf[259 as i32]=-0.013867020394932705;
p.buf[260 as i32]=0.09977497303252257;
p.buf[261 as i32]=-0.06534094297732727;
p.buf[262 as i32]=0.04986899783316223;
p.buf[263 as i32]=0.018377781350558935;
p.buf[264 as i32]=0.03957303211562422;
p.buf[265 as i32]=0.04921186244187315;
p.buf[266 as i32]=0.019885755753608115;
p.buf[267 as i32]=-0.01668181023576714;
p.buf[268 as i32]=0.026899511904047622;
p.buf[269 as i32]=0.12157348163896138;
p.buf[270 as i32]=0.07961166869077765;
p.buf[271 as i32]=-0.018246066981989374;
p.buf[272 as i32]=-0.026306680922417506;
p.buf[273 as i32]=-0.0071748720367672955;
p.buf[274 as i32]=-0.063010332165685;
p.buf[275 as i32]=-0.050666570363639286;
p.buf[276 as i32]=0.08433907568914208;
p.buf[277 as i32]=0.007417560488206004;
p.buf[278 as i32]=0.04726263293709999;
p.buf[279 as i32]=0.10446770072530366;
p.buf[280 as i32]=-0.04441711435718246;
p.buf[281 as i32]=-0.05651527631268915;
p.buf[282 as i32]=0.0628480115115764;
p.buf[283 as i32]=0.0236378913090538;
p.buf[284 as i32]=-0.015090439235157266;
p.buf[285 as i32]=-0.004693580991980979;
p.buf[286 as i32]=-0.056819954662488986;
p.buf[287 as i32]=0.06064881536603289;
p.buf[288 as i32]=-0.11392849879168591;
p.buf[289 as i32]=-0.0004804108354163894;
p.buf[290 as i32]=-0.08622545021911643;
p.buf[291 as i32]=-0.008700918883207677;
p.buf[292 as i32]=0.06880889326322281;
p.buf[293 as i32]=-0.0237424079084974;
p.buf[294 as i32]=0.07430034393561097;
p.buf[295 as i32]=0.06648734816719905;
p.buf[296 as i32]=-0.06512646117944948;
p.buf[297 as i32]=0.009047357045849394;
p.buf[298 as i32]=-0.017275668216617534;
p.buf[299 as i32]=-0.020048834262840643;
p.buf[300 as i32]=-0.003672524106823892;
p.buf[301 as i32]=-0.04100887022768194;
p.buf[302 as i32]=-0.09235920992754652;
p.buf[303 as i32]=0.07059873922214926;
p.buf[304 as i32]=0.06133740300256813;
p.buf[305 as i32]=-0.028494050311576844;
p.buf[306 as i32]=-0.07378722088559225;
p.buf[307 as i32]=0.11452091168111439;
p.buf[308 as i32]=-0.054769917625113684;
p.buf[309 as i32]=-0.016585100235189065;
p.buf[310 as i32]=0.03939999313253146;
p.buf[311 as i32]=-0.05523439492285749;
p.buf[312 as i32]=0.03238161113080023;
p.buf[313 as i32]=-0.08751558689767205;
p.buf[314 as i32]=0.17209547410006076;
p.buf[315 as i32]=0.028271881378325106;
p.buf[316 as i32]=0.07740413981680729;
p.buf[317 as i32]=0.015079115574176946;
p.buf[318 as i32]=-0.050563217201473484;
p.buf[319 as i32]=-0.031571188842364886;
p.buf[320 as i32]=-0.10924583265368812;
p.buf[321 as i32]=0.021558653394854216;
p.buf[322 as i32]=-0.10064294105320432;
p.buf[323 as i32]=-0.020478086525734143;
p.buf[324 as i32]=0.10232149550818004;
p.buf[325 as i32]=-0.06153852865249931;
p.buf[326 as i32]=0.08087095696283811;
p.buf[327 as i32]=0.029299472839995656;
p.buf[328 as i32]=-0.030149551356241394;
p.buf[329 as i32]=-0.04790308117803004;
p.buf[330 as i32]=0.028075476921636578;
p.buf[331 as i32]=0.03277185866887631;
p.buf[332 as i32]=0.0851664896813377;
p.buf[333 as i32]=0.003337376936876492;
p.buf[334 as i32]=-0.06689030121443736;
p.buf[335 as i32]=0.08598534240583693;
p.buf[336 as i32]=0.04863834058745151;
p.buf[337 as i32]=-0.10450630290456359;
p.buf[338 as i32]=-0.04893775206236505;
p.buf[339 as i32]=0.07395758441066008;
p.buf[340 as i32]=0.04726874424591396;
p.buf[341 as i32]=-0.09539552256042048;
p.buf[342 as i32]=-0.06814352651157808;
p.buf[343 as i32]=-0.04419588440587458;
p.buf[344 as i32]=-0.04577408134015148;
p.buf[345 as i32]=-0.11829682932685831;
p.buf[346 as i32]=0.07832388350837136;
p.buf[347 as i32]=-0.06643278501262943;
p.buf[348 as i32]=0.041260577220810404;
p.buf[349 as i32]=-0.024842146612754166;
p.buf[350 as i32]=0.057207014363269026;
p.buf[351 as i32]=0.0052216131020261436;
p.buf[352 as i32]=-0.009412490677818531;
p.buf[353 as i32]=-0.06793065412943249;
p.buf[354 as i32]=-0.05402612373115538;
p.buf[355 as i32]=-0.03683263887606461;
p.buf[356 as i32]=0.02864978769209984;
p.buf[357 as i32]=-0.012111478311411404;
p.buf[358 as i32]=-0.0005166416599067906;
p.buf[359 as i32]=-0.058375645166290666;
p.buf[360 as i32]=0.027774838505233962;
p.buf[361 as i32]=0.05978583208116472;
p.buf[362 as i32]=0.13028619082190795;
p.buf[363 as i32]=0.0489169435194506;
p.buf[364 as i32]=0.043195921576742236;
p.buf[365 as i32]=0.11346065255183453;
p.buf[366 as i32]=0.045532089939265684;
p.buf[367 as i32]=0.09523830305305353;
p.buf[368 as i32]=0.02361940939441814;
p.buf[369 as i32]=-0.10684194348933027;
p.buf[370 as i32]=-0.003503410416524976;
p.buf[371 as i32]=0.09611535853185715;
p.buf[372 as i32]=-0.019568808280785537;
p.buf[373 as i32]=-0.009284271998161493;
p.buf[374 as i32]=-0.04836093285806187;
p.buf[375 as i32]=0.09140211335172935;
p.buf[376 as i32]=-0.09680888555293032;
p.buf[377 as i32]=-0.10461561503109115;
p.buf[378 as i32]=-0.050682030165968325;
p.buf[379 as i32]=-0.10275560267023674;
p.buf[380 as i32]=-0.05242742674081328;
p.buf[381 as i32]=0.0807546420734995;
p.buf[382 as i32]=0.07106715252506221;
p.buf[383 as i32]=0.07874758972603269;
p.buf[384 as i32]=0.054403731576405406;
p.buf[385 as i32]=0.008900029587752612;
p.buf[386 as i32]=-0.05189875813034017;
p.buf[387 as i32]=0.058100773113399055;
p.buf[388 as i32]=0.010540058481499314;
p.buf[389 as i32]=0.05499128420947049;
p.buf[390 as i32]=0.03242264297843711;
p.buf[391 as i32]=0.026097974266435408;
p.buf[392 as i32]=-0.018451707682171692;
p.buf[393 as i32]=-0.07408588796383363;
p.buf[394 as i32]=0.0572232614705484;
p.buf[395 as i32]=0.03547133056780035;
p.buf[396 as i32]=-0.021052673652994573;
p.buf[397 as i32]=0.0201103326714479;
p.buf[398 as i32]=-0.05048175689449464;
p.buf[399 as i32]=0.08845230198201186;
p.buf[400 as i32]=-0.004917601249875356;
p.buf[401 as i32]=-0.09502636984872312;
p.buf[402 as i32]=-0.07957069734534325;
p.buf[403 as i32]=0.02892464965441227;
p.buf[404 as i32]=0.03251050019726765;
p.buf[405 as i32]=0.05582336915470396;
p.buf[406 as i32]=0.02265033170003271;
p.buf[407 as i32]=0.036903017721366005;
p.buf[408 as i32]=-0.028055313557049554;
p.buf[409 as i32]=0.009850171792955595;
p.buf[410 as i32]=0.05896130930414415;
p.buf[411 as i32]=-0.006906680282884699;
p.buf[412 as i32]=0.021068495871977583;
p.buf[413 as i32]=0.03250477753485697;
p.buf[414 as i32]=0.09398884397121937;
p.buf[415 as i32]=-0.001444466632352849;
p.buf[416 as i32]=-0.002844327924064241;
p.buf[417 as i32]=0.005208047744549713;
p.buf[418 as i32]=-0.04789564397639889;
p.buf[419 as i32]=0.07414683261347313;
p.buf[420 as i32]=-0.012313733684776954;
p.buf[421 as i32]=0.06164557691830935;
p.buf[422 as i32]=-0.0005182552663196762;
p.buf[423 as i32]=-0.014639968085013829;
p.buf[424 as i32]=-0.05045019873346265;
p.buf[425 as i32]=-0.01678941015601792;
p.buf[426 as i32]=0.07849648779717933;
p.buf[427 as i32]=-0.025720360801247708;
p.buf[428 as i32]=-0.0446139447619816;
p.buf[429 as i32]=0.006811140144434307;
p.buf[430 as i32]=-0.019529272793701452;
p.buf[431 as i32]=0.023651229829737476;
p.buf[432 as i32]=-0.10766511360638;
p.buf[433 as i32]=0.03824826389084728;
p.buf[434 as i32]=-0.10308443270426759;
p.buf[435 as i32]=0.09659379988341181;
p.buf[436 as i32]=0.10355825475567457;
p.buf[437 as i32]=0.04625719160125854;
p.buf[438 as i32]=0.013632183538300147;
p.buf[439 as i32]=0.0403321296079524;
p.buf[440 as i32]=-0.08324798860885689;
p.buf[441 as i32]=0.05350521152189451;
p.buf[442 as i32]=-0.00022042561623244154;
p.buf[443 as i32]=0.021285648767297365;
p.buf[444 as i32]=-0.07219402039351;
p.buf[445 as i32]=0.04373901379873721;
p.buf[446 as i32]=-0.07460447728118506;
p.buf[447 as i32]=-0.08878006368959648;
p.buf[448 as i32]=0.007496771526021852;
p.buf[449 as i32]=-0.011037019301167062;
p.buf[450 as i32]=0.06187245946118213;
p.buf[451 as i32]=-0.07295028894594312;
p.buf[452 as i32]=-0.06814715560178855;
p.buf[453 as i32]=0.03786239456794979;
p.buf[454 as i32]=-0.08068459242726016;
p.buf[455 as i32]=-0.05409896253807516;
p.buf[456 as i32]=-0.08353589306598566;
p.buf[457 as i32]=-0.09450093959846098;
p.buf[458 as i32]=-0.03944166149456874;
p.buf[459 as i32]=-0.08447445441088983;
p.buf[460 as i32]=0.048650467390373764;
p.buf[461 as i32]=0.007124741534372583;
p.buf[462 as i32]=-0.07128447912691055;
p.buf[463 as i32]=0.053268536069797943;
p.buf[464 as i32]=-0.12344344655364593;
p.buf[465 as i32]=-0.08196789147096306;
p.buf[466 as i32]=-0.07102286406408485;
p.buf[467 as i32]=-0.050296908513856764;
p.buf[468 as i32]=0.04407023152409493;
p.buf[469 as i32]=-0.03902317501522084;
p.buf[470 as i32]=-0.03017591867307114;
p.buf[471 as i32]=0.049858001218201844;
p.buf[472 as i32]=-0.03455839620279566;
p.buf[473 as i32]=-0.026759914390482174;
p.buf[474 as i32]=-0.06197705265664048;
p.buf[475 as i32]=0.01769057096089288;
p.buf[476 as i32]=0.05152382014578457;
p.buf[477 as i32]=0.0028859472610443743;
p.buf[478 as i32]=-0.024707536670503388;
p.buf[479 as i32]=-0.024184366064146052;
p.buf[480 as i32]=-0.017978909701521134;
p.buf[481 as i32]=-0.03143889954029662;
p.buf[482 as i32]=-0.07224987217713812;
p.buf[483 as i32]=0.011164416081612167;
p.buf[484 as i32]=0.09306796585608365;
p.buf[485 as i32]=-0.03688611645839871;
p.buf[486 as i32]=0.01116548055052406;
p.buf[487 as i32]=0.12207068635514455;
p.buf[488 as i32]=0.052266767332255666;
p.buf[489 as i32]=0.076162566325702;
p.buf[490 as i32]=0.07877607198259029;
p.buf[491 as i32]=0.01808395099896412;
p.buf[492 as i32]=-0.04285395738940704;
p.buf[493 as i32]=0.09815814760151229;
p.buf[494 as i32]=-0.09172878828984142;
p.buf[495 as i32]=-0.0618281474245617;
p.buf[496 as i32]=-0.008175463490926474;
p.buf[497 as i32]=-0.14595588845789606;
p.buf[498 as i32]=0.008988319687830537;
p.buf[499 as i32]=-0.015374479208637694;
p.buf[500 as i32]=0.07609240081045243;
p.buf[501 as i32]=-0.005378371986277956;
p.buf[502 as i32]=-0.05579038933397151;
p.buf[503 as i32]=0.035729286137191216;
p.buf[504 as i32]=-0.07854329846056401;
p.buf[505 as i32]=0.06694124316445582;
p.buf[506 as i32]=0.04086624519392703;
p.buf[507 as i32]=-0.005880603423641627;
p.buf[508 as i32]=-0.028521850621340727;
p.buf[509 as i32]=0.00947329498179943;
p.buf[510 as i32]=0.056839316994026966;
p.buf[511 as i32]=0.038403602108068764;
p.buf[512 as i32]=-0.08877937760422133;
p.buf[513 as i32]=-0.006961620815189544;
p.buf[514 as i32]=-0.0064897630319590985;
p.buf[515 as i32]=-0.03962638758338893;
p.buf[516 as i32]=0.06949769030066132;
p.buf[517 as i32]=0.03367255387680756;
p.buf[518 as i32]=0.010609669660572118;
p.buf[519 as i32]=0.06594185791859042;
p.buf[520 as i32]=-0.09891316306031071;
p.buf[521 as i32]=-0.047388882372040766;
p.buf[522 as i32]=0.031164799527051885;
p.buf[523 as i32]=0.03508719503159207;
p.buf[524 as i32]=0.012576647803891046;
p.buf[525 as i32]=-0.004793594590700416;
p.buf[526 as i32]=-0.040678995007802636;
p.buf[527 as i32]=0.09000113300487071;
p.buf[528 as i32]=0.030827103853393607;
p.buf[529 as i32]=-0.11712265481171422;
p.buf[530 as i32]=-0.046215959489605746;
p.buf[531 as i32]=0.06789573801394092;
p.buf[532 as i32]=-0.035264349571171416;
p.buf[533 as i32]=0.0674560593415692;
p.buf[534 as i32]=-0.033408747734367875;
p.buf[535 as i32]=0.05121908761910097;
p.buf[536 as i32]=-0.09707187833291024;
p.buf[537 as i32]=-0.08189442955047356;
p.buf[538 as i32]=0.06478658332095921;
p.buf[539 as i32]=-0.00968910438289484;
p.buf[540 as i32]=-0.01863472143906048;
p.buf[541 as i32]=0.08275711086057884;
p.buf[542 as i32]=-0.05207677176217495;
p.buf[543 as i32]=-0.07001985069016087;
p.buf[544 as i32]=-0.0990077954458136;
p.buf[545 as i32]=-0.14568798923194717;
p.buf[546 as i32]=0.02395833348335867;
p.buf[547 as i32]=0.08170678126798764;
p.buf[548 as i32]=0.06747856232449859;
p.buf[549 as i32]=-0.08174953799261285;
p.buf[550 as i32]=-0.09271781977169788;
p.buf[551 as i32]=0.07807167527849271;
p.buf[552 as i32]=0.017848965049553682;
p.buf[553 as i32]=0.003331672155026836;
p.buf[554 as i32]=0.15007446646916323;
p.buf[555 as i32]=-0.09924712791291637;
p.buf[556 as i32]=-0.007004655003857731;
p.buf[557 as i32]=0.14759405234666234;
p.buf[558 as i32]=0.06806986961780812;
p.buf[559 as i32]=0.021086924270543293;
p.buf[560 as i32]=-0.059027720699425565;
p.buf[561 as i32]=0.03358184453037361;
p.buf[562 as i32]=0.0005345994538534224;
p.buf[563 as i32]=-0.08739019379935992;
p.buf[564 as i32]=0.09242739462312335;
p.buf[565 as i32]=-0.020121948468105444;
p.buf[566 as i32]=-0.02778455965033267;
p.buf[567 as i32]=0.12326065206121622;
p.buf[568 as i32]=0.0036623303764751224;
p.buf[569 as i32]=0.058877569270599;
p.buf[570 as i32]=-0.030996588029431848;
p.buf[571 as i32]=-0.07878442474527513;
p.buf[572 as i32]=-0.021435395532730078;
p.buf[573 as i32]=0.04782314929917207;
p.buf[574 as i32]=0.035325583916620856;
p.buf[575 as i32]=-0.029770388320627072;
p.buf[576 as i32]=0.12082210312542185;
p.buf[577 as i32]=0.09543045236842483;
p.buf[578 as i32]=-0.009642939858813085;
p.buf[579 as i32]=0.08542208839074047;
p.buf[580 as i32]=-0.09909918137739264;
p.buf[581 as i32]=-0.06995963215920609;
p.buf[582 as i32]=-0.03074295092065194;
p.buf[583 as i32]=-0.216518552080112;
p.buf[584 as i32]=0.013949187221684185;
p.buf[585 as i32]=-0.07626097183962698;
p.buf[586 as i32]=-0.03738100094503957;
p.buf[587 as i32]=0.1060636078480853;
p.buf[588 as i32]=-0.04788285017990424;
p.buf[589 as i32]=-0.11379850347117966;
p.buf[590 as i32]=0.025963686502381508;
p.buf[591 as i32]=-0.1329720889841125;
p.buf[592 as i32]=0.0696570671367514;
p.buf[593 as i32]=-0.09232472178763629;
p.buf[594 as i32]=0.07777211257390375;
p.buf[595 as i32]=0.042224221835816124;
p.buf[596 as i32]=0.08796037587846248;
p.buf[597 as i32]=-0.14788007102737555;
p.buf[598 as i32]=0.10608511130445449;
p.buf[599 as i32]=-0.2537336433505349;
p.buf[600 as i32]=0.22693544059841705;
p.buf[601 as i32]=-0.09115013527883051;
p.buf[602 as i32]=-0.15505685204425534;
p.buf[603 as i32]=0.12289623699522488;
p.buf[604 as i32]=0.08645388878577362;
p.buf[605 as i32]=0.04941927687851861;
p.buf[606 as i32]=0.03567354389148665;
p.buf[607 as i32]=-0.08307662310183668;
p.buf[608 as i32]=-0.042978813654085936;
p.buf[609 as i32]=-0.1375898899788147;
p.buf[610 as i32]=0.10203958207800692;
p.buf[611 as i32]=-0.07362297932210356;
p.buf[612 as i32]=0.05117599869527891;
p.buf[613 as i32]=0.2115357400055876;
p.buf[614 as i32]=-0.20356531656099836;
p.buf[615 as i32]=-0.10601499694357838;
p.buf[616 as i32]=-0.05641236172969778;
p.buf[617 as i32]=0.08385950673964956;
p.buf[618 as i32]=0.06275326168494623;
p.buf[619 as i32]=-0.10924252758794455;
p.buf[620 as i32]=-0.015780660052553633;
p.buf[621 as i32]=-0.09197959118055925;
p.buf[622 as i32]=-0.27106502753249645;
p.buf[623 as i32]=0.18347460212068364;
p.buf[624 as i32]=0.09013653021140222;
p.buf[625 as i32]=0.2512857171842594;
p.buf[626 as i32]=0.05486836871978522;
p.buf[627 as i32]=0.018370602698714347;
p.buf[628 as i32]=-0.08378022777258001;
p.buf[629 as i32]=-0.09278082495509071;
p.buf[630 as i32]=0.14911084479108894;
p.buf[631 as i32]=0.003960451729230891;
p.buf[632 as i32]=-0.03752416258840019;
p.buf[633 as i32]=-0.11343260050149624;
p.buf[634 as i32]=-0.0663455754753356;
p.buf[635 as i32]=0.2024326238158825;
p.buf[636 as i32]=-0.10315546747852007;
p.buf[637 as i32]=0.031420350439865886;
p.buf[638 as i32]=0.05289642277493363;
p.buf[639 as i32]=0.05048837663759291;
p.buf[640 as i32]=0.22360616538834155;
p.buf[641 as i32]=-0.005546218838794736;
p.buf[642 as i32]=-0.037123913478874754;
p.buf[643 as i32]=-0.16130949641727155;
p.buf[644 as i32]=0.05783638085914625;
p.buf[645 as i32]=0.11549314483126967;
p.buf[646 as i32]=0.04625896141651692;
p.buf[647 as i32]=0.08181907269458107;
p.buf[648 as i32]=-0.15366065001211648;
p.buf[649 as i32]=0.04786031403478454;
p.buf[650 as i32]=-0.2337123989295956;
p.buf[651 as i32]=-0.21210552451337789;
p.buf[652 as i32]=0.03361112798490833;
p.buf[653 as i32]=-0.03996793587100611;
p.buf[654 as i32]=0.18134562972118692;
p.buf[655 as i32]=0.0325023120186782;
p.buf[656 as i32]=-0.06457890642634197;
p.buf[657 as i32]=-0.06315905971002439;
p.buf[658 as i32]=-0.023290959231196597;
p.buf[659 as i32]=0.011214522746645183;
p.buf[660 as i32]=-0.013771320266736303;
p.buf[661 as i32]=-0.060961464846623736;
p.buf[662 as i32]=-0.0719136546701644;
p.buf[663 as i32]=0.09892717745832588;
p.buf[664 as i32]=-0.03870208532175332;
p.buf[665 as i32]=-0.0974588733552515;
p.buf[666 as i32]=0.1691161682081684;
p.buf[667 as i32]=-0.01391127717146566;
p.buf[668 as i32]=0.020507438666555425;
p.buf[669 as i32]=0.1259951911068399;
p.buf[670 as i32]=0.15464165934802987;
p.buf[671 as i32]=0.02300562346744439;
p.buf[672 as i32]=-0.3741353160238319;
p.buf[673 as i32]=0.13631247841366903;
p.buf[674 as i32]=-0.16492333305164902;
p.buf[675 as i32]=-0.03821152810484447;
p.buf[676 as i32]=-0.06729554005237803;
p.buf[677 as i32]=-0.05234415067848739;
p.buf[678 as i32]=0.4369337249773003;
p.buf[679 as i32]=0.01807002948517902;
p.buf[680 as i32]=-0.051676894752265765;
p.buf[681 as i32]=0.19387271145614798;
p.buf[682 as i32]=0.16021684771743674;
p.buf[683 as i32]=-0.25491852747692456;
p.buf[684 as i32]=-0.3295094740412482;
p.buf[685 as i32]=0.03099672483695138;
p.buf[686 as i32]=0.15300635999405424;
p.buf[687 as i32]=0.2412739761244472;
p.buf[688 as i32]=-0.05404054593614186;
p.buf[689 as i32]=-0.041083960930976895;
p.buf[690 as i32]=0.0005155117793450507;
p.buf[691 as i32]=-0.03889168303089571;
p.buf[692 as i32]=0.04498377420177301;
p.buf[693 as i32]=0.030645356321558223;
p.buf[694 as i32]=0.020488338807844505;
p.buf[695 as i32]=0.0990766118595523;
p.buf[696 as i32]=-0.009247293685419598;
p.buf[697 as i32]=-0.020312191958936847;
p.buf[698 as i32]=0.04458915223617291;
p.buf[699 as i32]=-0.03125504552185318;
p.buf[700 as i32]=0.030632013338296904;
p.buf[701 as i32]=0.04126467941219621;
p.buf[702 as i32]=-0.018918494822090258;
p.buf[703 as i32]=0.0491915065312691;
p.buf[704 as i32]=-0.058324143800313935;
p.buf[705 as i32]=0.17208333853266647;
p.buf[706 as i32]=-0.045576180262446093;
p.buf[707 as i32]=-0.2097080327619383;
p.buf[708 as i32]=0.0211326951971458;
p.buf[709 as i32]=-0.25914855324293085;
p.buf[710 as i32]=0.18023767708899815;
p.buf[711 as i32]=-0.1954912544639729;
p.buf[712 as i32]=0.07002402689617356;
p.buf[713 as i32]=0.19001590530572784;
p.buf[714 as i32]=0.3065873740513206;
p.buf[715 as i32]=0.2636816116316999;
p.buf[716 as i32]=0.03962889377636812;
p.buf[717 as i32]=0.08350323129474932;
p.buf[718 as i32]=-0.18771500430712804;
p.buf[719 as i32]=-0.3294054543492575;
p.buf[720 as i32]=-0.09437253085463224;
p.buf[721 as i32]=-0.1851376442462937;
p.buf[722 as i32]=-0.05557521662160262;
p.buf[723 as i32]=0.04728507006204598;
p.buf[724 as i32]=-0.0003211041503264798;
p.buf[725 as i32]=-0.05669018541708102;
p.buf[726 as i32]=-0.13010139041126684;
p.buf[727 as i32]=0.052566973657865015;
p.buf[728 as i32]=-0.07860995249306749;
p.buf[729 as i32]=-0.10631847095646638;
p.buf[730 as i32]=0.1589318850439692;
p.buf[731 as i32]=-0.12934107349686863;
p.buf[732 as i32]=0.04273448946696247;
p.buf[733 as i32]=0.04983260217870615;
p.buf[734 as i32]=0.07025860640754529;
p.buf[735 as i32]=-0.07860173214042648;
p.buf[736 as i32]=0.01724580436603227;
p.buf[737 as i32]=0.11570914460166161;
p.buf[738 as i32]=0.12515838719144484;
p.buf[739 as i32]=-0.08654971695065036;
p.buf[740 as i32]=0.2294539347625201;
p.buf[741 as i32]=0.2842408306466977;
p.buf[742 as i32]=-0.15871588194085914;
p.buf[743 as i32]=0.1503387275077006;
p.buf[744 as i32]=-0.01440025984205425;
p.buf[745 as i32]=-0.16822802074630028;
p.buf[746 as i32]=-0.4463591614871607;
p.buf[747 as i32]=0.16680178025025735;
p.buf[748 as i32]=0.1492406348297465;
p.buf[749 as i32]=0.04577971943447894;
p.buf[750 as i32]=-0.3055313380503805;
p.buf[751 as i32]=-0.14304723839484107;
p.buf[752 as i32]=-0.11567000880384185;
p.buf[753 as i32]=-0.08911908784847346;
p.buf[754 as i32]=-0.12335837429166083;
p.buf[755 as i32]=0.03937389886059241;
p.buf[756 as i32]=0.08914529170194188;
p.buf[757 as i32]=-0.022276742143374523;
p.buf[758 as i32]=0.014483386931274761;
p.buf[759 as i32]=0.0710384102821341;
p.buf[760 as i32]=-0.03742132349508754;
p.buf[761 as i32]=-0.07205574884667702;
p.buf[762 as i32]=0.10068889977043978;
p.buf[763 as i32]=-0.03413500098769869;
p.buf[764 as i32]=0.04831532088199604;
p.buf[765 as i32]=0.05375164850716983;
p.buf[766 as i32]=-0.004916561284899269;
p.buf[767 as i32]=-0.06281978694928;
p.buf[768 as i32]=-0.2643612870983719;
p.buf[769 as i32]=-0.039945473716317424;
p.buf[770 as i32]=-0.0246696497025373;
p.buf[771 as i32]=0.0961741068305002;
p.buf[772 as i32]=0.11421020641143693;
p.buf[773 as i32]=0.07589531322501095;
p.buf[774 as i32]=0.19725058670709675;
p.buf[775 as i32]=0.21523608309692;
p.buf[776 as i32]=-0.3113100824187008;
p.buf[777 as i32]=0.25296663720098395;
p.buf[778 as i32]=-0.2977503515234607;
p.buf[779 as i32]=-0.2041758608144842;
p.buf[780 as i32]=-0.0021902706294757383;
p.buf[781 as i32]=-0.02150980653676007;
p.buf[782 as i32]=0.03717285616020237;
p.buf[783 as i32]=0.04616497840580607;
p.buf[784 as i32]=-0.03649298461316158;
p.buf[785 as i32]=-0.05048609448930954;
p.buf[786 as i32]=-0.03112575433862594;
p.buf[787 as i32]=0.12769706287595653;
p.buf[788 as i32]=0.009542481709453599;
p.buf[789 as i32]=0.00043144764412186826;
p.buf[790 as i32]=-0.03890131479951037;
p.buf[791 as i32]=-0.032542925147011355;
p.buf[792 as i32]=-0.13558266311071354;
p.buf[793 as i32]=-0.12011332219396949;
p.buf[794 as i32]=0.11075288361214669;
p.buf[795 as i32]=0.012210629788429161;
p.buf[796 as i32]=0.062416168536486905;
p.buf[797 as i32]=0.0868211705935219;
p.buf[798 as i32]=-0.056691413764335015;
p.buf[799 as i32]=0.007810295064694089;
p.buf[800 as i32]=-0.03655664367170019;
p.buf[801 as i32]=-0.11925216821068364;
p.buf[802 as i32]=-0.16040784982217018;
p.buf[803 as i32]=0.04768007738987352;
p.buf[804 as i32]=0.003316321501639718;
p.buf[805 as i32]=-0.06268447387630756;
p.buf[806 as i32]=-0.3479218369676698;
p.buf[807 as i32]=-0.05941840027453154;
p.buf[808 as i32]=0.05123255202617895;
p.buf[809 as i32]=0.33650675635626803;
p.buf[810 as i32]=0.12938407684782852;
p.buf[811 as i32]=-0.15699611341351508;
p.buf[812 as i32]=0.20556672844455906;
p.buf[813 as i32]=-0.2539745995627883;
p.buf[814 as i32]=0.1390104723952349;
p.buf[815 as i32]=0.22275939968331354;
p.buf[816 as i32]=-0.016865183837351753;
p.buf[817 as i32]=-0.11574987838671746;
p.buf[818 as i32]=-0.10486275972998058;
p.buf[819 as i32]=0.04290462887049495;
p.buf[820 as i32]=0.0710783961811988;
p.buf[821 as i32]=-0.01168280118421474;
p.buf[822 as i32]=0.01422823468230585;
p.buf[823 as i32]=0.05813238045662273;
p.buf[824 as i32]=-0.05215122722871134;
p.buf[825 as i32]=-0.010606305709935263;
p.buf[826 as i32]=0.12933632681381674;
p.buf[827 as i32]=0.006750850532004123;
p.buf[828 as i32]=0.09558808593650728;
p.buf[829 as i32]=0.09426963021926789;
p.buf[830 as i32]=-0.061577025425945855;
p.buf[831 as i32]=-0.02743244090944469;
p.buf[832 as i32]=0.620735896068192;
p.buf[833 as i32]=-0.2829540117650996;
p.buf[834 as i32]=-0.14196310317066396;
p.buf[835 as i32]=0.050910582900830295;
p.buf[836 as i32]=-0.12877226932170072;
p.buf[837 as i32]=-0.14223698974083493;
p.buf[838 as i32]=-0.28509215762507517;
p.buf[839 as i32]=0.08901202255310556;
p.buf[840 as i32]=0.4449120362861757;
p.buf[841 as i32]=-0.2625981919094244;
p.buf[842 as i32]=0.07002034867701937;
p.buf[843 as i32]=0.3478224711681549;
p.buf[844 as i32]=-0.14753347075902287;
p.buf[845 as i32]=-0.14104587798515;
p.buf[846 as i32]=-0.16649224295040366;
p.buf[847 as i32]=0.11632749349523258;
p.buf[848 as i32]=0.022268910412235336;
p.buf[849 as i32]=0.02089984773784325;
p.buf[850 as i32]=0.04503873033590317;
p.buf[851 as i32]=0.08622659410705573;
p.buf[852 as i32]=-0.006400405589580942;
p.buf[853 as i32]=0.028650011564382204;
p.buf[854 as i32]=0.020332178310713992;
p.buf[855 as i32]=-0.007388298002181014;
p.buf[856 as i32]=0.05680074030721432;
p.buf[857 as i32]=-0.03225309254893522;
p.buf[858 as i32]=0.0269500670836973;
p.buf[859 as i32]=-0.023461230569451024;
p.buf[860 as i32]=0.06896200535594306;
p.buf[861 as i32]=0.007137500811318388;
p.buf[862 as i32]=-0.029063592036633785;
p.buf[863 as i32]=0.07982623674026029;
p.buf[864 as i32]=-0.0427925847997566;
p.buf[865 as i32]=0.16334008041991108;
p.buf[866 as i32]=0.21993797983133165;
p.buf[867 as i32]=-0.20521543985100657;
p.buf[868 as i32]=-0.4588187798358919;
p.buf[869 as i32]=-0.16765306656921966;
p.buf[870 as i32]=0.2509992749768743;
p.buf[871 as i32]=-0.07531291863732291;
p.buf[872 as i32]=-0.23463475974055453;
p.buf[873 as i32]=0.021062601627258738;
p.buf[874 as i32]=-0.1754572948095308;
p.buf[875 as i32]=0.0204944107932638;
p.buf[876 as i32]=-0.2250137031318683;
p.buf[877 as i32]=0.19510278485973936;
p.buf[878 as i32]=0.26438869820869554;
p.buf[879 as i32]=0.19981166348334276;
p.buf[880 as i32]=-0.04285185235838632;
p.buf[881 as i32]=0.04845448373328483;
p.buf[882 as i32]=-0.0008457701978751451;
p.buf[883 as i32]=0.025246961039714487;
p.buf[884 as i32]=0.01408094487261577;
p.buf[885 as i32]=-0.004596728228838247;
p.buf[886 as i32]=-0.015532391476939142;
p.buf[887 as i32]=-0.04152270128047665;
p.buf[888 as i32]=0.09005773234257015;
p.buf[889 as i32]=-0.027056901455325567;
p.buf[890 as i32]=0.01243839223692078;
p.buf[891 as i32]=0.026720896876259174;
p.buf[892 as i32]=-0.0482882173661995;
p.buf[893 as i32]=-0.042949738228271236;
p.buf[894 as i32]=-0.08791223602586333;
p.buf[895 as i32]=-0.007545078895411917;
p.buf[896 as i32]=-0.018048765230977988;
p.buf[897 as i32]=0.08134407587392715;
p.buf[898 as i32]=-0.06489090373648469;
p.buf[899 as i32]=-0.06828063036766291;
p.buf[900 as i32]=0.06685555653447545;
p.buf[901 as i32]=-0.19138131463118882;
p.buf[902 as i32]=0.2720943143743564;
p.buf[903 as i32]=-0.10010771008044615;
p.buf[904 as i32]=-0.03093077970310882;
p.buf[905 as i32]=0.24740186926832924;
p.buf[906 as i32]=0.028323090624942492;
p.buf[907 as i32]=0.14211296969898693;
p.buf[908 as i32]=0.006970683831068401;
p.buf[909 as i32]=-0.05001245360397164;
p.buf[910 as i32]=-0.09681476340322717;
p.buf[911 as i32]=-0.2861754578916962;
p.buf[912 as i32]=-0.1003414602091965;
p.buf[913 as i32]=0.03140656056331646;
p.buf[914 as i32]=0.051932334866887774;
p.buf[915 as i32]=0.05288861032481757;
p.buf[916 as i32]=0.054550449126106425;
p.buf[917 as i32]=-0.0519650634266551;
p.buf[918 as i32]=-0.0601568711245912;
p.buf[919 as i32]=-0.03305869218062861;
p.buf[920 as i32]=0.04662882855006521;
p.buf[921 as i32]=0.056511311336844144;
p.buf[922 as i32]=0.13035250306824275;
p.buf[923 as i32]=0.009427831345911403;
p.buf[924 as i32]=-0.039036911185202736;
p.buf[925 as i32]=-0.049225302846265355;
p.buf[926 as i32]=-0.09426384472591712;
p.buf[927 as i32]=0.02848165250016105;
p.buf[928 as i32]=0.03571083695451955;
p.buf[929 as i32]=0.03597624924441348;
p.buf[930 as i32]=0.1601942468500739;
p.buf[931 as i32]=-0.18646378789813256;
p.buf[932 as i32]=0.22260275891876247;
p.buf[933 as i32]=0.18865943050133688;
p.buf[934 as i32]=-0.035407844857060056;
p.buf[935 as i32]=0.10198858800689255;
p.buf[936 as i32]=0.0321312247702347;
p.buf[937 as i32]=-0.14604815558960826;
p.buf[938 as i32]=-0.20454560050775694;
p.buf[939 as i32]=0.17648021280167342;
p.buf[940 as i32]=0.17425824899920686;
p.buf[941 as i32]=-0.01737383160698255;
p.buf[942 as i32]=-0.29306208837149594;
p.buf[943 as i32]=-0.2667291980985749;
p.buf[944 as i32]=-0.11222232416560511;
p.buf[945 as i32]=-0.11130336111617276;
p.buf[946 as i32]=-0.09145983301378802;
p.buf[947 as i32]=-0.03356804696773254;
p.buf[948 as i32]=0.016365712390757754;
p.buf[949 as i32]=0.012874000957880018;
p.buf[950 as i32]=-0.0045043082594954;
p.buf[951 as i32]=0.0026072978011786167;
p.buf[952 as i32]=-0.003485171367359905;
p.buf[953 as i32]=-0.022319145626141314;
p.buf[954 as i32]=0.07825842977148133;
p.buf[955 as i32]=0.018368847962898963;
p.buf[956 as i32]=-0.004023635186182906;
p.buf[957 as i32]=0.0753704621911749;
p.buf[958 as i32]=-0.014984957805341882;
p.buf[959 as i32]=-0.010089092359412487;
p.buf[960 as i32]=-0.18491822219628942;
p.buf[961 as i32]=0.10095022267226494;
p.buf[962 as i32]=0.00013874886640795944;
p.buf[963 as i32]=0.11080151712819411;
p.buf[964 as i32]=0.13548591949544192;
p.buf[965 as i32]=0.1875553830322937;
p.buf[966 as i32]=0.14153829249643823;
p.buf[967 as i32]=0.1685007528509857;
p.buf[968 as i32]=-0.15113637565118687;
p.buf[969 as i32]=0.08773907325763815;
p.buf[970 as i32]=-0.33346491168225206;
p.buf[971 as i32]=-0.2217298985801628;
p.buf[972 as i32]=0.03722573242796488;
p.buf[973 as i32]=0.07046344817018661;
p.buf[974 as i32]=-0.0008969615820501303;
p.buf[975 as i32]=-0.00562299820006671;
p.buf[976 as i32]=-0.022121442458878256;
p.buf[977 as i32]=-0.11002852352235903;
p.buf[978 as i32]=-0.05877736081532127;
p.buf[979 as i32]=0.05992140161763812;
p.buf[980 as i32]=-0.04026562364114518;
p.buf[981 as i32]=0.07598004692629748;
p.buf[982 as i32]=-0.054751723693279346;
p.buf[983 as i32]=0.03328785655445381;
p.buf[984 as i32]=-0.012196431787875595;
p.buf[985 as i32]=-0.040455265315027814;
p.buf[986 as i32]=0.06402652509516189;
p.buf[987 as i32]=-0.01049348381279076;
p.buf[988 as i32]=-0.022877065501404992;
p.buf[989 as i32]=0.03287217311741797;
p.buf[990 as i32]=-0.005545941670922009;
p.buf[991 as i32]=0.017237722168542528;
p.buf[992 as i32]=-0.05575639455262579;
p.buf[993 as i32]=-0.013979236409628358;
p.buf[994 as i32]=-0.14146564363159578;
p.buf[995 as i32]=-0.0036453277301678614;
p.buf[996 as i32]=0.027355164134238472;
p.buf[997 as i32]=0.055428693242783364;
p.buf[998 as i32]=-0.10573673168993934;
p.buf[999 as i32]=0.0030089885286140807;
p.buf[1000 as i32]=0.025559405767582376;
p.buf[1001 as i32]=0.24160864971366947;
p.buf[1002 as i32]=0.2055455244254205;
p.buf[1003 as i32]=-0.12469099018483128;
p.buf[1004 as i32]=0.10728479806704136;
p.buf[1005 as i32]=-0.1888158740819652;
p.buf[1006 as i32]=0.1919914346078465;
p.buf[1007 as i32]=0.18019886851579547;
p.buf[1008 as i32]=-0.05157309693433032;
p.buf[1009 as i32]=-0.09463171719255523;
p.buf[1010 as i32]=-0.005491478598502561;
p.buf[1011 as i32]=-0.0386892122122772;
p.buf[1012 as i32]=0.08224610057947279;
p.buf[1013 as i32]=0.039342685948159976;
p.buf[1014 as i32]=-0.019035478471879395;
p.buf[1015 as i32]=-0.017875880758617704;
p.buf[1016 as i32]=0.018563674819568676;
p.buf[1017 as i32]=-0.08982976120805997;
p.buf[1018 as i32]=0.1076446507851311;
p.buf[1019 as i32]=-0.013471400164904954;
p.buf[1020 as i32]=0.07030202848364214;
p.buf[1021 as i32]=0.03142757282138808;
p.buf[1022 as i32]=-0.0626273509359017;
p.buf[1023 as i32]=0.0302708131806673;
p.buf[1024 as i32]=0.31486052462132685;
p.buf[1025 as i32]=-0.11500327528702209;
p.buf[1026 as i32]=-0.04635303712756384;
p.buf[1027 as i32]=-0.05466814823886784;
p.buf[1028 as i32]=-0.38257860990681647;
p.buf[1029 as i32]=-0.0658482700717767;
p.buf[1030 as i32]=-0.3370993664019417;
p.buf[1031 as i32]=-0.013032615027722076;
p.buf[1032 as i32]=0.11804164700358957;
p.buf[1033 as i32]=-0.021636838838957603;
p.buf[1034 as i32]=0.03711546222161356;
p.buf[1035 as i32]=0.14289694674637052;
p.buf[1036 as i32]=-0.041130459351406926;
p.buf[1037 as i32]=-0.038730618078497245;
p.buf[1038 as i32]=0.17925804439855447;
p.buf[1039 as i32]=0.15872097210591196;
p.buf[1040 as i32]=-0.05280013409456855;
p.buf[1041 as i32]=0.002214226489944602;
p.buf[1042 as i32]=0.032264131138982764;
p.buf[1043 as i32]=0.09030892722558721;
p.buf[1044 as i32]=0.08386355308155265;
p.buf[1045 as i32]=0.027554329625272787;
p.buf[1046 as i32]=0.08084964664509128;
p.buf[1047 as i32]=0.027388269737988524;
p.buf[1048 as i32]=0.04339774791207381;
p.buf[1049 as i32]=0.007039340731473393;
p.buf[1050 as i32]=-0.012766515183538735;
p.buf[1051 as i32]=-0.10736628513744648;
p.buf[1052 as i32]=-0.014111647847048093;
p.buf[1053 as i32]=0.02519383654675919;
p.buf[1054 as i32]=-0.0779835669428345;
p.buf[1055 as i32]=0.005773125920328982;
p.buf[1056 as i32]=0.3593202483364168;
p.buf[1057 as i32]=0.04057778878098439;
p.buf[1058 as i32]=0.02866191637536485;
p.buf[1059 as i32]=0.0045028929033663475;
p.buf[1060 as i32]=-0.3725459318476855;
p.buf[1061 as i32]=-0.0158366802155721;
p.buf[1062 as i32]=0.06954800060218125;
p.buf[1063 as i32]=-0.050865809359031;
p.buf[1064 as i32]=0.08031442995233187;
p.buf[1065 as i32]=-0.2973425677059908;
p.buf[1066 as i32]=-0.13356748053208375;
p.buf[1067 as i32]=0.2710910544578011;
p.buf[1068 as i32]=-0.22825121008443147;
p.buf[1069 as i32]=-0.06453769364777928;
p.buf[1070 as i32]=0.2008594865090157;
p.buf[1071 as i32]=0.11612061811458696;
p.buf[1072 as i32]=0.005644888938054988;
p.buf[1073 as i32]=0.11699456509106129;
p.buf[1074 as i32]=-0.003074386499113494;
p.buf[1075 as i32]=0.033118944582875884;
p.buf[1076 as i32]=-0.01415007877934435;
p.buf[1077 as i32]=-0.03204131218160387;
p.buf[1078 as i32]=-0.03064358905634742;
p.buf[1079 as i32]=-0.08061002607074104;
p.buf[1080 as i32]=0.1397617256026044;
p.buf[1081 as i32]=0.013289303237772167;
p.buf[1082 as i32]=0.08357711401958948;
p.buf[1083 as i32]=0.020389514420908778;
p.buf[1084 as i32]=-0.048196239472172865;
p.buf[1085 as i32]=-0.05722752304642488;
p.buf[1086 as i32]=-0.038619535931736525;
p.buf[1087 as i32]=-0.05700374446901995;
p.buf[1088 as i32]=0.07587519706937393;
p.buf[1089 as i32]=-0.017850249184911744;
p.buf[1090 as i32]=0.028089049304712267;
p.buf[1091 as i32]=-0.035580858020495744;
p.buf[1092 as i32]=-0.02108384773200946;
p.buf[1093 as i32]=-0.05242691902084703;
p.buf[1094 as i32]=0.026687280638023905;
p.buf[1095 as i32]=0.06442963088905816;
p.buf[1096 as i32]=0.05351254234231861;
p.buf[1097 as i32]=0.06811392970003534;
p.buf[1098 as i32]=-0.13832006641649155;
p.buf[1099 as i32]=0.10581187045215414;
p.buf[1100 as i32]=-0.05233166577833244;
p.buf[1101 as i32]=0.024108644306668457;
p.buf[1102 as i32]=0.062340339358009235;
p.buf[1103 as i32]=0.0048828124330144934;
p.buf[1104 as i32]=0.03136866877493409;
p.buf[1105 as i32]=0.11767338415685256;
p.buf[1106 as i32]=0.007324559378406481;
p.buf[1107 as i32]=-0.00626308700060041;
p.buf[1108 as i32]=0.030136071440465276;
p.buf[1109 as i32]=-0.010604212526576786;
p.buf[1110 as i32]=-0.0990758370127712;
p.buf[1111 as i32]=0.03614546555934315;
p.buf[1112 as i32]=0.04835044016641312;
p.buf[1113 as i32]=0.015841208129812916;
p.buf[1114 as i32]=0.07733955536012019;
p.buf[1115 as i32]=0.07147672321873595;
p.buf[1116 as i32]=-0.026547150791675033;
p.buf[1117 as i32]=-0.0002228813745696121;
p.buf[1118 as i32]=-0.06074959652252236;
p.buf[1119 as i32]=-0.051793007205138165;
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
p.buf[1360 as i32]=1.0508900070074512;
p.buf[1361 as i32]=1.0261373344803755;
p.buf[1362 as i32]=1.0122062521775899;
p.buf[1363 as i32]=1.0413218543624119;
p.buf[1364 as i32]=1.042866728200639;
p.buf[1365 as i32]=1.0099522106821242;
p.buf[1366 as i32]=0.9845510841412822;
p.buf[1367 as i32]=1.0951309066823844;
p.buf[1368 as i32]=1.001288056685306;
p.buf[1369 as i32]=1.04104211080681;
p.buf[1370 as i32]=1.0160417836039186;
p.buf[1371 as i32]=1.0698032686187984;
p.buf[1372 as i32]=1.0036747097484613;
p.buf[1373 as i32]=1.0073350915626762;
p.buf[1374 as i32]=1.0100046664694577;
p.buf[1375 as i32]=1.034108230595198;
p.buf[1376 as i32]=0.020276440661988585;
p.buf[1377 as i32]=0.001228886377134397;
p.buf[1378 as i32]=0.006871342086293862;
p.buf[1379 as i32]=0.017563800509896723;
p.buf[1380 as i32]=0.002555533967986517;
p.buf[1381 as i32]=-0.03221063645304502;
p.buf[1382 as i32]=0.007980502726142834;
p.buf[1383 as i32]=-0.02453652448174332;
p.buf[1384 as i32]=0.0052653227220469615;
p.buf[1385 as i32]=-0.040892641431365805;
p.buf[1386 as i32]=-0.0035175498152983406;
p.buf[1387 as i32]=0.007320407513562407;
p.buf[1388 as i32]=-0.026065196139277068;
p.buf[1389 as i32]=0.02089531022161511;
p.buf[1390 as i32]=0.014328591537391244;
p.buf[1391 as i32]=-0.03139100114114003;
p.buf[1392 as i32]=-0.07910046447502408;
p.buf[1393 as i32]=-0.07687091851430566;
p.buf[1394 as i32]=-0.0006078071439212568;
p.buf[1395 as i32]=-0.044341051692280156;
p.buf[1396 as i32]=0.08077635794565322;
p.buf[1397 as i32]=0.11514730602840795;
p.buf[1398 as i32]=-0.09479009342876825;
p.buf[1399 as i32]=0.052420805066096046;
p.buf[1400 as i32]=0.09802357502435666;
p.buf[1401 as i32]=-0.008691493216133241;
p.buf[1402 as i32]=-0.05485652932956266;
p.buf[1403 as i32]=-0.07207909115144787;
p.buf[1404 as i32]=0.09060558819106694;
p.buf[1405 as i32]=-0.02607601521255089;
p.buf[1406 as i32]=0.07289280923899721;
p.buf[1407 as i32]=-0.018885802364824598;
p.buf[1408 as i32]=0.10192741035495445;
p.buf[1409 as i32]=0.09647883844451646;
p.buf[1410 as i32]=-0.08055164154582008;
p.buf[1411 as i32]=-0.052368793723218156;
p.buf[1412 as i32]=-0.01757741463932453;
p.buf[1413 as i32]=0.07882029814513651;
p.buf[1414 as i32]=-0.07241595360291626;
p.buf[1415 as i32]=0.025339745028178567;
p.buf[1416 as i32]=0.01124520098896806;
p.buf[1417 as i32]=0.11220296142812089;
p.buf[1418 as i32]=0.03348714325015146;
p.buf[1419 as i32]=0.07300029214526864;
p.buf[1420 as i32]=0.06683831728777279;
p.buf[1421 as i32]=0.01840552337471854;
p.buf[1422 as i32]=-0.0645417925867711;
p.buf[1423 as i32]=0.05361823460214828;
p.buf[1424 as i32]=-0.05131945266631939;
p.buf[1425 as i32]=-0.0922767346743998;
p.buf[1426 as i32]=-0.04368222012272639;
p.buf[1427 as i32]=0.06638423988600693;
p.buf[1428 as i32]=0.08282032256118915;
p.buf[1429 as i32]=-0.011879664188836531;
p.buf[1430 as i32]=0.10815620595978197;
p.buf[1431 as i32]=0.04919388994530512;
p.buf[1432 as i32]=-0.06674815221431382;
p.buf[1433 as i32]=-0.06619859700845063;
p.buf[1434 as i32]=-0.019573124128860406;
p.buf[1435 as i32]=0.11156197408312137;
p.buf[1436 as i32]=-0.05156913935115939;
p.buf[1437 as i32]=-0.05480073360842429;
p.buf[1438 as i32]=0.05672311944061783;
p.buf[1439 as i32]=0.015457858107099166;
p.buf[1440 as i32]=0.09210724262345144;
p.buf[1441 as i32]=-0.052552082378906725;
p.buf[1442 as i32]=-0.04517056651124645;
p.buf[1443 as i32]=0.0896130866922662;
p.buf[1444 as i32]=0.05996198576575384;
p.buf[1445 as i32]=0.06636674704402586;
p.buf[1446 as i32]=-0.047858557150602145;
p.buf[1447 as i32]=-0.08682824409279447;
p.buf[1448 as i32]=-0.08212494285199555;
p.buf[1449 as i32]=-0.07142937462740703;
p.buf[1450 as i32]=-0.07509363743328067;
p.buf[1451 as i32]=-0.08251420022399422;
p.buf[1452 as i32]=-0.014319766603534387;
p.buf[1453 as i32]=-0.0830716064138138;
p.buf[1454 as i32]=0.10482260520296396;
p.buf[1455 as i32]=0.029790247785248213;
p.buf[1456 as i32]=-0.09444589870593638;
p.buf[1457 as i32]=-0.024412377764839666;
p.buf[1458 as i32]=0.07703749149918128;
p.buf[1459 as i32]=-0.1639643694285895;
p.buf[1460 as i32]=-0.1350623175778192;
p.buf[1461 as i32]=0.010756676212544194;
p.buf[1462 as i32]=0.011627976343496597;
p.buf[1463 as i32]=0.050228104706363706;
p.buf[1464 as i32]=0.058289439241974605;
p.buf[1465 as i32]=0.1655394651346416;
p.buf[1466 as i32]=-0.14466700328689444;
p.buf[1467 as i32]=-0.11898356185868421;
p.buf[1468 as i32]=0.10100246595794408;
p.buf[1469 as i32]=-0.0916439602166283;
p.buf[1470 as i32]=-0.1266424009940527;
p.buf[1471 as i32]=-0.0515051157428474;
p.buf[1472 as i32]=-0.017058357562307166;
p.buf[1473 as i32]=-0.08126759411243391;
p.buf[1474 as i32]=0.05798738094240947;
p.buf[1475 as i32]=0.03288926957672436;
p.buf[1476 as i32]=-0.04311401230063804;
p.buf[1477 as i32]=0.10685137133974817;
p.buf[1478 as i32]=0.022274826981226726;
p.buf[1479 as i32]=-0.07874027538372977;
p.buf[1480 as i32]=0.09122068529639579;
p.buf[1481 as i32]=0.10318699340697678;
p.buf[1482 as i32]=0.018741095234298167;
p.buf[1483 as i32]=-0.07499242482295261;
p.buf[1484 as i32]=0.012152989816973906;
p.buf[1485 as i32]=0.06194881260121555;
p.buf[1486 as i32]=0.005098482481578432;
p.buf[1487 as i32]=0.02810567109155437;
p.buf[1488 as i32]=-0.08395490372509305;
p.buf[1489 as i32]=-0.08083904154004612;
p.buf[1490 as i32]=-0.028438758700310998;
p.buf[1491 as i32]=0.0008215293630255062;
p.buf[1492 as i32]=0.09012088779793012;
p.buf[1493 as i32]=-0.06816763251259611;
p.buf[1494 as i32]=0.08654322604368345;
p.buf[1495 as i32]=0.04672493989108007;
p.buf[1496 as i32]=0.08169446418075943;
p.buf[1497 as i32]=0.016440944247460045;
p.buf[1498 as i32]=0.057134006935721605;
p.buf[1499 as i32]=0.012713966521954497;
p.buf[1500 as i32]=-0.026141325887273602;
p.buf[1501 as i32]=-0.03989220127345095;
p.buf[1502 as i32]=0.09438031467058353;
p.buf[1503 as i32]=0.04770828756466083;
p.buf[1504 as i32]=0.03943332564561865;
p.buf[1505 as i32]=0.05794334146840492;
p.buf[1506 as i32]=0.05449131699229857;
p.buf[1507 as i32]=0.08881422489327419;
p.buf[1508 as i32]=0.05474814716159589;
p.buf[1509 as i32]=0.055686020731554695;
p.buf[1510 as i32]=0.04828554830839903;
p.buf[1511 as i32]=0.007184978587063343;
p.buf[1512 as i32]=0.053475773109184825;
p.buf[1513 as i32]=-0.024043151245042676;
p.buf[1514 as i32]=-0.0485701979562145;
p.buf[1515 as i32]=-0.08544609445008265;
p.buf[1516 as i32]=0.024332138091394073;
p.buf[1517 as i32]=0.05200351198328092;
p.buf[1518 as i32]=0.10193854276270095;
p.buf[1519 as i32]=-0.013481424261298076;
p.buf[1520 as i32]=-0.06502551455746076;
p.buf[1521 as i32]=0.04918275495958552;
p.buf[1522 as i32]=-0.0244612786459158;
p.buf[1523 as i32]=0.06847225650268148;
p.buf[1524 as i32]=-0.0035839091413053564;
p.buf[1525 as i32]=0.04553815888874514;
p.buf[1526 as i32]=0.028116430015982245;
p.buf[1527 as i32]=0.007222381530401383;
p.buf[1528 as i32]=0.09314278026317777;
p.buf[1529 as i32]=0.02185747067940776;
p.buf[1530 as i32]=-0.08461630896086761;
p.buf[1531 as i32]=0.06625628517736194;
p.buf[1532 as i32]=-0.057492588882182866;
p.buf[1533 as i32]=-0.05958279029534593;
p.buf[1534 as i32]=-0.08433829726934784;
p.buf[1535 as i32]=0.07403941065428761;
p.buf[1536 as i32]=0.07288931523745394;
p.buf[1537 as i32]=0.09272470811026097;
p.buf[1538 as i32]=0.06832342209092447;
p.buf[1539 as i32]=0.09075792964473045;
p.buf[1540 as i32]=-0.08302694440186698;
p.buf[1541 as i32]=0.08365290693804348;
p.buf[1542 as i32]=-0.06523012028519153;
p.buf[1543 as i32]=0.09197553526898693;
p.buf[1544 as i32]=0.017176444621244513;
p.buf[1545 as i32]=0.05052803449723121;
p.buf[1546 as i32]=0.020233604524660116;
p.buf[1547 as i32]=-0.02609326732394593;
p.buf[1548 as i32]=-0.06767933782257844;
p.buf[1549 as i32]=-0.07381132308365258;
p.buf[1550 as i32]=0.10168513553851355;
p.buf[1551 as i32]=-0.07057290451108905;
p.buf[1552 as i32]=0.06926946120755817;
p.buf[1553 as i32]=-0.04658673132628596;
p.buf[1554 as i32]=0.08584079247830875;
p.buf[1555 as i32]=0.0975685262424936;
p.buf[1556 as i32]=-0.0697830136880883;
p.buf[1557 as i32]=-0.07488627800254294;
p.buf[1558 as i32]=-0.060561301009284925;
p.buf[1559 as i32]=-0.026293974161908196;
p.buf[1560 as i32]=-0.005275247626335416;
p.buf[1561 as i32]=-0.12524808145722569;
p.buf[1562 as i32]=0.07622530526251237;
p.buf[1563 as i32]=0.08555696542505725;
p.buf[1564 as i32]=-0.08439393522130524;
p.buf[1565 as i32]=0.00770728473067515;
p.buf[1566 as i32]=0.0735887678222738;
p.buf[1567 as i32]=0.017860568828979108;
p.buf[1568 as i32]=-0.021783007664758797;
p.buf[1569 as i32]=-0.016734100495433196;
p.buf[1570 as i32]=0.058966928618314894;
p.buf[1571 as i32]=0.07494692727427874;
p.buf[1572 as i32]=-0.06310983653675259;
p.buf[1573 as i32]=-0.039001442055896396;
p.buf[1574 as i32]=-0.09782924360348301;
p.buf[1575 as i32]=-0.07952682047115874;
p.buf[1576 as i32]=-0.04176601749445028;
p.buf[1577 as i32]=0.08868282970996168;
p.buf[1578 as i32]=-0.04409193099436474;
p.buf[1579 as i32]=0.08068883900257308;
p.buf[1580 as i32]=-0.08131409259168196;
p.buf[1581 as i32]=-0.09626994237481863;
p.buf[1582 as i32]=-0.025362824429738112;
p.buf[1583 as i32]=0.007997288347713186;
p.buf[1584 as i32]=-0.019566683554327134;
p.buf[1585 as i32]=-0.10311657067173614;
p.buf[1586 as i32]=-0.08751567272793614;
p.buf[1587 as i32]=0.04133726565916484;
p.buf[1588 as i32]=-0.08741277887314643;
p.buf[1589 as i32]=-0.006345186209846833;
p.buf[1590 as i32]=-0.057163613967151125;
p.buf[1591 as i32]=-0.014733062652820683;
p.buf[1592 as i32]=0.09444025707278712;
p.buf[1593 as i32]=-0.07228674066054168;
p.buf[1594 as i32]=0.024050013080468405;
p.buf[1595 as i32]=-0.02001677632640228;
p.buf[1596 as i32]=0.06482787300931007;
p.buf[1597 as i32]=-0.05440587677037838;
p.buf[1598 as i32]=0.07186486360150682;
p.buf[1599 as i32]=0.06497809620404885;
p.buf[1600 as i32]=0.03780382870738677;
p.buf[1601 as i32]=0.01598710416396925;
p.buf[1602 as i32]=0.015375143635078567;
p.buf[1603 as i32]=0.10126774906153707;
p.buf[1604 as i32]=0.09524228865257553;
p.buf[1605 as i32]=0.03923528411675825;
p.buf[1606 as i32]=0.016373943154531834;
p.buf[1607 as i32]=-0.06633818529510539;
p.buf[1608 as i32]=-0.08895669412548703;
p.buf[1609 as i32]=-0.08425210600163756;
p.buf[1610 as i32]=-0.017325731066165764;
p.buf[1611 as i32]=-0.020757295635338912;
p.buf[1612 as i32]=-0.02190276629296831;
p.buf[1613 as i32]=0.07249627249599393;
p.buf[1614 as i32]=0.08642928363172026;
p.buf[1615 as i32]=-0.06694613531378774;
p.buf[1616 as i32]=-0.025419210097166713;
p.buf[1617 as i32]=0.006199928501657779;
p.buf[1618 as i32]=0.020259569005722747;
p.buf[1619 as i32]=0.07341387958738822;
p.buf[1620 as i32]=0.08667995579261181;
p.buf[1621 as i32]=-0.033509668251484215;
p.buf[1622 as i32]=0.06578305408514443;
p.buf[1623 as i32]=-0.055027495059216475;
p.buf[1624 as i32]=-0.08669812130630007;
p.buf[1625 as i32]=0.09925297540285262;
p.buf[1626 as i32]=0.05357293236806667;
p.buf[1627 as i32]=-0.08939873525500722;
p.buf[1628 as i32]=0.008265922467952765;
p.buf[1629 as i32]=-0.08152691306771158;
p.buf[1630 as i32]=-0.07792609352167773;
p.buf[1631 as i32]=0.061254998269943094;
p.buf[1632 as i32]=-0.042950250397709874;
p.buf[1633 as i32]=-0.010428379292531952;
p.buf[1634 as i32]=-0.08402622534186739;
p.buf[1635 as i32]=-0.048466785415410246;
p.buf[1636 as i32]=0.028055012531047054;
p.buf[1637 as i32]=0.08836586416892424;
p.buf[1638 as i32]=0.023297121284496552;
p.buf[1639 as i32]=-0.05734276889017895;
p.buf[1640 as i32]=-0.10123281341237608;
p.buf[1641 as i32]=0.13109635034155473;
p.buf[1642 as i32]=-0.045009158117796995;
p.buf[1643 as i32]=-0.017229445699159733;
p.buf[1644 as i32]=0.06171716925797112;
p.buf[1645 as i32]=-0.011722344690245473;
p.buf[1646 as i32]=0.013413988134586293;
p.buf[1647 as i32]=-0.052470889986407775;
p.buf[1648 as i32]=0.00941531118510766;
p.buf[1649 as i32]=0.02540544882931396;
p.buf[1650 as i32]=-0.022332181388059383;
p.buf[1651 as i32]=-0.020075577096770672;
p.buf[1652 as i32]=0.05953001906868665;
p.buf[1653 as i32]=0.010540613756364206;
p.buf[1654 as i32]=-0.0016838195127524852;
p.buf[1655 as i32]=-0.035973889466349905;
p.buf[1656 as i32]=-0.01091257657983903;
p.buf[1657 as i32]=-0.009768168704270483;
p.buf[1658 as i32]=-0.019733272245550167;
p.buf[1659 as i32]=0.0003393146977901584;
p.buf[1660 as i32]=-0.005036997332276981;
p.buf[1661 as i32]=-0.007432311070289298;
p.buf[1662 as i32]=0.0017167601850117094;
p.buf[1663 as i32]=0.023548601596254673;
p.buf[1664 as i32]=0.03939191397384737;
p.buf[1665 as i32]=0.029195009650008905;
p.buf[1666 as i32]=-0.002424710212759723;
p.buf[1667 as i32]=-0.04818826152371241;
p.buf[1668 as i32]=0.05129867459825784;
p.buf[1669 as i32]=0.02075183346569805;
p.buf[1670 as i32]=-0.05126675476013249;
p.buf[1671 as i32]=-0.05276829882340909;
p.buf[1672 as i32]=-0.06923102097111336;
p.buf[1673 as i32]=-0.07026959251847285;
p.buf[1674 as i32]=-0.09272047639387637;
p.buf[1675 as i32]=0.07414059927311675;
p.buf[1676 as i32]=0.09562247238000164;
p.buf[1677 as i32]=-0.001710998005905647;
p.buf[1678 as i32]=-0.033419705252254295;
p.buf[1679 as i32]=-0.10333201058990714;
p.buf[1680 as i32]=0.06692689753891681;
p.buf[1681 as i32]=0.04095414455948087;
p.buf[1682 as i32]=-0.028027183262575663;
p.buf[1683 as i32]=0.07599464774942612;
p.buf[1684 as i32]=0.05188663940172608;
p.buf[1685 as i32]=0.03172429974099195;
p.buf[1686 as i32]=-0.07960236333813678;
p.buf[1687 as i32]=-0.08622590722762982;
p.buf[1688 as i32]=0.082467899763572;
p.buf[1689 as i32]=-0.07038120630642034;
p.buf[1690 as i32]=0.11163313098223401;
p.buf[1691 as i32]=0.04677952803143754;
p.buf[1692 as i32]=0.021076225781454325;
p.buf[1693 as i32]=-0.03697745088959526;
p.buf[1694 as i32]=-0.06658762395326266;
p.buf[1695 as i32]=0.02221448098604342;
p.buf[1696 as i32]=-0.10468311161116847;
p.buf[1697 as i32]=-0.06021048267444775;
p.buf[1698 as i32]=0.08087425946451893;
p.buf[1699 as i32]=-0.005335877839553387;
p.buf[1700 as i32]=0.033880641581120786;
p.buf[1701 as i32]=0.007709850201316767;
p.buf[1702 as i32]=0.09537988506958814;
p.buf[1703 as i32]=0.11723408381797808;
p.buf[1704 as i32]=0.07648600021718137;
p.buf[1705 as i32]=0.06759426596065558;
p.buf[1706 as i32]=-0.08226624674120732;
p.buf[1707 as i32]=-0.06833042377670416;
p.buf[1708 as i32]=-0.054700828727276156;
p.buf[1709 as i32]=-0.022305834406539157;
p.buf[1710 as i32]=-0.05210695941590642;
p.buf[1711 as i32]=0.025810071301151625;
p.buf[1712 as i32]=-0.0691193886313717;
p.buf[1713 as i32]=-0.026558294994372254;
p.buf[1714 as i32]=-0.017518616091500377;
p.buf[1715 as i32]=-0.02955082932509531;
p.buf[1716 as i32]=-0.05947945855261138;
p.buf[1717 as i32]=0.10404947780619056;
p.buf[1718 as i32]=-0.01755581310806302;
p.buf[1719 as i32]=-0.04948094417986738;
p.buf[1720 as i32]=-0.08119909847209685;
p.buf[1721 as i32]=0.07625318633256854;
p.buf[1722 as i32]=-0.11409454813772864;
p.buf[1723 as i32]=0.09155113885300632;
p.buf[1724 as i32]=-0.07035534728887255;
p.buf[1725 as i32]=0.0704042020973515;
p.buf[1726 as i32]=-0.01915905466153801;
p.buf[1727 as i32]=0.035612172996846;
p.buf[1728 as i32]=0.08423097979412614;
p.buf[1729 as i32]=0.061767893196865715;
p.buf[1730 as i32]=0.03571528198820452;
p.buf[1731 as i32]=0.20730360077666518;
p.buf[1732 as i32]=0.009311859358125195;
p.buf[1733 as i32]=-0.08479547125408478;
p.buf[1734 as i32]=-0.02655223035806701;
p.buf[1735 as i32]=-0.04691963897881716;
p.buf[1736 as i32]=0.10481984337777397;
p.buf[1737 as i32]=-0.2103919157237154;
p.buf[1738 as i32]=0.05887401055610184;
p.buf[1739 as i32]=0.13644319977301284;
p.buf[1740 as i32]=0.013278793179136774;
p.buf[1741 as i32]=-0.08596203816172067;
p.buf[1742 as i32]=-0.02761769288738754;
p.buf[1743 as i32]=-0.13564479856599126;
p.buf[1744 as i32]=0.07818764226360542;
p.buf[1745 as i32]=0.010220254257935229;
p.buf[1746 as i32]=-0.03947715882113618;
p.buf[1747 as i32]=-0.05202233499760363;
p.buf[1748 as i32]=-0.007154844063773815;
p.buf[1749 as i32]=0.009203381770980025;
p.buf[1750 as i32]=-0.00887764593015537;
p.buf[1751 as i32]=-0.08860782057596268;
p.buf[1752 as i32]=0.014354756025870816;
p.buf[1753 as i32]=-0.09503044825848488;
p.buf[1754 as i32]=-0.004761761949416451;
p.buf[1755 as i32]=-0.042860834522408506;
p.buf[1756 as i32]=-0.024986119196316037;
p.buf[1757 as i32]=0.07028227733038775;
p.buf[1758 as i32]=0.07251949365640607;
p.buf[1759 as i32]=-0.03801261419752314;
p.buf[1760 as i32]=0.08688337634248354;
p.buf[1761 as i32]=-0.06053252194717936;
p.buf[1762 as i32]=-0.04786628300996589;
p.buf[1763 as i32]=0.026135254472934424;
p.buf[1764 as i32]=0.07385437571448529;
p.buf[1765 as i32]=0.0492134986757249;
p.buf[1766 as i32]=-0.0925817505627443;
p.buf[1767 as i32]=0.09090112422736879;
p.buf[1768 as i32]=-0.03326740962508782;
p.buf[1769 as i32]=0.07591402009758809;
p.buf[1770 as i32]=-0.008387958794530977;
p.buf[1771 as i32]=-0.04165944551358848;
p.buf[1772 as i32]=0.09581826309564281;
p.buf[1773 as i32]=0.03683486031163989;
p.buf[1774 as i32]=0.05983967950278893;
p.buf[1775 as i32]=-0.04351019011176436;
p.buf[1776 as i32]=0.03207532939222286;
p.buf[1777 as i32]=-0.05035698519410682;
p.buf[1778 as i32]=0.006897330600863107;
p.buf[1779 as i32]=-0.05198198616288396;
p.buf[1780 as i32]=-0.0736690165102208;
p.buf[1781 as i32]=0.008446317881154743;
p.buf[1782 as i32]=-0.07705273732962217;
p.buf[1783 as i32]=-0.012200853703806481;
p.buf[1784 as i32]=0.06282726200417478;
p.buf[1785 as i32]=0.06313275811050686;
p.buf[1786 as i32]=-0.08440535522056765;
p.buf[1787 as i32]=-0.04328234995385862;
p.buf[1788 as i32]=-0.0465462505999746;
p.buf[1789 as i32]=-0.016450118338504273;
p.buf[1790 as i32]=-0.06154604751457352;
p.buf[1791 as i32]=0.031504200364610276;
p.buf[1792 as i32]=-0.08466149035448911;
p.buf[1793 as i32]=-0.009461923557365323;
p.buf[1794 as i32]=-0.05009387639376334;
p.buf[1795 as i32]=-0.03229770518266978;
p.buf[1796 as i32]=-0.004619831988926397;
p.buf[1797 as i32]=-0.035774699352327834;
p.buf[1798 as i32]=-0.04028136121014402;
p.buf[1799 as i32]=0.034485933651368074;
p.buf[1800 as i32]=0.03496638508125716;
p.buf[1801 as i32]=-0.06825763204782172;
p.buf[1802 as i32]=-0.0703181211760494;
p.buf[1803 as i32]=0.030687210988333186;
p.buf[1804 as i32]=0.0063995469176094085;
p.buf[1805 as i32]=-0.0796225858326953;
p.buf[1806 as i32]=-0.026081225499998743;
p.buf[1807 as i32]=0.03764508767956741;
p.buf[1808 as i32]=-0.08791140176059245;
p.buf[1809 as i32]=0.05823878002583816;
p.buf[1810 as i32]=-0.04647038006448394;
p.buf[1811 as i32]=-0.06195022504659652;
p.buf[1812 as i32]=0.07969096896870802;
p.buf[1813 as i32]=0.09008818063905723;
p.buf[1814 as i32]=-0.06679535827488449;
p.buf[1815 as i32]=-0.1150264808562625;
p.buf[1816 as i32]=0.04921171306339788;
p.buf[1817 as i32]=0.04085757149211889;
p.buf[1818 as i32]=-0.08823424540145648;
p.buf[1819 as i32]=0.07451012290410072;
p.buf[1820 as i32]=-0.06530724949864883;
p.buf[1821 as i32]=-0.07753637311865827;
p.buf[1822 as i32]=0.025510487204657737;
p.buf[1823 as i32]=0.03546452239034939;
p.buf[1824 as i32]=-0.006545954635154034;
p.buf[1825 as i32]=0.07077080385128497;
p.buf[1826 as i32]=0.05775944914282841;
p.buf[1827 as i32]=-0.056842157827009944;
p.buf[1828 as i32]=-0.029978896144188593;
p.buf[1829 as i32]=0.022101852141134266;
p.buf[1830 as i32]=0.03377219722209441;
p.buf[1831 as i32]=0.11576923432636448;
p.buf[1832 as i32]=-0.01256681828733903;
p.buf[1833 as i32]=0.06463525865936658;
p.buf[1834 as i32]=-0.04173014166440594;
p.buf[1835 as i32]=-0.025590808858938816;
p.buf[1836 as i32]=0.03580247923169453;
p.buf[1837 as i32]=0.07159915151464595;
p.buf[1838 as i32]=-0.007708526415656686;
p.buf[1839 as i32]=0.09383279248743132;
p.buf[1840 as i32]=-0.04965381874640667;
p.buf[1841 as i32]=0.04891665533764295;
p.buf[1842 as i32]=0.005037561825866659;
p.buf[1843 as i32]=0.023216996082886316;
p.buf[1844 as i32]=0.09195953081323163;
p.buf[1845 as i32]=0.004717787234757015;
p.buf[1846 as i32]=0.005322426922335667;
p.buf[1847 as i32]=-0.0009130850431704504;
p.buf[1848 as i32]=-0.06338783202298703;
p.buf[1849 as i32]=0.07121086910257429;
p.buf[1850 as i32]=-0.013470856046348897;
p.buf[1851 as i32]=0.10705642601264116;
p.buf[1852 as i32]=-0.005121972792231505;
p.buf[1853 as i32]=0.036003392759654015;
p.buf[1854 as i32]=-0.06793851060094554;
p.buf[1855 as i32]=-0.05338584832143753;
p.buf[1856 as i32]=0.0013505950776587403;
p.buf[1857 as i32]=0.03205055137045168;
p.buf[1858 as i32]=0.06408365125117828;
p.buf[1859 as i32]=-0.030034107820872482;
p.buf[1860 as i32]=-0.019961816776550487;
p.buf[1861 as i32]=-0.014345730705073204;
p.buf[1862 as i32]=-0.045147616863368385;
p.buf[1863 as i32]=0.043091195160386446;
p.buf[1864 as i32]=0.06476427153123422;
p.buf[1865 as i32]=-0.09052477491779082;
p.buf[1866 as i32]=-0.047426165562736516;
p.buf[1867 as i32]=-0.03830158287376643;
p.buf[1868 as i32]=0.08515341339113931;
p.buf[1869 as i32]=0.03010775908489287;
p.buf[1870 as i32]=0.03896221624543216;
p.buf[1871 as i32]=0.0879774745068523;
p.buf[1872 as i32]=-0.05817828117950419;
p.buf[1873 as i32]=-0.06475367386077491;
p.buf[1874 as i32]=0.07763464825041912;
p.buf[1875 as i32]=-0.08394826243969464;
p.buf[1876 as i32]=-0.01340522786848756;
p.buf[1877 as i32]=0.08521594894579645;
p.buf[1878 as i32]=-0.09375352793980327;
p.buf[1879 as i32]=0.03994949416408737;
p.buf[1880 as i32]=0.03988870875303539;
p.buf[1881 as i32]=0.09041943959660892;
p.buf[1882 as i32]=0.040260901943147215;
p.buf[1883 as i32]=0.07476440639436827;
p.buf[1884 as i32]=0.08639261181841244;
p.buf[1885 as i32]=0.005640198133162141;
p.buf[1886 as i32]=0.023726469212784106;
p.buf[1887 as i32]=0.03941435384901217;
p.buf[1888 as i32]=0.059948960280517466;
p.buf[1889 as i32]=0.009462934655208912;
p.buf[1890 as i32]=-0.08078093765880304;
p.buf[1891 as i32]=0.00596492518442086;
p.buf[1892 as i32]=-0.01950144106218415;
p.buf[1893 as i32]=-0.08543780557501286;
p.buf[1894 as i32]=0.06527375315375379;
p.buf[1895 as i32]=0.07930241903279527;
p.buf[1896 as i32]=0.026918790678621907;
p.buf[1897 as i32]=-0.08949364259735254;
p.buf[1898 as i32]=-0.05180497761877794;
p.buf[1899 as i32]=-0.06684847379151716;
p.buf[1900 as i32]=-0.08405000598778824;
p.buf[1901 as i32]=0.0637276931012655;
p.buf[1902 as i32]=-0.037591737240246316;
p.buf[1903 as i32]=-0.0559524325877522;
p.buf[1904 as i32]=0.04777747543476127;
p.buf[1905 as i32]=-0.037277363795206006;
p.buf[1906 as i32]=-0.10430234231541095;
p.buf[1907 as i32]=0.10634203936496045;
p.buf[1908 as i32]=0.10233360791170434;
p.buf[1909 as i32]=-0.020222388543805772;
p.buf[1910 as i32]=0.01973807208142353;
p.buf[1911 as i32]=-0.026837001390931665;
p.buf[1912 as i32]=0.0011615091844721572;
p.buf[1913 as i32]=-0.09257228182540994;
p.buf[1914 as i32]=-0.02219544643129359;
p.buf[1915 as i32]=0.1040716870187432;
p.buf[1916 as i32]=-0.021431252566576593;
p.buf[1917 as i32]=-0.08196230207625269;
p.buf[1918 as i32]=-0.08462855197321195;
p.buf[1919 as i32]=0.020529017286356616;
p.buf[1920 as i32]=1.1323311895494318e-18;
p.buf[1921 as i32]=1.6160764014454165e-18;
p.buf[1922 as i32]=-1.2484766220962376e-19;
p.buf[1923 as i32]=-4.721327195717602e-19;
p.buf[1924 as i32]=2.463176514269182e-18;
p.buf[1925 as i32]=-1.1153160555675213e-18;
p.buf[1926 as i32]=1.2166559570990755e-19;
p.buf[1927 as i32]=-4.369576870390084e-19;
p.buf[1928 as i32]=1.8472892880364208e-18;
p.buf[1929 as i32]=1.0801549178355169e-18;
p.buf[1930 as i32]=5.522538455226476e-20;
p.buf[1931 as i32]=-4.2298465412636936e-19;
p.buf[1932 as i32]=7.858675620541167e-19;
p.buf[1933 as i32]=-9.842352627066994e-19;
p.buf[1934 as i32]=-3.7901573664775624e-19;
p.buf[1935 as i32]=-2.855925173408982e-19;
p.buf[1936 as i32]=-0.18180121456938886;
p.buf[1937 as i32]=-0.14595618658224513;
p.buf[1938 as i32]=-0.04736286749521445;
p.buf[1939 as i32]=-0.12766921859326677;
p.buf[1940 as i32]=0.0832808791404277;
p.buf[1941 as i32]=-0.029661610168387594;
p.buf[1942 as i32]=-0.01177864033036414;
p.buf[1943 as i32]=0.19407978548079394;
p.buf[1944 as i32]=-0.04807973061818603;
p.buf[1945 as i32]=-0.038392777879966034;
p.buf[1946 as i32]=0.05069095118602876;
p.buf[1947 as i32]=-0.10657051066698808;
p.buf[1948 as i32]=-0.05066676156510589;
p.buf[1949 as i32]=0.11541635525379638;
p.buf[1950 as i32]=-0.029231401335112553;
p.buf[1951 as i32]=0.10445672310277518;
p.buf[1952 as i32]=-0.17198150971766357;
p.buf[1953 as i32]=-0.11693428349877726;
p.buf[1954 as i32]=0.017008797550624174;
p.buf[1955 as i32]=0.009480171713783998;
p.buf[1956 as i32]=0.18577919391679173;
p.buf[1957 as i32]=0.04240965138396981;
p.buf[1958 as i32]=-0.09772171152613987;
p.buf[1959 as i32]=0.23281004920583914;
p.buf[1960 as i32]=-0.05889792120095688;
p.buf[1961 as i32]=0.1457438882193543;
p.buf[1962 as i32]=0.08926217905301236;
p.buf[1963 as i32]=-0.17605142057528045;
p.buf[1964 as i32]=0.01647718844616474;
p.buf[1965 as i32]=0.2320402939140546;
p.buf[1966 as i32]=-0.13393873821392704;
p.buf[1967 as i32]=0.15993530680240384;
p.buf[1968 as i32]=0.09893124018191896;
p.buf[1969 as i32]=-0.07532863736152971;
p.buf[1970 as i32]=0.019234441902638854;
p.buf[1971 as i32]=0.07595903806623525;
p.buf[1972 as i32]=0.007626738392874803;
p.buf[1973 as i32]=-0.05348197906104621;
p.buf[1974 as i32]=-0.09223600103707803;
p.buf[1975 as i32]=-0.17665769676074455;
p.buf[1976 as i32]=0.08134706410115025;
p.buf[1977 as i32]=0.06627547767786945;
p.buf[1978 as i32]=-0.03342386815451417;
p.buf[1979 as i32]=0.06727994670499228;
p.buf[1980 as i32]=-0.09352033136105922;
p.buf[1981 as i32]=-0.024903250814738955;
p.buf[1982 as i32]=0.0926226524251604;
p.buf[1983 as i32]=-0.0767039965151503;
p.buf[1984 as i32]=-0.014945358126425393;
p.buf[1985 as i32]=-0.0024441267262170726;
p.buf[1986 as i32]=-0.04685295631050366;
p.buf[1987 as i32]=-0.08894903519456537;
p.buf[1988 as i32]=0.034324750220657424;
p.buf[1989 as i32]=-0.08805961091341453;
p.buf[1990 as i32]=0.03682591599266138;
p.buf[1991 as i32]=-0.026097633201078326;
p.buf[1992 as i32]=-0.084958417085167;
p.buf[1993 as i32]=-0.047149675505276434;
p.buf[1994 as i32]=0.11272946477751554;
p.buf[1995 as i32]=0.10439274653426799;
p.buf[1996 as i32]=0.08542270698765922;
p.buf[1997 as i32]=0.028571448576005243;
p.buf[1998 as i32]=0.07249501248246037;
p.buf[1999 as i32]=-0.028709268848446542;
p.buf[2000 as i32]=-0.020156572660641324;
p.buf[2001 as i32]=0.010800632029193576;
p.buf[2002 as i32]=0.07152652325806225;
p.buf[2003 as i32]=0.07391822364021884;
p.buf[2004 as i32]=0.048583514543929854;
p.buf[2005 as i32]=-0.03646268256440531;
p.buf[2006 as i32]=0.056289419762415596;
p.buf[2007 as i32]=0.048832567222956855;
p.buf[2008 as i32]=-0.062247199681935504;
p.buf[2009 as i32]=-0.01596418468036431;
p.buf[2010 as i32]=0.02698876718270165;
p.buf[2011 as i32]=0.015321152263904465;
p.buf[2012 as i32]=0.0019296763311032103;
p.buf[2013 as i32]=0.04596309536591729;
p.buf[2014 as i32]=-0.026007055030775807;
p.buf[2015 as i32]=0.023301115031561306;
p.buf[2016 as i32]=-0.09939811659563762;
p.buf[2017 as i32]=-0.14889130068314343;
p.buf[2018 as i32]=0.09916536827260218;
p.buf[2019 as i32]=-0.030930170541871704;
p.buf[2020 as i32]=0.07961955296488042;
p.buf[2021 as i32]=-0.060085736333730155;
p.buf[2022 as i32]=-0.019305170016775928;
p.buf[2023 as i32]=-0.04442599360763895;
p.buf[2024 as i32]=-0.016489404075881616;
p.buf[2025 as i32]=0.024862078279377666;
p.buf[2026 as i32]=-0.15700588775790025;
p.buf[2027 as i32]=-0.06478425304113929;
p.buf[2028 as i32]=-0.051974216480357875;
p.buf[2029 as i32]=0.09422967522206374;
p.buf[2030 as i32]=-0.15506553142735105;
p.buf[2031 as i32]=0.010878758498443669;
p.buf[2032 as i32]=-0.11396605492539252;
p.buf[2033 as i32]=-0.18898276563852862;
p.buf[2034 as i32]=-0.138930504567037;
p.buf[2035 as i32]=-0.15246426472678293;
p.buf[2036 as i32]=0.19521714857820208;
p.buf[2037 as i32]=-0.04603835187759261;
p.buf[2038 as i32]=-0.0294261034522209;
p.buf[2039 as i32]=0.2577090573502917;
p.buf[2040 as i32]=0.05244415518952003;
p.buf[2041 as i32]=0.11315630112478413;
p.buf[2042 as i32]=-0.023184562102920293;
p.buf[2043 as i32]=-0.19141593364553486;
p.buf[2044 as i32]=0.0192675995152743;
p.buf[2045 as i32]=0.09230358694250684;
p.buf[2046 as i32]=-0.025743675058051346;
p.buf[2047 as i32]=0.10037039635465814;
p.buf[2048 as i32]=-0.05919901967874573;
p.buf[2049 as i32]=-0.07311753303278451;
p.buf[2050 as i32]=-0.06422761667823239;
p.buf[2051 as i32]=0.03302334455218801;
p.buf[2052 as i32]=0.07661836326851794;
p.buf[2053 as i32]=-0.032032640262317946;
p.buf[2054 as i32]=-0.03301210646148797;
p.buf[2055 as i32]=0.050971753222601474;
p.buf[2056 as i32]=0.06897141934824522;
p.buf[2057 as i32]=0.12307110193698015;
p.buf[2058 as i32]=-0.05288070811730006;
p.buf[2059 as i32]=-0.08955624320304831;
p.buf[2060 as i32]=0.05976859898516139;
p.buf[2061 as i32]=-0.0021913317808577933;
p.buf[2062 as i32]=-0.014019006919687335;
p.buf[2063 as i32]=0.11499768630886625;
p.buf[2064 as i32]=0.04619253671677356;
p.buf[2065 as i32]=-0.06760486462864766;
p.buf[2066 as i32]=-0.07104952253905832;
p.buf[2067 as i32]=0.02630595091471555;
p.buf[2068 as i32]=0.01948116489498613;
p.buf[2069 as i32]=0.09177770619528354;
p.buf[2070 as i32]=0.07068696348613718;
p.buf[2071 as i32]=0.09974602594912035;
p.buf[2072 as i32]=-0.03845199000392545;
p.buf[2073 as i32]=0.02557677731469696;
p.buf[2074 as i32]=-0.029510796702817255;
p.buf[2075 as i32]=-0.03830186406809996;
p.buf[2076 as i32]=0.09329879759447741;
p.buf[2077 as i32]=-0.05636781035767187;
p.buf[2078 as i32]=0.003253277416747237;
p.buf[2079 as i32]=0.03280649367532111;
p.buf[2080 as i32]=-0.09132909232141466;
p.buf[2081 as i32]=-0.037965615685645854;
p.buf[2082 as i32]=0.029846927562037603;
p.buf[2083 as i32]=-0.023148441993820705;
p.buf[2084 as i32]=0.07298557527580293;
p.buf[2085 as i32]=-0.12626275602724416;
p.buf[2086 as i32]=-0.07278570938479109;
p.buf[2087 as i32]=-0.06506061029852703;
p.buf[2088 as i32]=0.10314393359489726;
p.buf[2089 as i32]=0.06591780581144166;
p.buf[2090 as i32]=0.031705341225688626;
p.buf[2091 as i32]=-0.08498826217360181;
p.buf[2092 as i32]=-0.08101788818495775;
p.buf[2093 as i32]=-0.06653003676819473;
p.buf[2094 as i32]=-0.021677986972071926;
p.buf[2095 as i32]=-0.044998495297775644;
p.buf[2096 as i32]=-0.10441224827527902;
p.buf[2097 as i32]=-0.03564596978619849;
p.buf[2098 as i32]=-0.02246224809137944;
p.buf[2099 as i32]=0.03894572833848226;
p.buf[2100 as i32]=0.04225131029057607;
p.buf[2101 as i32]=0.05802798764197742;
p.buf[2102 as i32]=-0.04386488387109679;
p.buf[2103 as i32]=0.04614105590371243;
p.buf[2104 as i32]=-0.018783511050016268;
p.buf[2105 as i32]=-0.05262053693374537;
p.buf[2106 as i32]=0.10936236349136513;
p.buf[2107 as i32]=-0.08598795538846624;
p.buf[2108 as i32]=-0.03577253826074672;
p.buf[2109 as i32]=0.026500406573652616;
p.buf[2110 as i32]=-0.051752632559494506;
p.buf[2111 as i32]=0.07550122785572957;
p.buf[2112 as i32]=-0.16265533711582605;
p.buf[2113 as i32]=-0.11983008204696093;
p.buf[2114 as i32]=-0.0486424843755402;
p.buf[2115 as i32]=-0.07883644300609045;
p.buf[2116 as i32]=0.11080534677548468;
p.buf[2117 as i32]=0.08679842636615784;
p.buf[2118 as i32]=-0.0656414894597729;
p.buf[2119 as i32]=0.16897783617852738;
p.buf[2120 as i32]=-0.09008807302907193;
p.buf[2121 as i32]=0.030504005852618015;
p.buf[2122 as i32]=-0.030285239618025237;
p.buf[2123 as i32]=-0.126913454795229;
p.buf[2124 as i32]=0.06382398375087017;
p.buf[2125 as i32]=0.04191430560359405;
p.buf[2126 as i32]=0.017288743633728225;
p.buf[2127 as i32]=0.17216943423182315;
p.buf[2128 as i32]=-0.02511259672050204;
p.buf[2129 as i32]=-0.09514979819510683;
p.buf[2130 as i32]=-0.008179279398819702;
p.buf[2131 as i32]=-0.09415009276382717;
p.buf[2132 as i32]=0.09779116127693796;
p.buf[2133 as i32]=-0.026694942372404724;
p.buf[2134 as i32]=-0.02293468052434162;
p.buf[2135 as i32]=0.15625959129450712;
p.buf[2136 as i32]=0.03090710620068853;
p.buf[2137 as i32]=0.07790606581720562;
p.buf[2138 as i32]=0.11599061244418145;
p.buf[2139 as i32]=-0.10489089158590263;
p.buf[2140 as i32]=0.0955320742056064;
p.buf[2141 as i32]=-0.028826109279423313;
p.buf[2142 as i32]=-0.0058783301982895265;
p.buf[2143 as i32]=-0.08049968357998685;
p.buf[2144 as i32]=0.02857079912864361;
p.buf[2145 as i32]=0.008881325667445164;
p.buf[2146 as i32]=-0.12038376972486102;
p.buf[2147 as i32]=0.005207583266275931;
p.buf[2148 as i32]=-0.05738844187045487;
p.buf[2149 as i32]=0.07250660179552781;
p.buf[2150 as i32]=0.019755747727096713;
p.buf[2151 as i32]=0.10833195379179246;
p.buf[2152 as i32]=0.004079100318502015;
p.buf[2153 as i32]=-0.008223709580585478;
p.buf[2154 as i32]=-0.061531097782634825;
p.buf[2155 as i32]=0.01358819194127841;
p.buf[2156 as i32]=-0.0193482981817698;
p.buf[2157 as i32]=0.016082006327661838;
p.buf[2158 as i32]=-0.03071449885593874;
p.buf[2159 as i32]=0.0838406361831764;
p.buf[2160 as i32]=-0.09840019196802292;
p.buf[2161 as i32]=0.010523043201816231;
p.buf[2162 as i32]=0.019215736141285075;
p.buf[2163 as i32]=-0.09087195454166727;
p.buf[2164 as i32]=0.08867501736527368;
p.buf[2165 as i32]=0.11842190286242263;
p.buf[2166 as i32]=0.060195198415318056;
p.buf[2167 as i32]=0.06789103365609349;
p.buf[2168 as i32]=-0.08242242272970568;
p.buf[2169 as i32]=-0.05895682982786159;
p.buf[2170 as i32]=-0.0075821342674393345;
p.buf[2171 as i32]=-0.08758540120906648;
p.buf[2172 as i32]=0.013885291127853907;
p.buf[2173 as i32]=0.04582824301766383;
p.buf[2174 as i32]=-0.0543558963911777;
p.buf[2175 as i32]=0.10527237552142109;
p.buf[2176 as i32]=-0.020608948165358843;
p.buf[2177 as i32]=-0.04261760262629552;
p.buf[2178 as i32]=0.12333772162323749;
p.buf[2179 as i32]=0.03503832219986457;
p.buf[2180 as i32]=-0.06883763547476633;
p.buf[2181 as i32]=-0.08899179755771697;
p.buf[2182 as i32]=-0.023779062823793367;
p.buf[2183 as i32]=-0.04462022460136185;
p.buf[2184 as i32]=-0.07000813907835784;
p.buf[2185 as i32]=-9.417738574449647e-05;
p.buf[2186 as i32]=-0.06492784264198848;
p.buf[2187 as i32]=0.016341133104516223;
p.buf[2188 as i32]=-0.12668523656061784;
p.buf[2189 as i32]=-0.03105330897262648;
p.buf[2190 as i32]=0.004127334300464029;
p.buf[2191 as i32]=-0.04938719074251091;
p.buf[2192 as i32]=0.003933523573937202;
p.buf[2193 as i32]=-0.036211129285550425;
p.buf[2194 as i32]=0.024237931083496894;
p.buf[2195 as i32]=0.0278025115281176;
p.buf[2196 as i32]=0.01893986074918974;
p.buf[2197 as i32]=-0.008848557685489701;
p.buf[2198 as i32]=-0.0046447360548100645;
p.buf[2199 as i32]=-0.006238742262142128;
p.buf[2200 as i32]=-0.022127849224462082;
p.buf[2201 as i32]=-0.009802314541643124;
p.buf[2202 as i32]=0.03893866160050496;
p.buf[2203 as i32]=-0.06041023794089293;
p.buf[2204 as i32]=-0.009131550241046291;
p.buf[2205 as i32]=-0.04260311732185747;
p.buf[2206 as i32]=-0.05848854571550145;
p.buf[2207 as i32]=0.013273318188267288;
p.buf[2208 as i32]=0.14280178932367454;
p.buf[2209 as i32]=0.2088075832922206;
p.buf[2210 as i32]=-0.020607300562852506;
p.buf[2211 as i32]=0.04041098970343762;
p.buf[2212 as i32]=0.02029297649736022;
p.buf[2213 as i32]=0.1750068145394595;
p.buf[2214 as i32]=0.19683050344004543;
p.buf[2215 as i32]=0.09236127794407803;
p.buf[2216 as i32]=0.006761592378496826;
p.buf[2217 as i32]=0.1260212453074901;
p.buf[2218 as i32]=0.03365269621296544;
p.buf[2219 as i32]=0.20414177887451998;
p.buf[2220 as i32]=-2.9266789976532446e-05;
p.buf[2221 as i32]=0.0018942959228408184;
p.buf[2222 as i32]=0.13753395180843397;
p.buf[2223 as i32]=-0.017070262598336827;
p.buf[2224 as i32]=-0.03799104389899491;
p.buf[2225 as i32]=-0.0433394890849321;
p.buf[2226 as i32]=-0.0953723456001316;
p.buf[2227 as i32]=-0.08351762293397805;
p.buf[2228 as i32]=-0.07032662170344009;
p.buf[2229 as i32]=-0.015095900543876679;
p.buf[2230 as i32]=0.06499935489054805;
p.buf[2231 as i32]=-0.012967094103132636;
p.buf[2232 as i32]=0.04709354753741933;
p.buf[2233 as i32]=0.005485524837502691;
p.buf[2234 as i32]=-0.06691165718512869;
p.buf[2235 as i32]=0.07304442040636762;
p.buf[2236 as i32]=-0.06678298077900956;
p.buf[2237 as i32]=0.060359998619965174;
p.buf[2238 as i32]=0.1052979031251809;
p.buf[2239 as i32]=0.08653948830586161;
p.buf[2240 as i32]=0.04880379078841443;
p.buf[2241 as i32]=0.0005548220886157323;
p.buf[2242 as i32]=0.04172837881231599;
p.buf[2243 as i32]=0.0419369169667616;
p.buf[2244 as i32]=0.0031282300547665932;
p.buf[2245 as i32]=-0.037205106100430096;
p.buf[2246 as i32]=-0.035055449128469376;
p.buf[2247 as i32]=0.004965595080946555;
p.buf[2248 as i32]=0.005398038423824389;
p.buf[2249 as i32]=0.07324810479649917;
p.buf[2250 as i32]=-0.016811923051621023;
p.buf[2251 as i32]=0.10868840266110802;
p.buf[2252 as i32]=0.10934249639180252;
p.buf[2253 as i32]=0.09703431617408217;
p.buf[2254 as i32]=0.019870415949974903;
p.buf[2255 as i32]=-0.1250342706490313;
p.buf[2256 as i32]=0.10014342256157163;
p.buf[2257 as i32]=0.07153505617542458;
p.buf[2258 as i32]=-0.106781273081334;
p.buf[2259 as i32]=0.06404718308918897;
p.buf[2260 as i32]=-0.05752421199794886;
p.buf[2261 as i32]=-0.04502032059647406;
p.buf[2262 as i32]=0.13667765952507224;
p.buf[2263 as i32]=0.030533160952237105;
p.buf[2264 as i32]=0.09022306366138759;
p.buf[2265 as i32]=-0.015739561046656043;
p.buf[2266 as i32]=0.1004468995616434;
p.buf[2267 as i32]=0.1339568731416118;
p.buf[2268 as i32]=0.04904645051657488;
p.buf[2269 as i32]=0.010435913271650518;
p.buf[2270 as i32]=0.05719199940037981;
p.buf[2271 as i32]=-0.028633940751126834;
p.buf[2272 as i32]=-0.15766857297441342;
p.buf[2273 as i32]=-0.13134621452012266;
p.buf[2274 as i32]=0.19051895839995953;
p.buf[2275 as i32]=0.027543627450968645;
p.buf[2276 as i32]=-0.08356470651538614;
p.buf[2277 as i32]=-0.03328590801182433;
p.buf[2278 as i32]=-0.061299508999490826;
p.buf[2279 as i32]=0.04455188200862199;
p.buf[2280 as i32]=-0.077164004779355;
p.buf[2281 as i32]=0.1513138770430205;
p.buf[2282 as i32]=0.009322866394903243;
p.buf[2283 as i32]=-0.14745168398948455;
p.buf[2284 as i32]=-0.036699811351415416;
p.buf[2285 as i32]=-0.08984370056878269;
p.buf[2286 as i32]=-0.11020320909781345;
p.buf[2287 as i32]=0.064660686495733;
p.buf[2288 as i32]=-0.009862760727956579;
p.buf[2289 as i32]=-0.05744930588453981;
p.buf[2290 as i32]=0.05505684892323886;
p.buf[2291 as i32]=0.09544159255062476;
p.buf[2292 as i32]=0.03704683776427776;
p.buf[2293 as i32]=0.056852542240089565;
p.buf[2294 as i32]=-0.13970463023828114;
p.buf[2295 as i32]=-0.07743236131391629;
p.buf[2296 as i32]=0.011343487685422562;
p.buf[2297 as i32]=0.051388141874922105;
p.buf[2298 as i32]=0.03935980374657956;
p.buf[2299 as i32]=-0.10002175569012198;
p.buf[2300 as i32]=-0.08135213503836193;
p.buf[2301 as i32]=0.027807171209244082;
p.buf[2302 as i32]=-0.08989203851412084;
p.buf[2303 as i32]=-0.07730851552939702;
p.buf[2304 as i32]=-0.049289021993605214;
p.buf[2305 as i32]=-0.2415697952070466;
p.buf[2306 as i32]=0.07651141993713642;
p.buf[2307 as i32]=-0.007435479198264387;
p.buf[2308 as i32]=0.05681163478407089;
p.buf[2309 as i32]=0.016396296703551052;
p.buf[2310 as i32]=-0.16449094263815775;
p.buf[2311 as i32]=-0.1320251045207319;
p.buf[2312 as i32]=-0.07931786444151138;
p.buf[2313 as i32]=0.028097272517010496;
p.buf[2314 as i32]=-0.06532132278954735;
p.buf[2315 as i32]=-0.06573490967965882;
p.buf[2316 as i32]=-0.19002570056482157;
p.buf[2317 as i32]=0.07101397649037604;
p.buf[2318 as i32]=-0.03065752342120987;
p.buf[2319 as i32]=-0.02298338746894154;
p.buf[2320 as i32]=0.007439029879071607;
p.buf[2321 as i32]=-0.007306978750416608;
p.buf[2322 as i32]=0.02120635724668712;
p.buf[2323 as i32]=0.008202571330292324;
p.buf[2324 as i32]=-0.059184480410456174;
p.buf[2325 as i32]=-0.11462280889593607;
p.buf[2326 as i32]=-0.058439922413165216;
p.buf[2327 as i32]=-0.05811407017352123;
p.buf[2328 as i32]=-0.0028180612112824505;
p.buf[2329 as i32]=0.049522735882909334;
p.buf[2330 as i32]=-0.06532523774358072;
p.buf[2331 as i32]=-0.05466386578916429;
p.buf[2332 as i32]=-0.059643995722182416;
p.buf[2333 as i32]=0.08118555743424344;
p.buf[2334 as i32]=0.0945274016299652;
p.buf[2335 as i32]=-0.02783921354236487;
p.buf[2336 as i32]=0.11283657939561352;
p.buf[2337 as i32]=0.16587026354574086;
p.buf[2338 as i32]=-0.05484793532496375;
p.buf[2339 as i32]=-0.084679468788173;
p.buf[2340 as i32]=0.006729944064927526;
p.buf[2341 as i32]=0.03896173041725536;
p.buf[2342 as i32]=0.12616294194751404;
p.buf[2343 as i32]=-0.010938717780910327;
p.buf[2344 as i32]=-0.05434726728064942;
p.buf[2345 as i32]=0.0342476720510113;
p.buf[2346 as i32]=-0.004291316241704949;
p.buf[2347 as i32]=0.010687261676075623;
p.buf[2348 as i32]=0.0022973662609684885;
p.buf[2349 as i32]=0.0438483434923593;
p.buf[2350 as i32]=0.06905710958485613;
p.buf[2351 as i32]=-0.027904394401143135;
p.buf[2352 as i32]=-0.12260654861640913;
p.buf[2353 as i32]=-0.14710767980367803;
p.buf[2354 as i32]=-0.06558704458523566;
p.buf[2355 as i32]=0.036195155424673185;
p.buf[2356 as i32]=0.009561633100612291;
p.buf[2357 as i32]=-0.15472756380940775;
p.buf[2358 as i32]=-0.24883395933702843;
p.buf[2359 as i32]=-0.10884780236183521;
p.buf[2360 as i32]=0.07251411940413012;
p.buf[2361 as i32]=-0.020523243368713463;
p.buf[2362 as i32]=-0.06417257792357695;
p.buf[2363 as i32]=-0.07499420167776041;
p.buf[2364 as i32]=-0.14063928479682145;
p.buf[2365 as i32]=-0.06064001891393634;
p.buf[2366 as i32]=0.06027448102731938;
p.buf[2367 as i32]=0.08785233659632374;
p.buf[2368 as i32]=0.136901320776028;
p.buf[2369 as i32]=0.1402685983346012;
p.buf[2370 as i32]=-0.08623109495768222;
p.buf[2371 as i32]=-0.03130510469297749;
p.buf[2372 as i32]=0.08086628727054328;
p.buf[2373 as i32]=-0.08689273475794491;
p.buf[2374 as i32]=0.074798219304358;
p.buf[2375 as i32]=0.06089314327322389;
p.buf[2376 as i32]=-0.00643679525105559;
p.buf[2377 as i32]=0.031489253665619686;
p.buf[2378 as i32]=0.039131057074546435;
p.buf[2379 as i32]=0.14727791234031426;
p.buf[2380 as i32]=0.04898016764031881;
p.buf[2381 as i32]=0.0688963867524021;
p.buf[2382 as i32]=0.11517641545750944;
p.buf[2383 as i32]=-0.05325746679448327;
p.buf[2384 as i32]=0.1592456684589615;
p.buf[2385 as i32]=0.12163678410127779;
p.buf[2386 as i32]=-0.04740801912109202;
p.buf[2387 as i32]=0.0429902473038091;
p.buf[2388 as i32]=-0.002628737304825055;
p.buf[2389 as i32]=-0.033540695329199725;
p.buf[2390 as i32]=0.1349074794910775;
p.buf[2391 as i32]=0.03713640006402382;
p.buf[2392 as i32]=0.10526054403286168;
p.buf[2393 as i32]=0.1381869171182148;
p.buf[2394 as i32]=0.040264157208985525;
p.buf[2395 as i32]=0.02422179945440246;
p.buf[2396 as i32]=0.005759577312937469;
p.buf[2397 as i32]=0.018580495200722604;
p.buf[2398 as i32]=0.02202242998958591;
p.buf[2399 as i32]=-0.001046041248217268;
p.buf[2400 as i32]=-0.0011312514143688155;
p.buf[2401 as i32]=-0.13136753285843394;
p.buf[2402 as i32]=-0.030252903681567644;
p.buf[2403 as i32]=0.07343258626756641;
p.buf[2404 as i32]=-0.06618982186853167;
p.buf[2405 as i32]=-0.07876806129942937;
p.buf[2406 as i32]=-0.0019339068209570896;
p.buf[2407 as i32]=-0.05390528111824384;
p.buf[2408 as i32]=0.006493976773942831;
p.buf[2409 as i32]=0.027637988772226004;
p.buf[2410 as i32]=-0.007775769049873432;
p.buf[2411 as i32]=-0.07566058718691987;
p.buf[2412 as i32]=-0.046125855415567636;
p.buf[2413 as i32]=0.009739851996059493;
p.buf[2414 as i32]=-0.07904632616726791;
p.buf[2415 as i32]=-0.10183938496185126;
p.buf[2416 as i32]=-0.001014344298070906;
p.buf[2417 as i32]=-0.0531403410086424;
p.buf[2418 as i32]=-0.06373905755041227;
p.buf[2419 as i32]=0.06618398675391882;
p.buf[2420 as i32]=0.013529550153891068;
p.buf[2421 as i32]=-0.0867965272808027;
p.buf[2422 as i32]=-0.07880280695727199;
p.buf[2423 as i32]=-0.0514048263554159;
p.buf[2424 as i32]=-0.07245993592872398;
p.buf[2425 as i32]=0.07960300152656584;
p.buf[2426 as i32]=0.023036395129107913;
p.buf[2427 as i32]=-0.021441667439528227;
p.buf[2428 as i32]=0.08454911310603047;
p.buf[2429 as i32]=-0.06997928361980282;
p.buf[2430 as i32]=-0.02664623953664455;
p.buf[2431 as i32]=-0.018074410681344025;
p.buf[2432 as i32]=0.061609594965736064;
p.buf[2433 as i32]=0.03747419045510839;
p.buf[2434 as i32]=-0.1659909421362489;
p.buf[2435 as i32]=0.038106952918537496;
p.buf[2436 as i32]=-0.057325430906350665;
p.buf[2437 as i32]=0.015047819257958485;
p.buf[2438 as i32]=0.07829959978002259;
p.buf[2439 as i32]=-0.03004724181196664;
p.buf[2440 as i32]=0.07572841029978672;
p.buf[2441 as i32]=-0.08630246948959114;
p.buf[2442 as i32]=0.07547998122552349;
p.buf[2443 as i32]=-0.007198868757850728;
p.buf[2444 as i32]=-0.08619151693341984;
p.buf[2445 as i32]=0.0299897247186037;
p.buf[2446 as i32]=0.10475102790040378;
p.buf[2447 as i32]=-0.04187600406387777;
p.buf[2448 as i32]=-0.028174866044279562;
p.buf[2449 as i32]=-0.04052247249569827;
p.buf[2450 as i32]=0.1252791685546093;
p.buf[2451 as i32]=-0.12279615165393941;
p.buf[2452 as i32]=-0.015346436643617489;
p.buf[2453 as i32]=0.05925457248911435;
p.buf[2454 as i32]=-0.0027544446133215706;
p.buf[2455 as i32]=0.1123713149891868;
p.buf[2456 as i32]=-0.01560284544674989;
p.buf[2457 as i32]=0.04482298144695847;
p.buf[2458 as i32]=-0.06729672629291959;
p.buf[2459 as i32]=0.08385619896161582;
p.buf[2460 as i32]=0.009033394706663894;
p.buf[2461 as i32]=-0.09511664292516751;
p.buf[2462 as i32]=0.050841733169641426;
p.buf[2463 as i32]=0.02108860073876063;
p.buf[2464 as i32]=-0.14796532485665806;
p.buf[2465 as i32]=-0.15991233620773515;
p.buf[2466 as i32]=-0.07790994336649235;
p.buf[2467 as i32]=0.2395142922247393;
p.buf[2468 as i32]=0.12270683840362517;
p.buf[2469 as i32]=-0.08035609477734319;
p.buf[2470 as i32]=-0.010990795698150771;
p.buf[2471 as i32]=-0.14118789116908684;
p.buf[2472 as i32]=-0.14801099367579462;
p.buf[2473 as i32]=-0.1438317323215948;
p.buf[2474 as i32]=0.2256760583112575;
p.buf[2475 as i32]=0.009770974382064158;
p.buf[2476 as i32]=0.005562120830472371;
p.buf[2477 as i32]=0.23234314918395949;
p.buf[2478 as i32]=0.128603064520983;
p.buf[2479 as i32]=-0.054011385784245663;
p.buf[2480 as i32]=0.9851901142206657;
p.buf[2481 as i32]=0.9535880566262459;
p.buf[2482 as i32]=0.9936491320917499;
p.buf[2483 as i32]=0.9380669713703271;
p.buf[2484 as i32]=0.9645227754518804;
p.buf[2485 as i32]=1.0067878217377138;
p.buf[2486 as i32]=0.9604553290635751;
p.buf[2487 as i32]=1.0086844257447658;
p.buf[2488 as i32]=0.9699864770696074;
p.buf[2489 as i32]=0.8810890565950031;
p.buf[2490 as i32]=0.9687739622903275;
p.buf[2491 as i32]=0.9492260556794833;
p.buf[2492 as i32]=0.9770163472867385;
p.buf[2493 as i32]=0.9885855600940364;
p.buf[2494 as i32]=1.0051540077365657;
p.buf[2495 as i32]=1.0248843769569442;
p.buf[2496 as i32]=-0.02430375341502967;
p.buf[2497 as i32]=-0.033754675576662396;
p.buf[2498 as i32]=-0.008608249984136165;
p.buf[2499 as i32]=0.02949612759869919;
p.buf[2500 as i32]=0.042555244516777224;
p.buf[2501 as i32]=-0.0059600788819166705;
p.buf[2502 as i32]=-0.006742157126611774;
p.buf[2503 as i32]=-0.03165275312069933;
p.buf[2504 as i32]=-0.02620465170537539;
p.buf[2505 as i32]=-0.051862891784261456;
p.buf[2506 as i32]=0.037245521937782806;
p.buf[2507 as i32]=0.007082375728144641;
p.buf[2508 as i32]=-0.020075480187367052;
p.buf[2509 as i32]=0.035769881543049706;
p.buf[2510 as i32]=0.016080307056641263;
p.buf[2511 as i32]=-0.014816788730479053;
p.buf[2512 as i32]=-0.01595632954142978;
p.buf[2513 as i32]=-0.061273658246478374;
p.buf[2514 as i32]=-0.0060131743243329585;
p.buf[2515 as i32]=0.023911378900738342;
p.buf[2516 as i32]=0.05205122325385883;
p.buf[2517 as i32]=0.014321423371992935;
p.buf[2518 as i32]=0.04068459467874789;
p.buf[2519 as i32]=-0.08544755369482528;
p.buf[2520 as i32]=0.0058259693153579605;
p.buf[2521 as i32]=-0.025571490397310773;
p.buf[2522 as i32]=-0.0952019794309149;
p.buf[2523 as i32]=0.036599602171930624;
p.buf[2524 as i32]=-0.07049073658209129;
p.buf[2525 as i32]=0.05594751311098479;
p.buf[2526 as i32]=0.003582136324198428;
p.buf[2527 as i32]=-0.0294672292405571;
p.buf[2528 as i32]=-0.11470809884297817;
p.buf[2529 as i32]=0.06155392020261235;
p.buf[2530 as i32]=-0.08003257069148362;
p.buf[2531 as i32]=-0.058038301009307264;
p.buf[2532 as i32]=-0.08778026120809398;
p.buf[2533 as i32]=-0.10261664698635511;
p.buf[2534 as i32]=0.05808339739605938;
p.buf[2535 as i32]=-0.13528393642630174;
p.buf[2536 as i32]=0.07967142781453594;
p.buf[2537 as i32]=-0.03413519632453631;
p.buf[2538 as i32]=-0.0041403529615744;
p.buf[2539 as i32]=0.05960485129776334;
p.buf[2540 as i32]=-0.07003747224790903;
p.buf[2541 as i32]=-0.015488601925023972;
p.buf[2542 as i32]=0.116729608528923;
p.buf[2543 as i32]=-0.1000498809669635;
p.buf[2544 as i32]=-0.014768656859193654;
p.buf[2545 as i32]=-0.02863412812790846;
p.buf[2546 as i32]=-0.03425653518997302;
p.buf[2547 as i32]=0.08180377381697299;
p.buf[2548 as i32]=0.0218917854366567;
p.buf[2549 as i32]=-0.034757522454568694;
p.buf[2550 as i32]=-0.05012144498094382;
p.buf[2551 as i32]=-0.01258480702132149;
p.buf[2552 as i32]=0.08878126786262322;
p.buf[2553 as i32]=-0.13048650938247008;
p.buf[2554 as i32]=-0.04623041614822878;
p.buf[2555 as i32]=-0.09390239324105565;
p.buf[2556 as i32]=0.024401786285921493;
p.buf[2557 as i32]=-0.0419319043247475;
p.buf[2558 as i32]=-0.05448054910567926;
p.buf[2559 as i32]=0.05031408139286127;
p.buf[2560 as i32]=0.1344707531129519;
p.buf[2561 as i32]=-0.02326453372027645;
p.buf[2562 as i32]=-6.519462454780235e-05;
p.buf[2563 as i32]=0.014794360396843537;
p.buf[2564 as i32]=0.058919117907462196;
p.buf[2565 as i32]=-0.022973550727696985;
p.buf[2566 as i32]=-0.06899640735882871;
p.buf[2567 as i32]=0.14263494805458266;
p.buf[2568 as i32]=0.14054733874919575;
p.buf[2569 as i32]=0.016423340735079804;
p.buf[2570 as i32]=0.03986713061894193;
p.buf[2571 as i32]=0.09934311732998273;
p.buf[2572 as i32]=-0.14315553360809916;
p.buf[2573 as i32]=-0.08408219727044658;
p.buf[2574 as i32]=0.03287058804652148;
p.buf[2575 as i32]=-0.042066254746881554;
p.buf[2576 as i32]=0.011292421858256496;
p.buf[2577 as i32]=0.031830573465076076;
p.buf[2578 as i32]=0.02991726633694385;
p.buf[2579 as i32]=0.08232043801273731;
p.buf[2580 as i32]=0.017786023741419837;
p.buf[2581 as i32]=-0.08455718582092665;
p.buf[2582 as i32]=0.08814650857081384;
p.buf[2583 as i32]=0.0838951685060089;
p.buf[2584 as i32]=0.10718134279413649;
p.buf[2585 as i32]=-0.1205969291485589;
p.buf[2586 as i32]=-0.03099161507182643;
p.buf[2587 as i32]=-0.14755457641272302;
p.buf[2588 as i32]=0.041068818643919376;
p.buf[2589 as i32]=-0.05802548090471102;
p.buf[2590 as i32]=-0.0132255610865401;
p.buf[2591 as i32]=0.1621854934045728;
p.buf[2592 as i32]=-0.06695176909690756;
p.buf[2593 as i32]=-0.1121850744408473;
p.buf[2594 as i32]=-0.028391271408512043;
p.buf[2595 as i32]=0.011099799327187087;
p.buf[2596 as i32]=0.024659529149864527;
p.buf[2597 as i32]=-0.016352657060116575;
p.buf[2598 as i32]=0.12280679989698512;
p.buf[2599 as i32]=-0.010929499204749714;
p.buf[2600 as i32]=0.02031893016156513;
p.buf[2601 as i32]=0.053533842164828774;
p.buf[2602 as i32]=0.007430353330024124;
p.buf[2603 as i32]=-0.08481686088571083;
p.buf[2604 as i32]=-0.06833149263571271;
p.buf[2605 as i32]=-0.014623981707632126;
p.buf[2606 as i32]=-0.05642865412719073;
p.buf[2607 as i32]=0.0937943025197242;
p.buf[2608 as i32]=-0.030987166360218858;
p.buf[2609 as i32]=-0.04480134934383701;
p.buf[2610 as i32]=0.004007750794226144;
p.buf[2611 as i32]=0.06734281765304334;
p.buf[2612 as i32]=0.08869067064245052;
p.buf[2613 as i32]=-0.03009600468575585;
p.buf[2614 as i32]=0.06750222298009316;
p.buf[2615 as i32]=-0.042696831300668564;
p.buf[2616 as i32]=0.025033304009599945;
p.buf[2617 as i32]=0.10550802985483483;
p.buf[2618 as i32]=-0.08419379343549689;
p.buf[2619 as i32]=0.08519531941831877;
p.buf[2620 as i32]=0.033384059756134184;
p.buf[2621 as i32]=-0.057343986524982224;
p.buf[2622 as i32]=-0.050569268485212836;
p.buf[2623 as i32]=-0.09047211658149855;
p.buf[2624 as i32]=0.013508003679780767;
p.buf[2625 as i32]=-0.06237027083745519;
p.buf[2626 as i32]=-0.05844779345311475;
p.buf[2627 as i32]=0.11030900432460278;
p.buf[2628 as i32]=0.051959619912680416;
p.buf[2629 as i32]=0.018630931831035608;
p.buf[2630 as i32]=-0.06860583077972832;
p.buf[2631 as i32]=0.02511636099708548;
p.buf[2632 as i32]=0.02694203969710669;
p.buf[2633 as i32]=-0.10889528706430565;
p.buf[2634 as i32]=0.018139369402486415;
p.buf[2635 as i32]=0.028915699640687957;
p.buf[2636 as i32]=0.04117564507094193;
p.buf[2637 as i32]=0.03823677652780257;
p.buf[2638 as i32]=-0.0449466007343814;
p.buf[2639 as i32]=-0.07450698148560353;
p.buf[2640 as i32]=0.023767806428618157;
p.buf[2641 as i32]=-0.021744358704322;
p.buf[2642 as i32]=0.11357046790046232;
p.buf[2643 as i32]=0.018018268513737005;
p.buf[2644 as i32]=0.01800810228513911;
p.buf[2645 as i32]=-0.031211966309502476;
p.buf[2646 as i32]=-0.11550945368757433;
p.buf[2647 as i32]=-0.024482644814549485;
p.buf[2648 as i32]=0.05136515328082714;
p.buf[2649 as i32]=-0.08135368885638727;
p.buf[2650 as i32]=-0.024016207303940322;
p.buf[2651 as i32]=0.04489173823503344;
p.buf[2652 as i32]=0.025021494207443654;
p.buf[2653 as i32]=0.025850586127261786;
p.buf[2654 as i32]=-0.0536019131271467;
p.buf[2655 as i32]=-0.020925980174740053;
p.buf[2656 as i32]=0.03577733397168252;
p.buf[2657 as i32]=-0.05514081251837898;
p.buf[2658 as i32]=-0.04426390218666007;
p.buf[2659 as i32]=-0.011766203711751137;
p.buf[2660 as i32]=0.09018748690075355;
p.buf[2661 as i32]=-0.014062436154126974;
p.buf[2662 as i32]=0.03865417840711298;
p.buf[2663 as i32]=-0.06424027878826351;
p.buf[2664 as i32]=-0.05500518649664014;
p.buf[2665 as i32]=-0.01997087780129284;
p.buf[2666 as i32]=-0.033874430043863445;
p.buf[2667 as i32]=-0.05249406254966348;
p.buf[2668 as i32]=-0.08307593082161709;
p.buf[2669 as i32]=-0.10998404933052124;
p.buf[2670 as i32]=0.01880350884342066;
p.buf[2671 as i32]=0.0284167742048004;
p.buf[2672 as i32]=0.057459361592351495;
p.buf[2673 as i32]=0.0020020005877770613;
p.buf[2674 as i32]=-0.09779967751575057;
p.buf[2675 as i32]=-0.010078586907952703;
p.buf[2676 as i32]=0.0003734889294783649;
p.buf[2677 as i32]=0.015920133761229267;
p.buf[2678 as i32]=-0.04173512709616622;
p.buf[2679 as i32]=0.004387380532973794;
p.buf[2680 as i32]=-0.022157628804530302;
p.buf[2681 as i32]=-0.03723124579191735;
p.buf[2682 as i32]=-0.0790371730721666;
p.buf[2683 as i32]=0.06973747856066637;
p.buf[2684 as i32]=-0.07468013684404488;
p.buf[2685 as i32]=-0.08922711308399806;
p.buf[2686 as i32]=0.03279636575475674;
p.buf[2687 as i32]=-0.050042582822818565;
p.buf[2688 as i32]=0.1641534218792194;
p.buf[2689 as i32]=0.003330994185820991;
p.buf[2690 as i32]=0.03518228735119888;
p.buf[2691 as i32]=0.04391893217153129;
p.buf[2692 as i32]=-0.055607730824744794;
p.buf[2693 as i32]=-0.0003201979851941765;
p.buf[2694 as i32]=-0.04113205632949186;
p.buf[2695 as i32]=0.13332876902370208;
p.buf[2696 as i32]=0.12205946688597115;
p.buf[2697 as i32]=-0.05450580313682307;
p.buf[2698 as i32]=0.03199878650503794;
p.buf[2699 as i32]=0.010788730923118287;
p.buf[2700 as i32]=-0.07087275361978414;
p.buf[2701 as i32]=-0.0038771837200386114;
p.buf[2702 as i32]=-0.006606999616954219;
p.buf[2703 as i32]=-0.06041676728221991;
p.buf[2704 as i32]=0.1576574370944875;
p.buf[2705 as i32]=-0.054422307700181034;
p.buf[2706 as i32]=0.0855334235533693;
p.buf[2707 as i32]=0.059108453021504866;
p.buf[2708 as i32]=-0.09132008897650609;
p.buf[2709 as i32]=-0.01158102324250153;
p.buf[2710 as i32]=0.00882020880605961;
p.buf[2711 as i32]=0.09719522656938955;
p.buf[2712 as i32]=0.0065604212876921595;
p.buf[2713 as i32]=-0.02852136595340416;
p.buf[2714 as i32]=0.0791394510129697;
p.buf[2715 as i32]=-0.021952818651343565;
p.buf[2716 as i32]=-0.08867735879062925;
p.buf[2717 as i32]=-0.22389922181911645;
p.buf[2718 as i32]=-0.11764055207228767;
p.buf[2719 as i32]=-0.12344098869060764;
p.buf[2720 as i32]=0.11043064719182712;
p.buf[2721 as i32]=0.0018763430481445675;
p.buf[2722 as i32]=-0.05018312608382323;
p.buf[2723 as i32]=-0.004366064029528315;
p.buf[2724 as i32]=-0.02480941683415449;
p.buf[2725 as i32]=-0.05655802354539219;
p.buf[2726 as i32]=0.06556031987904028;
p.buf[2727 as i32]=0.08210608210297204;
p.buf[2728 as i32]=0.06738264138390626;
p.buf[2729 as i32]=-0.11246282845158527;
p.buf[2730 as i32]=-0.03235219742607775;
p.buf[2731 as i32]=0.05463237286073431;
p.buf[2732 as i32]=-0.11967358002790156;
p.buf[2733 as i32]=0.047551724538566674;
p.buf[2734 as i32]=-0.04756198221220405;
p.buf[2735 as i32]=0.03563615907356162;
p.buf[2736 as i32]=0.13892457673242264;
p.buf[2737 as i32]=0.024224141451533888;
p.buf[2738 as i32]=-0.023024665727600455;
p.buf[2739 as i32]=-0.06527594210038278;
p.buf[2740 as i32]=0.1352439244499683;
p.buf[2741 as i32]=-0.03971267124469571;
p.buf[2742 as i32]=0.1520285647312036;
p.buf[2743 as i32]=-0.07602954871691459;
p.buf[2744 as i32]=-0.0813287279031357;
p.buf[2745 as i32]=-0.05131091097092913;
p.buf[2746 as i32]=-0.11982885569645821;
p.buf[2747 as i32]=0.006009021619294293;
p.buf[2748 as i32]=-0.02201526984162023;
p.buf[2749 as i32]=0.08252474787866423;
p.buf[2750 as i32]=0.13972500064200824;
p.buf[2751 as i32]=0.07975121358769613;
p.buf[2752 as i32]=0.1255302495862626;
p.buf[2753 as i32]=-0.0347276556584287;
p.buf[2754 as i32]=0.08919996352457227;
p.buf[2755 as i32]=0.051043387918688954;
p.buf[2756 as i32]=0.023430834078557033;
p.buf[2757 as i32]=-0.07668597265237252;
p.buf[2758 as i32]=0.0611611424615811;
p.buf[2759 as i32]=-0.03619945767041971;
p.buf[2760 as i32]=0.11703558557600166;
p.buf[2761 as i32]=0.010588679273946994;
p.buf[2762 as i32]=0.02930479706206328;
p.buf[2763 as i32]=-0.04458016079968531;
p.buf[2764 as i32]=-0.03794282097541229;
p.buf[2765 as i32]=0.012595060032825671;
p.buf[2766 as i32]=-0.035888506725364;
p.buf[2767 as i32]=-0.03842975885748767;
p.buf[2768 as i32]=0.03408975884716888;
p.buf[2769 as i32]=-0.040418470094892425;
p.buf[2770 as i32]=-0.07629441051873508;
p.buf[2771 as i32]=-0.018611401035254414;
p.buf[2772 as i32]=0.10324622410262377;
p.buf[2773 as i32]=0.01851008427068628;
p.buf[2774 as i32]=-0.06821292399947153;
p.buf[2775 as i32]=0.010636699123411052;
p.buf[2776 as i32]=0.010142198036760221;
p.buf[2777 as i32]=-0.04468742010960466;
p.buf[2778 as i32]=0.08047402181195668;
p.buf[2779 as i32]=-0.08631987632992966;
p.buf[2780 as i32]=0.04634355829735964;
p.buf[2781 as i32]=-0.11871339403159674;
p.buf[2782 as i32]=0.07732208435399625;
p.buf[2783 as i32]=0.09240929257377024;
p.buf[2784 as i32]=0.06195403593551548;
p.buf[2785 as i32]=-0.05716279112050463;
p.buf[2786 as i32]=0.06165164984379433;
p.buf[2787 as i32]=-0.057448179748791614;
p.buf[2788 as i32]=-0.07827436369792305;
p.buf[2789 as i32]=0.10136651947667251;
p.buf[2790 as i32]=0.09017161491233684;
p.buf[2791 as i32]=0.09593997348697171;
p.buf[2792 as i32]=0.0371472697124031;
p.buf[2793 as i32]=-0.08862628904975343;
p.buf[2794 as i32]=0.020471782909883832;
p.buf[2795 as i32]=0.015268402493237878;
p.buf[2796 as i32]=-0.013973131980282428;
p.buf[2797 as i32]=-0.10715666754590497;
p.buf[2798 as i32]=-0.05299612450109681;
p.buf[2799 as i32]=-0.05275724462071388;
p.buf[2800 as i32]=0.08332800107036505;
p.buf[2801 as i32]=-0.07042505025535511;
p.buf[2802 as i32]=0.06719123173865421;
p.buf[2803 as i32]=0.07989146611324867;
p.buf[2804 as i32]=0.03104202815608729;
p.buf[2805 as i32]=-0.12333062359530174;
p.buf[2806 as i32]=0.0003798577086721257;
p.buf[2807 as i32]=-0.10975151096916326;
p.buf[2808 as i32]=0.107918070216684;
p.buf[2809 as i32]=-0.011910076168139687;
p.buf[2810 as i32]=-0.026932312871523152;
p.buf[2811 as i32]=-0.07853878693315341;
p.buf[2812 as i32]=-0.030939172866669744;
p.buf[2813 as i32]=0.06172068397745856;
p.buf[2814 as i32]=0.15415552199930785;
p.buf[2815 as i32]=-0.029562792711661543;
p.buf[2816 as i32]=0.06798934509542807;
p.buf[2817 as i32]=0.024192465568481127;
p.buf[2818 as i32]=0.027108269239789855;
p.buf[2819 as i32]=0.03940750452636004;
p.buf[2820 as i32]=-0.03196402284945609;
p.buf[2821 as i32]=-0.151900339023986;
p.buf[2822 as i32]=0.09167516958974871;
p.buf[2823 as i32]=-0.015985595312500912;
p.buf[2824 as i32]=-0.08321264487756745;
p.buf[2825 as i32]=0.04332320990301985;
p.buf[2826 as i32]=0.126158906063572;
p.buf[2827 as i32]=0.08486661991037836;
p.buf[2828 as i32]=-0.06594192603507257;
p.buf[2829 as i32]=-0.01832171180715246;
p.buf[2830 as i32]=-0.0917207676096658;
p.buf[2831 as i32]=-0.12973824631808595;
p.buf[2832 as i32]=-0.06050407500323091;
p.buf[2833 as i32]=0.07222937764138507;
p.buf[2834 as i32]=-0.08653196295570295;
p.buf[2835 as i32]=0.1380287481286838;
p.buf[2836 as i32]=-0.025039906469224545;
p.buf[2837 as i32]=0.04455178743565598;
p.buf[2838 as i32]=0.01249231651786461;
p.buf[2839 as i32]=0.054423546640282185;
p.buf[2840 as i32]=0.07648732343743309;
p.buf[2841 as i32]=-0.07726335374347625;
p.buf[2842 as i32]=-0.05830126101511752;
p.buf[2843 as i32]=-0.0823476492556617;
p.buf[2844 as i32]=0.06408755290928149;
p.buf[2845 as i32]=0.01929956031548586;
p.buf[2846 as i32]=-0.008979598319335189;
p.buf[2847 as i32]=-0.04594642513338506;
p.buf[2848 as i32]=-0.004521549291806732;
p.buf[2849 as i32]=-0.07389933623796324;
p.buf[2850 as i32]=-0.08425949107376357;
p.buf[2851 as i32]=-0.09081636486387198;
p.buf[2852 as i32]=0.12414400129995853;
p.buf[2853 as i32]=0.18355409754691626;
p.buf[2854 as i32]=0.03467033142185792;
p.buf[2855 as i32]=0.07946113207935708;
p.buf[2856 as i32]=0.03226629087523355;
p.buf[2857 as i32]=-0.05546413526772022;
p.buf[2858 as i32]=-0.12064195553386925;
p.buf[2859 as i32]=-0.008411556847246511;
p.buf[2860 as i32]=-0.04443233167413132;
p.buf[2861 as i32]=-0.06281926825764551;
p.buf[2862 as i32]=-0.08173371098410703;
p.buf[2863 as i32]=-0.035572871902788766;
p.buf[2864 as i32]=0.0014821504019922774;
p.buf[2865 as i32]=-0.051639385529367615;
p.buf[2866 as i32]=-0.022533732285410012;
p.buf[2867 as i32]=0.043756904410526314;
p.buf[2868 as i32]=0.036003178478450124;
p.buf[2869 as i32]=0.03357634263213162;
p.buf[2870 as i32]=0.0790079910581975;
p.buf[2871 as i32]=-0.004800278899706008;
p.buf[2872 as i32]=0.0569672889182021;
p.buf[2873 as i32]=-0.02016498304530263;
p.buf[2874 as i32]=-0.059969091960378945;
p.buf[2875 as i32]=0.028979079196256675;
p.buf[2876 as i32]=0.023775242371387718;
p.buf[2877 as i32]=0.08630072467266556;
p.buf[2878 as i32]=0.08812300142835745;
p.buf[2879 as i32]=0.08922560878934818;
p.buf[2880 as i32]=0.10142647488967627;
p.buf[2881 as i32]=0.05220180639112295;
p.buf[2882 as i32]=-0.06467876020031572;
p.buf[2883 as i32]=0.012360449902621994;
p.buf[2884 as i32]=-0.033961810580369;
p.buf[2885 as i32]=0.03187664365275302;
p.buf[2886 as i32]=-0.005611033500687888;
p.buf[2887 as i32]=0.12634755286696162;
p.buf[2888 as i32]=0.08013397618552207;
p.buf[2889 as i32]=-0.09049834893888874;
p.buf[2890 as i32]=0.055726430825026395;
p.buf[2891 as i32]=0.004687725560766466;
p.buf[2892 as i32]=0.022317663843379795;
p.buf[2893 as i32]=-0.026885458970421744;
p.buf[2894 as i32]=-0.09229181824354027;
p.buf[2895 as i32]=0.054851368785393526;
p.buf[2896 as i32]=-0.1076523894315861;
p.buf[2897 as i32]=0.0811469305029785;
p.buf[2898 as i32]=0.02826648448882108;
p.buf[2899 as i32]=-0.037853814099957334;
p.buf[2900 as i32]=-0.016251612322077176;
p.buf[2901 as i32]=-0.06280292923156713;
p.buf[2902 as i32]=-0.09043137177313376;
p.buf[2903 as i32]=0.08091721866407146;
p.buf[2904 as i32]=-0.0626181347650985;
p.buf[2905 as i32]=-0.11775313104398465;
p.buf[2906 as i32]=0.059645696474412806;
p.buf[2907 as i32]=0.10238563628633385;
p.buf[2908 as i32]=-0.13712433141835292;
p.buf[2909 as i32]=-0.010494117408900716;
p.buf[2910 as i32]=0.11841598453767488;
p.buf[2911 as i32]=0.0528164622528159;
p.buf[2912 as i32]=0.04275261019701248;
p.buf[2913 as i32]=0.10915200659588321;
p.buf[2914 as i32]=-0.011084320783722009;
p.buf[2915 as i32]=-0.0748682871922847;
p.buf[2916 as i32]=0.0645907875420643;
p.buf[2917 as i32]=-0.043424194843332195;
p.buf[2918 as i32]=0.023194255410442403;
p.buf[2919 as i32]=-0.08550160469511765;
p.buf[2920 as i32]=-0.11969147199349797;
p.buf[2921 as i32]=-0.07086068416755655;
p.buf[2922 as i32]=-0.14748792968661753;
p.buf[2923 as i32]=-0.022656640541552885;
p.buf[2924 as i32]=-0.09053209793858763;
p.buf[2925 as i32]=-0.049632439855145746;
p.buf[2926 as i32]=-0.05480758619230677;
p.buf[2927 as i32]=0.06523808855026378;
p.buf[2928 as i32]=-0.06062350982774071;
p.buf[2929 as i32]=0.014923053498928853;
p.buf[2930 as i32]=0.030810959011865067;
p.buf[2931 as i32]=-0.08269460415662983;
p.buf[2932 as i32]=0.1771563671045372;
p.buf[2933 as i32]=0.027480517935111082;
p.buf[2934 as i32]=-0.029913969965091783;
p.buf[2935 as i32]=0.060872902749756985;
p.buf[2936 as i32]=-0.0241453864984811;
p.buf[2937 as i32]=0.07466474427395237;
p.buf[2938 as i32]=-0.11497248951587449;
p.buf[2939 as i32]=-0.032984634721884176;
p.buf[2940 as i32]=0.16011230834544923;
p.buf[2941 as i32]=0.06269875125874236;
p.buf[2942 as i32]=-0.24607402396492215;
p.buf[2943 as i32]=-0.17576330550440292;
p.buf[2944 as i32]=-0.018604148844679546;
p.buf[2945 as i32]=-0.06642886357605518;
p.buf[2946 as i32]=0.06703251061497945;
p.buf[2947 as i32]=-0.03298973456508931;
p.buf[2948 as i32]=0.10716375602044324;
p.buf[2949 as i32]=0.08571142088141546;
p.buf[2950 as i32]=0.02416957154887744;
p.buf[2951 as i32]=0.05989268365258425;
p.buf[2952 as i32]=-0.0018293318413963608;
p.buf[2953 as i32]=-0.06694325089072943;
p.buf[2954 as i32]=-0.0859175634814484;
p.buf[2955 as i32]=0.009482550073796921;
p.buf[2956 as i32]=0.09077131601115455;
p.buf[2957 as i32]=0.027218826505601677;
p.buf[2958 as i32]=-0.02830762965509223;
p.buf[2959 as i32]=0.009216815031116718;
p.buf[2960 as i32]=0.07862698091444381;
p.buf[2961 as i32]=0.10337549251249424;
p.buf[2962 as i32]=0.057714012564128656;
p.buf[2963 as i32]=0.12828327192379796;
p.buf[2964 as i32]=-0.07536420451885688;
p.buf[2965 as i32]=-0.12321954020619669;
p.buf[2966 as i32]=0.12206156559002497;
p.buf[2967 as i32]=-0.07417674630709453;
p.buf[2968 as i32]=-0.02262739446375147;
p.buf[2969 as i32]=0.016202145632936264;
p.buf[2970 as i32]=-0.1427306244170486;
p.buf[2971 as i32]=0.004397616560194748;
p.buf[2972 as i32]=0.021708356944064727;
p.buf[2973 as i32]=0.0036234038898237345;
p.buf[2974 as i32]=0.10296445569860858;
p.buf[2975 as i32]=-0.02388193987744919;
p.buf[2976 as i32]=0.021491800824678685;
p.buf[2977 as i32]=0.010972544546757437;
p.buf[2978 as i32]=-0.050582690170641105;
p.buf[2979 as i32]=-0.05691208167904798;
p.buf[2980 as i32]=-0.13781742916124226;
p.buf[2981 as i32]=0.08392400538356663;
p.buf[2982 as i32]=-0.11471612325792944;
p.buf[2983 as i32]=-0.018426681425250665;
p.buf[2984 as i32]=0.057381637592774114;
p.buf[2985 as i32]=-0.05746068503428092;
p.buf[2986 as i32]=-0.12480788407669224;
p.buf[2987 as i32]=0.03244031974280151;
p.buf[2988 as i32]=-0.024027658727434807;
p.buf[2989 as i32]=0.06091280516162639;
p.buf[2990 as i32]=0.05150596672963913;
p.buf[2991 as i32]=0.13906465421068154;
p.buf[2992 as i32]=0.03379651698420023;
p.buf[2993 as i32]=0.07148708736626472;
p.buf[2994 as i32]=-0.08270019051127744;
p.buf[2995 as i32]=-0.04615951042092692;
p.buf[2996 as i32]=0.1446164492797813;
p.buf[2997 as i32]=-0.008399956155647991;
p.buf[2998 as i32]=-0.003637254725281402;
p.buf[2999 as i32]=0.04272553806082182;
p.buf[3000 as i32]=0.008569812208506328;
p.buf[3001 as i32]=-0.06033015351036007;
p.buf[3002 as i32]=-0.024699947181032314;
p.buf[3003 as i32]=-0.07137758378846508;
p.buf[3004 as i32]=0.08865625878315062;
p.buf[3005 as i32]=0.05352695750292534;
p.buf[3006 as i32]=0.10803237458484376;
p.buf[3007 as i32]=0.021969181179481698;
p.buf[3008 as i32]=-0.032102903829754954;
p.buf[3009 as i32]=-0.05292412958246965;
p.buf[3010 as i32]=-0.12295779410991496;
p.buf[3011 as i32]=0.13451433684624767;
p.buf[3012 as i32]=0.17241742635180646;
p.buf[3013 as i32]=0.06329876026771966;
p.buf[3014 as i32]=0.07007092716184622;
p.buf[3015 as i32]=-0.06263761568898442;
p.buf[3016 as i32]=0.012921536242278535;
p.buf[3017 as i32]=0.01591738260811903;
p.buf[3018 as i32]=0.09577246793263909;
p.buf[3019 as i32]=0.046186265968096225;
p.buf[3020 as i32]=-0.029371002129530727;
p.buf[3021 as i32]=0.061160403813379206;
p.buf[3022 as i32]=-0.0653660328493618;
p.buf[3023 as i32]=-0.08208972026919954;
p.buf[3024 as i32]=-0.0819781964481956;
p.buf[3025 as i32]=-0.050458159148637195;
p.buf[3026 as i32]=-0.05557027548126774;
p.buf[3027 as i32]=-0.07338602401263536;
p.buf[3028 as i32]=-0.08542776857045711;
p.buf[3029 as i32]=-0.02034665992372792;
p.buf[3030 as i32]=-0.03179362796086035;
p.buf[3031 as i32]=-0.03880323834213029;
p.buf[3032 as i32]=-0.041892836417238274;
p.buf[3033 as i32]=-0.03433130062313097;
p.buf[3034 as i32]=-0.008941435955478385;
p.buf[3035 as i32]=-0.10283475511306071;
p.buf[3036 as i32]=-0.04317825052809039;
p.buf[3037 as i32]=-0.0768045542592295;
p.buf[3038 as i32]=-0.011483494603089438;
p.buf[3039 as i32]=-0.025076616125235818;
p.buf[3040 as i32]=-0.12090458496725935;
p.buf[3041 as i32]=-0.012104298795499539;
p.buf[3042 as i32]=-0.02314424570191596;
p.buf[3043 as i32]=-0.026037660901153305;
p.buf[3044 as i32]=-0.07244190541899038;
p.buf[3045 as i32]=-0.056325325731422876;
p.buf[3046 as i32]=-0.0670849192502823;
p.buf[3047 as i32]=-0.06124233897949791;
p.buf[3048 as i32]=-0.03201871096962897;
p.buf[3049 as i32]=0.004696365851198191;
p.buf[3050 as i32]=-0.06865413075909899;
p.buf[3051 as i32]=-0.06198683929442416;
p.buf[3052 as i32]=-0.038843107875028524;
p.buf[3053 as i32]=-0.06893712809091714;
p.buf[3054 as i32]=-0.10147308153961904;
p.buf[3055 as i32]=-0.02606133829050882;
p.buf[3056 as i32]=0.06347499037361497;
p.buf[3057 as i32]=0.006380182439613676;
p.buf[3058 as i32]=0.03233992334173159;
p.buf[3059 as i32]=0.11686301369963568;
p.buf[3060 as i32]=-0.03522415817009923;
p.buf[3061 as i32]=-0.04454428360277645;
p.buf[3062 as i32]=-0.09206491507593301;
p.buf[3063 as i32]=0.0443318037023774;
p.buf[3064 as i32]=0.05610379240104306;
p.buf[3065 as i32]=0.048823311260891296;
p.buf[3066 as i32]=0.10648185074329237;
p.buf[3067 as i32]=0.04339314449941963;
p.buf[3068 as i32]=0.12483054764777228;
p.buf[3069 as i32]=0.15407321128497223;
p.buf[3070 as i32]=0.09718042498971736;
p.buf[3071 as i32]=-0.023224194984497067;
p.buf[3072 as i32]=0.019046202621709637;
p.buf[3073 as i32]=-0.05253153198676431;
p.buf[3074 as i32]=0.03922232519362984;
p.buf[3075 as i32]=-0.029137741056962523;
p.buf[3076 as i32]=-0.010647320068727312;
p.buf[3077 as i32]=0.04933708523990331;
p.buf[3078 as i32]=0.06776812208143942;
p.buf[3079 as i32]=0.11284822445063634;
p.buf[3080 as i32]=-0.04687149109383467;
p.buf[3081 as i32]=0.0520538138359571;
p.buf[3082 as i32]=-0.15235655040809212;
p.buf[3083 as i32]=-0.05321274697973942;
p.buf[3084 as i32]=-0.06434038694482486;
p.buf[3085 as i32]=0.0460086490471336;
p.buf[3086 as i32]=0.0911983069907992;
p.buf[3087 as i32]=-0.05187333315769518;
p.buf[3088 as i32]=-0.06161260047607298;
p.buf[3089 as i32]=0.007418634985799977;
p.buf[3090 as i32]=0.07312922643680934;
p.buf[3091 as i32]=0.0909061062617606;
p.buf[3092 as i32]=0.020624317010125303;
p.buf[3093 as i32]=-0.01518046242641995;
p.buf[3094 as i32]=-0.034024934863730184;
p.buf[3095 as i32]=-0.004881636010050515;
p.buf[3096 as i32]=-0.008275993074415526;
p.buf[3097 as i32]=-0.00015120679608411785;
p.buf[3098 as i32]=0.04144364687557537;
p.buf[3099 as i32]=-0.08185302720194154;
p.buf[3100 as i32]=-0.0065738210172076135;
p.buf[3101 as i32]=-0.08986962284347776;
p.buf[3102 as i32]=0.021945393053644208;
p.buf[3103 as i32]=0.0030333087202885707;
p.buf[3104 as i32]=-0.09552622868039987;
p.buf[3105 as i32]=0.008367870628847399;
p.buf[3106 as i32]=-0.01155455142527847;
p.buf[3107 as i32]=0.09549788432608675;
p.buf[3108 as i32]=-0.06254821231088203;
p.buf[3109 as i32]=0.05219616399832594;
p.buf[3110 as i32]=-0.03595365405661819;
p.buf[3111 as i32]=-0.13589441887483095;
p.buf[3112 as i32]=0.12194767783032323;
p.buf[3113 as i32]=-0.04717423173409046;
p.buf[3114 as i32]=0.14489572333917589;
p.buf[3115 as i32]=0.09778461756596428;
p.buf[3116 as i32]=0.05731210925817302;
p.buf[3117 as i32]=-0.1761337848108438;
p.buf[3118 as i32]=-0.05596231752244696;
p.buf[3119 as i32]=-0.07989746796591038;
p.buf[3120 as i32]=-0.03010030215852155;
p.buf[3121 as i32]=0.026059415505736046;
p.buf[3122 as i32]=0.07312504306187644;
p.buf[3123 as i32]=-0.05349322312077657;
p.buf[3124 as i32]=0.10440324420280882;
p.buf[3125 as i32]=-0.08865423218598652;
p.buf[3126 as i32]=-0.010120772318926887;
p.buf[3127 as i32]=0.06505108964120043;
p.buf[3128 as i32]=0.032803005574371706;
p.buf[3129 as i32]=0.057960350438069665;
p.buf[3130 as i32]=-0.000802553660589457;
p.buf[3131 as i32]=0.006917356137282762;
p.buf[3132 as i32]=-0.04457062698395823;
p.buf[3133 as i32]=0.015136430444883869;
p.buf[3134 as i32]=0.03658174385837976;
p.buf[3135 as i32]=-0.08153121617137385;
p.buf[3136 as i32]=-0.05248639773488608;
p.buf[3137 as i32]=-0.004504593790924849;
p.buf[3138 as i32]=0.03284805359712986;
p.buf[3139 as i32]=0.021087047219614963;
p.buf[3140 as i32]=0.08002195102718859;
p.buf[3141 as i32]=0.10673058490601463;
p.buf[3142 as i32]=0.0529694217809567;
p.buf[3143 as i32]=-0.05986261781387224;
p.buf[3144 as i32]=-0.05985503360485115;
p.buf[3145 as i32]=-0.06514422449098384;
p.buf[3146 as i32]=-0.05088483748973989;
p.buf[3147 as i32]=-0.013493537849486698;
p.buf[3148 as i32]=0.10314026403979332;
p.buf[3149 as i32]=0.058530645507137664;
p.buf[3150 as i32]=0.01325849196067846;
p.buf[3151 as i32]=0.026648240104351788;
p.buf[3152 as i32]=0.013163476768655561;
p.buf[3153 as i32]=-0.13783472047126769;
p.buf[3154 as i32]=0.052235745846380896;
p.buf[3155 as i32]=-0.14243132813120524;
p.buf[3156 as i32]=0.09349830957489835;
p.buf[3157 as i32]=0.08236381847866363;
p.buf[3158 as i32]=-0.0395432735686059;
p.buf[3159 as i32]=-0.040664553261827274;
p.buf[3160 as i32]=-0.0349433381434198;
p.buf[3161 as i32]=-0.10055013701887439;
p.buf[3162 as i32]=-0.0911669258839137;
p.buf[3163 as i32]=0.031329217134932724;
p.buf[3164 as i32]=-0.06410717088684409;
p.buf[3165 as i32]=0.016647321118584954;
p.buf[3166 as i32]=-0.0702727420457745;
p.buf[3167 as i32]=0.1009409993116916;
p.buf[3168 as i32]=0.04528290702396413;
p.buf[3169 as i32]=0.009606601561441169;
p.buf[3170 as i32]=-0.059125747673267844;
p.buf[3171 as i32]=-0.0910136139879381;
p.buf[3172 as i32]=-0.03892242190351467;
p.buf[3173 as i32]=-0.13386177821578604;
p.buf[3174 as i32]=0.029614466226469818;
p.buf[3175 as i32]=0.058532347285892884;
p.buf[3176 as i32]=0.004021679734041026;
p.buf[3177 as i32]=-0.04474305033371888;
p.buf[3178 as i32]=-0.002956736854460699;
p.buf[3179 as i32]=0.03918762976449605;
p.buf[3180 as i32]=-0.044312395740271134;
p.buf[3181 as i32]=0.10031109128159109;
p.buf[3182 as i32]=-0.012253587313573946;
p.buf[3183 as i32]=0.0035349777252867217;
p.buf[3184 as i32]=0.01568452778249456;
p.buf[3185 as i32]=-0.01998761368943405;
p.buf[3186 as i32]=0.01054602371103523;
p.buf[3187 as i32]=-0.08298914849131316;
p.buf[3188 as i32]=-0.07453818334913444;
p.buf[3189 as i32]=0.03401279494424582;
p.buf[3190 as i32]=0.046933841034286154;
p.buf[3191 as i32]=-0.006793781617798816;
p.buf[3192 as i32]=0.02337225024127077;
p.buf[3193 as i32]=0.04885951386850773;
p.buf[3194 as i32]=0.02796510648311995;
p.buf[3195 as i32]=-0.09132248350680358;
p.buf[3196 as i32]=-0.06522223022431144;
p.buf[3197 as i32]=0.006276996604331055;
p.buf[3198 as i32]=-0.032981595568746684;
p.buf[3199 as i32]=-0.0727740809521866;
p.buf[3200 as i32]=0.05901543548514347;
p.buf[3201 as i32]=-0.07682032197930111;
p.buf[3202 as i32]=0.10603830796707842;
p.buf[3203 as i32]=-0.001129307333191342;
p.buf[3204 as i32]=-0.029087611802903927;
p.buf[3205 as i32]=-0.023471010969043738;
p.buf[3206 as i32]=0.04652808433498757;
p.buf[3207 as i32]=-0.07488622838036291;
p.buf[3208 as i32]=-0.10231466884942553;
p.buf[3209 as i32]=-0.04721471431366895;
p.buf[3210 as i32]=0.11300228910298403;
p.buf[3211 as i32]=0.022407191528012012;
p.buf[3212 as i32]=-0.15674195758038145;
p.buf[3213 as i32]=-0.10751976166785501;
p.buf[3214 as i32]=-0.022135266795297367;
p.buf[3215 as i32]=-0.12960666289877526;
p.buf[3216 as i32]=-0.04936055431647983;
p.buf[3217 as i32]=-0.09513219862400432;
p.buf[3218 as i32]=0.06218253823089161;
p.buf[3219 as i32]=-0.07039829909301691;
p.buf[3220 as i32]=0.03636015200526107;
p.buf[3221 as i32]=0.062101971737957284;
p.buf[3222 as i32]=0.07811902799228276;
p.buf[3223 as i32]=-0.0840908324048762;
p.buf[3224 as i32]=-0.03316449331201152;
p.buf[3225 as i32]=0.10353950315308597;
p.buf[3226 as i32]=0.07042553073639757;
p.buf[3227 as i32]=-0.10815439561094442;
p.buf[3228 as i32]=0.01986530078870378;
p.buf[3229 as i32]=-0.032420383753623015;
p.buf[3230 as i32]=-0.060584724416269116;
p.buf[3231 as i32]=-0.019261818644345126;
p.buf[3232 as i32]=0.011983805479771096;
p.buf[3233 as i32]=-0.04743229366443422;
p.buf[3234 as i32]=0.021271993258107826;
p.buf[3235 as i32]=-0.09019207060439023;
p.buf[3236 as i32]=0.08470675394161498;
p.buf[3237 as i32]=0.06161259822623171;
p.buf[3238 as i32]=0.00689463014166151;
p.buf[3239 as i32]=-0.08765971415592702;
p.buf[3240 as i32]=0.10658761562147694;
p.buf[3241 as i32]=0.0759666160064595;
p.buf[3242 as i32]=0.07609989132382708;
p.buf[3243 as i32]=0.028741788760798304;
p.buf[3244 as i32]=-0.08301213745526416;
p.buf[3245 as i32]=-0.10892602843400437;
p.buf[3246 as i32]=-0.019500867651589975;
p.buf[3247 as i32]=-0.08125431010776961;
p.buf[3248 as i32]=-0.040845122215029006;
p.buf[3249 as i32]=0.013859510555935524;
p.buf[3250 as i32]=0.07632212759172607;
p.buf[3251 as i32]=-0.14332948613029883;
p.buf[3252 as i32]=0.13955092228594337;
p.buf[3253 as i32]=-0.0019289385361888753;
p.buf[3254 as i32]=0.07511806179477011;
p.buf[3255 as i32]=0.0731792696677863;
p.buf[3256 as i32]=-0.07626199649125996;
p.buf[3257 as i32]=-0.11475067640564204;
p.buf[3258 as i32]=-0.0878266341055476;
p.buf[3259 as i32]=-0.05953781040608789;
p.buf[3260 as i32]=-0.07197842461112625;
p.buf[3261 as i32]=-0.02451449916354812;
p.buf[3262 as i32]=0.14832246617617634;
p.buf[3263 as i32]=-0.009346289390878355;
p.buf[3264 as i32]=-0.08623725622196779;
p.buf[3265 as i32]=-0.11173093854582543;
p.buf[3266 as i32]=0.15579806546981007;
p.buf[3267 as i32]=0.032071517901787326;
p.buf[3268 as i32]=0.021759997975818304;
p.buf[3269 as i32]=-0.14457053282782328;
p.buf[3270 as i32]=-0.03412041822472362;
p.buf[3271 as i32]=-0.05912004250546133;
p.buf[3272 as i32]=0.003754605232511029;
p.buf[3273 as i32]=0.009743360843726337;
p.buf[3274 as i32]=0.14744597116118863;
p.buf[3275 as i32]=0.06560651557222351;
p.buf[3276 as i32]=0.08766330957258084;
p.buf[3277 as i32]=-0.013939585423116522;
p.buf[3278 as i32]=-0.04380989866307177;
p.buf[3279 as i32]=-0.08028155122565865;
p.buf[3280 as i32]=-0.02138178456314033;
p.buf[3281 as i32]=0.035523305541177295;
p.buf[3282 as i32]=-0.0377832578922679;
p.buf[3283 as i32]=-0.06052319690201906;
p.buf[3284 as i32]=-0.11394635097893713;
p.buf[3285 as i32]=-0.003953975290285795;
p.buf[3286 as i32]=-0.0735815415574257;
p.buf[3287 as i32]=0.12122219688946576;
p.buf[3288 as i32]=0.07787805026834452;
p.buf[3289 as i32]=0.032028365098527;
p.buf[3290 as i32]=0.012945888555754875;
p.buf[3291 as i32]=-0.057301331687983736;
p.buf[3292 as i32]=-0.06811140071330533;
p.buf[3293 as i32]=-0.0034974478079107378;
p.buf[3294 as i32]=0.08487056570049378;
p.buf[3295 as i32]=-0.048921276268454696;
p.buf[3296 as i32]=0.02071957266386668;
p.buf[3297 as i32]=-0.06495519205580295;
p.buf[3298 as i32]=0.09008457337116786;
p.buf[3299 as i32]=-0.0887887635080433;
p.buf[3300 as i32]=0.051692483357155566;
p.buf[3301 as i32]=-0.025123203095137336;
p.buf[3302 as i32]=0.024793776425761548;
p.buf[3303 as i32]=-0.007390367794123007;
p.buf[3304 as i32]=-0.04515443028575083;
p.buf[3305 as i32]=0.11050151299589855;
p.buf[3306 as i32]=0.08771239675119735;
p.buf[3307 as i32]=-0.04747911447018331;
p.buf[3308 as i32]=-0.10481417902105034;
p.buf[3309 as i32]=-0.041095728750566204;
p.buf[3310 as i32]=0.06374263077104711;
p.buf[3311 as i32]=0.06081418362668872;
p.buf[3312 as i32]=0.05631815111100476;
p.buf[3313 as i32]=-0.01072428791658539;
p.buf[3314 as i32]=-0.041967244805782844;
p.buf[3315 as i32]=0.1864766384757792;
p.buf[3316 as i32]=-0.058602130873946584;
p.buf[3317 as i32]=0.07351399398636867;
p.buf[3318 as i32]=-0.0637803806213547;
p.buf[3319 as i32]=0.04015296544086645;
p.buf[3320 as i32]=-0.04675938026902405;
p.buf[3321 as i32]=0.043757846965114165;
p.buf[3322 as i32]=-0.03264117087990268;
p.buf[3323 as i32]=0.12337196143678694;
p.buf[3324 as i32]=0.16672621778960023;
p.buf[3325 as i32]=-0.002188268563304809;
p.buf[3326 as i32]=-0.010125680959501112;
p.buf[3327 as i32]=0.07758511626555781;
p.buf[3328 as i32]=0.006567645587990049;
p.buf[3329 as i32]=0.0634469792804942;
p.buf[3330 as i32]=-0.036315271312776475;
p.buf[3331 as i32]=-0.010775682559683534;
p.buf[3332 as i32]=0.0743992947744237;
p.buf[3333 as i32]=0.030354355863675832;
p.buf[3334 as i32]=-0.02129286829143113;
p.buf[3335 as i32]=0.01085600230331852;
p.buf[3336 as i32]=0.02595873950738444;
p.buf[3337 as i32]=-0.044178920619539784;
p.buf[3338 as i32]=-0.04028360686058336;
p.buf[3339 as i32]=-0.1195233210069736;
p.buf[3340 as i32]=0.03305500808925145;
p.buf[3341 as i32]=0.04564920960603937;
p.buf[3342 as i32]=-0.012034471370975627;
p.buf[3343 as i32]=-0.022243657819371297;
p.buf[3344 as i32]=0.027025793192595505;
p.buf[3345 as i32]=-0.010840731554152248;
p.buf[3346 as i32]=0.04479051688459212;
p.buf[3347 as i32]=-0.057643299628887965;
p.buf[3348 as i32]=0.06497891760538878;
p.buf[3349 as i32]=-0.06763083141961602;
p.buf[3350 as i32]=-0.03408491390443436;
p.buf[3351 as i32]=0.08665423199955584;
p.buf[3352 as i32]=-0.042868042456275415;
p.buf[3353 as i32]=-0.12687129077110593;
p.buf[3354 as i32]=0.009448438460744498;
p.buf[3355 as i32]=-0.05230216076971349;
p.buf[3356 as i32]=-0.13588274821235521;
p.buf[3357 as i32]=-0.019851468939762078;
p.buf[3358 as i32]=-0.13731202517778857;
p.buf[3359 as i32]=-0.1128713812174564;
p.buf[3360 as i32]=0.15083227061618473;
p.buf[3361 as i32]=-0.031099604567835875;
p.buf[3362 as i32]=-0.06641676496750738;
p.buf[3363 as i32]=-0.08368425707298575;
p.buf[3364 as i32]=0.08988912896788455;
p.buf[3365 as i32]=0.06448808317133355;
p.buf[3366 as i32]=-0.0314658853186068;
p.buf[3367 as i32]=-0.01419825288215336;
p.buf[3368 as i32]=0.1368085012061516;
p.buf[3369 as i32]=-0.07172009056968945;
p.buf[3370 as i32]=-0.005263698954799787;
p.buf[3371 as i32]=-0.10170067123586582;
p.buf[3372 as i32]=-0.024653163394614673;
p.buf[3373 as i32]=0.05907457057469553;
p.buf[3374 as i32]=0.04186965205979728;
p.buf[3375 as i32]=-0.011063030147343387;
p.buf[3376 as i32]=-0.02054184387699174;
p.buf[3377 as i32]=0.06295387645437113;
p.buf[3378 as i32]=-0.06698710130483403;
p.buf[3379 as i32]=-0.027238167438493062;
p.buf[3380 as i32]=-0.14767984953215924;
p.buf[3381 as i32]=-0.06694136009056521;
p.buf[3382 as i32]=0.08517539541219757;
p.buf[3383 as i32]=0.055828330942881706;
p.buf[3384 as i32]=-0.11682428029452283;
p.buf[3385 as i32]=-0.09152903857248525;
p.buf[3386 as i32]=-0.04780949857802343;
p.buf[3387 as i32]=-0.03615844432370526;
p.buf[3388 as i32]=-0.1361360672142881;
p.buf[3389 as i32]=-0.001608092114453716;
p.buf[3390 as i32]=-0.10039232605629426;
p.buf[3391 as i32]=-0.12058410452815814;
p.buf[3392 as i32]=-0.03452580770024543;
p.buf[3393 as i32]=-0.13363738119956814;
p.buf[3394 as i32]=0.003263132941351439;
p.buf[3395 as i32]=0.01860078889906409;
p.buf[3396 as i32]=-0.006008390932455243;
p.buf[3397 as i32]=-0.07683066231085338;
p.buf[3398 as i32]=0.01814578620441569;
p.buf[3399 as i32]=-0.013379045621253485;
p.buf[3400 as i32]=0.0598396894655872;
p.buf[3401 as i32]=0.019043432015431114;
p.buf[3402 as i32]=-0.1058912473865944;
p.buf[3403 as i32]=-0.06675992769155704;
p.buf[3404 as i32]=-0.002303992970132598;
p.buf[3405 as i32]=-0.01834869420812531;
p.buf[3406 as i32]=-0.09964645436359132;
p.buf[3407 as i32]=0.09500230085849723;
p.buf[3408 as i32]=0.10552267057935176;
p.buf[3409 as i32]=0.03100705901264983;
p.buf[3410 as i32]=-0.0741374594500055;
p.buf[3411 as i32]=0.09976261984199869;
p.buf[3412 as i32]=-0.11449901263517955;
p.buf[3413 as i32]=-0.12024070248078644;
p.buf[3414 as i32]=0.04001585623013626;
p.buf[3415 as i32]=0.01803534330384964;
p.buf[3416 as i32]=0.03690326787641273;
p.buf[3417 as i32]=0.0019133371745565803;
p.buf[3418 as i32]=0.07060771889271011;
p.buf[3419 as i32]=0.10577131213165372;
p.buf[3420 as i32]=0.02571631724220024;
p.buf[3421 as i32]=0.07349184644297198;
p.buf[3422 as i32]=0.10943531834300241;
p.buf[3423 as i32]=0.010933382106623767;
p.buf[3424 as i32]=-0.10403034013222509;
p.buf[3425 as i32]=0.025348183702853667;
p.buf[3426 as i32]=-0.004327119135858863;
p.buf[3427 as i32]=0.09372349139929795;
p.buf[3428 as i32]=-0.029168155272611917;
p.buf[3429 as i32]=0.006285304685921502;
p.buf[3430 as i32]=0.05487699564511784;
p.buf[3431 as i32]=0.04915695852588196;
p.buf[3432 as i32]=0.07452395368103772;
p.buf[3433 as i32]=-0.007080089819354886;
p.buf[3434 as i32]=-0.003652029308221724;
p.buf[3435 as i32]=-0.00044158596340672547;
p.buf[3436 as i32]=0.0700907341071488;
p.buf[3437 as i32]=-0.11370407857638605;
p.buf[3438 as i32]=-0.07261613000306136;
p.buf[3439 as i32]=-0.058597428816129886;
p.buf[3440 as i32]=-0.10682293104294263;
p.buf[3441 as i32]=-0.1404024357235207;
p.buf[3442 as i32]=-0.016553474141544944;
p.buf[3443 as i32]=-0.07674472148297581;
p.buf[3444 as i32]=0.09602331905936652;
p.buf[3445 as i32]=-0.09252583899864347;
p.buf[3446 as i32]=0.0881685302539128;
p.buf[3447 as i32]=0.07994168097019681;
p.buf[3448 as i32]=-0.053990395515391414;
p.buf[3449 as i32]=-0.05254379133671309;
p.buf[3450 as i32]=-0.03747581887590564;
p.buf[3451 as i32]=0.04455164344521252;
p.buf[3452 as i32]=0.09417994382919012;
p.buf[3453 as i32]=0.07560152085641116;
p.buf[3454 as i32]=-0.10147756129762929;
p.buf[3455 as i32]=-0.03033931088230619;
p.buf[3456 as i32]=0.06801693970061327;
p.buf[3457 as i32]=0.05152617643652145;
p.buf[3458 as i32]=0.02987322002538318;
p.buf[3459 as i32]=0.018261254576999498;
p.buf[3460 as i32]=0.025890065832561628;
p.buf[3461 as i32]=0.09531295056257755;
p.buf[3462 as i32]=-0.08827016293376637;
p.buf[3463 as i32]=0.044796887341074385;
p.buf[3464 as i32]=-0.056186148203167745;
p.buf[3465 as i32]=-0.12206174370343674;
p.buf[3466 as i32]=-0.009030954105013771;
p.buf[3467 as i32]=0.059254172959205105;
p.buf[3468 as i32]=-0.015944379602902053;
p.buf[3469 as i32]=0.07185489400317258;
p.buf[3470 as i32]=-0.061516942977705234;
p.buf[3471 as i32]=0.09048937717598789;
p.buf[3472 as i32]=0.05461951848753521;
p.buf[3473 as i32]=-0.05014014202164755;
p.buf[3474 as i32]=0.028790961959262933;
p.buf[3475 as i32]=-0.01480040008628228;
p.buf[3476 as i32]=-0.10925105310785255;
p.buf[3477 as i32]=-0.04583891886774331;
p.buf[3478 as i32]=0.011412091680354997;
p.buf[3479 as i32]=0.034187362512262585;
p.buf[3480 as i32]=0.005212489797675468;
p.buf[3481 as i32]=-0.014405388365031416;
p.buf[3482 as i32]=-0.07183349904310253;
p.buf[3483 as i32]=-0.06063226323737711;
p.buf[3484 as i32]=-0.031282704945197554;
p.buf[3485 as i32]=0.131266442309361;
p.buf[3486 as i32]=0.03885441050260624;
p.buf[3487 as i32]=-0.04179336026996782;
p.buf[3488 as i32]=-0.06970968825486928;
p.buf[3489 as i32]=0.1083084043725626;
p.buf[3490 as i32]=0.03261041767490064;
p.buf[3491 as i32]=0.18873956618833246;
p.buf[3492 as i32]=-0.09974802727764298;
p.buf[3493 as i32]=0.10265963131851372;
p.buf[3494 as i32]=-0.09214165003420591;
p.buf[3495 as i32]=-0.028386312426356863;
p.buf[3496 as i32]=-0.07301289825854398;
p.buf[3497 as i32]=-0.09521243928615364;
p.buf[3498 as i32]=0.009563844487660823;
p.buf[3499 as i32]=-0.024132485432591673;
p.buf[3500 as i32]=0.02651438890545014;
p.buf[3501 as i32]=-0.047304504849210005;
p.buf[3502 as i32]=0.027435476319731845;
p.buf[3503 as i32]=-0.030641747185838474;
p.buf[3504 as i32]=-0.0010855000380721315;
p.buf[3505 as i32]=-0.11051699830467758;
p.buf[3506 as i32]=0.02302097411528796;
p.buf[3507 as i32]=-0.03667414274516923;
p.buf[3508 as i32]=0.004207646606987781;
p.buf[3509 as i32]=-0.00964113594798555;
p.buf[3510 as i32]=-0.018285424607911622;
p.buf[3511 as i32]=0.0964525343021588;
p.buf[3512 as i32]=-0.060821518260517494;
p.buf[3513 as i32]=-0.027384968902439882;
p.buf[3514 as i32]=0.0833453113951834;
p.buf[3515 as i32]=-0.07127510597172151;
p.buf[3516 as i32]=-0.04464239477421672;
p.buf[3517 as i32]=-0.006229529382300348;
p.buf[3518 as i32]=0.1013133262561435;
p.buf[3519 as i32]=-0.050902260502708754;
p.buf[3520 as i32]=0.11803245191249674;
p.buf[3521 as i32]=-0.060769044768814194;
p.buf[3522 as i32]=-0.07043746383678046;
p.buf[3523 as i32]=-0.04442550329027852;
p.buf[3524 as i32]=0.021566622721198875;
p.buf[3525 as i32]=-0.16377503486479486;
p.buf[3526 as i32]=0.03754165572835165;
p.buf[3527 as i32]=0.022098368766476445;
p.buf[3528 as i32]=0.021118883267275578;
p.buf[3529 as i32]=0.10011771194192041;
p.buf[3530 as i32]=-0.08659270488089396;
p.buf[3531 as i32]=-0.08616795969951307;
p.buf[3532 as i32]=-0.07633068811724854;
p.buf[3533 as i32]=0.055959216215578374;
p.buf[3534 as i32]=-0.02555187343611698;
p.buf[3535 as i32]=0.022359202031330155;
p.buf[3536 as i32]=-0.08301868926210457;
p.buf[3537 as i32]=-0.07415010361888796;
p.buf[3538 as i32]=0.015292221992633883;
p.buf[3539 as i32]=0.0038113733072549848;
p.buf[3540 as i32]=-0.006233797530562466;
p.buf[3541 as i32]=0.02200551417289158;
p.buf[3542 as i32]=-0.08587170237972126;
p.buf[3543 as i32]=0.08304287833757755;
p.buf[3544 as i32]=0.03154176467497376;
p.buf[3545 as i32]=-0.04462258440081961;
p.buf[3546 as i32]=-0.020611509498723864;
p.buf[3547 as i32]=0.02737194681370334;
p.buf[3548 as i32]=0.029206971004120248;
p.buf[3549 as i32]=-0.011156551629778213;
p.buf[3550 as i32]=-0.056363906245256494;
p.buf[3551 as i32]=0.04777703615714119;
p.buf[3552 as i32]=0.13229099118767473;
p.buf[3553 as i32]=0.048956764701550526;
p.buf[3554 as i32]=-0.09108626003859589;
p.buf[3555 as i32]=-0.13893345288409456;
p.buf[3556 as i32]=0.05810381621112221;
p.buf[3557 as i32]=-0.008609179596606254;
p.buf[3558 as i32]=0.06265561395262396;
p.buf[3559 as i32]=0.010965895444428905;
p.buf[3560 as i32]=-0.10633399532286598;
p.buf[3561 as i32]=0.051156666602428895;
p.buf[3562 as i32]=-0.23341150914681721;
p.buf[3563 as i32]=-0.10876527714893465;
p.buf[3564 as i32]=-0.006132835939687473;
p.buf[3565 as i32]=0.10337965373892423;
p.buf[3566 as i32]=-0.04507574863738603;
p.buf[3567 as i32]=0.07661078680492106;
p.buf[3568 as i32]=0.022975392647035287;
p.buf[3569 as i32]=-0.08803893490698217;
p.buf[3570 as i32]=-0.08044708030165405;
p.buf[3571 as i32]=0.15628342402484247;
p.buf[3572 as i32]=0.0002670805084020807;
p.buf[3573 as i32]=-0.07925887939405689;
p.buf[3574 as i32]=0.03893858193499216;
p.buf[3575 as i32]=0.1029372213301844;
p.buf[3576 as i32]=0.07025381625470062;
p.buf[3577 as i32]=-0.06555235043188862;
p.buf[3578 as i32]=0.06214154655833886;
p.buf[3579 as i32]=-0.0951793063951007;
p.buf[3580 as i32]=0.009531234399936828;
p.buf[3581 as i32]=-0.045691137736072494;
p.buf[3582 as i32]=0.015358343512274455;
p.buf[3583 as i32]=-0.024518952004953045;
p.buf[3584 as i32]=1.4317009056784393;
p.buf[3585 as i32]=1.5656199982191163;
p.buf[3586 as i32]=1.1653037955696552;
p.buf[3587 as i32]=1.5557204758594705;
p.buf[3588 as i32]=1.6956111736206028;
p.buf[3589 as i32]=1.345163606252912;
p.buf[3590 as i32]=1.6992884662819576;
p.buf[3591 as i32]=1.2571562887232093;
p.buf[3592 as i32]=1.3476715510077668;
p.buf[3593 as i32]=1.7535346802101086;
p.buf[3594 as i32]=1.7993768606583382;
p.buf[3595 as i32]=1.5563350320255267;
p.buf[3596 as i32]=1.6032658800329491;
p.buf[3597 as i32]=1.334989639121529;
p.buf[3598 as i32]=1.6849502036275859;
p.buf[3599 as i32]=1.461312896469629;
p.buf[3600 as i32]=0.0631714954672935;
p.buf[3601 as i32]=-0.05033527509247662;
p.buf[3602 as i32]=0.0333171187563884;
p.buf[3603 as i32]=0.04632682089073872;
p.buf[3604 as i32]=-0.10074072008025309;
p.buf[3605 as i32]=0.028301616657130657;
p.buf[3606 as i32]=0.18151914765141583;
p.buf[3607 as i32]=0.05902454175693725;
p.buf[3608 as i32]=-0.10822171561427063;
p.buf[3609 as i32]=-0.061146336359818795;
p.buf[3610 as i32]=0.07813282595517236;
p.buf[3611 as i32]=-0.07850270632423764;
p.buf[3612 as i32]=-0.1802743722781959;
p.buf[3613 as i32]=-0.11682503613445656;
p.buf[3614 as i32]=0.06269373381397915;
p.buf[3615 as i32]=-0.04245699107510926;
p.buf[3616 as i32]=-0.07405636171008394;
p.buf[3617 as i32]=-0.032642717949202885;
p.buf[3618 as i32]=-0.0540345669240318;
p.buf[3619 as i32]=0.01767822262750041;
p.buf[3620 as i32]=0.30881408588547793;
p.buf[3621 as i32]=0.04198586300948036;
p.buf[3622 as i32]=-0.10021184698187707;
p.buf[3623 as i32]=-0.13562084469746857;
p.buf[3624 as i32]=0.11791444259209923;
p.buf[3625 as i32]=-0.10029872183870853;
p.buf[3626 as i32]=-0.012464084805317643;
p.buf[3627 as i32]=0.05721812340720536;
p.buf[3628 as i32]=0.0036692089400021917;
p.buf[3629 as i32]=0.12324176549214683;
p.buf[3630 as i32]=0.1432200322267741;
p.buf[3631 as i32]=0.09021823098516052;
p.buf[3632 as i32]=-0.004473030289530853;
p.buf[3633 as i32]=0.07900390897119053;
p.buf[3634 as i32]=0.0008549146250604432;
p.buf[3635 as i32]=0.09467103255136902;
p.buf[3636 as i32]=0.3032612128185626;
p.buf[3637 as i32]=-0.0938807896225747;
p.buf[3638 as i32]=-0.04930387244313108;
p.buf[3639 as i32]=-0.18220455987562195;
p.buf[3640 as i32]=0.11035594919667002;
p.buf[3641 as i32]=-0.15945643446141514;
p.buf[3642 as i32]=-0.047637283629473656;
p.buf[3643 as i32]=-0.053240798753917414;
p.buf[3644 as i32]=0.08774626466895612;
p.buf[3645 as i32]=0.05131409684070032;
p.buf[3646 as i32]=0.10679159611886377;
p.buf[3647 as i32]=-0.006292290923253488;
p.buf[3648 as i32]=-0.11628536963025131;
p.buf[3649 as i32]=0.010571808133901007;
p.buf[3650 as i32]=-0.09445233283420844;
p.buf[3651 as i32]=0.08846504040878299;
p.buf[3652 as i32]=0.23661221876185;
p.buf[3653 as i32]=-0.09133044931285879;
p.buf[3654 as i32]=-0.15418414365163824;
p.buf[3655 as i32]=-0.09368945658919638;
p.buf[3656 as i32]=0.05736599114281628;
p.buf[3657 as i32]=-0.1542384233098842;
p.buf[3658 as i32]=-0.055011021021035805;
p.buf[3659 as i32]=0.06968024520418108;
p.buf[3660 as i32]=-0.03235640534170301;
p.buf[3661 as i32]=0.10035279753880183;
p.buf[3662 as i32]=0.03304397502891526;
p.buf[3663 as i32]=0.03968586093398727;
p.buf[3664 as i32]=-0.026458994865773734;
p.buf[3665 as i32]=0.4721563424532971;
p.buf[3666 as i32]=-0.17615105746218723;
p.buf[3667 as i32]=0.14503984650463259;
p.buf[3668 as i32]=0.013512055481515515;
p.buf[3669 as i32]=0.1376970828423681;
p.buf[3670 as i32]=-0.3955640737490428;
p.buf[3671 as i32]=0.19168603913727347;
p.buf[3672 as i32]=0.10575422089938506;
p.buf[3673 as i32]=-0.3172599567047459;
p.buf[3674 as i32]=0.7617223646440416;
p.buf[3675 as i32]=0.16681802232686446;
p.buf[3676 as i32]=-0.7754660068463737;
p.buf[3677 as i32]=-0.4803774597256076;
p.buf[3678 as i32]=0.6114911335641603;
p.buf[3679 as i32]=-0.2079536294052748;
p.buf[3680 as i32]=-0.10206938870966262;
p.buf[3681 as i32]=0.17833934239547322;
p.buf[3682 as i32]=0.3130703120331689;
p.buf[3683 as i32]=-0.25995936222499044;
p.buf[3684 as i32]=-0.5096827722263373;
p.buf[3685 as i32]=-0.18482930144243592;
p.buf[3686 as i32]=0.15205590609782293;
p.buf[3687 as i32]=-0.025976847092412887;
p.buf[3688 as i32]=-0.2174104138030043;
p.buf[3689 as i32]=0.03350563895799765;
p.buf[3690 as i32]=-0.20424878685496983;
p.buf[3691 as i32]=-0.016004647614111862;
p.buf[3692 as i32]=-0.10497628808606363;
p.buf[3693 as i32]=0.20871717484966884;
p.buf[3694 as i32]=0.22592140440799;
p.buf[3695 as i32]=0.16626845466405876;
p.buf[3696 as i32]=0.5742118275715615;
p.buf[3697 as i32]=0.024031240338013102;
p.buf[3698 as i32]=0.2738580311992074;
p.buf[3699 as i32]=-0.05017710714311657;
p.buf[3700 as i32]=-0.9506346034253544;
p.buf[3701 as i32]=-0.15100649479229278;
p.buf[3702 as i32]=-0.041511715097262314;
p.buf[3703 as i32]=0.03450682189513602;
p.buf[3704 as i32]=0.17137755802752455;
p.buf[3705 as i32]=-0.13167334378927126;
p.buf[3706 as i32]=-0.08546291525610165;
p.buf[3707 as i32]=0.24260647668509566;
p.buf[3708 as i32]=-0.13966276253584703;
p.buf[3709 as i32]=-0.11588415106953229;
p.buf[3710 as i32]=0.13081493130382835;
p.buf[3711 as i32]=0.10482861761271257;
p.buf[3712 as i32]=-0.06789129997280095;
p.buf[3713 as i32]=-0.651804274630464;
p.buf[3714 as i32]=-0.009397888465360403;
p.buf[3715 as i32]=0.11517834699300819;
p.buf[3716 as i32]=0.9557704419414303;
p.buf[3717 as i32]=-0.19168135984233042;
p.buf[3718 as i32]=0.5309846954290968;
p.buf[3719 as i32]=-0.5191998671224359;
p.buf[3720 as i32]=0.0784683788551798;
p.buf[3721 as i32]=-0.5385365512870754;
p.buf[3722 as i32]=-0.3773057946454224;
p.buf[3723 as i32]=0.20697343946607324;
p.buf[3724 as i32]=-0.043754677958461045;
p.buf[3725 as i32]=0.3844162957408468;
p.buf[3726 as i32]=-0.10385127646277599;
p.buf[3727 as i32]=-0.184617437029014;
p.buf[3728 as i32]=0.041372675148740726;
p.buf[3729 as i32]=-0.07155978267485151;
p.buf[3730 as i32]=0.3554116646926833;
p.buf[3731 as i32]=0.8514753379112279;
p.buf[3732 as i32]=-0.1419820496318913;
p.buf[3733 as i32]=-0.1588185299406818;
p.buf[3734 as i32]=0.6668594295447443;
p.buf[3735 as i32]=-0.028392565505648906;
p.buf[3736 as i32]=0.09599702297819504;
p.buf[3737 as i32]=-0.6932683330892674;
p.buf[3738 as i32]=-0.07773739029908369;
p.buf[3739 as i32]=-0.6575611600534396;
p.buf[3740 as i32]=-0.07114628085960104;
p.buf[3741 as i32]=-0.08825301922605429;
p.buf[3742 as i32]=-0.04304716739871401;
p.buf[3743 as i32]=0.18335380681760946;
p.buf[3744 as i32]=0.4251839393065946;
p.buf[3745 as i32]=0.08190883618864518;
p.buf[3746 as i32]=-0.215991393314686;
p.buf[3747 as i32]=-0.32090887788879857;
p.buf[3748 as i32]=0.2887383149767913;
p.buf[3749 as i32]=0.38069448250113014;
p.buf[3750 as i32]=-0.027872902422218952;
p.buf[3751 as i32]=0.5385309976526527;
p.buf[3752 as i32]=-0.41424318561996915;
p.buf[3753 as i32]=-0.26788937403682644;
p.buf[3754 as i32]=-0.1885504172563877;
p.buf[3755 as i32]=-0.3519092990804012;
p.buf[3756 as i32]=-0.6243508723818197;
p.buf[3757 as i32]=-0.3453605784057062;
p.buf[3758 as i32]=0.8717886703175739;
p.buf[3759 as i32]=0.005237605566596244;
p.buf[3760 as i32]=0.42678621599288574;
p.buf[3761 as i32]=0.15054658114127317;
p.buf[3762 as i32]=-0.13725091438146939;
p.buf[3763 as i32]=0.019915885208474884;
p.buf[3764 as i32]=0.03199730953404138;
p.buf[3765 as i32]=-0.4343508116455448;
p.buf[3766 as i32]=0.7123802808879853;
p.buf[3767 as i32]=-0.012679070561522236;
p.buf[3768 as i32]=-0.385057579636616;
p.buf[3769 as i32]=-0.6858655373245386;
p.buf[3770 as i32]=0.0326077932715008;
p.buf[3771 as i32]=0.6397298182328441;
p.buf[3772 as i32]=-0.8220283158689595;
p.buf[3773 as i32]=0.2132100686932396;
p.buf[3774 as i32]=0.57570575498922;
p.buf[3775 as i32]=-0.3353401072390067;
p.buf[3776 as i32]=-0.09451589232034188;
p.buf[3777 as i32]=0.051145168917408196;
p.buf[3778 as i32]=-0.03060161782298631;
p.buf[3779 as i32]=0.05597284767891836;
p.buf[3780 as i32]=0.29911516882295824;
p.buf[3781 as i32]=-0.11425877629382994;
p.buf[3782 as i32]=-0.09728199449391643;
p.buf[3783 as i32]=-0.12925362658213815;
p.buf[3784 as i32]=0.05951236849686684;
p.buf[3785 as i32]=-0.09414525985158018;
p.buf[3786 as i32]=-0.061978909385405005;
p.buf[3787 as i32]=0.10898274251750473;
p.buf[3788 as i32]=-0.03297769902938049;
p.buf[3789 as i32]=0.13296127285295145;
p.buf[3790 as i32]=0.12765039639826117;
p.buf[3791 as i32]=0.08122906538558611;
p.buf[3792 as i32]=-0.14706651876994747;
p.buf[3793 as i32]=-0.7362460206351559;
p.buf[3794 as i32]=0.056327804116943686;
p.buf[3795 as i32]=0.34220387087242204;
p.buf[3796 as i32]=0.7327670162132984;
p.buf[3797 as i32]=0.3390461911655565;
p.buf[3798 as i32]=-0.13358194571909435;
p.buf[3799 as i32]=-0.08293006945554686;
p.buf[3800 as i32]=-0.08967491910677694;
p.buf[3801 as i32]=-0.19143606992024728;
p.buf[3802 as i32]=0.4738427561109613;
p.buf[3803 as i32]=-0.2376465039898659;
p.buf[3804 as i32]=-0.22444083191722697;
p.buf[3805 as i32]=0.1006103222768153;
p.buf[3806 as i32]=-0.506483991228107;
p.buf[3807 as i32]=0.5853224477389238;
p.buf[3808 as i32]=-0.31757113907001494;
p.buf[3809 as i32]=-0.7849501630266554;
p.buf[3810 as i32]=-0.3541328608661015;
p.buf[3811 as i32]=0.8158657470133965;
p.buf[3812 as i32]=-0.04722054891895651;
p.buf[3813 as i32]=-0.3129389114803396;
p.buf[3814 as i32]=0.10965703732516026;
p.buf[3815 as i32]=0.415479992765744;
p.buf[3816 as i32]=-0.5702802690492819;
p.buf[3817 as i32]=-0.5485320079838978;
p.buf[3818 as i32]=1.164072085149442;
p.buf[3819 as i32]=-0.24783495558726404;
p.buf[3820 as i32]=-0.14295755118605696;
p.buf[3821 as i32]=0.5488646888254338;
p.buf[3822 as i32]=0.4872804194033328;
p.buf[3823 as i32]=-0.3666052647022043;
p.buf[3824 as i32]=-0.39500602106064014;
p.buf[3825 as i32]=0.08354889288431057;
p.buf[3826 as i32]=-0.016056492780360785;
p.buf[3827 as i32]=-0.02885086481984966;
p.buf[3828 as i32]=-0.3508625518849197;
p.buf[3829 as i32]=0.03399989375353086;
p.buf[3830 as i32]=0.36922337101547775;
p.buf[3831 as i32]=0.25856720008815004;
p.buf[3832 as i32]=-0.327126763169859;
p.buf[3833 as i32]=0.7690349564702926;
p.buf[3834 as i32]=-0.13284747487692825;
p.buf[3835 as i32]=-0.5022408977110381;
p.buf[3836 as i32]=0.08538444635271564;
p.buf[3837 as i32]=-0.2174916425014047;
p.buf[3838 as i32]=0.0868624651032668;
p.buf[3839 as i32]=0.13854770845110478;
p.buf[3840 as i32]=0.09082262827760604;
p.buf[3841 as i32]=-0.07442221833809057;
p.buf[3842 as i32]=-0.05000289077063348;
p.buf[3843 as i32]=0.034446644730511934;
p.buf[3844 as i32]=-0.20122004924065742;
p.buf[3845 as i32]=-0.08515685087196673;
p.buf[3846 as i32]=-0.44469734371203384;
p.buf[3847 as i32]=0.006394781808078328;
p.buf[3848 as i32]=0.08709214413767649;
p.buf[3849 as i32]=0.34188637368919383;
p.buf[3850 as i32]=0.09185730468619607;
p.buf[3851 as i32]=-0.12527073027831387;
p.buf[3852 as i32]=0.3121043086788153;
p.buf[3853 as i32]=-0.22690587703817391;
p.buf[3854 as i32]=0.15879538573080557;
p.buf[3855 as i32]=0.2087926445602817;
p.buf[3856 as i32]=0.3750901966558262;
p.buf[3857 as i32]=-0.11010308501810698;
p.buf[3858 as i32]=0.03464001046136596;
p.buf[3859 as i32]=0.02418675316116468;
p.buf[3860 as i32]=-0.21760047681824182;
p.buf[3861 as i32]=-0.1461128749605228;
p.buf[3862 as i32]=-0.17025452993924417;
p.buf[3863 as i32]=0.056866243111074084;
p.buf[3864 as i32]=0.321865125669995;
p.buf[3865 as i32]=-0.2395421690565881;
p.buf[3866 as i32]=0.018414498109259055;
p.buf[3867 as i32]=0.21165383103916183;
p.buf[3868 as i32]=0.014001067231294576;
p.buf[3869 as i32]=0.010769816318785074;
p.buf[3870 as i32]=-0.16814770201603157;
p.buf[3871 as i32]=-0.021753505834895867;
p.buf[3872 as i32]=-0.11763229373566103;
p.buf[3873 as i32]=0.21062965380537207;
p.buf[3874 as i32]=0.09540563140697354;
p.buf[3875 as i32]=-0.3116974820368806;
p.buf[3876 as i32]=-0.06305132594865888;
p.buf[3877 as i32]=-0.11042301199909832;
p.buf[3878 as i32]=0.14245480240729919;
p.buf[3879 as i32]=-0.17137340331525308;
p.buf[3880 as i32]=-0.045924027311954906;
p.buf[3881 as i32]=0.16918582120333422;
p.buf[3882 as i32]=0.07587888924413086;
p.buf[3883 as i32]=0.20514378883101683;
p.buf[3884 as i32]=0.2847700025061656;
p.buf[3885 as i32]=0.05594473223733324;
p.buf[3886 as i32]=-0.32120880846870475;
p.buf[3887 as i32]=-0.3911909489915476;
p.buf[3888 as i32]=-0.021009443387935048;
p.buf[3889 as i32]=-0.11748390245141116;
p.buf[3890 as i32]=-0.13967625245793913;
p.buf[3891 as i32]=-0.04926134904153463;
p.buf[3892 as i32]=-0.2090574402398567;
p.buf[3893 as i32]=-0.07378288375706722;
p.buf[3894 as i32]=-0.4306831172101904;
p.buf[3895 as i32]=-0.0882588848547087;
p.buf[3896 as i32]=0.0672643925659975;
p.buf[3897 as i32]=0.36692586551810286;
p.buf[3898 as i32]=0.0964409685289984;
p.buf[3899 as i32]=-0.18072553304055544;
p.buf[3900 as i32]=0.24829443303967122;
p.buf[3901 as i32]=-0.21718684990809473;
p.buf[3902 as i32]=0.11272642829723921;
p.buf[3903 as i32]=0.22306889069581246;
p.buf[3904 as i32]=0.21012009284416536;
p.buf[3905 as i32]=-0.03800241402902709;
p.buf[3906 as i32]=-0.13199481769438018;
p.buf[3907 as i32]=-0.005223043485661781;
p.buf[3908 as i32]=0.12600040604051138;
p.buf[3909 as i32]=-0.06717596630340236;
p.buf[3910 as i32]=-0.17572227871442847;
p.buf[3911 as i32]=-0.0013698874911490422;
p.buf[3912 as i32]=0.22641685448106125;
p.buf[3913 as i32]=-0.18141722917483583;
p.buf[3914 as i32]=-0.022645858982376848;
p.buf[3915 as i32]=0.18830951416432537;
p.buf[3916 as i32]=0.04952057840773771;
p.buf[3917 as i32]=0.05789595653509123;
p.buf[3918 as i32]=-0.07302729159236224;
p.buf[3919 as i32]=0.10545725809616956;
p.buf[3920 as i32]=-0.20903256425066596;
p.buf[3921 as i32]=0.22808827335671192;
p.buf[3922 as i32]=0.02013003187866935;
p.buf[3923 as i32]=-0.37812278387777054;
p.buf[3924 as i32]=-0.024519142274836998;
p.buf[3925 as i32]=-0.033774322030568314;
p.buf[3926 as i32]=0.1397865573170129;
p.buf[3927 as i32]=-0.04966352208373281;
p.buf[3928 as i32]=0.03171593693694939;
p.buf[3929 as i32]=0.2487307198792926;
p.buf[3930 as i32]=0.007661427290193944;
p.buf[3931 as i32]=0.0964443272489633;
p.buf[3932 as i32]=0.20590845418130846;
p.buf[3933 as i32]=0.11444824681682891;
p.buf[3934 as i32]=-0.25873090243827374;
p.buf[3935 as i32]=-0.3519225393240384;
p.buf[3936 as i32]=-0.17486446326231875;
p.buf[3937 as i32]=0.16438212035721236;
p.buf[3938 as i32]=0.06853805030882144;
p.buf[3939 as i32]=-0.24364216703627678;
p.buf[3940 as i32]=0.035047864421680223;
p.buf[3941 as i32]=-0.0918497359297268;
p.buf[3942 as i32]=0.2067525649322077;
p.buf[3943 as i32]=-0.12219091642946348;
p.buf[3944 as i32]=0.031275886334778145;
p.buf[3945 as i32]=0.3011665569564371;
p.buf[3946 as i32]=0.12302283674647942;
p.buf[3947 as i32]=0.17237388081878105;
p.buf[3948 as i32]=0.28051710664661;
p.buf[3949 as i32]=0.11922165826613218;
p.buf[3950 as i32]=-0.2678774783752042;
p.buf[3951 as i32]=-0.45166429063908625;
p.buf[3952 as i32]=0.0811452822416417;
p.buf[3953 as i32]=-0.176785716889568;
p.buf[3954 as i32]=-0.08418621374346377;
p.buf[3955 as i32]=0.08642396696901518;
p.buf[3956 as i32]=-0.24208063402855076;
p.buf[3957 as i32]=-0.056058107707535276;
p.buf[3958 as i32]=-0.45419205424121034;
p.buf[3959 as i32]=-0.027977150082253877;
p.buf[3960 as i32]=0.1333794399185873;
p.buf[3961 as i32]=0.25025758965314643;
p.buf[3962 as i32]=0.1225955910260892;
p.buf[3963 as i32]=-0.14441509911285672;
p.buf[3964 as i32]=0.18087471838130742;
p.buf[3965 as i32]=-0.27198512787282114;
p.buf[3966 as i32]=0.07471111840694734;
p.buf[3967 as i32]=0.1889885198195277;
p.buf[3968 as i32]=-0.1422661250957974;
p.buf[3969 as i32]=0.27557430449004433;
p.buf[3970 as i32]=-0.027920839733897;
p.buf[3971 as i32]=-0.3980317594188114;
p.buf[3972 as i32]=-0.07655228292583777;
p.buf[3973 as i32]=-0.10652794409930838;
p.buf[3974 as i32]=0.2563431388392277;
p.buf[3975 as i32]=-0.14749012272485698;
p.buf[3976 as i32]=0.08019279073693866;
p.buf[3977 as i32]=0.3595015525322494;
p.buf[3978 as i32]=0.05460397225617246;
p.buf[3979 as i32]=0.1801742550476673;
p.buf[3980 as i32]=0.13266336393126676;
p.buf[3981 as i32]=0.029354482197637477;
p.buf[3982 as i32]=-0.3807453811825987;
p.buf[3983 as i32]=-0.30508729546933144;
p.buf[3984 as i32]=-0.12630953578748122;
p.buf[3985 as i32]=0.08253877571875312;
p.buf[3986 as i32]=0.11466416559885656;
p.buf[3987 as i32]=0.02650786055289527;
p.buf[3988 as i32]=0.05785254582934302;
p.buf[3989 as i32]=0.24707920931440872;
p.buf[3990 as i32]=-0.05506221464994084;
p.buf[3991 as i32]=0.2268426115948502;
p.buf[3992 as i32]=-0.09894955490362972;
p.buf[3993 as i32]=-0.010717387303270412;
p.buf[3994 as i32]=-0.5563091082131554;
p.buf[3995 as i32]=-0.08616076619271854;
p.buf[3996 as i32]=0.21836498097029494;
p.buf[3997 as i32]=-0.013984823437312081;
p.buf[3998 as i32]=-0.26508504336166067;
p.buf[3999 as i32]=-0.053277685057363786;
p.buf[4000 as i32]=-0.14103340640364984;
p.buf[4001 as i32]=0.15390853435843815;
p.buf[4002 as i32]=0.1651791261314269;
p.buf[4003 as i32]=-0.18661232904740477;
p.buf[4004 as i32]=-0.026164449328797523;
p.buf[4005 as i32]=0.25914808294625524;
p.buf[4006 as i32]=-0.10584606907486055;
p.buf[4007 as i32]=0.2240572362463593;
p.buf[4008 as i32]=-0.128869511640778;
p.buf[4009 as i32]=0.10491456839907483;
p.buf[4010 as i32]=-0.3949092253098047;
p.buf[4011 as i32]=-0.06553980722630567;
p.buf[4012 as i32]=0.2753093739258075;
p.buf[4013 as i32]=0.0423043145986887;
p.buf[4014 as i32]=-0.22815454314317435;
p.buf[4015 as i32]=-0.03435877900825794;
p.buf[4016 as i32]=0.08109642910447325;
p.buf[4017 as i32]=-0.11312780838101742;
p.buf[4018 as i32]=-0.04551518521292629;
p.buf[4019 as i32]=-0.015853266949306912;
p.buf[4020 as i32]=-0.21539687168890417;
p.buf[4021 as i32]=0.06095535925468051;
p.buf[4022 as i32]=-0.3558501040940527;
p.buf[4023 as i32]=0.03394744536270907;
p.buf[4024 as i32]=0.10444584752490109;
p.buf[4025 as i32]=0.35646660524450663;
p.buf[4026 as i32]=0.2671849267382852;
p.buf[4027 as i32]=-0.12073520635309339;
p.buf[4028 as i32]=0.2519472705340934;
p.buf[4029 as i32]=-0.21125800589210328;
p.buf[4030 as i32]=0.21825951810130212;
p.buf[4031 as i32]=0.16411864911228505;
p.buf[4032 as i32]=-0.03623503271837359;
p.buf[4033 as i32]=0.17305521035306576;
p.buf[4034 as i32]=0.1382739289430963;
p.buf[4035 as i32]=-0.0689840523245316;
p.buf[4036 as i32]=0.08560714085360512;
p.buf[4037 as i32]=0.33585500637414145;
p.buf[4038 as i32]=-0.04757053020004164;
p.buf[4039 as i32]=0.1991945335433981;
p.buf[4040 as i32]=-0.1612599660672824;
p.buf[4041 as i32]=0.06248088179058033;
p.buf[4042 as i32]=-0.5157406633607947;
p.buf[4043 as i32]=-0.0982219543069195;
p.buf[4044 as i32]=0.22241976729905277;
p.buf[4045 as i32]=-0.0209306153142395;
p.buf[4046 as i32]=-0.2836641739087307;
p.buf[4047 as i32]=-0.12122468196066574;
p.buf[4048 as i32]=0.09578182694624503;
p.buf[4049 as i32]=-0.12923886914522936;
p.buf[4050 as i32]=-0.08430856883333854;
p.buf[4051 as i32]=0.14751775076957307;
p.buf[4052 as i32]=-0.2258747955408496;
p.buf[4053 as i32]=0.017303652944014838;
p.buf[4054 as i32]=-0.4467206686601609;
p.buf[4055 as i32]=-0.05226892555745991;
p.buf[4056 as i32]=0.21174561940087516;
p.buf[4057 as i32]=0.3662870722162112;
p.buf[4058 as i32]=0.14233847170820876;
p.buf[4059 as i32]=-0.14899478592937818;
p.buf[4060 as i32]=0.2576356510046482;
p.buf[4061 as i32]=-0.31209297470615993;
p.buf[4062 as i32]=0.09836171476471424;
p.buf[4063 as i32]=0.2472835351271454;
p.buf[4064 as i32]=-0.17731502083564832;
p.buf[4065 as i32]=0.1951831269682609;
p.buf[4066 as i32]=0.09899354644554954;
p.buf[4067 as i32]=-0.08683663509544726;
p.buf[4068 as i32]=0.03911945351222522;
p.buf[4069 as i32]=0.3089943643871313;
p.buf[4070 as i32]=-0.06282581454610933;
p.buf[4071 as i32]=0.12029916298814654;
p.buf[4072 as i32]=0.03429661713574612;
p.buf[4073 as i32]=0.05658064526385808;
p.buf[4074 as i32]=-0.5488413144982135;
p.buf[4075 as i32]=-0.10193081044225284;
p.buf[4076 as i32]=0.2199365572271584;
p.buf[4077 as i32]=0.021767828323387903;
p.buf[4078 as i32]=-0.23659097646347238;
p.buf[4079 as i32]=-0.021080878464136393;
p.buf[4080 as i32]=0.08055070667213163;
p.buf[4081 as i32]=-0.09403358319585996;
p.buf[4082 as i32]=-0.07233171264794937;
p.buf[4083 as i32]=0.015542303914850713;
p.buf[4084 as i32]=0.043380408462894086;
p.buf[4085 as i32]=-0.11564387636517667;
p.buf[4086 as i32]=-0.1171968566306083;
p.buf[4087 as i32]=-0.12038810989445985;
p.buf[4088 as i32]=0.26742566902979975;
p.buf[4089 as i32]=-0.1521703968425797;
p.buf[4090 as i32]=-0.07506866035271052;
p.buf[4091 as i32]=0.11849889938011586;
p.buf[4092 as i32]=0.1656783103017591;
p.buf[4093 as i32]=0.07123290108662265;
p.buf[4094 as i32]=-0.09552669721321265;
p.buf[4095 as i32]=0.1144149864862365;
p.buf[4096 as i32]=0.23901249283828518;
p.buf[4097 as i32]=-0.10109979641938759;
p.buf[4098 as i32]=-0.014462305120999332;
p.buf[4099 as i32]=-0.006956331765248555;
p.buf[4100 as i32]=0.04517450783460117;
p.buf[4101 as i32]=-0.12747285308275536;
p.buf[4102 as i32]=-0.25682625428145783;
p.buf[4103 as i32]=-0.16711910613431677;
p.buf[4104 as i32]=0.249947435116183;
p.buf[4105 as i32]=-0.17584715101074896;
p.buf[4106 as i32]=-0.09209694578857952;
p.buf[4107 as i32]=0.17764153524098392;
p.buf[4108 as i32]=-0.036545094057113134;
p.buf[4109 as i32]=-0.07279755108109756;
p.buf[4110 as i32]=-0.02803951529344667;
p.buf[4111 as i32]=0.08147329714553302;
p.buf[4112 as i32]=-0.06886802691736263;
p.buf[4113 as i32]=0.178737538828716;
p.buf[4114 as i32]=-0.038430809300623724;
p.buf[4115 as i32]=-0.3295561341835245;
p.buf[4116 as i32]=-0.04226455306514093;
p.buf[4117 as i32]=-0.07227957837613352;
p.buf[4118 as i32]=0.07340364024742624;
p.buf[4119 as i32]=-0.12006004481790279;
p.buf[4120 as i32]=0.046619510219941825;
p.buf[4121 as i32]=0.29554508238376;
p.buf[4122 as i32]=0.1375120552189436;
p.buf[4123 as i32]=0.22619397700276234;
p.buf[4124 as i32]=0.17847349065374446;
p.buf[4125 as i32]=0.11922914877966262;
p.buf[4126 as i32]=-0.23457380231978414;
p.buf[4127 as i32]=-0.22982029160873937;
p.buf[4128 as i32]=-0.15679284668897492;
p.buf[4129 as i32]=0.05961619744928869;
p.buf[4130 as i32]=0.09412445653491176;
p.buf[4131 as i32]=-0.020247504795316007;
p.buf[4132 as i32]=0.0867225907842312;
p.buf[4133 as i32]=0.23140508747479413;
p.buf[4134 as i32]=-0.007229907700769336;
p.buf[4135 as i32]=0.1627993093003103;
p.buf[4136 as i32]=-0.09464285523587038;
p.buf[4137 as i32]=0.12244075263841919;
p.buf[4138 as i32]=-0.4052691897427649;
p.buf[4139 as i32]=-0.04242978068431789;
p.buf[4140 as i32]=0.24383330604803025;
p.buf[4141 as i32]=0.07550062479662542;
p.buf[4142 as i32]=-0.14699624118851018;
p.buf[4143 as i32]=-0.12430590876954062;
p.buf[4144 as i32]=0.23896942364030785;
p.buf[4145 as i32]=-0.08831884944373558;
p.buf[4146 as i32]=-0.01732088714139255;
p.buf[4147 as i32]=0.06157053918770728;
p.buf[4148 as i32]=-0.007345981793597133;
p.buf[4149 as i32]=-0.11649234271070294;
p.buf[4150 as i32]=-0.1857908330934923;
p.buf[4151 as i32]=-0.06835031613039957;
p.buf[4152 as i32]=0.31362405826975126;
p.buf[4153 as i32]=-0.09680040500826999;
p.buf[4154 as i32]=-0.07981934181265171;
p.buf[4155 as i32]=0.22071690580737843;
p.buf[4156 as i32]=0.0020586230945166422;
p.buf[4157 as i32]=0.013257601986622257;
p.buf[4158 as i32]=0.017175849472784572;
p.buf[4159 as i32]=0.10340656328791016;
p.buf[4160 as i32]=-0.39570202682712297;
p.buf[4161 as i32]=0.12989625303303934;
p.buf[4162 as i32]=0.062275012403858715;
p.buf[4163 as i32]=-0.027374555626020092;
p.buf[4164 as i32]=-0.3436208337230908;
p.buf[4165 as i32]=0.04199587881787877;
p.buf[4166 as i32]=0.468918122572525;
p.buf[4167 as i32]=0.17922408925104194;
p.buf[4168 as i32]=-0.314754813953114;
p.buf[4169 as i32]=0.6390982391097834;
p.buf[4170 as i32]=-0.0047141743430228105;
p.buf[4171 as i32]=-0.38465719920184344;
p.buf[4172 as i32]=0.008725505764951931;
p.buf[4173 as i32]=-0.10265493184603097;
p.buf[4174 as i32]=0.1786951590885218;
p.buf[4175 as i32]=0.13002806358236998;
p.buf[4176 as i32]=0.16234069751584923;
p.buf[4177 as i32]=-0.011946698762046792;
p.buf[4178 as i32]=-0.11684257537713182;
p.buf[4179 as i32]=0.0570977050050744;
p.buf[4180 as i32]=0.01996042907326986;
p.buf[4181 as i32]=-0.13957654247796236;
p.buf[4182 as i32]=-0.12784959327698478;
p.buf[4183 as i32]=-0.08086311136442363;
p.buf[4184 as i32]=0.20811667461355368;
p.buf[4185 as i32]=-0.19816701634887626;
p.buf[4186 as i32]=-0.03239808353783269;
p.buf[4187 as i32]=0.19497204479329142;
p.buf[4188 as i32]=0.13288101259631208;
p.buf[4189 as i32]=0.06845547835390206;
p.buf[4190 as i32]=-0.08380126264119886;
p.buf[4191 as i32]=0.08327584297508209;
p.buf[4192 as i32]=-0.38987266331623605;
p.buf[4193 as i32]=0.07693899170029672;
p.buf[4194 as i32]=-0.14282899143196937;
p.buf[4195 as i32]=-0.10170311843787146;
p.buf[4196 as i32]=0.05920914967655504;
p.buf[4197 as i32]=0.014932968161215171;
p.buf[4198 as i32]=0.436123178700921;
p.buf[4199 as i32]=0.05135181460256937;
p.buf[4200 as i32]=0.031040143193472983;
p.buf[4201 as i32]=0.2529466751271836;
p.buf[4202 as i32]=0.09405622340064489;
p.buf[4203 as i32]=-0.366845641838756;
p.buf[4204 as i32]=-0.2626237902876208;
p.buf[4205 as i32]=0.03727198769845634;
p.buf[4206 as i32]=0.11614445329674472;
p.buf[4207 as i32]=0.29385745613101527;
p.buf[4208 as i32]=-0.19594200487909313;
p.buf[4209 as i32]=-0.20726529554114534;
p.buf[4210 as i32]=-0.22970092509614393;
p.buf[4211 as i32]=0.14262916729512307;
p.buf[4212 as i32]=-0.09259548560396803;
p.buf[4213 as i32]=0.15441421047874185;
p.buf[4214 as i32]=0.19410386520272627;
p.buf[4215 as i32]=0.1493684194942508;
p.buf[4216 as i32]=0.14508459230752185;
p.buf[4217 as i32]=0.19002908644816613;
p.buf[4218 as i32]=-0.20484108718824914;
p.buf[4219 as i32]=0.16799752094572357;
p.buf[4220 as i32]=0.3218066174508357;
p.buf[4221 as i32]=0.15416438292003984;
p.buf[4222 as i32]=-0.011295328158689322;
p.buf[4223 as i32]=-0.0466931470756108;
p.buf[4224 as i32]=-0.022581185991904305;
p.buf[4225 as i32]=-0.03689875961220816;
p.buf[4226 as i32]=-0.12191275160155958;
p.buf[4227 as i32]=-0.024545144860982863;
p.buf[4228 as i32]=-0.028474643305850977;
p.buf[4229 as i32]=-0.011226354665021518;
p.buf[4230 as i32]=0.030371377370147428;
p.buf[4231 as i32]=-0.00760516124420416;
p.buf[4232 as i32]=0.0003324569805091316;
p.buf[4233 as i32]=-0.010130490375714993;
p.buf[4234 as i32]=0.009614561178529652;
p.buf[4235 as i32]=-0.002555161657646379;
p.buf[4236 as i32]=-0.026439716194074137;
p.buf[4237 as i32]=-0.1572992568633908;
p.buf[4238 as i32]=-0.09177566236487081;
p.buf[4239 as i32]=-0.02521354444683421;
p.buf[4240 as i32]=-0.007876505892705409;
p.buf[4241 as i32]=-0.10297353961869489;
p.buf[4242 as i32]=0.20404494317707064;
p.buf[4243 as i32]=-0.1291441251044899;
p.buf[4244 as i32]=-0.0689759239063325;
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
tokens.push(10);
tokens.push(6);
tokens.push(11);
tokens.push(9);
tokens.push(8);
tokens.push(12);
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
