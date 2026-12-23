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
p.buf[48 as i32]=0.06705482023077126;
p.buf[49 as i32]=-0.041373900931152376;
p.buf[50 as i32]=-0.07528759051044978;
p.buf[51 as i32]=-0.01755671067953007;
p.buf[52 as i32]=0.011882726488525605;
p.buf[53 as i32]=0.021878497976317697;
p.buf[54 as i32]=0.014587428380557542;
p.buf[55 as i32]=0.12638583395548914;
p.buf[56 as i32]=-0.10649564816959976;
p.buf[57 as i32]=0.0585784121270575;
p.buf[58 as i32]=-0.09392845764637328;
p.buf[59 as i32]=-0.056932111330631315;
p.buf[60 as i32]=-0.011234087739960631;
p.buf[61 as i32]=-0.11429876538857742;
p.buf[62 as i32]=-0.06064963963963119;
p.buf[63 as i32]=0.03091261938013006;
p.buf[64 as i32]=0.05693135117780306;
p.buf[65 as i32]=0.05719348694543055;
p.buf[66 as i32]=0.05964262358928796;
p.buf[67 as i32]=-0.02152016545533704;
p.buf[68 as i32]=-0.033199479505604604;
p.buf[69 as i32]=-0.02090158987257722;
p.buf[70 as i32]=0.01600707008368604;
p.buf[71 as i32]=0.0026176608818871553;
p.buf[72 as i32]=-0.05019523255992681;
p.buf[73 as i32]=0.03869386348781279;
p.buf[74 as i32]=0.019446916871401376;
p.buf[75 as i32]=0.02721681127077857;
p.buf[76 as i32]=0.04516972455087744;
p.buf[77 as i32]=-0.09166291226769026;
p.buf[78 as i32]=0.07295914336108544;
p.buf[79 as i32]=0.00805150017358179;
p.buf[80 as i32]=0.019769965857267383;
p.buf[81 as i32]=-0.08337480267509818;
p.buf[82 as i32]=-0.0008364746347069741;
p.buf[83 as i32]=0.08854619776830078;
p.buf[84 as i32]=-0.07589397095143796;
p.buf[85 as i32]=0.05150221707299352;
p.buf[86 as i32]=0.09134877342730761;
p.buf[87 as i32]=0.08908599196001887;
p.buf[88 as i32]=0.0438294067978859;
p.buf[89 as i32]=-0.019225131627172234;
p.buf[90 as i32]=-0.037715064175426964;
p.buf[91 as i32]=-0.08373585501685739;
p.buf[92 as i32]=0.03578929267823696;
p.buf[93 as i32]=0.07820251630619168;
p.buf[94 as i32]=-0.05875524040311575;
p.buf[95 as i32]=0.09152297480031849;
p.buf[96 as i32]=-0.04592241274067223;
p.buf[97 as i32]=-0.0714465967256968;
p.buf[98 as i32]=0.05129517448302779;
p.buf[99 as i32]=0.08035310667099886;
p.buf[100 as i32]=0.07687948376368801;
p.buf[101 as i32]=-0.05063197405657494;
p.buf[102 as i32]=0.0234293932606317;
p.buf[103 as i32]=0.07923420225874876;
p.buf[104 as i32]=0.07341232436528533;
p.buf[105 as i32]=-0.006952650852679772;
p.buf[106 as i32]=0.058292167506881425;
p.buf[107 as i32]=0.06605546108830444;
p.buf[108 as i32]=-0.054425149551171816;
p.buf[109 as i32]=-0.02130358034303234;
p.buf[110 as i32]=-0.05875937895290253;
p.buf[111 as i32]=0.08806658593473556;
p.buf[112 as i32]=0.032047083299590835;
p.buf[113 as i32]=-0.0289452050798647;
p.buf[114 as i32]=0.018531526823911838;
p.buf[115 as i32]=0.022087683992905397;
p.buf[116 as i32]=-0.009698281969422674;
p.buf[117 as i32]=-0.005531307826977511;
p.buf[118 as i32]=-0.06857632431010931;
p.buf[119 as i32]=-0.023935905951960518;
p.buf[120 as i32]=0.07612549936237396;
p.buf[121 as i32]=0.046690203120626994;
p.buf[122 as i32]=0.10970431678562755;
p.buf[123 as i32]=0.029333015699931627;
p.buf[124 as i32]=0.04008483148691064;
p.buf[125 as i32]=-0.1067487290464444;
p.buf[126 as i32]=-0.036221987162429185;
p.buf[127 as i32]=-0.07647691346757711;
p.buf[128 as i32]=-0.004513180628252261;
p.buf[129 as i32]=-0.023687235045250644;
p.buf[130 as i32]=0.024651778684895726;
p.buf[131 as i32]=0.0710087216828604;
p.buf[132 as i32]=-0.004027863984805011;
p.buf[133 as i32]=0.03348240266690487;
p.buf[134 as i32]=-0.03999369271378093;
p.buf[135 as i32]=-0.0416030299622525;
p.buf[136 as i32]=-0.02121575235587705;
p.buf[137 as i32]=0.0022145403385598643;
p.buf[138 as i32]=0.05678968649171576;
p.buf[139 as i32]=-0.03697856555067582;
p.buf[140 as i32]=0.05810794994926489;
p.buf[141 as i32]=-0.0340990603779591;
p.buf[142 as i32]=-0.016809556684008787;
p.buf[143 as i32]=-0.08486364013406779;
p.buf[144 as i32]=0.000718896142624868;
p.buf[145 as i32]=-0.018033752766676552;
p.buf[146 as i32]=-0.08486327836887546;
p.buf[147 as i32]=-0.002520700368971897;
p.buf[148 as i32]=-0.023456182928823826;
p.buf[149 as i32]=0.06314037107033992;
p.buf[150 as i32]=-0.04023148611416822;
p.buf[151 as i32]=0.06334979508299769;
p.buf[152 as i32]=-0.03394031267271854;
p.buf[153 as i32]=-0.09796671055398741;
p.buf[154 as i32]=-0.002902573392751691;
p.buf[155 as i32]=-0.015435614813376283;
p.buf[156 as i32]=-0.03876893129236691;
p.buf[157 as i32]=-0.08785090947021157;
p.buf[158 as i32]=0.0361154989971476;
p.buf[159 as i32]=0.10217669366992424;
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
p.buf[176 as i32]=0.01913328802679539;
p.buf[177 as i32]=0.042406105967683586;
p.buf[178 as i32]=-0.05244527134399902;
p.buf[179 as i32]=0.02825848464172376;
p.buf[180 as i32]=0.012901805939937448;
p.buf[181 as i32]=0.05520328527972729;
p.buf[182 as i32]=0.08013621718777503;
p.buf[183 as i32]=-0.01146580089459408;
p.buf[184 as i32]=-0.0007844784937963674;
p.buf[185 as i32]=0.08749192533738917;
p.buf[186 as i32]=-0.08626582310239743;
p.buf[187 as i32]=0.0674961561086716;
p.buf[188 as i32]=-0.05358888715465163;
p.buf[189 as i32]=0.07126890359298758;
p.buf[190 as i32]=0.046777020330387616;
p.buf[191 as i32]=-0.07249699484989613;
p.buf[192 as i32]=-0.0713872462606473;
p.buf[193 as i32]=0.033556830151595364;
p.buf[194 as i32]=0.027856407296320194;
p.buf[195 as i32]=-0.03332921213191194;
p.buf[196 as i32]=-0.04746712831485672;
p.buf[197 as i32]=0.027694501941886326;
p.buf[198 as i32]=0.08639466681203498;
p.buf[199 as i32]=0.0937649476748413;
p.buf[200 as i32]=-0.044035191665234626;
p.buf[201 as i32]=0.006380235322841691;
p.buf[202 as i32]=-0.06118481363152015;
p.buf[203 as i32]=0.005964605545807268;
p.buf[204 as i32]=0.0362962914821424;
p.buf[205 as i32]=-0.036697042179482095;
p.buf[206 as i32]=-0.06875574367282249;
p.buf[207 as i32]=0.03759697521355286;
p.buf[208 as i32]=-0.0060291216670489015;
p.buf[209 as i32]=0.005701416053215575;
p.buf[210 as i32]=-0.07783579257419171;
p.buf[211 as i32]=-0.025625580028933205;
p.buf[212 as i32]=0.048933450143175586;
p.buf[213 as i32]=0.01502233854349701;
p.buf[214 as i32]=0.02745987966073371;
p.buf[215 as i32]=0.021570133182306897;
p.buf[216 as i32]=0.019976970733542484;
p.buf[217 as i32]=0.091028017326319;
p.buf[218 as i32]=-0.0206825447872877;
p.buf[219 as i32]=-0.07790996575262854;
p.buf[220 as i32]=0.009253412203036045;
p.buf[221 as i32]=-0.011182202535240776;
p.buf[222 as i32]=-0.04676109302398091;
p.buf[223 as i32]=-0.010183158658508058;
p.buf[224 as i32]=-0.00013770846686397912;
p.buf[225 as i32]=0.015811642688189863;
p.buf[226 as i32]=0.012775018952660165;
p.buf[227 as i32]=0.01243526190222076;
p.buf[228 as i32]=-0.06941867602103391;
p.buf[229 as i32]=0.08263463516678206;
p.buf[230 as i32]=0.03732535980111735;
p.buf[231 as i32]=0.08160045106363666;
p.buf[232 as i32]=0.10376584714482602;
p.buf[233 as i32]=0.0322757621462988;
p.buf[234 as i32]=-0.10888842654264277;
p.buf[235 as i32]=0.06938098819256257;
p.buf[236 as i32]=0.0010472396424945924;
p.buf[237 as i32]=0.05773676635001567;
p.buf[238 as i32]=0.037632090837768715;
p.buf[239 as i32]=0.031533565666089676;
p.buf[240 as i32]=0.0020324092265636387;
p.buf[241 as i32]=0.0099950140216719;
p.buf[242 as i32]=-0.06499010898170686;
p.buf[243 as i32]=-0.039514359280635285;
p.buf[244 as i32]=-0.047258568419178935;
p.buf[245 as i32]=0.025301757044939532;
p.buf[246 as i32]=0.0424565053982884;
p.buf[247 as i32]=0.008264599581328731;
p.buf[248 as i32]=-0.10961470202174847;
p.buf[249 as i32]=-0.007782564740454315;
p.buf[250 as i32]=0.025980455317683747;
p.buf[251 as i32]=-0.032590502757722975;
p.buf[252 as i32]=-0.008521619554599638;
p.buf[253 as i32]=-0.01671944896524053;
p.buf[254 as i32]=0.07943455583070387;
p.buf[255 as i32]=-0.060030702746998635;
p.buf[256 as i32]=-0.029275826035026126;
p.buf[257 as i32]=0.023399117799895893;
p.buf[258 as i32]=0.08642175432498814;
p.buf[259 as i32]=-0.07993737188835247;
p.buf[260 as i32]=0.08658339917696317;
p.buf[261 as i32]=-0.029909959641869256;
p.buf[262 as i32]=0.06934810798328182;
p.buf[263 as i32]=0.05299211058248325;
p.buf[264 as i32]=0.037298242015438805;
p.buf[265 as i32]=0.07672838074631834;
p.buf[266 as i32]=-0.04733162718525255;
p.buf[267 as i32]=-0.0610299813526766;
p.buf[268 as i32]=0.04879498334006579;
p.buf[269 as i32]=0.06033918287637488;
p.buf[270 as i32]=0.045777130843632066;
p.buf[271 as i32]=0.015059872768057281;
p.buf[272 as i32]=0.004245270487261261;
p.buf[273 as i32]=0.0342185282116393;
p.buf[274 as i32]=-0.0464708178744836;
p.buf[275 as i32]=-0.05831990894303887;
p.buf[276 as i32]=0.06366849363484373;
p.buf[277 as i32]=-0.004735686107823278;
p.buf[278 as i32]=0.05390887786112535;
p.buf[279 as i32]=0.07629763922581739;
p.buf[280 as i32]=-0.02818999477170477;
p.buf[281 as i32]=-0.06923555348205532;
p.buf[282 as i32]=0.03776267365427318;
p.buf[283 as i32]=0.09455539245472473;
p.buf[284 as i32]=-0.03933574665080708;
p.buf[285 as i32]=-0.02100298029196021;
p.buf[286 as i32]=-0.07262232043633429;
p.buf[287 as i32]=0.041183000006929406;
p.buf[288 as i32]=-0.1111137946920802;
p.buf[289 as i32]=0.05447967389357615;
p.buf[290 as i32]=-0.07648161862631672;
p.buf[291 as i32]=-0.011767933205297848;
p.buf[292 as i32]=0.04236062993698049;
p.buf[293 as i32]=-0.013457041137068132;
p.buf[294 as i32]=0.09568892475064548;
p.buf[295 as i32]=0.018547680898259693;
p.buf[296 as i32]=-0.038203015281814134;
p.buf[297 as i32]=0.010216214024180223;
p.buf[298 as i32]=-0.04658176739832272;
p.buf[299 as i32]=-0.0038139444547469078;
p.buf[300 as i32]=0.014728590845194333;
p.buf[301 as i32]=-0.06940601020698516;
p.buf[302 as i32]=-0.10111612076747212;
p.buf[303 as i32]=0.05259295849641524;
p.buf[304 as i32]=0.04742933370270617;
p.buf[305 as i32]=0.004075890960105862;
p.buf[306 as i32]=-0.051412895675727155;
p.buf[307 as i32]=0.0996288410214355;
p.buf[308 as i32]=-0.07202465291489048;
p.buf[309 as i32]=0.03598085287418176;
p.buf[310 as i32]=0.0763731309257805;
p.buf[311 as i32]=-0.039802479684490105;
p.buf[312 as i32]=0.03506192250075208;
p.buf[313 as i32]=-0.014052149497119675;
p.buf[314 as i32]=0.12911939057585847;
p.buf[315 as i32]=-0.04254226739191461;
p.buf[316 as i32]=0.05600500418422739;
p.buf[317 as i32]=-0.044625147399027267;
p.buf[318 as i32]=-0.08450662894231228;
p.buf[319 as i32]=0.007261707654978346;
p.buf[320 as i32]=-0.09116333954941494;
p.buf[321 as i32]=0.07598933100280297;
p.buf[322 as i32]=-0.07145878446976435;
p.buf[323 as i32]=-0.029255607055563817;
p.buf[324 as i32]=0.10237152164238252;
p.buf[325 as i32]=-0.07456418375918546;
p.buf[326 as i32]=0.09324613590611372;
p.buf[327 as i32]=-0.056923004934493274;
p.buf[328 as i32]=-0.006644332513841411;
p.buf[329 as i32]=-0.0633800816034831;
p.buf[330 as i32]=0.04247386757945989;
p.buf[331 as i32]=0.08696341734930789;
p.buf[332 as i32]=0.08224742620770509;
p.buf[333 as i32]=-0.06322499111772861;
p.buf[334 as i32]=-0.04459770787778633;
p.buf[335 as i32]=0.05045913388008707;
p.buf[336 as i32]=0.09322506342928846;
p.buf[337 as i32]=-0.07097622039385712;
p.buf[338 as i32]=-0.014383272306772839;
p.buf[339 as i32]=0.06812816099283647;
p.buf[340 as i32]=0.05136678402331529;
p.buf[341 as i32]=-0.11919523421795548;
p.buf[342 as i32]=-0.03011488307774694;
p.buf[343 as i32]=-0.06148425615633038;
p.buf[344 as i32]=-0.023101986127725117;
p.buf[345 as i32]=-0.10584883128351885;
p.buf[346 as i32]=-0.003779044311961873;
p.buf[347 as i32]=-0.11789760943420946;
p.buf[348 as i32]=0.05178350161236217;
p.buf[349 as i32]=-0.07634212833749102;
p.buf[350 as i32]=0.06617863548429204;
p.buf[351 as i32]=0.027794246806781976;
p.buf[352 as i32]=0.03492090938537995;
p.buf[353 as i32]=-0.0046552996300833335;
p.buf[354 as i32]=-0.02065789647286045;
p.buf[355 as i32]=-0.05281726234097408;
p.buf[356 as i32]=0.001847366524739599;
p.buf[357 as i32]=-0.004565670407433971;
p.buf[358 as i32]=-0.0008965573125721547;
p.buf[359 as i32]=-0.09569985159630771;
p.buf[360 as i32]=0.059499505440984424;
p.buf[361 as i32]=0.06653782150540304;
p.buf[362 as i32]=0.08605472354410246;
p.buf[363 as i32]=0.07268814676183803;
p.buf[364 as i32]=0.019482627411657575;
p.buf[365 as i32]=0.05223134617558885;
p.buf[366 as i32]=0.046346814235906385;
p.buf[367 as i32]=0.0933181639633044;
p.buf[368 as i32]=0.036970318023999825;
p.buf[369 as i32]=-0.08282763044604007;
p.buf[370 as i32]=-0.002782688160306978;
p.buf[371 as i32]=0.10361718280049913;
p.buf[372 as i32]=-0.045466299302795644;
p.buf[373 as i32]=-0.01614050166525221;
p.buf[374 as i32]=-0.08356058472518645;
p.buf[375 as i32]=0.11344117678360575;
p.buf[376 as i32]=-0.05575234139140351;
p.buf[377 as i32]=-0.077726528888559;
p.buf[378 as i32]=-0.09221555465783088;
p.buf[379 as i32]=-0.06275602313699022;
p.buf[380 as i32]=-0.08508006444111502;
p.buf[381 as i32]=0.06409235368590642;
p.buf[382 as i32]=0.06522794829453293;
p.buf[383 as i32]=0.06781657562563087;
p.buf[384 as i32]=0.05897548663028393;
p.buf[385 as i32]=0.04026991249508571;
p.buf[386 as i32]=-0.06981724019829581;
p.buf[387 as i32]=0.051288948316184836;
p.buf[388 as i32]=-0.0016319397672447536;
p.buf[389 as i32]=0.06359202474302199;
p.buf[390 as i32]=0.06013056417516643;
p.buf[391 as i32]=-0.00752256752777228;
p.buf[392 as i32]=0.04652310738499985;
p.buf[393 as i32]=-0.004119316371527364;
p.buf[394 as i32]=0.05346201842866399;
p.buf[395 as i32]=0.023292243604287024;
p.buf[396 as i32]=-0.056461193511622605;
p.buf[397 as i32]=-0.064030599261311;
p.buf[398 as i32]=-0.02628316334864905;
p.buf[399 as i32]=0.06307465079010235;
p.buf[400 as i32]=0.036038612054794916;
p.buf[401 as i32]=-0.05687341627317801;
p.buf[402 as i32]=-0.08440642020867546;
p.buf[403 as i32]=0.00030763796051043056;
p.buf[404 as i32]=0.022675826754309035;
p.buf[405 as i32]=0.06563042687272082;
p.buf[406 as i32]=0.024033175318071007;
p.buf[407 as i32]=0.01912426279860805;
p.buf[408 as i32]=-0.011368721279795697;
p.buf[409 as i32]=0.022853684987955026;
p.buf[410 as i32]=0.028094560571099023;
p.buf[411 as i32]=0.012810876393331828;
p.buf[412 as i32]=0.029638329275991585;
p.buf[413 as i32]=-0.022626760099005584;
p.buf[414 as i32]=0.09480645546065611;
p.buf[415 as i32]=-0.003474192600685392;
p.buf[416 as i32]=0.019827496725100098;
p.buf[417 as i32]=0.02643796637717406;
p.buf[418 as i32]=-0.041640416067250885;
p.buf[419 as i32]=0.09202619087038919;
p.buf[420 as i32]=-0.01786717205074524;
p.buf[421 as i32]=0.04643387269850375;
p.buf[422 as i32]=-0.005465436172012186;
p.buf[423 as i32]=-0.0820000270919444;
p.buf[424 as i32]=0.0038042563597909616;
p.buf[425 as i32]=0.004839181324119479;
p.buf[426 as i32]=0.08277858076161355;
p.buf[427 as i32]=0.0063735931200303705;
p.buf[428 as i32]=-0.07170441945287885;
p.buf[429 as i32]=-0.03061110536711776;
p.buf[430 as i32]=-0.00855694643938336;
p.buf[431 as i32]=-0.01003141673069036;
p.buf[432 as i32]=-0.09810138912198996;
p.buf[433 as i32]=0.06969720273865324;
p.buf[434 as i32]=-0.0832483924313031;
p.buf[435 as i32]=0.07944363683951813;
p.buf[436 as i32]=0.08978447219208216;
p.buf[437 as i32]=0.051182674249590714;
p.buf[438 as i32]=0.021648282342802107;
p.buf[439 as i32]=0.029239464739771688;
p.buf[440 as i32]=-0.06606255364438171;
p.buf[441 as i32]=0.08321763340249601;
p.buf[442 as i32]=-0.05979948615960838;
p.buf[443 as i32]=0.040955335582018894;
p.buf[444 as i32]=-0.08201786247562272;
p.buf[445 as i32]=0.03550283247794177;
p.buf[446 as i32]=-0.09403540085449455;
p.buf[447 as i32]=-0.09005127441212893;
p.buf[448 as i32]=0.02149263827614168;
p.buf[449 as i32]=0.006715422767653465;
p.buf[450 as i32]=0.06231102185187399;
p.buf[451 as i32]=-0.07081255988613637;
p.buf[452 as i32]=-0.07974983785448284;
p.buf[453 as i32]=0.052065547245296655;
p.buf[454 as i32]=-0.07663857840196277;
p.buf[455 as i32]=-0.10269725539196708;
p.buf[456 as i32]=-0.04376964974854359;
p.buf[457 as i32]=-0.05790970786888836;
p.buf[458 as i32]=-0.03370750715776731;
p.buf[459 as i32]=-0.09540433869413419;
p.buf[460 as i32]=0.052077444091807375;
p.buf[461 as i32]=-0.03369011636637314;
p.buf[462 as i32]=-0.08730733828872199;
p.buf[463 as i32]=0.043144739464853026;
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
p.buf[496 as i32]=0.012888716686604384;
p.buf[497 as i32]=-0.06740229258833072;
p.buf[498 as i32]=0.054053557097026056;
p.buf[499 as i32]=-0.07383437320086174;
p.buf[500 as i32]=0.041929428430295825;
p.buf[501 as i32]=0.02769642096398886;
p.buf[502 as i32]=-0.0551011517061271;
p.buf[503 as i32]=0.05762567132539111;
p.buf[504 as i32]=-0.08076415180548299;
p.buf[505 as i32]=0.10009956327361999;
p.buf[506 as i32]=-0.013005257661615945;
p.buf[507 as i32]=-0.008763337867328547;
p.buf[508 as i32]=-0.029170414846842727;
p.buf[509 as i32]=-0.047168308454147094;
p.buf[510 as i32]=0.04646438681337046;
p.buf[511 as i32]=0.024164907634936048;
p.buf[512 as i32]=-0.10032708676520363;
p.buf[513 as i32]=0.043796944917565674;
p.buf[514 as i32]=-0.00983424900771433;
p.buf[515 as i32]=-0.057793413127848116;
p.buf[516 as i32]=0.07972752850648583;
p.buf[517 as i32]=0.043783253395218255;
p.buf[518 as i32]=0.02460697896898527;
p.buf[519 as i32]=0.0014764896669990462;
p.buf[520 as i32]=-0.04101762195905479;
p.buf[521 as i32]=0.011101893100432683;
p.buf[522 as i32]=0.04502248097207165;
p.buf[523 as i32]=0.06933812542283986;
p.buf[524 as i32]=-0.023541344416109132;
p.buf[525 as i32]=-0.09162911732396534;
p.buf[526 as i32]=-0.024575261111920252;
p.buf[527 as i32]=0.0447841618196413;
p.buf[528 as i32]=0.07029160711357034;
p.buf[529 as i32]=-0.09271315866802073;
p.buf[530 as i32]=-0.027550536059574998;
p.buf[531 as i32]=0.09158461506882655;
p.buf[532 as i32]=-0.0646244929526493;
p.buf[533 as i32]=0.0558780560397869;
p.buf[534 as i32]=-0.024930242131157642;
p.buf[535 as i32]=0.005398770685674565;
p.buf[536 as i32]=-0.08045919274470216;
p.buf[537 as i32]=-0.0932215232240165;
p.buf[538 as i32]=0.041969401982887324;
p.buf[539 as i32]=0.026784320386205856;
p.buf[540 as i32]=-0.034951151782554896;
p.buf[541 as i32]=0.06337018509107442;
p.buf[542 as i32]=-0.03674592247856679;
p.buf[543 as i32]=-0.09653752108177452;
p.buf[544 as i32]=-0.09478894666374073;
p.buf[545 as i32]=-0.07696806078251285;
p.buf[546 as i32]=0.04047099873675971;
p.buf[547 as i32]=-0.018375701138972425;
p.buf[548 as i32]=-0.05609035787175575;
p.buf[549 as i32]=0.08325506290013693;
p.buf[550 as i32]=-0.0869660646671174;
p.buf[551 as i32]=-0.014850630531887987;
p.buf[552 as i32]=0.11087537683809151;
p.buf[553 as i32]=0.04975788714291815;
p.buf[554 as i32]=0.02139841213822234;
p.buf[555 as i32]=0.03149386096971842;
p.buf[556 as i32]=-0.09751668985799614;
p.buf[557 as i32]=0.10499305767246199;
p.buf[558 as i32]=-0.02872971680351414;
p.buf[559 as i32]=0.16584788882343762;
p.buf[560 as i32]=-0.03358249440789223;
p.buf[561 as i32]=0.05576482871547342;
p.buf[562 as i32]=0.02233982887119055;
p.buf[563 as i32]=-0.06994893932715059;
p.buf[564 as i32]=0.08091043867170811;
p.buf[565 as i32]=-0.04613140402361751;
p.buf[566 as i32]=-0.013315108232200147;
p.buf[567 as i32]=0.07694328902289271;
p.buf[568 as i32]=0.03720441311597824;
p.buf[569 as i32]=0.05476109171286225;
p.buf[570 as i32]=-0.062012191303074365;
p.buf[571 as i32]=-0.07879782179370523;
p.buf[572 as i32]=-0.02214581109583378;
p.buf[573 as i32]=0.042858419287949805;
p.buf[574 as i32]=0.06085579935461283;
p.buf[575 as i32]=-0.06552243428304792;
p.buf[576 as i32]=0.07104824791875136;
p.buf[577 as i32]=0.057301766213193835;
p.buf[578 as i32]=-0.045964243417410004;
p.buf[579 as i32]=0.08594875502785747;
p.buf[580 as i32]=0.004352560471118847;
p.buf[581 as i32]=-0.06059518579066393;
p.buf[582 as i32]=-0.06447796015733202;
p.buf[583 as i32]=-0.08435341956720521;
p.buf[584 as i32]=-0.046679420326644044;
p.buf[585 as i32]=-0.09599324861991335;
p.buf[586 as i32]=0.009873866407098272;
p.buf[587 as i32]=0.05397898458006033;
p.buf[588 as i32]=0.012759785300410326;
p.buf[589 as i32]=-0.10650140239489711;
p.buf[590 as i32]=-0.10728349125006108;
p.buf[591 as i32]=-0.07002314075366425;
p.buf[592 as i32]=0.005944578799429534;
p.buf[593 as i32]=0.05913845235231388;
p.buf[594 as i32]=0.021191973893153117;
p.buf[595 as i32]=-0.032739376986232534;
p.buf[596 as i32]=-0.1569422886778171;
p.buf[597 as i32]=0.030789325937643205;
p.buf[598 as i32]=0.06493888048244857;
p.buf[599 as i32]=-0.002654074589260356;
p.buf[600 as i32]=0.007160439024749261;
p.buf[601 as i32]=0.011878611998740475;
p.buf[602 as i32]=0.001987040471387002;
p.buf[603 as i32]=0.003694917462493173;
p.buf[604 as i32]=0.04342142384527244;
p.buf[605 as i32]=-0.03530813670303335;
p.buf[606 as i32]=0.04054314286170598;
p.buf[607 as i32]=0.018810319115346315;
p.buf[608 as i32]=-0.07937088766589871;
p.buf[609 as i32]=-0.06870284342363771;
p.buf[610 as i32]=0.05596474927995458;
p.buf[611 as i32]=-0.13066136912025342;
p.buf[612 as i32]=-0.06418024333227665;
p.buf[613 as i32]=0.1494277916518008;
p.buf[614 as i32]=-0.06056894289493769;
p.buf[615 as i32]=-0.006590650174064218;
p.buf[616 as i32]=-0.11085556008657435;
p.buf[617 as i32]=-0.043267441966759815;
p.buf[618 as i32]=0.0019749885739728064;
p.buf[619 as i32]=-0.06056859444267624;
p.buf[620 as i32]=0.1423695790115131;
p.buf[621 as i32]=-0.026034235642994792;
p.buf[622 as i32]=-0.08379049147960606;
p.buf[623 as i32]=-0.028559321506241124;
p.buf[624 as i32]=-0.059959650437415205;
p.buf[625 as i32]=0.10512546309880658;
p.buf[626 as i32]=0.027575193961636678;
p.buf[627 as i32]=0.0936818913774178;
p.buf[628 as i32]=0.08863701040321989;
p.buf[629 as i32]=0.06928126104187912;
p.buf[630 as i32]=0.15512509778252942;
p.buf[631 as i32]=-0.029116346940723407;
p.buf[632 as i32]=0.006165691525101299;
p.buf[633 as i32]=0.041139263035113165;
p.buf[634 as i32]=0.033592570168176766;
p.buf[635 as i32]=-0.04837103836078753;
p.buf[636 as i32]=-0.004331287265189722;
p.buf[637 as i32]=-0.01723209420028002;
p.buf[638 as i32]=-0.0752608608403078;
p.buf[639 as i32]=0.021899265882155773;
p.buf[640 as i32]=0.0662544244720395;
p.buf[641 as i32]=-0.0703472945928334;
p.buf[642 as i32]=-0.08188131707325706;
p.buf[643 as i32]=-0.035616171823288176;
p.buf[644 as i32]=-0.05190756695939072;
p.buf[645 as i32]=0.052890753605527356;
p.buf[646 as i32]=0.09518122298083927;
p.buf[647 as i32]=0.0686809026633026;
p.buf[648 as i32]=-0.03241341374379125;
p.buf[649 as i32]=0.09298415348275965;
p.buf[650 as i32]=-0.0634615271652812;
p.buf[651 as i32]=-0.062785948927049;
p.buf[652 as i32]=0.0699419171929654;
p.buf[653 as i32]=-0.11039516335809971;
p.buf[654 as i32]=-0.022110133639422443;
p.buf[655 as i32]=0.061892133773355534;
p.buf[656 as i32]=-0.020411201028406857;
p.buf[657 as i32]=0.03217466075976846;
p.buf[658 as i32]=0.07842544282579145;
p.buf[659 as i32]=0.028686795448981485;
p.buf[660 as i32]=0.02044651569086662;
p.buf[661 as i32]=-0.0771930561518079;
p.buf[662 as i32]=-0.04283267114690127;
p.buf[663 as i32]=0.08443725153228485;
p.buf[664 as i32]=-0.05175436735776143;
p.buf[665 as i32]=-0.13810476284112191;
p.buf[666 as i32]=0.029216618073283265;
p.buf[667 as i32]=-0.0512559363456878;
p.buf[668 as i32]=0.034745516399936754;
p.buf[669 as i32]=0.042557996770159374;
p.buf[670 as i32]=0.11363598493100759;
p.buf[671 as i32]=0.07288539244205816;
p.buf[672 as i32]=-0.1003755733445675;
p.buf[673 as i32]=0.02591683154011021;
p.buf[674 as i32]=-0.06295586821034976;
p.buf[675 as i32]=-0.00027302033742015314;
p.buf[676 as i32]=-0.06148046235705669;
p.buf[677 as i32]=-0.01745810102454349;
p.buf[678 as i32]=0.0751673289467654;
p.buf[679 as i32]=0.05833877019419782;
p.buf[680 as i32]=-0.030124040767680525;
p.buf[681 as i32]=0.02470917599005527;
p.buf[682 as i32]=0.12450778853515644;
p.buf[683 as i32]=-0.06764229467286928;
p.buf[684 as i32]=-0.0014692668758517237;
p.buf[685 as i32]=0.044614487855741944;
p.buf[686 as i32]=-0.017005589759943502;
p.buf[687 as i32]=0.04319792311181248;
p.buf[688 as i32]=-0.036164210827325065;
p.buf[689 as i32]=-0.060994172014458274;
p.buf[690 as i32]=-0.005765081383421767;
p.buf[691 as i32]=-0.10343838996258231;
p.buf[692 as i32]=0.09566098842753896;
p.buf[693 as i32]=0.04910380663883263;
p.buf[694 as i32]=0.02472589448024693;
p.buf[695 as i32]=0.08095978221531713;
p.buf[696 as i32]=-0.012867941393596188;
p.buf[697 as i32]=0.03295427521435672;
p.buf[698 as i32]=0.037431350026048894;
p.buf[699 as i32]=0.05431349377697628;
p.buf[700 as i32]=0.059889303861448404;
p.buf[701 as i32]=0.06233987699680784;
p.buf[702 as i32]=-0.11458146183956938;
p.buf[703 as i32]=-0.015929785614926736;
p.buf[704 as i32]=0.013646838486636292;
p.buf[705 as i32]=0.0375260955107867;
p.buf[706 as i32]=-0.04915229666841824;
p.buf[707 as i32]=-0.10616382365764927;
p.buf[708 as i32]=-0.10837063808268826;
p.buf[709 as i32]=-0.05247149799898891;
p.buf[710 as i32]=-0.030186728821322645;
p.buf[711 as i32]=0.04554717005295608;
p.buf[712 as i32]=0.05164171012667023;
p.buf[713 as i32]=0.07107501126310004;
p.buf[714 as i32]=0.0976225982494375;
p.buf[715 as i32]=0.057604117167453985;
p.buf[716 as i32]=-0.012957240084185154;
p.buf[717 as i32]=0.07293576554068684;
p.buf[718 as i32]=0.02010853745290639;
p.buf[719 as i32]=-0.06687948795051903;
p.buf[720 as i32]=-0.06227632945502854;
p.buf[721 as i32]=-0.07022583897517996;
p.buf[722 as i32]=0.0025165170975399195;
p.buf[723 as i32]=-0.028369630786221945;
p.buf[724 as i32]=-0.001050476289046177;
p.buf[725 as i32]=-0.03943736711037826;
p.buf[726 as i32]=-0.06024672960162776;
p.buf[727 as i32]=-0.07272641571753916;
p.buf[728 as i32]=-0.033158032995025614;
p.buf[729 as i32]=-0.0390263824471439;
p.buf[730 as i32]=0.10396832229539989;
p.buf[731 as i32]=-0.09586677356970938;
p.buf[732 as i32]=0.047816616072836285;
p.buf[733 as i32]=-0.10209999826854846;
p.buf[734 as i32]=0.06621455804161488;
p.buf[735 as i32]=-0.10949171226287961;
p.buf[736 as i32]=0.04685676826972743;
p.buf[737 as i32]=-0.08796300244719724;
p.buf[738 as i32]=-0.05097574581288105;
p.buf[739 as i32]=0.0371925444664159;
p.buf[740 as i32]=-0.05289795259000918;
p.buf[741 as i32]=0.07948230821632975;
p.buf[742 as i32]=-0.0727042368801961;
p.buf[743 as i32]=0.06447862784951605;
p.buf[744 as i32]=0.00956967142622285;
p.buf[745 as i32]=0.10305327645783122;
p.buf[746 as i32]=-0.08947796651546759;
p.buf[747 as i32]=0.10176701159228933;
p.buf[748 as i32]=-0.04315797244417226;
p.buf[749 as i32]=-0.06905036213857486;
p.buf[750 as i32]=-0.06987288144737369;
p.buf[751 as i32]=0.054837258175832675;
p.buf[752 as i32]=-0.1008163031666167;
p.buf[753 as i32]=0.04257701618564948;
p.buf[754 as i32]=-0.06911807224281735;
p.buf[755 as i32]=0.021146606520580927;
p.buf[756 as i32]=0.021486282186826706;
p.buf[757 as i32]=0.06398366542268417;
p.buf[758 as i32]=-0.017083166160674755;
p.buf[759 as i32]=0.1390559169477432;
p.buf[760 as i32]=-0.019687234656440292;
p.buf[761 as i32]=-0.032994250078051436;
p.buf[762 as i32]=-0.06589475809290171;
p.buf[763 as i32]=-0.008133562106941626;
p.buf[764 as i32]=-0.002248609232049252;
p.buf[765 as i32]=-0.04237540210558423;
p.buf[766 as i32]=-0.07881926589416839;
p.buf[767 as i32]=0.003945358757316668;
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
p.buf[1360 as i32]=1.0002728427260152;
p.buf[1361 as i32]=0.9984082730085175;
p.buf[1362 as i32]=1.0017631001125085;
p.buf[1363 as i32]=0.9997572784786184;
p.buf[1364 as i32]=1.0046867947889406;
p.buf[1365 as i32]=1.002949005424894;
p.buf[1366 as i32]=1.0013115658570615;
p.buf[1367 as i32]=0.9937946790620652;
p.buf[1368 as i32]=0.9966484007852502;
p.buf[1369 as i32]=0.9992374003083291;
p.buf[1370 as i32]=0.9990194343431505;
p.buf[1371 as i32]=1.0011880751239117;
p.buf[1372 as i32]=1.0010685055997826;
p.buf[1373 as i32]=1.0001538700654602;
p.buf[1374 as i32]=1.003153476169451;
p.buf[1375 as i32]=1.0083834599511774;
p.buf[1376 as i32]=-0.0009775674350328304;
p.buf[1377 as i32]=-0.0016058326901121599;
p.buf[1378 as i32]=-0.0014032535949510016;
p.buf[1379 as i32]=-0.0012935149321822274;
p.buf[1380 as i32]=-0.001836568467653473;
p.buf[1381 as i32]=0.009134722694765734;
p.buf[1382 as i32]=0.006344815522183215;
p.buf[1383 as i32]=0.015150726101759873;
p.buf[1384 as i32]=-0.008732438479793112;
p.buf[1385 as i32]=0.00019317613832650133;
p.buf[1386 as i32]=-0.0018367735262681067;
p.buf[1387 as i32]=-0.003192058472699367;
p.buf[1388 as i32]=0.0034848590265675553;
p.buf[1389 as i32]=0.0010705840359359882;
p.buf[1390 as i32]=-0.0009924594521314694;
p.buf[1391 as i32]=0.009088746842934564;
p.buf[1392 as i32]=-0.0758432509586103;
p.buf[1393 as i32]=-0.08337620626194242;
p.buf[1394 as i32]=-0.004164235366145696;
p.buf[1395 as i32]=-0.028479315791059518;
p.buf[1396 as i32]=0.08906625457811866;
p.buf[1397 as i32]=0.10007915179078293;
p.buf[1398 as i32]=-0.08813100945701137;
p.buf[1399 as i32]=0.03601099465139285;
p.buf[1400 as i32]=0.09738151452555764;
p.buf[1401 as i32]=-0.03625170529361176;
p.buf[1402 as i32]=-0.03755407550526653;
p.buf[1403 as i32]=-0.05809018568572164;
p.buf[1404 as i32]=0.0754885563237271;
p.buf[1405 as i32]=-0.008610783083330431;
p.buf[1406 as i32]=0.08557937762004103;
p.buf[1407 as i32]=-0.029749802108575165;
p.buf[1408 as i32]=0.0981903879184469;
p.buf[1409 as i32]=0.07344167530559027;
p.buf[1410 as i32]=-0.08112450729590603;
p.buf[1411 as i32]=-0.02082005322316025;
p.buf[1412 as i32]=0.002459127431830397;
p.buf[1413 as i32]=0.06759395339892497;
p.buf[1414 as i32]=-0.06454653829986187;
p.buf[1415 as i32]=0.02844494195841028;
p.buf[1416 as i32]=0.0024230351112764946;
p.buf[1417 as i32]=0.05967851569564141;
p.buf[1418 as i32]=0.05779852454873537;
p.buf[1419 as i32]=0.0768061106021604;
p.buf[1420 as i32]=0.04959214207043484;
p.buf[1421 as i32]=0.048089977214445384;
p.buf[1422 as i32]=-0.055459670398886475;
p.buf[1423 as i32]=0.04252975779606693;
p.buf[1424 as i32]=-0.06400187747408641;
p.buf[1425 as i32]=-0.08656888559165123;
p.buf[1426 as i32]=-0.03695343981670481;
p.buf[1427 as i32]=0.03961311366333854;
p.buf[1428 as i32]=0.0691399398951034;
p.buf[1429 as i32]=0.0028421653247515254;
p.buf[1430 as i32]=0.09518770526626781;
p.buf[1431 as i32]=0.05785376149845458;
p.buf[1432 as i32]=-0.06269590492921034;
p.buf[1433 as i32]=-0.012246614157124488;
p.buf[1434 as i32]=-0.0359818103239809;
p.buf[1435 as i32]=0.09377700136731926;
p.buf[1436 as i32]=-0.018293614192652772;
p.buf[1437 as i32]=-0.07647165827869971;
p.buf[1438 as i32]=0.03355621948653003;
p.buf[1439 as i32]=0.03283623587256345;
p.buf[1440 as i32]=0.089400250669071;
p.buf[1441 as i32]=-0.03814321396587097;
p.buf[1442 as i32]=-0.04349704632624438;
p.buf[1443 as i32]=0.06022696554876761;
p.buf[1444 as i32]=0.043734118274699696;
p.buf[1445 as i32]=0.06984504205787351;
p.buf[1446 as i32]=-0.05553997720423854;
p.buf[1447 as i32]=-0.0940009884401602;
p.buf[1448 as i32]=-0.07341173769519593;
p.buf[1449 as i32]=-0.026397785864923456;
p.buf[1450 as i32]=-0.08520913522572438;
p.buf[1451 as i32]=-0.08469577964956337;
p.buf[1452 as i32]=0.004590900485917109;
p.buf[1453 as i32]=-0.09967984509870982;
p.buf[1454 as i32]=0.09686289030623348;
p.buf[1455 as i32]=0.03620178643587675;
p.buf[1456 as i32]=-0.07819621862081551;
p.buf[1457 as i32]=-0.06397765439362985;
p.buf[1458 as i32]=0.060805804619205525;
p.buf[1459 as i32]=-0.07972355209830143;
p.buf[1460 as i32]=-0.08649189295163909;
p.buf[1461 as i32]=-0.03503643197350976;
p.buf[1462 as i32]=0.04289749669510206;
p.buf[1463 as i32]=0.023724469009833077;
p.buf[1464 as i32]=0.044930107468358516;
p.buf[1465 as i32]=0.01876590867673444;
p.buf[1466 as i32]=-0.08050595423620736;
p.buf[1467 as i32]=-0.07565960752094372;
p.buf[1468 as i32]=0.024839235821623427;
p.buf[1469 as i32]=-0.016373150150008158;
p.buf[1470 as i32]=-0.07858353243321359;
p.buf[1471 as i32]=-0.09653752073797968;
p.buf[1472 as i32]=-0.010101720824869136;
p.buf[1473 as i32]=-0.08506664210329482;
p.buf[1474 as i32]=0.04849174257307632;
p.buf[1475 as i32]=0.04807196250308396;
p.buf[1476 as i32]=-0.030289589825944187;
p.buf[1477 as i32]=0.09374051047918856;
p.buf[1478 as i32]=0.024970733584773995;
p.buf[1479 as i32]=-0.0928291965396838;
p.buf[1480 as i32]=0.09244565712370538;
p.buf[1481 as i32]=0.07626222379466728;
p.buf[1482 as i32]=0.03499072192993402;
p.buf[1483 as i32]=-0.06125374159636483;
p.buf[1484 as i32]=-0.005047453521848719;
p.buf[1485 as i32]=0.07468998334247257;
p.buf[1486 as i32]=0.020809458121252858;
p.buf[1487 as i32]=0.015390401073728912;
p.buf[1488 as i32]=-0.09216872807404722;
p.buf[1489 as i32]=-0.07850441308684089;
p.buf[1490 as i32]=-0.021267300871753183;
p.buf[1491 as i32]=-0.0012340845233186483;
p.buf[1492 as i32]=0.09096038957827711;
p.buf[1493 as i32]=-0.05243313416761103;
p.buf[1494 as i32]=0.08520394670915689;
p.buf[1495 as i32]=0.06831875695140723;
p.buf[1496 as i32]=0.07126520371963319;
p.buf[1497 as i32]=0.02878638181327962;
p.buf[1498 as i32]=0.039933983978527196;
p.buf[1499 as i32]=-0.007609424802717419;
p.buf[1500 as i32]=-0.01593498163173424;
p.buf[1501 as i32]=-0.053573242765945446;
p.buf[1502 as i32]=0.08537949058026365;
p.buf[1503 as i32]=0.06058094964692691;
p.buf[1504 as i32]=0.03345807709227107;
p.buf[1505 as i32]=0.09176267272289028;
p.buf[1506 as i32]=0.07078698362948067;
p.buf[1507 as i32]=0.026810244795829934;
p.buf[1508 as i32]=0.008981779946205965;
p.buf[1509 as i32]=0.07363558386408207;
p.buf[1510 as i32]=0.04243892521547133;
p.buf[1511 as i32]=0.012124934730986468;
p.buf[1512 as i32]=0.061284821364591846;
p.buf[1513 as i32]=0.06104328213170517;
p.buf[1514 as i32]=-0.0871173284377255;
p.buf[1515 as i32]=-0.09472692440077239;
p.buf[1516 as i32]=0.05663535896822044;
p.buf[1517 as i32]=0.018655832551765637;
p.buf[1518 as i32]=0.08218354704290251;
p.buf[1519 as i32]=0.0066236017005271725;
p.buf[1520 as i32]=-0.06540172747824806;
p.buf[1521 as i32]=0.053393961755050595;
p.buf[1522 as i32]=-0.020805336843823446;
p.buf[1523 as i32]=0.060938242170705294;
p.buf[1524 as i32]=-0.008847258915651015;
p.buf[1525 as i32]=0.056764636776214704;
p.buf[1526 as i32]=0.02465950520590472;
p.buf[1527 as i32]=0.014296584051258424;
p.buf[1528 as i32]=0.09154148089165401;
p.buf[1529 as i32]=0.03715443538423413;
p.buf[1530 as i32]=-0.09611633464220107;
p.buf[1531 as i32]=0.058673017081530145;
p.buf[1532 as i32]=-0.050632250090561756;
p.buf[1533 as i32]=-0.07046384009864466;
p.buf[1534 as i32]=-0.08978037193302889;
p.buf[1535 as i32]=0.07924120683494436;
p.buf[1536 as i32]=0.07135516869309656;
p.buf[1537 as i32]=0.09768436713064078;
p.buf[1538 as i32]=0.06911452552408247;
p.buf[1539 as i32]=0.07893593236030291;
p.buf[1540 as i32]=-0.0904098913957706;
p.buf[1541 as i32]=0.08748339192136437;
p.buf[1542 as i32]=-0.06598751108969689;
p.buf[1543 as i32]=0.09294797165063619;
p.buf[1544 as i32]=0.01739572751612321;
p.buf[1545 as i32]=0.0702082977680039;
p.buf[1546 as i32]=0.011958987086717639;
p.buf[1547 as i32]=-0.029484325353734173;
p.buf[1548 as i32]=-0.05798599968776318;
p.buf[1549 as i32]=-0.08174277572472138;
p.buf[1550 as i32]=0.09869040109918892;
p.buf[1551 as i32]=-0.0674271309985202;
p.buf[1552 as i32]=0.06456311792321971;
p.buf[1553 as i32]=-0.04378006233163591;
p.buf[1554 as i32]=0.09207233003190858;
p.buf[1555 as i32]=0.08313189729673906;
p.buf[1556 as i32]=-0.0786127762212175;
p.buf[1557 as i32]=-0.05686774229474289;
p.buf[1558 as i32]=-0.06985213519709793;
p.buf[1559 as i32]=-0.016124782586753816;
p.buf[1560 as i32]=-0.004288484632213801;
p.buf[1561 as i32]=-0.0945886368664324;
p.buf[1562 as i32]=0.057112471698689715;
p.buf[1563 as i32]=0.07167789100868902;
p.buf[1564 as i32]=-0.06596805461560347;
p.buf[1565 as i32]=-0.007281877880630831;
p.buf[1566 as i32]=0.06053520875612073;
p.buf[1567 as i32]=0.02842608212742614;
p.buf[1568 as i32]=-0.02416598298773663;
p.buf[1569 as i32]=-0.021450806834312126;
p.buf[1570 as i32]=0.058294277378924064;
p.buf[1571 as i32]=0.07728695464699693;
p.buf[1572 as i32]=-0.06142577734460921;
p.buf[1573 as i32]=-0.04276855243253459;
p.buf[1574 as i32]=-0.0983611356019522;
p.buf[1575 as i32]=-0.08317273616583817;
p.buf[1576 as i32]=-0.03963029059328785;
p.buf[1577 as i32]=0.08678577319267218;
p.buf[1578 as i32]=-0.039539482175096875;
p.buf[1579 as i32]=0.08063041615815549;
p.buf[1580 as i32]=-0.07906478214120397;
p.buf[1581 as i32]=-0.09164736501759331;
p.buf[1582 as i32]=-0.025210793162919465;
p.buf[1583 as i32]=0.00772212204739105;
p.buf[1584 as i32]=-0.021436351199181854;
p.buf[1585 as i32]=-0.0997134710025941;
p.buf[1586 as i32]=-0.08403689408303947;
p.buf[1587 as i32]=0.03583002665230306;
p.buf[1588 as i32]=-0.09151837035343553;
p.buf[1589 as i32]=-0.0005949795089299172;
p.buf[1590 as i32]=-0.0604988281764615;
p.buf[1591 as i32]=-0.010446167922784771;
p.buf[1592 as i32]=0.09364873038350854;
p.buf[1593 as i32]=-0.0618539762455847;
p.buf[1594 as i32]=0.016159759932409798;
p.buf[1595 as i32]=-0.024595520717195122;
p.buf[1596 as i32]=0.06903806797319675;
p.buf[1597 as i32]=-0.05885419189181794;
p.buf[1598 as i32]=0.06802930474297993;
p.buf[1599 as i32]=0.06968802180790984;
p.buf[1600 as i32]=0.03617801173811465;
p.buf[1601 as i32]=0.02631244300693464;
p.buf[1602 as i32]=0.020965901933027397;
p.buf[1603 as i32]=0.08782103885774027;
p.buf[1604 as i32]=0.08251917447609883;
p.buf[1605 as i32]=0.047663834724226015;
p.buf[1606 as i32]=0.017438335654274162;
p.buf[1607 as i32]=-0.055634872169410654;
p.buf[1608 as i32]=-0.09245371453791705;
p.buf[1609 as i32]=-0.06441236559538639;
p.buf[1610 as i32]=-0.036953560531492555;
p.buf[1611 as i32]=-0.025254848053881493;
p.buf[1612 as i32]=-0.013288256071803551;
p.buf[1613 as i32]=0.06525044713134227;
p.buf[1614 as i32]=0.07594958856088826;
p.buf[1615 as i32]=-0.05835100067705837;
p.buf[1616 as i32]=-0.026340084357722487;
p.buf[1617 as i32]=-0.0018788703833023752;
p.buf[1618 as i32]=0.017757469786524323;
p.buf[1619 as i32]=0.0837375015466626;
p.buf[1620 as i32]=0.09653380283332343;
p.buf[1621 as i32]=-0.034593188390247144;
p.buf[1622 as i32]=0.061886315232767664;
p.buf[1623 as i32]=-0.06035264133918509;
p.buf[1624 as i32]=-0.08526158998069344;
p.buf[1625 as i32]=0.0865884770469775;
p.buf[1626 as i32]=0.06402608499917323;
p.buf[1627 as i32]=-0.09116007549120787;
p.buf[1628 as i32]=0.003483236961400502;
p.buf[1629 as i32]=-0.07691454807696972;
p.buf[1630 as i32]=-0.07110115499059254;
p.buf[1631 as i32]=0.05880636785915635;
p.buf[1632 as i32]=-0.04052131977469455;
p.buf[1633 as i32]=-0.02330841623858972;
p.buf[1634 as i32]=-0.09133896112015473;
p.buf[1635 as i32]=-0.025317043719226016;
p.buf[1636 as i32]=0.044119229120973553;
p.buf[1637 as i32]=0.06980081935407753;
p.buf[1638 as i32]=0.02643848708462913;
p.buf[1639 as i32]=-0.0709533688360564;
p.buf[1640 as i32]=-0.09909097774518828;
p.buf[1641 as i32]=0.09240554929655066;
p.buf[1642 as i32]=-0.01618493158087284;
p.buf[1643 as i32]=-0.008341851237822592;
p.buf[1644 as i32]=0.04543826748629527;
p.buf[1645 as i32]=0.008076080216862758;
p.buf[1646 as i32]=0.02885053612671852;
p.buf[1647 as i32]=-0.06441668490326771;
p.buf[1648 as i32]=0.00043204031876923715;
p.buf[1649 as i32]=4.662643295408736e-05;
p.buf[1650 as i32]=0.00017354802293997684;
p.buf[1651 as i32]=-0.00022255036253787758;
p.buf[1652 as i32]=0.00018062677674047644;
p.buf[1653 as i32]=-0.000427497419931753;
p.buf[1654 as i32]=0.0002938841167116772;
p.buf[1655 as i32]=1.0662462760515082e-05;
p.buf[1656 as i32]=9.583781691908407e-05;
p.buf[1657 as i32]=-8.716741779859985e-06;
p.buf[1658 as i32]=9.656872668121134e-05;
p.buf[1659 as i32]=-0.0005206811310397416;
p.buf[1660 as i32]=9.769809174518126e-05;
p.buf[1661 as i32]=6.783599627826719e-05;
p.buf[1662 as i32]=2.743139469970339e-05;
p.buf[1663 as i32]=-0.0004026665241801244;
p.buf[1664 as i32]=0.027436789583653597;
p.buf[1665 as i32]=0.019069362192618518;
p.buf[1666 as i32]=-0.0034618932513635252;
p.buf[1667 as i32]=-0.05730139217814643;
p.buf[1668 as i32]=0.05644953974027233;
p.buf[1669 as i32]=0.03128310983851355;
p.buf[1670 as i32]=-0.04683614209514144;
p.buf[1671 as i32]=-0.03888668837496019;
p.buf[1672 as i32]=-0.0773888336135277;
p.buf[1673 as i32]=-0.06124488469518221;
p.buf[1674 as i32]=-0.09589010900246833;
p.buf[1675 as i32]=0.054032263993068694;
p.buf[1676 as i32]=0.09596244090897008;
p.buf[1677 as i32]=0.005462192191485686;
p.buf[1678 as i32]=-0.0430282643127106;
p.buf[1679 as i32]=-0.08081375076777948;
p.buf[1680 as i32]=0.05365357755655535;
p.buf[1681 as i32]=0.042776600666973384;
p.buf[1682 as i32]=-0.02045826199737367;
p.buf[1683 as i32]=0.02724620629512084;
p.buf[1684 as i32]=0.04212134115436194;
p.buf[1685 as i32]=0.04777180539786655;
p.buf[1686 as i32]=-0.0806596053949948;
p.buf[1687 as i32]=-0.051525579347000645;
p.buf[1688 as i32]=0.07563017761336883;
p.buf[1689 as i32]=-0.023452448692159213;
p.buf[1690 as i32]=0.07299895987772681;
p.buf[1691 as i32]=0.015099736616062944;
p.buf[1692 as i32]=0.023040221660341694;
p.buf[1693 as i32]=-0.029030241574019462;
p.buf[1694 as i32]=-0.07151835956212221;
p.buf[1695 as i32]=0.05991296943081526;
p.buf[1696 as i32]=-0.09870574579898647;
p.buf[1697 as i32]=-0.07094442065697885;
p.buf[1698 as i32]=0.06537091587143823;
p.buf[1699 as i32]=0.045173173426060025;
p.buf[1700 as i32]=0.044216689645069224;
p.buf[1701 as i32]=-0.005319402052573318;
p.buf[1702 as i32]=0.09871281814884528;
p.buf[1703 as i32]=0.09446181508842068;
p.buf[1704 as i32]=0.0772398825533234;
p.buf[1705 as i32]=0.019899678678837636;
p.buf[1706 as i32]=-0.034718319069191754;
p.buf[1707 as i32]=-0.04730540303725903;
p.buf[1708 as i32]=-0.05420387234907161;
p.buf[1709 as i32]=-0.026384475359318642;
p.buf[1710 as i32]=-0.045295517445431255;
p.buf[1711 as i32]=-0.006957402687539915;
p.buf[1712 as i32]=-0.06452040284326355;
p.buf[1713 as i32]=-0.02794160079658797;
p.buf[1714 as i32]=-0.03262288948052925;
p.buf[1715 as i32]=-0.013958008159026225;
p.buf[1716 as i32]=-0.05949431100645287;
p.buf[1717 as i32]=0.09799273179248451;
p.buf[1718 as i32]=-0.01052622453990735;
p.buf[1719 as i32]=-0.05111913684656182;
p.buf[1720 as i32]=-0.08613731194327534;
p.buf[1721 as i32]=0.0542921194825491;
p.buf[1722 as i32]=-0.09557238466119283;
p.buf[1723 as i32]=0.0969626465439504;
p.buf[1724 as i32]=-0.06801858695747097;
p.buf[1725 as i32]=0.06826869557965276;
p.buf[1726 as i32]=-0.005273828412048123;
p.buf[1727 as i32]=0.021343342307870414;
p.buf[1728 as i32]=0.05659848375343222;
p.buf[1729 as i32]=0.0768146545883113;
p.buf[1730 as i32]=0.0616797017052804;
p.buf[1731 as i32]=0.09177613864799175;
p.buf[1732 as i32]=-0.010919715098279667;
p.buf[1733 as i32]=-0.04455482545476952;
p.buf[1734 as i32]=-0.044554565800609014;
p.buf[1735 as i32]=0.034525871121990216;
p.buf[1736 as i32]=0.09110898039254911;
p.buf[1737 as i32]=-0.09469238269227594;
p.buf[1738 as i32]=-0.029981525263285524;
p.buf[1739 as i32]=0.06880113764354988;
p.buf[1740 as i32]=0.017138442323059472;
p.buf[1741 as i32]=-0.08106375273387606;
p.buf[1742 as i32]=-0.049635445770340715;
p.buf[1743 as i32]=-0.04896327285291926;
p.buf[1744 as i32]=0.07439067406266857;
p.buf[1745 as i32]=0.014312737727838665;
p.buf[1746 as i32]=-0.026750191661374583;
p.buf[1747 as i32]=-0.07238160301084937;
p.buf[1748 as i32]=-0.007501155440359145;
p.buf[1749 as i32]=0.015371056358524076;
p.buf[1750 as i32]=-0.007920269829733914;
p.buf[1751 as i32]=-0.08414017401243658;
p.buf[1752 as i32]=0.016398354088831307;
p.buf[1753 as i32]=-0.07652832772856832;
p.buf[1754 as i32]=-0.028557584779867;
p.buf[1755 as i32]=-0.050158208053913377;
p.buf[1756 as i32]=-0.025028559162614317;
p.buf[1757 as i32]=0.07335918027762595;
p.buf[1758 as i32]=0.06107038459276601;
p.buf[1759 as i32]=-0.023054693752700448;
p.buf[1760 as i32]=0.08165013639714097;
p.buf[1761 as i32]=-0.0799231935454259;
p.buf[1762 as i32]=-0.059405269906446595;
p.buf[1763 as i32]=0.061043582256657805;
p.buf[1764 as i32]=0.08978107464866887;
p.buf[1765 as i32]=0.04694122604976145;
p.buf[1766 as i32]=-0.08812764185044875;
p.buf[1767 as i32]=0.08147356832752295;
p.buf[1768 as i32]=-0.03679017323919943;
p.buf[1769 as i32]=0.04484605996605972;
p.buf[1770 as i32]=0.024583237795490216;
p.buf[1771 as i32]=-0.038230309290424466;
p.buf[1772 as i32]=0.09583627815628115;
p.buf[1773 as i32]=0.04196936969838358;
p.buf[1774 as i32]=0.05495875627227392;
p.buf[1775 as i32]=-0.05284525950114804;
p.buf[1776 as i32]=0.030581950648065594;
p.buf[1777 as i32]=-0.044888322962428354;
p.buf[1778 as i32]=0.0007563167505502203;
p.buf[1779 as i32]=-0.06309060139154106;
p.buf[1780 as i32]=-0.08293622657796637;
p.buf[1781 as i32]=0.01939657217540101;
p.buf[1782 as i32]=-0.08969114569086209;
p.buf[1783 as i32]=0.010210330866784776;
p.buf[1784 as i32]=0.05465699924628452;
p.buf[1785 as i32]=0.07301576025219439;
p.buf[1786 as i32]=-0.07359064993834205;
p.buf[1787 as i32]=-0.05986062098857738;
p.buf[1788 as i32]=-0.040917128817829405;
p.buf[1789 as i32]=-0.029506627158702694;
p.buf[1790 as i32]=-0.059699329951024956;
p.buf[1791 as i32]=0.04320136944704087;
p.buf[1792 as i32]=-0.09260066670662183;
p.buf[1793 as i32]=-0.011440540303331463;
p.buf[1794 as i32]=-0.046270886237693806;
p.buf[1795 as i32]=-0.048319136642044416;
p.buf[1796 as i32]=-0.009198703173523495;
p.buf[1797 as i32]=-0.028167723144463388;
p.buf[1798 as i32]=-0.04982684106032179;
p.buf[1799 as i32]=0.0527918668602531;
p.buf[1800 as i32]=0.0350653686479037;
p.buf[1801 as i32]=-0.046194403445629396;
p.buf[1802 as i32]=-0.07111226023972841;
p.buf[1803 as i32]=0.00999336376562173;
p.buf[1804 as i32]=0.010240934813438192;
p.buf[1805 as i32]=-0.08513225918674029;
p.buf[1806 as i32]=-0.029565447122399776;
p.buf[1807 as i32]=0.0524225086989456;
p.buf[1808 as i32]=-0.09325682041624764;
p.buf[1809 as i32]=0.05878920189702773;
p.buf[1810 as i32]=-0.05109498303911996;
p.buf[1811 as i32]=-0.07655542555743884;
p.buf[1812 as i32]=0.07915581026314708;
p.buf[1813 as i32]=0.09709525255057744;
p.buf[1814 as i32]=-0.0768086568253715;
p.buf[1815 as i32]=-0.09269820446989219;
p.buf[1816 as i32]=0.04275871908402315;
p.buf[1817 as i32]=0.05168106275509009;
p.buf[1818 as i32]=-0.08361553151046762;
p.buf[1819 as i32]=0.055671915412070755;
p.buf[1820 as i32]=-0.06472145737934275;
p.buf[1821 as i32]=-0.08447648314992635;
p.buf[1822 as i32]=0.032040433628305234;
p.buf[1823 as i32]=0.050384296218049275;
p.buf[1824 as i32]=0.008677158879278524;
p.buf[1825 as i32]=0.07010825482545704;
p.buf[1826 as i32]=0.04833633069536494;
p.buf[1827 as i32]=-0.023110000404787875;
p.buf[1828 as i32]=-0.021068518076029233;
p.buf[1829 as i32]=0.005384567156558847;
p.buf[1830 as i32]=0.04174415672685408;
p.buf[1831 as i32]=0.08773212762054489;
p.buf[1832 as i32]=-0.0093698832599527;
p.buf[1833 as i32]=0.02099598633706696;
p.buf[1834 as i32]=-0.023346151471727663;
p.buf[1835 as i32]=0.005378282234209436;
p.buf[1836 as i32]=0.03460481889207774;
p.buf[1837 as i32]=0.07509903091374769;
p.buf[1838 as i32]=0.001425968270550369;
p.buf[1839 as i32]=0.06269307377432418;
p.buf[1840 as i32]=-0.04999400191274792;
p.buf[1841 as i32]=0.052431036046778005;
p.buf[1842 as i32]=0.00887795525900428;
p.buf[1843 as i32]=0.011803848066783721;
p.buf[1844 as i32]=0.08702238189160985;
p.buf[1845 as i32]=0.005677282514128214;
p.buf[1846 as i32]=0.003400355735567332;
p.buf[1847 as i32]=0.004930887594502456;
p.buf[1848 as i32]=-0.061418908877329745;
p.buf[1849 as i32]=0.08266864494620703;
p.buf[1850 as i32]=-0.01987068984108984;
p.buf[1851 as i32]=0.1007195961700691;
p.buf[1852 as i32]=-0.002344742900910602;
p.buf[1853 as i32]=0.03198883536110715;
p.buf[1854 as i32]=-0.06761030166592562;
p.buf[1855 as i32]=-0.0488649668106081;
p.buf[1856 as i32]=0.0031075948229893195;
p.buf[1857 as i32]=0.03373426478406029;
p.buf[1858 as i32]=0.05952703526828238;
p.buf[1859 as i32]=-0.025577660029243096;
p.buf[1860 as i32]=-0.016795716270072574;
p.buf[1861 as i32]=-0.014774091045469284;
p.buf[1862 as i32]=-0.03821464048048634;
p.buf[1863 as i32]=0.041421678918134586;
p.buf[1864 as i32]=0.0623732462100203;
p.buf[1865 as i32]=-0.09817007303138812;
p.buf[1866 as i32]=-0.04693439861087414;
p.buf[1867 as i32]=-0.033907395686043784;
p.buf[1868 as i32]=0.08212043865296169;
p.buf[1869 as i32]=0.032801179423455736;
p.buf[1870 as i32]=0.03470428692246849;
p.buf[1871 as i32]=0.08652436197801737;
p.buf[1872 as i32]=-0.049417103463649616;
p.buf[1873 as i32]=-0.06887987932004505;
p.buf[1874 as i32]=0.0672747063920574;
p.buf[1875 as i32]=-0.05552432115803468;
p.buf[1876 as i32]=-0.006111548621994342;
p.buf[1877 as i32]=0.07207424877255615;
p.buf[1878 as i32]=-0.08503654224035886;
p.buf[1879 as i32]=0.020229718579107134;
p.buf[1880 as i32]=0.041950692716973215;
p.buf[1881 as i32]=0.057016930846787314;
p.buf[1882 as i32]=0.05251998943441284;
p.buf[1883 as i32]=0.09803720300886214;
p.buf[1884 as i32]=0.08520065777114808;
p.buf[1885 as i32]=0.010766097149109411;
p.buf[1886 as i32]=0.03227605539075478;
p.buf[1887 as i32]=0.01688636952693675;
p.buf[1888 as i32]=0.055178272255118954;
p.buf[1889 as i32]=0.010623789140931768;
p.buf[1890 as i32]=-0.07925345946683847;
p.buf[1891 as i32]=-0.002383069756321298;
p.buf[1892 as i32]=-0.021865482643949705;
p.buf[1893 as i32]=-0.0782318869426235;
p.buf[1894 as i32]=0.07049880040762643;
p.buf[1895 as i32]=0.08770098065039611;
p.buf[1896 as i32]=0.023021394488006955;
p.buf[1897 as i32]=-0.08003289163171133;
p.buf[1898 as i32]=-0.06024767641571627;
p.buf[1899 as i32]=-0.07461645029788094;
p.buf[1900 as i32]=-0.08424818649349217;
p.buf[1901 as i32]=0.0628686478353263;
p.buf[1902 as i32]=-0.042609627278528725;
p.buf[1903 as i32]=-0.04733754274502625;
p.buf[1904 as i32]=0.04205382563831669;
p.buf[1905 as i32]=-0.033150999839128864;
p.buf[1906 as i32]=-0.09853535049065389;
p.buf[1907 as i32]=0.08732940641725036;
p.buf[1908 as i32]=0.09425102188167588;
p.buf[1909 as i32]=-0.013307853889724415;
p.buf[1910 as i32]=0.021034402764154133;
p.buf[1911 as i32]=-0.015263073025184945;
p.buf[1912 as i32]=0.0007264251532112772;
p.buf[1913 as i32]=-0.06907416078727985;
p.buf[1914 as i32]=-0.03942904099962491;
p.buf[1915 as i32]=0.09307663976802273;
p.buf[1916 as i32]=-0.022379589638025256;
p.buf[1917 as i32]=-0.08406046648274347;
p.buf[1918 as i32]=-0.08747186685564246;
p.buf[1919 as i32]=0.03447420679644082;
p.buf[1920 as i32]=7.978789795381543e-20;
p.buf[1921 as i32]=3.083917556864428e-20;
p.buf[1922 as i32]=1.4512931666089614e-19;
p.buf[1923 as i32]=4.1945615031355746e-20;
p.buf[1924 as i32]=-4.11044312726453e-20;
p.buf[1925 as i32]=-9.573589184187283e-20;
p.buf[1926 as i32]=9.831030531490333e-20;
p.buf[1927 as i32]=1.0643904096165598e-20;
p.buf[1928 as i32]=-1.70001414950181e-19;
p.buf[1929 as i32]=3.924841351710278e-20;
p.buf[1930 as i32]=1.1701501449151983e-19;
p.buf[1931 as i32]=-8.094132332649653e-21;
p.buf[1932 as i32]=1.2352507714915797e-19;
p.buf[1933 as i32]=1.4780146009890588e-20;
p.buf[1934 as i32]=-1.651005100315504e-19;
p.buf[1935 as i32]=-6.1771216896381754e-21;
p.buf[1936 as i32]=-0.07876193564562735;
p.buf[1937 as i32]=-0.07343877947901888;
p.buf[1938 as i32]=-0.001933148115475554;
p.buf[1939 as i32]=-0.08927712847717205;
p.buf[1940 as i32]=0.031489716558876835;
p.buf[1941 as i32]=-0.03730703378036993;
p.buf[1942 as i32]=-0.005497873146937331;
p.buf[1943 as i32]=0.08343255027500787;
p.buf[1944 as i32]=-0.0513559748601213;
p.buf[1945 as i32]=-0.0876671803487692;
p.buf[1946 as i32]=0.04924178777113231;
p.buf[1947 as i32]=-0.03125737598146497;
p.buf[1948 as i32]=-0.08231741791568975;
p.buf[1949 as i32]=0.018315627862055466;
p.buf[1950 as i32]=0.02147491984013306;
p.buf[1951 as i32]=0.07118475040966768;
p.buf[1952 as i32]=0.0018183554779977467;
p.buf[1953 as i32]=-0.003913772573465646;
p.buf[1954 as i32]=0.03140761210619344;
p.buf[1955 as i32]=0.07386661257158351;
p.buf[1956 as i32]=0.07295303523849253;
p.buf[1957 as i32]=0.03330588519544467;
p.buf[1958 as i32]=-0.06637936714662476;
p.buf[1959 as i32]=0.050736587835592956;
p.buf[1960 as i32]=-0.03742542442233086;
p.buf[1961 as i32]=0.09417670794901974;
p.buf[1962 as i32]=0.089435083836857;
p.buf[1963 as i32]=-0.049789926458449985;
p.buf[1964 as i32]=0.0058809434284114075;
p.buf[1965 as i32]=0.08601093728782994;
p.buf[1966 as i32]=-0.10907433171003451;
p.buf[1967 as i32]=0.1090501959863723;
p.buf[1968 as i32]=0.07851794802642417;
p.buf[1969 as i32]=-0.03312211249640142;
p.buf[1970 as i32]=-0.027531217949152805;
p.buf[1971 as i32]=0.052956581682552024;
p.buf[1972 as i32]=0.03582292734127598;
p.buf[1973 as i32]=-0.028734014869587644;
p.buf[1974 as i32]=-0.1344680195448484;
p.buf[1975 as i32]=-0.040686565152760146;
p.buf[1976 as i32]=0.0020403173174879967;
p.buf[1977 as i32]=0.05236213813809352;
p.buf[1978 as i32]=-0.04804168028346272;
p.buf[1979 as i32]=0.020145438976707238;
p.buf[1980 as i32]=-0.1114391171743311;
p.buf[1981 as i32]=0.03978597585724987;
p.buf[1982 as i32]=0.11163336669111866;
p.buf[1983 as i32]=-0.09037343762304799;
p.buf[1984 as i32]=-0.014062285854032913;
p.buf[1985 as i32]=-0.014256997229857345;
p.buf[1986 as i32]=-0.025395716303641517;
p.buf[1987 as i32]=-0.09002225058544845;
p.buf[1988 as i32]=0.04300009022431724;
p.buf[1989 as i32]=-0.07047424182806737;
p.buf[1990 as i32]=0.035351736577177315;
p.buf[1991 as i32]=0.0065036915498037475;
p.buf[1992 as i32]=-0.11030403267714306;
p.buf[1993 as i32]=-0.056144142986082016;
p.buf[1994 as i32]=0.09041641180555898;
p.buf[1995 as i32]=0.07324172471685043;
p.buf[1996 as i32]=0.06038498233071485;
p.buf[1997 as i32]=0.032012287588798184;
p.buf[1998 as i32]=0.08936798139079959;
p.buf[1999 as i32]=-0.002430533454963545;
p.buf[2000 as i32]=-0.018238174677138223;
p.buf[2001 as i32]=0.03339552840578407;
p.buf[2002 as i32]=0.07143956967123079;
p.buf[2003 as i32]=0.06349097930275921;
p.buf[2004 as i32]=0.06846901566732107;
p.buf[2005 as i32]=-0.061812394761321846;
p.buf[2006 as i32]=0.05134543018888631;
p.buf[2007 as i32]=0.03225937344323258;
p.buf[2008 as i32]=-0.05513680270967584;
p.buf[2009 as i32]=-0.017181389590237104;
p.buf[2010 as i32]=0.036843026380171506;
p.buf[2011 as i32]=0.02661178123335842;
p.buf[2012 as i32]=0.013623057422944507;
p.buf[2013 as i32]=0.05622480540257457;
p.buf[2014 as i32]=-0.02523286340063585;
p.buf[2015 as i32]=-0.012941382721184964;
p.buf[2016 as i32]=-0.02946846039694608;
p.buf[2017 as i32]=-0.06505985946570976;
p.buf[2018 as i32]=0.09307077964282391;
p.buf[2019 as i32]=0.014534962834922241;
p.buf[2020 as i32]=0.018575293121782945;
p.buf[2021 as i32]=-0.07518953049278884;
p.buf[2022 as i32]=-0.03560505651488704;
p.buf[2023 as i32]=-0.08349855745033592;
p.buf[2024 as i32]=-0.06339470055298664;
p.buf[2025 as i32]=-0.038829072748018;
p.buf[2026 as i32]=-0.08672083093212454;
p.buf[2027 as i32]=-0.0370957117729537;
p.buf[2028 as i32]=-0.039005483992732196;
p.buf[2029 as i32]=0.06879966554052823;
p.buf[2030 as i32]=-0.10794216074847882;
p.buf[2031 as i32]=-0.07273497271584708;
p.buf[2032 as i32]=0.07205562787046847;
p.buf[2033 as i32]=-0.07852071849857961;
p.buf[2034 as i32]=-0.11252653833500842;
p.buf[2035 as i32]=-0.06874314591177633;
p.buf[2036 as i32]=0.10089436400700291;
p.buf[2037 as i32]=-0.05467679110280803;
p.buf[2038 as i32]=-0.028791664485997206;
p.buf[2039 as i32]=0.08920599813143482;
p.buf[2040 as i32]=0.046000993845683576;
p.buf[2041 as i32]=0.05351560811635484;
p.buf[2042 as i32]=0.001305790079784705;
p.buf[2043 as i32]=-0.08246022698008787;
p.buf[2044 as i32]=0.017934889307166985;
p.buf[2045 as i32]=-0.07554437243286387;
p.buf[2046 as i32]=-5.652071817729737e-05;
p.buf[2047 as i32]=0.04810540310354297;
p.buf[2048 as i32]=0.041081326025357634;
p.buf[2049 as i32]=0.04191990378723418;
p.buf[2050 as i32]=-0.07506873708503252;
p.buf[2051 as i32]=0.05264830677892859;
p.buf[2052 as i32]=0.04489605486780709;
p.buf[2053 as i32]=-0.05013328165341484;
p.buf[2054 as i32]=-0.04018299636067195;
p.buf[2055 as i32]=0.03161394317004237;
p.buf[2056 as i32]=0.03245974023417473;
p.buf[2057 as i32]=0.07790058432020973;
p.buf[2058 as i32]=-0.06762734621527278;
p.buf[2059 as i32]=-0.020210641081510116;
p.buf[2060 as i32]=0.05325719260930851;
p.buf[2061 as i32]=-0.06756438343644476;
p.buf[2062 as i32]=0.009691039485587697;
p.buf[2063 as i32]=0.0458161319725553;
p.buf[2064 as i32]=0.07431090026069215;
p.buf[2065 as i32]=-0.10731951504183548;
p.buf[2066 as i32]=-0.0752135986632578;
p.buf[2067 as i32]=0.03779613900109213;
p.buf[2068 as i32]=-0.018144411577232712;
p.buf[2069 as i32]=0.1047528692348616;
p.buf[2070 as i32]=0.10730848090916291;
p.buf[2071 as i32]=0.07581775784396072;
p.buf[2072 as i32]=-0.013749945612225731;
p.buf[2073 as i32]=0.07252735309979513;
p.buf[2074 as i32]=-0.03959320589812165;
p.buf[2075 as i32]=-0.057689647491316894;
p.buf[2076 as i32]=0.08821981794546677;
p.buf[2077 as i32]=-0.11149305093097091;
p.buf[2078 as i32]=0.003514489682697379;
p.buf[2079 as i32]=0.06974681750586485;
p.buf[2080 as i32]=-0.05505319702516297;
p.buf[2081 as i32]=0.017525001159078676;
p.buf[2082 as i32]=0.02670729745610281;
p.buf[2083 as i32]=-0.0349440105743332;
p.buf[2084 as i32]=0.05575312549528428;
p.buf[2085 as i32]=-0.09323893161716448;
p.buf[2086 as i32]=-0.09641273538468022;
p.buf[2087 as i32]=-0.056555715739465294;
p.buf[2088 as i32]=0.05926852628473185;
p.buf[2089 as i32]=0.04397448157761936;
p.buf[2090 as i32]=0.006324251231534908;
p.buf[2091 as i32]=-0.05838450508441686;
p.buf[2092 as i32]=-0.08318691248972501;
p.buf[2093 as i32]=-0.08374750148491115;
p.buf[2094 as i32]=-0.018417562190985087;
p.buf[2095 as i32]=-0.04362390966280037;
p.buf[2096 as i32]=-0.032315973469884435;
p.buf[2097 as i32]=0.004674773033666196;
p.buf[2098 as i32]=-0.0002695283872796387;
p.buf[2099 as i32]=0.07536917836344521;
p.buf[2100 as i32]=0.05704309027675947;
p.buf[2101 as i32]=0.06095812828400722;
p.buf[2102 as i32]=-0.045273100134812616;
p.buf[2103 as i32]=-0.0037465901957264352;
p.buf[2104 as i32]=-0.02851375439175607;
p.buf[2105 as i32]=-0.06773379124784794;
p.buf[2106 as i32]=0.0936532188355663;
p.buf[2107 as i32]=-0.06206746143692627;
p.buf[2108 as i32]=-0.05945555585498689;
p.buf[2109 as i32]=-0.04704809436262149;
p.buf[2110 as i32]=-0.07081388544332387;
p.buf[2111 as i32]=0.07578519324509819;
p.buf[2112 as i32]=-0.06671498144461627;
p.buf[2113 as i32]=-0.0696270217761759;
p.buf[2114 as i32]=-0.044766516580374005;
p.buf[2115 as i32]=-0.04523524043897507;
p.buf[2116 as i32]=0.04154232963508701;
p.buf[2117 as i32]=0.048322562320712234;
p.buf[2118 as i32]=-0.07557549549584323;
p.buf[2119 as i32]=0.07784656983724658;
p.buf[2120 as i32]=-0.08284548088651827;
p.buf[2121 as i32]=0.06589591080622961;
p.buf[2122 as i32]=0.0008085113792677642;
p.buf[2123 as i32]=-0.08519570219250786;
p.buf[2124 as i32]=0.08211677873636247;
p.buf[2125 as i32]=-0.05371912474750344;
p.buf[2126 as i32]=0.07349485421734628;
p.buf[2127 as i32]=0.10811153854664021;
p.buf[2128 as i32]=0.030540249320111176;
p.buf[2129 as i32]=-0.022238071112815765;
p.buf[2130 as i32]=0.000570109046750758;
p.buf[2131 as i32]=-0.08687624008495905;
p.buf[2132 as i32]=0.06984854815302351;
p.buf[2133 as i32]=-0.04360280540663917;
p.buf[2134 as i32]=-0.040620991326708246;
p.buf[2135 as i32]=0.12003851045128354;
p.buf[2136 as i32]=0.024869466420999832;
p.buf[2137 as i32]=0.07011074648254163;
p.buf[2138 as i32]=0.08038866268862843;
p.buf[2139 as i32]=-0.034038014158565784;
p.buf[2140 as i32]=0.0763032312119029;
p.buf[2141 as i32]=-0.06251820900177628;
p.buf[2142 as i32]=0.027535847025057392;
p.buf[2143 as i32]=-0.12537015678723198;
p.buf[2144 as i32]=0.05228880373437674;
p.buf[2145 as i32]=0.0280869860978362;
p.buf[2146 as i32]=-0.08508500256222247;
p.buf[2147 as i32]=-0.005542240623226395;
p.buf[2148 as i32]=-0.10051821069101766;
p.buf[2149 as i32]=0.10883073396164057;
p.buf[2150 as i32]=0.029066485509784554;
p.buf[2151 as i32]=0.09009228301464382;
p.buf[2152 as i32]=-0.023084724222824125;
p.buf[2153 as i32]=-0.02043119924608685;
p.buf[2154 as i32]=-0.06742971999609872;
p.buf[2155 as i32]=0.018373009088096026;
p.buf[2156 as i32]=-0.013724718495951143;
p.buf[2157 as i32]=-0.0502189777710131;
p.buf[2158 as i32]=-0.013684261199546462;
p.buf[2159 as i32]=0.11800866952270013;
p.buf[2160 as i32]=-0.06810659760487979;
p.buf[2161 as i32]=0.018291984786994533;
p.buf[2162 as i32]=0.01821633572517993;
p.buf[2163 as i32]=-0.08612053747727681;
p.buf[2164 as i32]=0.04818963837814445;
p.buf[2165 as i32]=0.07819357207696055;
p.buf[2166 as i32]=0.09454297020684126;
p.buf[2167 as i32]=0.025654687193159956;
p.buf[2168 as i32]=-0.059425887677136996;
p.buf[2169 as i32]=-0.050293251129861466;
p.buf[2170 as i32]=0.02067491197657661;
p.buf[2171 as i32]=-0.055860959251662366;
p.buf[2172 as i32]=0.03279838455551771;
p.buf[2173 as i32]=0.00019939675087499555;
p.buf[2174 as i32]=-0.027445861348254195;
p.buf[2175 as i32]=0.06337733637649932;
p.buf[2176 as i32]=-0.08307368996151691;
p.buf[2177 as i32]=-0.05002371670830301;
p.buf[2178 as i32]=0.09274544904253312;
p.buf[2179 as i32]=-0.00034840062882212725;
p.buf[2180 as i32]=-0.07226577411417226;
p.buf[2181 as i32]=-0.0908822254145721;
p.buf[2182 as i32]=0.017312710822661028;
p.buf[2183 as i32]=0.04374109508279244;
p.buf[2184 as i32]=-0.09596367721394722;
p.buf[2185 as i32]=-0.03325965711756917;
p.buf[2186 as i32]=-0.05342530320175452;
p.buf[2187 as i32]=-0.006160609696885873;
p.buf[2188 as i32]=-0.08552078321677944;
p.buf[2189 as i32]=0.02687948391956045;
p.buf[2190 as i32]=-0.010289320436342444;
p.buf[2191 as i32]=-0.0544443235706826;
p.buf[2192 as i32]=0.007757028012028548;
p.buf[2193 as i32]=0.02812831150027763;
p.buf[2194 as i32]=-0.04396016310809804;
p.buf[2195 as i32]=-0.008012332799972398;
p.buf[2196 as i32]=0.0009681277084392025;
p.buf[2197 as i32]=-0.008188310216220122;
p.buf[2198 as i32]=0.01576106665678592;
p.buf[2199 as i32]=-0.022107188024295437;
p.buf[2200 as i32]=0.039565196338313964;
p.buf[2201 as i32]=-0.016796577002215755;
p.buf[2202 as i32]=-0.01315780512455721;
p.buf[2203 as i32]=0.014100606308528574;
p.buf[2204 as i32]=-0.02746375599751339;
p.buf[2205 as i32]=0.019652308288045865;
p.buf[2206 as i32]=0.01803392177323401;
p.buf[2207 as i32]=0.017074676704494543;
p.buf[2208 as i32]=0.027937368172139335;
p.buf[2209 as i32]=0.029594422416102883;
p.buf[2210 as i32]=-0.001836156123789076;
p.buf[2211 as i32]=0.08609327581698285;
p.buf[2212 as i32]=-0.0020369596558539095;
p.buf[2213 as i32]=0.08975227598858725;
p.buf[2214 as i32]=0.044817401778811924;
p.buf[2215 as i32]=0.01387383154467487;
p.buf[2216 as i32]=-0.01743224582109143;
p.buf[2217 as i32]=0.0790232950382373;
p.buf[2218 as i32]=-0.021720647088316825;
p.buf[2219 as i32]=0.07732724611809479;
p.buf[2220 as i32]=-0.05642941708444208;
p.buf[2221 as i32]=0.039810737583622545;
p.buf[2222 as i32]=0.09071509444806047;
p.buf[2223 as i32]=0.022501618431843097;
p.buf[2224 as i32]=-0.03198565044959982;
p.buf[2225 as i32]=-0.02978686476383612;
p.buf[2226 as i32]=-0.129187791853453;
p.buf[2227 as i32]=-0.08785979480668718;
p.buf[2228 as i32]=-0.08451004421640333;
p.buf[2229 as i32]=0.0018170029186015458;
p.buf[2230 as i32]=0.08455732529452627;
p.buf[2231 as i32]=0.0027265668320727433;
p.buf[2232 as i32]=0.05478406406247281;
p.buf[2233 as i32]=-0.003585127200944948;
p.buf[2234 as i32]=-0.07541386455858083;
p.buf[2235 as i32]=0.09750859464221179;
p.buf[2236 as i32]=-0.05196745900501111;
p.buf[2237 as i32]=0.03854522465420736;
p.buf[2238 as i32]=0.11216560563883145;
p.buf[2239 as i32]=0.0726230385014938;
p.buf[2240 as i32]=0.031968134429469414;
p.buf[2241 as i32]=-0.04194329909769005;
p.buf[2242 as i32]=0.06844958799442814;
p.buf[2243 as i32]=0.05169748846313095;
p.buf[2244 as i32]=-0.005990174748995217;
p.buf[2245 as i32]=-0.02909627848260439;
p.buf[2246 as i32]=-0.08282256181417166;
p.buf[2247 as i32]=-0.027163201355244967;
p.buf[2248 as i32]=-0.02353918336855387;
p.buf[2249 as i32]=0.07724443556621938;
p.buf[2250 as i32]=-0.041215658363683676;
p.buf[2251 as i32]=0.07291225080853239;
p.buf[2252 as i32]=0.06992699074746238;
p.buf[2253 as i32]=0.08713320680843596;
p.buf[2254 as i32]=0.0014547233918036427;
p.buf[2255 as i32]=-0.07719273770757779;
p.buf[2256 as i32]=0.030667737761582537;
p.buf[2257 as i32]=-0.00027556914593037806;
p.buf[2258 as i32]=-0.03552121201269373;
p.buf[2259 as i32]=0.03844946551522498;
p.buf[2260 as i32]=-0.058781789782879575;
p.buf[2261 as i32]=-0.04467739950990743;
p.buf[2262 as i32]=0.07784202626956782;
p.buf[2263 as i32]=0.04418795209847377;
p.buf[2264 as i32]=0.09433888810423359;
p.buf[2265 as i32]=0.01148256003407356;
p.buf[2266 as i32]=0.10843952492011391;
p.buf[2267 as i32]=0.059414964254326144;
p.buf[2268 as i32]=-0.01874583981228438;
p.buf[2269 as i32]=0.007552659856628193;
p.buf[2270 as i32]=0.00843111680282227;
p.buf[2271 as i32]=-0.028161700531650423;
p.buf[2272 as i32]=-0.08258453170182166;
p.buf[2273 as i32]=-0.036477266266366;
p.buf[2274 as i32]=0.07660082691299765;
p.buf[2275 as i32]=0.04015661777342162;
p.buf[2276 as i32]=-0.05469456045265888;
p.buf[2277 as i32]=-0.06212584301394817;
p.buf[2278 as i32]=-0.020923334495783825;
p.buf[2279 as i32]=0.042852081547631406;
p.buf[2280 as i32]=-0.021475925034861457;
p.buf[2281 as i32]=0.0752916205947111;
p.buf[2282 as i32]=0.05079700513049117;
p.buf[2283 as i32]=-0.04516259880502902;
p.buf[2284 as i32]=0.009570702455011055;
p.buf[2285 as i32]=-0.009808641799050206;
p.buf[2286 as i32]=-0.0058710226899829415;
p.buf[2287 as i32]=0.06424070747214976;
p.buf[2288 as i32]=0.04696459744007259;
p.buf[2289 as i32]=0.011171968062202896;
p.buf[2290 as i32]=0.009744223520614917;
p.buf[2291 as i32]=0.08508646799070682;
p.buf[2292 as i32]=0.02870512817047997;
p.buf[2293 as i32]=0.05749237048044981;
p.buf[2294 as i32]=-0.0864073975511388;
p.buf[2295 as i32]=-0.072054226533805;
p.buf[2296 as i32]=0.05761450541892524;
p.buf[2297 as i32]=0.021375135437313477;
p.buf[2298 as i32]=0.055134667405958744;
p.buf[2299 as i32]=-0.022031633494536792;
p.buf[2300 as i32]=-0.07420097151752544;
p.buf[2301 as i32]=0.06732285288021458;
p.buf[2302 as i32]=-0.052788728391352055;
p.buf[2303 as i32]=-0.10817720625460309;
p.buf[2304 as i32]=0.01727511838842935;
p.buf[2305 as i32]=-0.08692283129270387;
p.buf[2306 as i32]=0.06657533800486817;
p.buf[2307 as i32]=-0.007893464476663831;
p.buf[2308 as i32]=0.09503616590586796;
p.buf[2309 as i32]=0.05218382096843006;
p.buf[2310 as i32]=-0.04701503220305839;
p.buf[2311 as i32]=-0.0905540048740643;
p.buf[2312 as i32]=-0.07237245726047642;
p.buf[2313 as i32]=0.08557996450915105;
p.buf[2314 as i32]=-0.002607033371566374;
p.buf[2315 as i32]=0.07477200234238658;
p.buf[2316 as i32]=-0.0799571440839813;
p.buf[2317 as i32]=0.019979866786088735;
p.buf[2318 as i32]=-0.008193279346427189;
p.buf[2319 as i32]=-0.08371234717128566;
p.buf[2320 as i32]=0.04041138736479661;
p.buf[2321 as i32]=0.0749755544201227;
p.buf[2322 as i32]=0.07056353006571654;
p.buf[2323 as i32]=-0.05530293033706895;
p.buf[2324 as i32]=-0.07580315752034195;
p.buf[2325 as i32]=-0.08880361751015009;
p.buf[2326 as i32]=0.06152579210905761;
p.buf[2327 as i32]=0.016190162149962162;
p.buf[2328 as i32]=0.0672110057208215;
p.buf[2329 as i32]=0.08559975647938349;
p.buf[2330 as i32]=-0.047299370998432684;
p.buf[2331 as i32]=0.03493299148737451;
p.buf[2332 as i32]=-0.046000399395022915;
p.buf[2333 as i32]=0.08962871743092804;
p.buf[2334 as i32]=0.06339628991856242;
p.buf[2335 as i32]=-0.08545856262754477;
p.buf[2336 as i32]=0.05742047991765272;
p.buf[2337 as i32]=0.05050869730381093;
p.buf[2338 as i32]=-0.0980019686079693;
p.buf[2339 as i32]=-0.06569293545443;
p.buf[2340 as i32]=-0.015462919560813198;
p.buf[2341 as i32]=0.00684543635660113;
p.buf[2342 as i32]=-0.017969042014424147;
p.buf[2343 as i32]=-0.07991963266552611;
p.buf[2344 as i32]=-0.10177484826712087;
p.buf[2345 as i32]=-0.008673965487008462;
p.buf[2346 as i32]=-0.01565614274289884;
p.buf[2347 as i32]=-0.09190750973476285;
p.buf[2348 as i32]=-0.07945750003302382;
p.buf[2349 as i32]=0.07974487475036869;
p.buf[2350 as i32]=0.09488648657552463;
p.buf[2351 as i32]=0.003141179201452135;
p.buf[2352 as i32]=-0.02394376646403524;
p.buf[2353 as i32]=-0.021057904989875025;
p.buf[2354 as i32]=-0.11936816995835817;
p.buf[2355 as i32]=0.0023421686070745767;
p.buf[2356 as i32]=0.008122117541692715;
p.buf[2357 as i32]=-0.08529526348115618;
p.buf[2358 as i32]=-0.11071040088699784;
p.buf[2359 as i32]=-0.060491282824197044;
p.buf[2360 as i32]=0.10099655651542494;
p.buf[2361 as i32]=0.012346618186384889;
p.buf[2362 as i32]=-0.049681966211311684;
p.buf[2363 as i32]=0.022158429593780622;
p.buf[2364 as i32]=-0.0910849854576239;
p.buf[2365 as i32]=-0.08305298453491945;
p.buf[2366 as i32]=0.10804430960371292;
p.buf[2367 as i32]=0.06192636796417632;
p.buf[2368 as i32]=0.08195865328186996;
p.buf[2369 as i32]=0.09428924849390928;
p.buf[2370 as i32]=-0.051915503429974585;
p.buf[2371 as i32]=-0.03022383399747556;
p.buf[2372 as i32]=0.09662166435841683;
p.buf[2373 as i32]=-0.06841704341792025;
p.buf[2374 as i32]=0.0556346023203588;
p.buf[2375 as i32]=0.09929620159157011;
p.buf[2376 as i32]=-0.032063223255237125;
p.buf[2377 as i32]=0.060175277973586946;
p.buf[2378 as i32]=0.02234495571451286;
p.buf[2379 as i32]=0.0545410934415884;
p.buf[2380 as i32]=0.03684770811272645;
p.buf[2381 as i32]=0.03323550776984984;
p.buf[2382 as i32]=0.08396015420123201;
p.buf[2383 as i32]=-0.07822311895433604;
p.buf[2384 as i32]=0.1146705417186404;
p.buf[2385 as i32]=0.008290381764100943;
p.buf[2386 as i32]=-0.08617802814935364;
p.buf[2387 as i32]=0.08075373310816464;
p.buf[2388 as i32]=-0.015031153305523041;
p.buf[2389 as i32]=-0.0967572078581339;
p.buf[2390 as i32]=0.02463297411589644;
p.buf[2391 as i32]=-0.016812102105157795;
p.buf[2392 as i32]=0.10202158973503958;
p.buf[2393 as i32]=0.07350455789482489;
p.buf[2394 as i32]=0.013737075648397873;
p.buf[2395 as i32]=-0.034059335710616936;
p.buf[2396 as i32]=-0.0391717651552819;
p.buf[2397 as i32]=0.0843569072485142;
p.buf[2398 as i32]=0.05262406983197178;
p.buf[2399 as i32]=0.05034069692693847;
p.buf[2400 as i32]=0.04741594124348197;
p.buf[2401 as i32]=-0.09063715393687893;
p.buf[2402 as i32]=-0.046293547487649744;
p.buf[2403 as i32]=0.0488432465241014;
p.buf[2404 as i32]=-0.07246626598752315;
p.buf[2405 as i32]=-0.04304218536346725;
p.buf[2406 as i32]=0.009375535365056085;
p.buf[2407 as i32]=-0.062445723437224196;
p.buf[2408 as i32]=0.0052082342310643985;
p.buf[2409 as i32]=0.02953202137414485;
p.buf[2410 as i32]=0.01822590800543604;
p.buf[2411 as i32]=-0.038603919960420285;
p.buf[2412 as i32]=-0.08349101792472953;
p.buf[2413 as i32]=0.013470539600629935;
p.buf[2414 as i32]=-0.03541254036118802;
p.buf[2415 as i32]=-0.07121966678017305;
p.buf[2416 as i32]=-0.008145351955319754;
p.buf[2417 as i32]=-0.05443293558055855;
p.buf[2418 as i32]=-0.007421177632410043;
p.buf[2419 as i32]=0.06287185683282585;
p.buf[2420 as i32]=0.014804062347645454;
p.buf[2421 as i32]=-0.0748971175750138;
p.buf[2422 as i32]=-0.07630843137157926;
p.buf[2423 as i32]=-0.03668755878338785;
p.buf[2424 as i32]=-0.1045540987222971;
p.buf[2425 as i32]=0.10583386936064744;
p.buf[2426 as i32]=0.013910688770126875;
p.buf[2427 as i32]=-0.04089472387480607;
p.buf[2428 as i32]=0.09361948898644815;
p.buf[2429 as i32]=-0.10916327658208008;
p.buf[2430 as i32]=-0.06895322189127534;
p.buf[2431 as i32]=-0.012533727521740513;
p.buf[2432 as i32]=-0.001680431932848712;
p.buf[2433 as i32]=0.029340212098856254;
p.buf[2434 as i32]=-0.07629552692193219;
p.buf[2435 as i32]=0.023336665167487242;
p.buf[2436 as i32]=-0.04683620433979267;
p.buf[2437 as i32]=0.03159069098570218;
p.buf[2438 as i32]=0.0941786817135808;
p.buf[2439 as i32]=0.0011867886203240077;
p.buf[2440 as i32]=0.05397607954184695;
p.buf[2441 as i32]=-0.011995631524432024;
p.buf[2442 as i32]=0.08675800231417936;
p.buf[2443 as i32]=-0.07189992583798613;
p.buf[2444 as i32]=-0.04963084643409631;
p.buf[2445 as i32]=-0.05598859354046924;
p.buf[2446 as i32]=0.008360940228343376;
p.buf[2447 as i32]=-0.0722373567571694;
p.buf[2448 as i32]=0.013692558966463372;
p.buf[2449 as i32]=-0.04363917110578854;
p.buf[2450 as i32]=0.13356879095138469;
p.buf[2451 as i32]=-0.06790004423434849;
p.buf[2452 as i32]=0.004200737586575379;
p.buf[2453 as i32]=0.028994507536031874;
p.buf[2454 as i32]=0.010952048602792532;
p.buf[2455 as i32]=0.0729444229665423;
p.buf[2456 as i32]=-0.05026893574224626;
p.buf[2457 as i32]=0.025765054698697026;
p.buf[2458 as i32]=-0.11296581829812362;
p.buf[2459 as i32]=0.08969918203538964;
p.buf[2460 as i32]=0.06169047414509487;
p.buf[2461 as i32]=-0.0975612136581092;
p.buf[2462 as i32]=0.04727953434555484;
p.buf[2463 as i32]=0.059416635254590816;
p.buf[2464 as i32]=-0.052593613861550516;
p.buf[2465 as i32]=0.14742155079522237;
p.buf[2466 as i32]=-0.03361817519391716;
p.buf[2467 as i32]=0.11743320832268071;
p.buf[2468 as i32]=-0.11304286723730618;
p.buf[2469 as i32]=0.06960121185474093;
p.buf[2470 as i32]=-0.008520267055181057;
p.buf[2471 as i32]=0.02223975224024914;
p.buf[2472 as i32]=0.02878514747099272;
p.buf[2473 as i32]=0.13886111219275157;
p.buf[2474 as i32]=0.05046653454150219;
p.buf[2475 as i32]=0.008674392248511034;
p.buf[2476 as i32]=-0.06621590900003664;
p.buf[2477 as i32]=-0.10323871367213652;
p.buf[2478 as i32]=-0.038064844342079907;
p.buf[2479 as i32]=-0.1681885193044428;
p.buf[2480 as i32]=1.0037075979672108;
p.buf[2481 as i32]=0.9980943620102238;
p.buf[2482 as i32]=0.9981322548527501;
p.buf[2483 as i32]=1.0024966946527998;
p.buf[2484 as i32]=1.0014627733305645;
p.buf[2485 as i32]=1.005112590088242;
p.buf[2486 as i32]=0.9994393305525127;
p.buf[2487 as i32]=1.000010910269492;
p.buf[2488 as i32]=1.002045218813155;
p.buf[2489 as i32]=0.9943181942956214;
p.buf[2490 as i32]=0.9959456868124419;
p.buf[2491 as i32]=0.9973093049673449;
p.buf[2492 as i32]=1.0016281404589342;
p.buf[2493 as i32]=0.9996540660149966;
p.buf[2494 as i32]=0.9979415579627928;
p.buf[2495 as i32]=0.9954489457254954;
p.buf[2496 as i32]=-0.005077950765491799;
p.buf[2497 as i32]=-0.000599151215079611;
p.buf[2498 as i32]=5.741780274454622e-05;
p.buf[2499 as i32]=0.002148097151960874;
p.buf[2500 as i32]=-0.00223170554139229;
p.buf[2501 as i32]=0.0001192244367650682;
p.buf[2502 as i32]=0.004630018537900603;
p.buf[2503 as i32]=0.0017365749551822391;
p.buf[2504 as i32]=-0.0013951090786402634;
p.buf[2505 as i32]=0.006473661234974956;
p.buf[2506 as i32]=-0.0018862999916077314;
p.buf[2507 as i32]=-0.0020862867392969914;
p.buf[2508 as i32]=-0.0015187890960873865;
p.buf[2509 as i32]=0.0018097591085925646;
p.buf[2510 as i32]=9.550823616540776e-06;
p.buf[2511 as i32]=-0.004390411445076773;
p.buf[2512 as i32]=-0.09365881861569535;
p.buf[2513 as i32]=-0.07493757480662518;
p.buf[2514 as i32]=-0.002655062780503882;
p.buf[2515 as i32]=0.06854087014147477;
p.buf[2516 as i32]=-0.06241531654460848;
p.buf[2517 as i32]=0.0552491034689748;
p.buf[2518 as i32]=0.07589621418820612;
p.buf[2519 as i32]=-0.051545026707459675;
p.buf[2520 as i32]=0.0007870892376336382;
p.buf[2521 as i32]=0.07885275609288388;
p.buf[2522 as i32]=-0.051909962091037175;
p.buf[2523 as i32]=-0.0019668133033593094;
p.buf[2524 as i32]=-0.049672506398288074;
p.buf[2525 as i32]=0.027897027684193478;
p.buf[2526 as i32]=-0.04635151339099708;
p.buf[2527 as i32]=-0.03288250059410554;
p.buf[2528 as i32]=-0.08883520884939958;
p.buf[2529 as i32]=-0.046646972748562526;
p.buf[2530 as i32]=-0.05322688882866124;
p.buf[2531 as i32]=-0.018337496667271403;
p.buf[2532 as i32]=-0.04654172008610427;
p.buf[2533 as i32]=-0.004899085990084198;
p.buf[2534 as i32]=0.0916063117578636;
p.buf[2535 as i32]=-0.1040748407331396;
p.buf[2536 as i32]=0.10646948187579015;
p.buf[2537 as i32]=-0.07273843199870673;
p.buf[2538 as i32]=-0.08675206846542699;
p.buf[2539 as i32]=0.039368840599664785;
p.buf[2540 as i32]=-0.04522901491917435;
p.buf[2541 as i32]=-0.07736896952857786;
p.buf[2542 as i32]=0.07007319587785434;
p.buf[2543 as i32]=-0.0836927142126001;
p.buf[2544 as i32]=-0.019448205369624466;
p.buf[2545 as i32]=-0.02239974430388718;
p.buf[2546 as i32]=-0.018781848711319174;
p.buf[2547 as i32]=0.06029636597120447;
p.buf[2548 as i32]=-0.04753445803165893;
p.buf[2549 as i32]=-0.021388047398530074;
p.buf[2550 as i32]=-0.08572071500400825;
p.buf[2551 as i32]=-0.011577656968539856;
p.buf[2552 as i32]=0.10573141960920507;
p.buf[2553 as i32]=-0.0786334575416798;
p.buf[2554 as i32]=-0.03106136088281757;
p.buf[2555 as i32]=-0.061192485930879933;
p.buf[2556 as i32]=0.04325061067670108;
p.buf[2557 as i32]=-0.06758760602862297;
p.buf[2558 as i32]=-0.07602205440500719;
p.buf[2559 as i32]=0.05822119341711105;
p.buf[2560 as i32]=0.06311465032113249;
p.buf[2561 as i32]=0.002421527607301634;
p.buf[2562 as i32]=-0.002751306762084271;
p.buf[2563 as i32]=-0.03546550064805926;
p.buf[2564 as i32]=0.038471236428447755;
p.buf[2565 as i32]=-0.015239826057018369;
p.buf[2566 as i32]=-0.0604209810061578;
p.buf[2567 as i32]=0.07645316587305616;
p.buf[2568 as i32]=0.07503562702254969;
p.buf[2569 as i32]=0.08859390192813366;
p.buf[2570 as i32]=0.06975943433218725;
p.buf[2571 as i32]=0.04957231356782417;
p.buf[2572 as i32]=-0.08585504037337084;
p.buf[2573 as i32]=-0.019514051143325346;
p.buf[2574 as i32]=0.07631673063244716;
p.buf[2575 as i32]=-0.026603186020791484;
p.buf[2576 as i32]=0.06359926867992004;
p.buf[2577 as i32]=0.11002652376225448;
p.buf[2578 as i32]=0.06619241363783714;
p.buf[2579 as i32]=0.011627926206871657;
p.buf[2580 as i32]=0.016376639714061003;
p.buf[2581 as i32]=-0.0814190821493123;
p.buf[2582 as i32]=0.08620583518413234;
p.buf[2583 as i32]=0.05906604322658342;
p.buf[2584 as i32]=0.03212887679599227;
p.buf[2585 as i32]=-0.04041215472598339;
p.buf[2586 as i32]=-0.0644455616527131;
p.buf[2587 as i32]=-0.09328992212003188;
p.buf[2588 as i32]=-0.010937358573924211;
p.buf[2589 as i32]=-0.07613616511603911;
p.buf[2590 as i32]=0.035158733163812975;
p.buf[2591 as i32]=0.0879114548876082;
p.buf[2592 as i32]=-0.07679895151626864;
p.buf[2593 as i32]=-0.07628033308595782;
p.buf[2594 as i32]=-0.056161931508616196;
p.buf[2595 as i32]=-0.033351712965731944;
p.buf[2596 as i32]=0.059236777479956856;
p.buf[2597 as i32]=-0.02083862864309981;
p.buf[2598 as i32]=0.09169933655082879;
p.buf[2599 as i32]=-0.0536718624950489;
p.buf[2600 as i32]=-0.008188819088643573;
p.buf[2601 as i32]=0.06558393364343519;
p.buf[2602 as i32]=-0.016850662628843657;
p.buf[2603 as i32]=-0.0032055569328993602;
p.buf[2604 as i32]=-0.09675366204799896;
p.buf[2605 as i32]=0.06739934599128573;
p.buf[2606 as i32]=-0.025194227206540108;
p.buf[2607 as i32]=0.05906748173018598;
p.buf[2608 as i32]=0.01132315549211679;
p.buf[2609 as i32]=-0.06335853960816168;
p.buf[2610 as i32]=0.026434008810728063;
p.buf[2611 as i32]=0.04532905755003684;
p.buf[2612 as i32]=0.10138370845685926;
p.buf[2613 as i32]=-0.06290183015960486;
p.buf[2614 as i32]=-0.015205353033742312;
p.buf[2615 as i32]=-0.08338358948827893;
p.buf[2616 as i32]=0.02815583965037241;
p.buf[2617 as i32]=0.0819778535665545;
p.buf[2618 as i32]=-0.018774156444915244;
p.buf[2619 as i32]=0.06708897238920325;
p.buf[2620 as i32]=0.043959813028683556;
p.buf[2621 as i32]=-0.07068959952121666;
p.buf[2622 as i32]=-0.03594014583519945;
p.buf[2623 as i32]=-0.007471226486424117;
p.buf[2624 as i32]=0.025044297517967447;
p.buf[2625 as i32]=-0.06866150147835026;
p.buf[2626 as i32]=-0.003807761652494128;
p.buf[2627 as i32]=0.06166926279565955;
p.buf[2628 as i32]=0.04174308027597719;
p.buf[2629 as i32]=0.06056222913494708;
p.buf[2630 as i32]=-0.09000961526070846;
p.buf[2631 as i32]=0.008111736276105013;
p.buf[2632 as i32]=0.02767244730608889;
p.buf[2633 as i32]=-0.0759974773666166;
p.buf[2634 as i32]=-0.04145291824328124;
p.buf[2635 as i32]=0.03948853946732538;
p.buf[2636 as i32]=0.0579273364219524;
p.buf[2637 as i32]=0.030717667762149334;
p.buf[2638 as i32]=-0.07216550945132577;
p.buf[2639 as i32]=-0.04403518988579453;
p.buf[2640 as i32]=0.019793668948388386;
p.buf[2641 as i32]=-0.04218854368458527;
p.buf[2642 as i32]=0.090385465038828;
p.buf[2643 as i32]=0.01271929143257172;
p.buf[2644 as i32]=-0.009421725062263936;
p.buf[2645 as i32]=-0.08476354776818541;
p.buf[2646 as i32]=-0.08717264935006071;
p.buf[2647 as i32]=-0.02199018037145185;
p.buf[2648 as i32]=0.06369751861873556;
p.buf[2649 as i32]=-0.07313297940778214;
p.buf[2650 as i32]=-0.002013138685731982;
p.buf[2651 as i32]=0.053298419728774214;
p.buf[2652 as i32]=-0.021495866869241976;
p.buf[2653 as i32]=0.07791645315923416;
p.buf[2654 as i32]=-0.012398393489880635;
p.buf[2655 as i32]=-0.016341023394520218;
p.buf[2656 as i32]=0.011207891035336945;
p.buf[2657 as i32]=-0.051023002919708405;
p.buf[2658 as i32]=-0.008339773479023456;
p.buf[2659 as i32]=0.05732548066662712;
p.buf[2660 as i32]=0.0024783771626374503;
p.buf[2661 as i32]=-0.07756060279734732;
p.buf[2662 as i32]=0.09606119004690604;
p.buf[2663 as i32]=-0.06166868550434975;
p.buf[2664 as i32]=-0.08175868303011581;
p.buf[2665 as i32]=-0.015710855297354557;
p.buf[2666 as i32]=0.026719479255333498;
p.buf[2667 as i32]=-0.09027740795408312;
p.buf[2668 as i32]=-0.07337081913644233;
p.buf[2669 as i32]=-0.0905796750955198;
p.buf[2670 as i32]=0.02321567750859224;
p.buf[2671 as i32]=0.00246624649547256;
p.buf[2672 as i32]=0.030310721440562086;
p.buf[2673 as i32]=0.010867767625479753;
p.buf[2674 as i32]=-0.09574825540563514;
p.buf[2675 as i32]=0.06226836208196278;
p.buf[2676 as i32]=-0.06172583046709229;
p.buf[2677 as i32]=0.00989731196014059;
p.buf[2678 as i32]=-0.00010509523039946246;
p.buf[2679 as i32]=0.006408247624829839;
p.buf[2680 as i32]=-0.021601614986629204;
p.buf[2681 as i32]=-0.015856636047104553;
p.buf[2682 as i32]=-0.07179384591834842;
p.buf[2683 as i32]=0.017800805305834375;
p.buf[2684 as i32]=-0.0675837287513925;
p.buf[2685 as i32]=-0.08219429938379574;
p.buf[2686 as i32]=-0.004347195420238724;
p.buf[2687 as i32]=-0.0358917186234092;
p.buf[2688 as i32]=0.06591811661555909;
p.buf[2689 as i32]=0.07918362090357589;
p.buf[2690 as i32]=0.04593113826728479;
p.buf[2691 as i32]=0.022250956797608357;
p.buf[2692 as i32]=-0.08889420355635777;
p.buf[2693 as i32]=-0.0339959230751774;
p.buf[2694 as i32]=-0.08864347398412306;
p.buf[2695 as i32]=0.08746700600804275;
p.buf[2696 as i32]=0.07146032017230045;
p.buf[2697 as i32]=0.0880103391719827;
p.buf[2698 as i32]=0.03662236603441213;
p.buf[2699 as i32]=-0.03199739798335855;
p.buf[2700 as i32]=0.008994810863349698;
p.buf[2701 as i32]=-0.011744247639568514;
p.buf[2702 as i32]=0.012659164362552086;
p.buf[2703 as i32]=-0.018455291608977402;
p.buf[2704 as i32]=0.0765231242975648;
p.buf[2705 as i32]=0.039734133360838135;
p.buf[2706 as i32]=0.08656053271097683;
p.buf[2707 as i32]=-0.010963643956379504;
p.buf[2708 as i32]=-0.007205853398515742;
p.buf[2709 as i32]=-0.05328672764999005;
p.buf[2710 as i32]=0.037979559100280086;
p.buf[2711 as i32]=-0.00736882463750642;
p.buf[2712 as i32]=-0.03620851808174555;
p.buf[2713 as i32]=0.01424793560205395;
p.buf[2714 as i32]=-0.031428246611011845;
p.buf[2715 as i32]=-0.06311558027660809;
p.buf[2716 as i32]=-0.07690524206831285;
p.buf[2717 as i32]=-0.10114546287310772;
p.buf[2718 as i32]=-0.06890186168737585;
p.buf[2719 as i32]=-0.06735938562352342;
p.buf[2720 as i32]=0.0965199194446048;
p.buf[2721 as i32]=0.041302734565416034;
p.buf[2722 as i32]=0.00725703767349337;
p.buf[2723 as i32]=-0.09357862351586015;
p.buf[2724 as i32]=-0.07331707051484006;
p.buf[2725 as i32]=-0.06316609397729535;
p.buf[2726 as i32]=-0.0028853994214193997;
p.buf[2727 as i32]=0.05314678994406266;
p.buf[2728 as i32]=0.04138615744121146;
p.buf[2729 as i32]=0.029941552689572333;
p.buf[2730 as i32]=-0.07664454461086058;
p.buf[2731 as i32]=0.06509435976994243;
p.buf[2732 as i32]=-0.024556494236506854;
p.buf[2733 as i32]=0.051238219533060535;
p.buf[2734 as i32]=-0.07481237919950534;
p.buf[2735 as i32]=0.03882912175417992;
p.buf[2736 as i32]=0.10036507547479304;
p.buf[2737 as i32]=0.0391967683378998;
p.buf[2738 as i32]=0.024917081202689016;
p.buf[2739 as i32]=-0.06600978566507672;
p.buf[2740 as i32]=0.02666362988067587;
p.buf[2741 as i32]=-0.010342857576679763;
p.buf[2742 as i32]=0.08848906396786861;
p.buf[2743 as i32]=-0.05954909307430726;
p.buf[2744 as i32]=-0.05534022000494389;
p.buf[2745 as i32]=0.0314143936274266;
p.buf[2746 as i32]=-0.029837912230409085;
p.buf[2747 as i32]=-0.020295276989659407;
p.buf[2748 as i32]=0.047363935404901115;
p.buf[2749 as i32]=0.07602322401254477;
p.buf[2750 as i32]=0.05648261580198742;
p.buf[2751 as i32]=0.0310717250794976;
p.buf[2752 as i32]=0.09064325585787324;
p.buf[2753 as i32]=-0.05428017290600699;
p.buf[2754 as i32]=0.07546951753678834;
p.buf[2755 as i32]=0.03039026631975917;
p.buf[2756 as i32]=0.04618535933272071;
p.buf[2757 as i32]=-0.06840435539224762;
p.buf[2758 as i32]=0.01206991451147385;
p.buf[2759 as i32]=-0.046303139680700274;
p.buf[2760 as i32]=0.10128224312058079;
p.buf[2761 as i32]=0.0406538624470104;
p.buf[2762 as i32]=0.09335762120428336;
p.buf[2763 as i32]=-0.0011800200361526206;
p.buf[2764 as i32]=-0.021771163668031383;
p.buf[2765 as i32]=0.040521216875157424;
p.buf[2766 as i32]=-0.051116711896855044;
p.buf[2767 as i32]=-0.0733996165027124;
p.buf[2768 as i32]=-0.03833132432839339;
p.buf[2769 as i32]=-0.02101559440491025;
p.buf[2770 as i32]=0.02707325110418381;
p.buf[2771 as i32]=-0.08144495993859249;
p.buf[2772 as i32]=0.062303192887768234;
p.buf[2773 as i32]=0.01410294670088922;
p.buf[2774 as i32]=-0.017504940624416494;
p.buf[2775 as i32]=-0.011553969298978704;
p.buf[2776 as i32]=-0.05421620493822808;
p.buf[2777 as i32]=0.0738694581103054;
p.buf[2778 as i32]=0.09535696501819253;
p.buf[2779 as i32]=-0.06246993732934083;
p.buf[2780 as i32]=0.030170191312653395;
p.buf[2781 as i32]=-0.04891016292078796;
p.buf[2782 as i32]=0.04639263293058334;
p.buf[2783 as i32]=-0.003011515691594987;
p.buf[2784 as i32]=0.0010925063911828923;
p.buf[2785 as i32]=-0.05876642053494955;
p.buf[2786 as i32]=0.02956158237492872;
p.buf[2787 as i32]=-0.09755660498700512;
p.buf[2788 as i32]=-0.021649983301965287;
p.buf[2789 as i32]=0.03231328788627631;
p.buf[2790 as i32]=0.07793374761242368;
p.buf[2791 as i32]=0.047977012647506104;
p.buf[2792 as i32]=0.02456400113522211;
p.buf[2793 as i32]=-0.05757285432153744;
p.buf[2794 as i32]=-0.0011508128018291063;
p.buf[2795 as i32]=0.0057102059102585485;
p.buf[2796 as i32]=0.023865761941650968;
p.buf[2797 as i32]=-0.0015845665999150937;
p.buf[2798 as i32]=-0.013835375495678471;
p.buf[2799 as i32]=-0.01911663243073706;
p.buf[2800 as i32]=0.08517009751116734;
p.buf[2801 as i32]=-0.08493198321935386;
p.buf[2802 as i32]=0.06871084897290307;
p.buf[2803 as i32]=0.03671734309507779;
p.buf[2804 as i32]=0.07594385550980717;
p.buf[2805 as i32]=-0.0807741946177884;
p.buf[2806 as i32]=0.044789428857181325;
p.buf[2807 as i32]=-0.09827139459038514;
p.buf[2808 as i32]=0.09212453724386119;
p.buf[2809 as i32]=0.024680197633788335;
p.buf[2810 as i32]=-0.0821742797377634;
p.buf[2811 as i32]=-0.08778550426874727;
p.buf[2812 as i32]=-0.008643586413599351;
p.buf[2813 as i32]=0.06311463144356226;
p.buf[2814 as i32]=0.07464190125233305;
p.buf[2815 as i32]=-0.019296861110572924;
p.buf[2816 as i32]=0.04782897318440606;
p.buf[2817 as i32]=0.03485236889615198;
p.buf[2818 as i32]=0.0017234016504164547;
p.buf[2819 as i32]=0.028825152438023444;
p.buf[2820 as i32]=0.028763382489185262;
p.buf[2821 as i32]=-0.04022534970084113;
p.buf[2822 as i32]=-0.006711840640286808;
p.buf[2823 as i32]=0.014546035841987834;
p.buf[2824 as i32]=-0.07343264232496367;
p.buf[2825 as i32]=-0.010164502523448526;
p.buf[2826 as i32]=0.04338333625320961;
p.buf[2827 as i32]=0.074459102425645;
p.buf[2828 as i32]=-0.024987501616930884;
p.buf[2829 as i32]=-0.03563384997661697;
p.buf[2830 as i32]=-0.08679967662619914;
p.buf[2831 as i32]=-0.07559055225515549;
p.buf[2832 as i32]=-0.056851638620242506;
p.buf[2833 as i32]=0.06944706763281448;
p.buf[2834 as i32]=-0.05157527377910136;
p.buf[2835 as i32]=0.09245009300745737;
p.buf[2836 as i32]=-0.07022794025625159;
p.buf[2837 as i32]=0.0622964833114613;
p.buf[2838 as i32]=0.0645198730522079;
p.buf[2839 as i32]=0.03925388976183485;
p.buf[2840 as i32]=0.07488751517510932;
p.buf[2841 as i32]=0.007224144397606173;
p.buf[2842 as i32]=-0.05196714206125618;
p.buf[2843 as i32]=-0.07772666176896961;
p.buf[2844 as i32]=0.09970913918823462;
p.buf[2845 as i32]=0.017177920475990874;
p.buf[2846 as i32]=-0.08484006756947808;
p.buf[2847 as i32]=-0.09163858997944252;
p.buf[2848 as i32]=0.03737150838993429;
p.buf[2849 as i32]=0.036830086180354986;
p.buf[2850 as i32]=-0.05096558484731129;
p.buf[2851 as i32]=-0.08541768637533989;
p.buf[2852 as i32]=-0.06702672769799883;
p.buf[2853 as i32]=0.09459154102159885;
p.buf[2854 as i32]=0.04225832244606396;
p.buf[2855 as i32]=0.06285963026156453;
p.buf[2856 as i32]=0.03507496006870989;
p.buf[2857 as i32]=0.026848383447356718;
p.buf[2858 as i32]=-0.043684488510476155;
p.buf[2859 as i32]=0.023403217551601962;
p.buf[2860 as i32]=-0.09970851758385282;
p.buf[2861 as i32]=-0.07908934455093548;
p.buf[2862 as i32]=-0.05981230025200302;
p.buf[2863 as i32]=-0.0800178062539157;
p.buf[2864 as i32]=-0.02209417156227049;
p.buf[2865 as i32]=-0.001499912490660262;
p.buf[2866 as i32]=0.014188095570044013;
p.buf[2867 as i32]=0.002760546458574994;
p.buf[2868 as i32]=-0.04739571586358205;
p.buf[2869 as i32]=0.07403417744450658;
p.buf[2870 as i32]=0.04884870849486731;
p.buf[2871 as i32]=0.012473638949506528;
p.buf[2872 as i32]=0.04440988200178005;
p.buf[2873 as i32]=0.07849180415992828;
p.buf[2874 as i32]=-0.09128310591458803;
p.buf[2875 as i32]=0.042931116250836884;
p.buf[2876 as i32]=0.04888587442261522;
p.buf[2877 as i32]=0.03639939175104798;
p.buf[2878 as i32]=0.07970876577272298;
p.buf[2879 as i32]=0.08620810162337136;
p.buf[2880 as i32]=0.04001455648400905;
p.buf[2881 as i32]=0.0645630401319798;
p.buf[2882 as i32]=-0.054591307235976966;
p.buf[2883 as i32]=0.03604231516368719;
p.buf[2884 as i32]=0.009822077645557582;
p.buf[2885 as i32]=0.09380701660861487;
p.buf[2886 as i32]=-0.047667398042058204;
p.buf[2887 as i32]=0.09502077355892918;
p.buf[2888 as i32]=0.061089825911499876;
p.buf[2889 as i32]=-0.06336128281084519;
p.buf[2890 as i32]=0.06194877839134845;
p.buf[2891 as i32]=-0.022469986150839415;
p.buf[2892 as i32]=0.039220333936198434;
p.buf[2893 as i32]=-0.03397009774884612;
p.buf[2894 as i32]=-0.10580160648014843;
p.buf[2895 as i32]=0.0478156153977782;
p.buf[2896 as i32]=-0.060991819786157586;
p.buf[2897 as i32]=0.017686412517534097;
p.buf[2898 as i32]=0.011546026105737517;
p.buf[2899 as i32]=-0.08419984541502673;
p.buf[2900 as i32]=-0.04150559377364976;
p.buf[2901 as i32]=-0.054517812162761185;
p.buf[2902 as i32]=-0.02797306375483533;
p.buf[2903 as i32]=0.08757126726634877;
p.buf[2904 as i32]=-0.08036990307551528;
p.buf[2905 as i32]=-0.07800349981443291;
p.buf[2906 as i32]=0.03607600545397951;
p.buf[2907 as i32]=0.09178317705769311;
p.buf[2908 as i32]=-0.09207654026634912;
p.buf[2909 as i32]=0.025466965202064696;
p.buf[2910 as i32]=0.07032848401281054;
p.buf[2911 as i32]=0.060363707522504695;
p.buf[2912 as i32]=0.0525112512813352;
p.buf[2913 as i32]=0.07500435357927111;
p.buf[2914 as i32]=0.010754367020211847;
p.buf[2915 as i32]=-0.0903104989812496;
p.buf[2916 as i32]=0.0658217900887755;
p.buf[2917 as i32]=-0.058731930134635506;
p.buf[2918 as i32]=-0.05495848804909959;
p.buf[2919 as i32]=-0.08971159147060809;
p.buf[2920 as i32]=-0.08853794883704556;
p.buf[2921 as i32]=-0.06801310600946286;
p.buf[2922 as i32]=-0.07322222986265954;
p.buf[2923 as i32]=0.02403028836633644;
p.buf[2924 as i32]=-0.07357777196817665;
p.buf[2925 as i32]=-0.07046609940734214;
p.buf[2926 as i32]=-0.07202169944559876;
p.buf[2927 as i32]=0.04846044646816914;
p.buf[2928 as i32]=-0.0935907288524146;
p.buf[2929 as i32]=-0.02190966033457847;
p.buf[2930 as i32]=-0.004410590356060742;
p.buf[2931 as i32]=-0.032692507296568446;
p.buf[2932 as i32]=0.07002413712105279;
p.buf[2933 as i32]=0.014351811849730528;
p.buf[2934 as i32]=0.018661940240877133;
p.buf[2935 as i32]=0.02253863763945112;
p.buf[2936 as i32]=-0.07319865961288775;
p.buf[2937 as i32]=0.09075482772787259;
p.buf[2938 as i32]=-0.014568661928855942;
p.buf[2939 as i32]=-0.09193223469447719;
p.buf[2940 as i32]=0.04539580910147419;
p.buf[2941 as i32]=0.08929045354289215;
p.buf[2942 as i32]=-0.11065786354754824;
p.buf[2943 as i32]=-0.06184315294703364;
p.buf[2944 as i32]=0.019450016822148048;
p.buf[2945 as i32]=-0.03494603201502153;
p.buf[2946 as i32]=0.023276882043176662;
p.buf[2947 as i32]=-0.028946528961777324;
p.buf[2948 as i32]=0.05720201577107667;
p.buf[2949 as i32]=0.024169362023762332;
p.buf[2950 as i32]=0.06562713474416271;
p.buf[2951 as i32]=-0.020742357542845355;
p.buf[2952 as i32]=-0.0773793390843199;
p.buf[2953 as i32]=-0.01142024948309686;
p.buf[2954 as i32]=-0.06215088813045169;
p.buf[2955 as i32]=0.05415753061610273;
p.buf[2956 as i32]=0.03825732047236021;
p.buf[2957 as i32]=0.049179019100901514;
p.buf[2958 as i32]=0.0482314325682903;
p.buf[2959 as i32]=0.028131450805369513;
p.buf[2960 as i32]=0.04980889507444526;
p.buf[2961 as i32]=0.07046078346890494;
p.buf[2962 as i32]=0.04147679812469966;
p.buf[2963 as i32]=0.09280557688285528;
p.buf[2964 as i32]=-0.07792012596055295;
p.buf[2965 as i32]=-0.049485221163099335;
p.buf[2966 as i32]=0.024692294878562608;
p.buf[2967 as i32]=-0.02399379292553355;
p.buf[2968 as i32]=8.299352021966784e-05;
p.buf[2969 as i32]=0.03965314333251304;
p.buf[2970 as i32]=-0.0896506271907459;
p.buf[2971 as i32]=-0.09601674999981095;
p.buf[2972 as i32]=0.07871599191753402;
p.buf[2973 as i32]=0.017260149591792784;
p.buf[2974 as i32]=0.08524538319209202;
p.buf[2975 as i32]=0.02122477568326115;
p.buf[2976 as i32]=-0.025630848896558436;
p.buf[2977 as i32]=0.005450932318940598;
p.buf[2978 as i32]=-0.05208552930950741;
p.buf[2979 as i32]=-0.05841679704945297;
p.buf[2980 as i32]=0.004794534435334595;
p.buf[2981 as i32]=0.06532760429137514;
p.buf[2982 as i32]=-0.09996816900588985;
p.buf[2983 as i32]=-0.08722000672604874;
p.buf[2984 as i32]=0.013707016794926146;
p.buf[2985 as i32]=-0.08626595764403971;
p.buf[2986 as i32]=-0.02964513012837791;
p.buf[2987 as i32]=0.08141909050020464;
p.buf[2988 as i32]=-0.07249627621735366;
p.buf[2989 as i32]=0.0376804408547132;
p.buf[2990 as i32]=0.06955125359345592;
p.buf[2991 as i32]=0.09253952306585234;
p.buf[2992 as i32]=0.06477310947971901;
p.buf[2993 as i32]=0.04657774873446641;
p.buf[2994 as i32]=-0.029497032810204864;
p.buf[2995 as i32]=-0.006976345809905313;
p.buf[2996 as i32]=0.06375590963507148;
p.buf[2997 as i32]=0.014921644017723387;
p.buf[2998 as i32]=-0.038470777510788465;
p.buf[2999 as i32]=0.0599809155220966;
p.buf[3000 as i32]=-0.00868959870774881;
p.buf[3001 as i32]=-0.007411288710597942;
p.buf[3002 as i32]=0.03989536998469897;
p.buf[3003 as i32]=-0.05299606989941245;
p.buf[3004 as i32]=0.06315169358731136;
p.buf[3005 as i32]=-0.02558143482112227;
p.buf[3006 as i32]=0.09017681792073966;
p.buf[3007 as i32]=0.0039200715352412175;
p.buf[3008 as i32]=0.060710834591442074;
p.buf[3009 as i32]=0.03466195736348516;
p.buf[3010 as i32]=-0.06518667296153187;
p.buf[3011 as i32]=0.0633485921914929;
p.buf[3012 as i32]=0.08265304901277348;
p.buf[3013 as i32]=0.09390833265575778;
p.buf[3014 as i32]=0.035746792828104286;
p.buf[3015 as i32]=-0.05210024144777615;
p.buf[3016 as i32]=0.01369819242993589;
p.buf[3017 as i32]=0.09810868529361133;
p.buf[3018 as i32]=9.42773693031719e-05;
p.buf[3019 as i32]=0.07176979657072273;
p.buf[3020 as i32]=-0.07581272983031491;
p.buf[3021 as i32]=-0.03805769356037248;
p.buf[3022 as i32]=-0.025452229036464644;
p.buf[3023 as i32]=-0.06911440632697628;
p.buf[3024 as i32]=0.02645692259375939;
p.buf[3025 as i32]=0.013567650614393105;
p.buf[3026 as i32]=-0.006946652598966964;
p.buf[3027 as i32]=0.000416347064328696;
p.buf[3028 as i32]=-0.00048162559325630927;
p.buf[3029 as i32]=0.0026995674447719063;
p.buf[3030 as i32]=-0.003662132863883172;
p.buf[3031 as i32]=-0.009271551630039497;
p.buf[3032 as i32]=-0.014555813001479043;
p.buf[3033 as i32]=-0.006147643528333482;
p.buf[3034 as i32]=0.0018855959814476372;
p.buf[3035 as i32]=0.012123917999819538;
p.buf[3036 as i32]=5.475901378750259e-05;
p.buf[3037 as i32]=-0.00585025247336384;
p.buf[3038 as i32]=-0.006444504353434895;
p.buf[3039 as i32]=0.0009275575752701178;
p.buf[3040 as i32]=-0.002976221528383733;
p.buf[3041 as i32]=-0.010660883614617825;
p.buf[3042 as i32]=-0.00190324129;
p.buf[3043 as i32]=0.005797116394864908;
p.buf[3044 as i32]=0.006548416494244335;
p.buf[3045 as i32]=-0.0023700077597615483;
p.buf[3046 as i32]=0.007780581850523332;
p.buf[3047 as i32]=0.0005454984141236215;
p.buf[3048 as i32]=0.010814695316258326;
p.buf[3049 as i32]=-0.0010823193991454719;
p.buf[3050 as i32]=0.010783883062198601;
p.buf[3051 as i32]=-0.00020228634624164477;
p.buf[3052 as i32]=-0.002128220290637172;
p.buf[3053 as i32]=-0.01957332340900717;
p.buf[3054 as i32]=-0.003825483463357109;
p.buf[3055 as i32]=-5.053731883113735e-05;
p.buf[3056 as i32]=0.044822260751003894;
p.buf[3057 as i32]=0.025468897435961445;
p.buf[3058 as i32]=-0.0015629842834398886;
p.buf[3059 as i32]=0.022675842811122518;
p.buf[3060 as i32]=-0.0693218072390111;
p.buf[3061 as i32]=-0.034869687168706566;
p.buf[3062 as i32]=-0.07381572450287384;
p.buf[3063 as i32]=0.06591828998836184;
p.buf[3064 as i32]=0.022062699039071005;
p.buf[3065 as i32]=0.031072078062373425;
p.buf[3066 as i32]=0.06911652103110662;
p.buf[3067 as i32]=-0.09389489494912448;
p.buf[3068 as i32]=-0.01664073157612959;
p.buf[3069 as i32]=0.06311141238461287;
p.buf[3070 as i32]=0.02790163976367739;
p.buf[3071 as i32]=-0.08153900908229654;
p.buf[3072 as i32]=0.07513676077604672;
p.buf[3073 as i32]=-0.07591951474705844;
p.buf[3074 as i32]=0.01970161846284845;
p.buf[3075 as i32]=0.02332533122529652;
p.buf[3076 as i32]=0.007206733433535569;
p.buf[3077 as i32]=-0.02407342475167406;
p.buf[3078 as i32]=0.05532674731401069;
p.buf[3079 as i32]=0.034791934960508926;
p.buf[3080 as i32]=-0.042140017244181704;
p.buf[3081 as i32]=0.050840185444581194;
p.buf[3082 as i32]=-0.0617278839975157;
p.buf[3083 as i32]=-0.030332513922274457;
p.buf[3084 as i32]=-0.08475105745832796;
p.buf[3085 as i32]=0.057255875089893805;
p.buf[3086 as i32]=0.05280533965262933;
p.buf[3087 as i32]=-0.06433207611222656;
p.buf[3088 as i32]=-0.021223604179149716;
p.buf[3089 as i32]=0.017866125271131187;
p.buf[3090 as i32]=0.0921282699318161;
p.buf[3091 as i32]=0.07374009160597296;
p.buf[3092 as i32]=-0.056792466539718395;
p.buf[3093 as i32]=-0.03339002996143025;
p.buf[3094 as i32]=-0.08437402857535274;
p.buf[3095 as i32]=0.04907146627006076;
p.buf[3096 as i32]=0.04099541581611036;
p.buf[3097 as i32]=-0.045043753922251975;
p.buf[3098 as i32]=-0.014980318972568251;
p.buf[3099 as i32]=-0.01322331075842785;
p.buf[3100 as i32]=0.0010607539837399677;
p.buf[3101 as i32]=-0.019005296737671144;
p.buf[3102 as i32]=0.04685969009551611;
p.buf[3103 as i32]=0.0363366386080147;
p.buf[3104 as i32]=-0.07239433381529502;
p.buf[3105 as i32]=0.029877219013122076;
p.buf[3106 as i32]=0.014073775314999357;
p.buf[3107 as i32]=0.10086548755758434;
p.buf[3108 as i32]=-0.031113475504964502;
p.buf[3109 as i32]=0.032063757098044106;
p.buf[3110 as i32]=-0.014271752512547288;
p.buf[3111 as i32]=-0.05063734138958948;
p.buf[3112 as i32]=0.07955886622961822;
p.buf[3113 as i32]=-0.028524915649099248;
p.buf[3114 as i32]=0.06942633718122256;
p.buf[3115 as i32]=0.024286110242830977;
p.buf[3116 as i32]=0.059991519442192505;
p.buf[3117 as i32]=-0.04382222519830325;
p.buf[3118 as i32]=-0.005755478560839221;
p.buf[3119 as i32]=-0.026501975913197303;
p.buf[3120 as i32]=-0.010462416296678576;
p.buf[3121 as i32]=0.04203120869358072;
p.buf[3122 as i32]=0.06206630022992368;
p.buf[3123 as i32]=-0.016686811513297806;
p.buf[3124 as i32]=0.08938018218102445;
p.buf[3125 as i32]=-0.08717300780900056;
p.buf[3126 as i32]=0.0060483243016859305;
p.buf[3127 as i32]=0.0669419547453203;
p.buf[3128 as i32]=0.07726169286703052;
p.buf[3129 as i32]=0.05811162775970163;
p.buf[3130 as i32]=-0.018916855950703255;
p.buf[3131 as i32]=0.0512797707373718;
p.buf[3132 as i32]=-0.018994998972033293;
p.buf[3133 as i32]=0.053225644899107326;
p.buf[3134 as i32]=0.06070348114726789;
p.buf[3135 as i32]=-0.06163500546070987;
p.buf[3136 as i32]=0.003752709707853229;
p.buf[3137 as i32]=0.008440247563975121;
p.buf[3138 as i32]=0.07579120294725779;
p.buf[3139 as i32]=0.04815272036628885;
p.buf[3140 as i32]=0.08431464694081997;
p.buf[3141 as i32]=0.10095072059741385;
p.buf[3142 as i32]=0.059748958692292686;
p.buf[3143 as i32]=-0.04229580969247971;
p.buf[3144 as i32]=-0.08128549209759707;
p.buf[3145 as i32]=-0.09060977558663495;
p.buf[3146 as i32]=-0.08801003809300322;
p.buf[3147 as i32]=-0.0035938213927522366;
p.buf[3148 as i32]=0.08443369978478425;
p.buf[3149 as i32]=0.06459660093457781;
p.buf[3150 as i32]=0.02576599283207578;
p.buf[3151 as i32]=0.030855489700952272;
p.buf[3152 as i32]=-0.028030431177709026;
p.buf[3153 as i32]=-0.08601989769530127;
p.buf[3154 as i32]=0.010466784263220725;
p.buf[3155 as i32]=-0.06557588160042245;
p.buf[3156 as i32]=0.10067238913273246;
p.buf[3157 as i32]=0.039188985613330486;
p.buf[3158 as i32]=0.013023387154945444;
p.buf[3159 as i32]=-0.05566824780745616;
p.buf[3160 as i32]=-0.06636772576407786;
p.buf[3161 as i32]=-0.08279758190844168;
p.buf[3162 as i32]=-0.02929545183984436;
p.buf[3163 as i32]=0.054476468194401426;
p.buf[3164 as i32]=-0.05263731398165594;
p.buf[3165 as i32]=0.024980074676427474;
p.buf[3166 as i32]=-0.062326964655451345;
p.buf[3167 as i32]=0.09429540055971704;
p.buf[3168 as i32]=0.019978254425218167;
p.buf[3169 as i32]=0.015905746504976163;
p.buf[3170 as i32]=-0.07544713391690495;
p.buf[3171 as i32]=-0.010243572021577526;
p.buf[3172 as i32]=-0.04620024415286099;
p.buf[3173 as i32]=0.009289193077314196;
p.buf[3174 as i32]=-0.020440986867812608;
p.buf[3175 as i32]=0.036659313551486425;
p.buf[3176 as i32]=0.05055813225096064;
p.buf[3177 as i32]=-0.07341533365675824;
p.buf[3178 as i32]=-0.024035220823251807;
p.buf[3179 as i32]=0.07731532462164022;
p.buf[3180 as i32]=-0.020718499257962836;
p.buf[3181 as i32]=-0.007919601568215433;
p.buf[3182 as i32]=0.010985012437315877;
p.buf[3183 as i32]=-0.004245594518613937;
p.buf[3184 as i32]=-0.009079055609685818;
p.buf[3185 as i32]=-0.0901334992818707;
p.buf[3186 as i32]=0.043104657666548314;
p.buf[3187 as i32]=-0.09105962548360273;
p.buf[3188 as i32]=-0.014557249739519823;
p.buf[3189 as i32]=0.03149438579091289;
p.buf[3190 as i32]=0.039823171563667346;
p.buf[3191 as i32]=0.004958601179024421;
p.buf[3192 as i32]=0.001619194295314929;
p.buf[3193 as i32]=0.013832517330642734;
p.buf[3194 as i32]=0.022125515487796805;
p.buf[3195 as i32]=0.00901332743704833;
p.buf[3196 as i32]=0.053266111976440364;
p.buf[3197 as i32]=0.04967222432276573;
p.buf[3198 as i32]=0.012496342770726797;
p.buf[3199 as i32]=-0.048814473703676524;
p.buf[3200 as i32]=0.04083584102551641;
p.buf[3201 as i32]=-0.1057152922622432;
p.buf[3202 as i32]=0.06040292462650729;
p.buf[3203 as i32]=-0.10829654588917935;
p.buf[3204 as i32]=-0.054124598792096315;
p.buf[3205 as i32]=-0.07667596039257409;
p.buf[3206 as i32]=0.07478515623694802;
p.buf[3207 as i32]=-0.05726701843053244;
p.buf[3208 as i32]=-0.05555501960881945;
p.buf[3209 as i32]=-0.03024868730062265;
p.buf[3210 as i32]=-0.07407586809081997;
p.buf[3211 as i32]=-0.00940766861582943;
p.buf[3212 as i32]=-0.09085613036531076;
p.buf[3213 as i32]=-0.09679638430547795;
p.buf[3214 as i32]=-0.037100436200616135;
p.buf[3215 as i32]=-0.09611475499072918;
p.buf[3216 as i32]=-0.010554812487113699;
p.buf[3217 as i32]=-0.06160244366059421;
p.buf[3218 as i32]=0.07410808589216006;
p.buf[3219 as i32]=-0.04277593975971248;
p.buf[3220 as i32]=0.003477509512726575;
p.buf[3221 as i32]=0.05816628463898036;
p.buf[3222 as i32]=0.09576595615339589;
p.buf[3223 as i32]=-0.08572946923841687;
p.buf[3224 as i32]=-0.02701739971878242;
p.buf[3225 as i32]=0.07744207854416511;
p.buf[3226 as i32]=0.046927755204964734;
p.buf[3227 as i32]=-0.04810661699662695;
p.buf[3228 as i32]=0.034093067582385166;
p.buf[3229 as i32]=0.014117595008596702;
p.buf[3230 as i32]=-0.039032519980312534;
p.buf[3231 as i32]=0.007333350646666379;
p.buf[3232 as i32]=0.05319996715064048;
p.buf[3233 as i32]=-0.053257926784449086;
p.buf[3234 as i32]=0.009682402522657774;
p.buf[3235 as i32]=-0.044962503204588125;
p.buf[3236 as i32]=0.09899025024958098;
p.buf[3237 as i32]=0.011735818720031188;
p.buf[3238 as i32]=0.018157547845215713;
p.buf[3239 as i32]=-0.029821208625725605;
p.buf[3240 as i32]=0.04671305993930517;
p.buf[3241 as i32]=0.07328256869062334;
p.buf[3242 as i32]=0.053116203055300265;
p.buf[3243 as i32]=-0.020170191934897316;
p.buf[3244 as i32]=-0.09472989150596703;
p.buf[3245 as i32]=-0.07071093889710045;
p.buf[3246 as i32]=-0.04522927381869892;
p.buf[3247 as i32]=-0.0719467195075831;
p.buf[3248 as i32]=-0.11200984022899702;
p.buf[3249 as i32]=-0.04676742060292315;
p.buf[3250 as i32]=0.03208964671071672;
p.buf[3251 as i32]=-0.07512025027113824;
p.buf[3252 as i32]=0.08231621309699481;
p.buf[3253 as i32]=-0.07909536835195742;
p.buf[3254 as i32]=0.047447911876379076;
p.buf[3255 as i32]=0.04910272688958966;
p.buf[3256 as i32]=-0.05829642798844545;
p.buf[3257 as i32]=-0.04348085566111458;
p.buf[3258 as i32]=-0.11589957217383058;
p.buf[3259 as i32]=-0.06749527646483498;
p.buf[3260 as i32]=-0.059490091345506715;
p.buf[3261 as i32]=-0.004290062019139434;
p.buf[3262 as i32]=0.09711929916427436;
p.buf[3263 as i32]=-0.0472980454845403;
p.buf[3264 as i32]=0.011112630243732546;
p.buf[3265 as i32]=-0.04919337838551168;
p.buf[3266 as i32]=0.050849684102496795;
p.buf[3267 as i32]=-0.02459252412932621;
p.buf[3268 as i32]=0.011653452549742666;
p.buf[3269 as i32]=-0.07724938839606928;
p.buf[3270 as i32]=-0.10105723667116252;
p.buf[3271 as i32]=-0.08090853755517532;
p.buf[3272 as i32]=-0.02271106056676859;
p.buf[3273 as i32]=-0.0626299207724625;
p.buf[3274 as i32]=-0.0039013003627007825;
p.buf[3275 as i32]=-0.010910629411256926;
p.buf[3276 as i32]=0.07057591398261576;
p.buf[3277 as i32]=-0.005275182908026292;
p.buf[3278 as i32]=0.07631314961909018;
p.buf[3279 as i32]=-0.10173162484520172;
p.buf[3280 as i32]=-0.024168034562753033;
p.buf[3281 as i32]=0.06712184077757342;
p.buf[3282 as i32]=-0.06365371029590582;
p.buf[3283 as i32]=0.0541981674182857;
p.buf[3284 as i32]=-0.08919041851715485;
p.buf[3285 as i32]=-0.04677596653278347;
p.buf[3286 as i32]=-0.09038846140348208;
p.buf[3287 as i32]=0.06384129729745375;
p.buf[3288 as i32]=0.05470751915472521;
p.buf[3289 as i32]=0.07145903528083464;
p.buf[3290 as i32]=0.05814227430505761;
p.buf[3291 as i32]=-0.015778302312413946;
p.buf[3292 as i32]=-0.039467294810423735;
p.buf[3293 as i32]=0.012646028275624836;
p.buf[3294 as i32]=0.07027056164598745;
p.buf[3295 as i32]=-0.07427356424548136;
p.buf[3296 as i32]=-0.018487291973160246;
p.buf[3297 as i32]=-0.07238590710905252;
p.buf[3298 as i32]=0.0771103031481318;
p.buf[3299 as i32]=-0.07966625110667959;
p.buf[3300 as i32]=0.08030143628154833;
p.buf[3301 as i32]=0.05316148679445878;
p.buf[3302 as i32]=0.0024310068217233195;
p.buf[3303 as i32]=-0.015423764963182282;
p.buf[3304 as i32]=0.012822342419435768;
p.buf[3305 as i32]=0.08224929171584558;
p.buf[3306 as i32]=0.07522205392048649;
p.buf[3307 as i32]=-0.09692877286565947;
p.buf[3308 as i32]=-0.08374202243605997;
p.buf[3309 as i32]=-0.05369063986638176;
p.buf[3310 as i32]=0.050581121534988706;
p.buf[3311 as i32]=0.017362426340308806;
p.buf[3312 as i32]=0.07774113898387715;
p.buf[3313 as i32]=-0.024713191381210843;
p.buf[3314 as i32]=-0.03863876682835783;
p.buf[3315 as i32]=0.04807599381842553;
p.buf[3316 as i32]=-0.08799651121488256;
p.buf[3317 as i32]=0.09451087552163014;
p.buf[3318 as i32]=-0.06939931010053182;
p.buf[3319 as i32]=0.07277765691524443;
p.buf[3320 as i32]=-0.0716814679153203;
p.buf[3321 as i32]=-0.0191986844778481;
p.buf[3322 as i32]=-0.06592771554175071;
p.buf[3323 as i32]=0.06544360909335274;
p.buf[3324 as i32]=0.06581327998048705;
p.buf[3325 as i32]=-0.06254673354128042;
p.buf[3326 as i32]=-0.0010219946973240453;
p.buf[3327 as i32]=0.06664838603899008;
p.buf[3328 as i32]=0.02898430049459401;
p.buf[3329 as i32]=0.039428717189711124;
p.buf[3330 as i32]=-0.04329068620919689;
p.buf[3331 as i32]=-0.05095861524969893;
p.buf[3332 as i32]=0.07357655760802508;
p.buf[3333 as i32]=-0.01815323419701075;
p.buf[3334 as i32]=0.020678409046806463;
p.buf[3335 as i32]=-0.014992716295177807;
p.buf[3336 as i32]=0.028877709262891557;
p.buf[3337 as i32]=0.0011578598961218274;
p.buf[3338 as i32]=0.07734193577649913;
p.buf[3339 as i32]=-0.09402709929590516;
p.buf[3340 as i32]=0.011648925085409465;
p.buf[3341 as i32]=0.06591437908105176;
p.buf[3342 as i32]=-0.01934155054801596;
p.buf[3343 as i32]=0.004706762054890097;
p.buf[3344 as i32]=0.09744829714300061;
p.buf[3345 as i32]=0.07695519168667064;
p.buf[3346 as i32]=0.09585866950844206;
p.buf[3347 as i32]=-0.041781551037543004;
p.buf[3348 as i32]=0.070725969005048;
p.buf[3349 as i32]=-0.009203752302768787;
p.buf[3350 as i32]=-0.08807929222426916;
p.buf[3351 as i32]=0.09563649991359673;
p.buf[3352 as i32]=-0.016491356120989613;
p.buf[3353 as i32]=-0.10014419424348477;
p.buf[3354 as i32]=0.034314097774822014;
p.buf[3355 as i32]=-0.014723912705276333;
p.buf[3356 as i32]=-0.07941791885965675;
p.buf[3357 as i32]=0.06691341936481238;
p.buf[3358 as i32]=-0.08967984511356326;
p.buf[3359 as i32]=-0.06326051209037295;
p.buf[3360 as i32]=0.09036266158477677;
p.buf[3361 as i32]=-0.002516893557668152;
p.buf[3362 as i32]=-0.0011164208428312177;
p.buf[3363 as i32]=-0.006615828551113034;
p.buf[3364 as i32]=0.09977640140907386;
p.buf[3365 as i32]=0.09998188970111747;
p.buf[3366 as i32]=-0.010627101407460631;
p.buf[3367 as i32]=0.04909160412166347;
p.buf[3368 as i32]=0.023153400347885274;
p.buf[3369 as i32]=-0.08073164518131956;
p.buf[3370 as i32]=0.09857587986849567;
p.buf[3371 as i32]=-0.08042763151442592;
p.buf[3372 as i32]=-0.05286992325826708;
p.buf[3373 as i32]=-0.08901975396279886;
p.buf[3374 as i32]=0.03201657297272273;
p.buf[3375 as i32]=0.02695137916060805;
p.buf[3376 as i32]=-0.04829073254783237;
p.buf[3377 as i32]=0.031794386304057023;
p.buf[3378 as i32]=-0.08094723411762063;
p.buf[3379 as i32]=-0.016551992662660685;
p.buf[3380 as i32]=-0.06700980507167746;
p.buf[3381 as i32]=-0.06770798332482662;
p.buf[3382 as i32]=0.10325324321742536;
p.buf[3383 as i32]=0.059281177250283944;
p.buf[3384 as i32]=-0.08301593683573856;
p.buf[3385 as i32]=-0.0628105319235086;
p.buf[3386 as i32]=-0.006694153931488735;
p.buf[3387 as i32]=-0.03774794042149222;
p.buf[3388 as i32]=-0.023604645608826046;
p.buf[3389 as i32]=-0.0007431561762851715;
p.buf[3390 as i32]=-0.0866149133779876;
p.buf[3391 as i32]=-0.08713544418308408;
p.buf[3392 as i32]=-0.05497233141795313;
p.buf[3393 as i32]=-0.0930126508962346;
p.buf[3394 as i32]=0.04100505684381638;
p.buf[3395 as i32]=0.013173809450521028;
p.buf[3396 as i32]=0.06449640936321835;
p.buf[3397 as i32]=0.03171271899144803;
p.buf[3398 as i32]=-0.011149036017549489;
p.buf[3399 as i32]=0.006835784216540112;
p.buf[3400 as i32]=0.03411780289502959;
p.buf[3401 as i32]=0.06394729263893649;
p.buf[3402 as i32]=-0.04204279105628891;
p.buf[3403 as i32]=-0.035202445742845444;
p.buf[3404 as i32]=0.0139353326806046;
p.buf[3405 as i32]=-0.07786796569523963;
p.buf[3406 as i32]=-0.08053763149884122;
p.buf[3407 as i32]=0.08126039222127417;
p.buf[3408 as i32]=0.08809254897805394;
p.buf[3409 as i32]=-0.03780850516102064;
p.buf[3410 as i32]=-0.032150980934638175;
p.buf[3411 as i32]=-0.025083925154117635;
p.buf[3412 as i32]=-0.06969919904905064;
p.buf[3413 as i32]=-0.08002440439093965;
p.buf[3414 as i32]=0.06238548387715698;
p.buf[3415 as i32]=0.057116968950247406;
p.buf[3416 as i32]=0.0381069179162806;
p.buf[3417 as i32]=-0.00328000094997649;
p.buf[3418 as i32]=0.0550600019420467;
p.buf[3419 as i32]=0.04033506967729513;
p.buf[3420 as i32]=-0.010140524660501546;
p.buf[3421 as i32]=0.009315908480760566;
p.buf[3422 as i32]=0.02175492412494125;
p.buf[3423 as i32]=-0.008839817395370679;
p.buf[3424 as i32]=-0.02865967337032339;
p.buf[3425 as i32]=0.037893779804012435;
p.buf[3426 as i32]=-0.03510454649705132;
p.buf[3427 as i32]=0.02356621671226924;
p.buf[3428 as i32]=0.005407496865694793;
p.buf[3429 as i32]=-0.06913200767514818;
p.buf[3430 as i32]=0.08036959334653532;
p.buf[3431 as i32]=0.06317840655655327;
p.buf[3432 as i32]=0.0477639978579309;
p.buf[3433 as i32]=0.0044095182445482856;
p.buf[3434 as i32]=-0.0773223098171849;
p.buf[3435 as i32]=-0.0006670310988782107;
p.buf[3436 as i32]=0.07687789361097572;
p.buf[3437 as i32]=-0.014766207759533375;
p.buf[3438 as i32]=-0.09861267902005305;
p.buf[3439 as i32]=-0.04208082389591145;
p.buf[3440 as i32]=-0.10681350190390283;
p.buf[3441 as i32]=-0.10265616644028473;
p.buf[3442 as i32]=0.009728949145549119;
p.buf[3443 as i32]=-0.052167175362428486;
p.buf[3444 as i32]=0.08036431856843845;
p.buf[3445 as i32]=-0.04081641998817233;
p.buf[3446 as i32]=0.045688068891928994;
p.buf[3447 as i32]=0.04768493837038205;
p.buf[3448 as i32]=-0.07518443473146824;
p.buf[3449 as i32]=-0.05963102383677941;
p.buf[3450 as i32]=0.029021992961324825;
p.buf[3451 as i32]=0.060619801793340755;
p.buf[3452 as i32]=0.10088701977167458;
p.buf[3453 as i32]=0.041810184258288856;
p.buf[3454 as i32]=-0.06587133608291608;
p.buf[3455 as i32]=-0.01050502489912527;
p.buf[3456 as i32]=0.06538146040788977;
p.buf[3457 as i32]=0.012949622591059713;
p.buf[3458 as i32]=0.019350759207412145;
p.buf[3459 as i32]=0.0157708012486475;
p.buf[3460 as i32]=-0.10027274337261378;
p.buf[3461 as i32]=-0.06692594644400968;
p.buf[3462 as i32]=-0.08002980984582977;
p.buf[3463 as i32]=0.06686561098754085;
p.buf[3464 as i32]=-0.0036213232199596317;
p.buf[3465 as i32]=-0.09102099933496878;
p.buf[3466 as i32]=-0.016420124437792085;
p.buf[3467 as i32]=0.09059533948633768;
p.buf[3468 as i32]=-0.0977251254533248;
p.buf[3469 as i32]=0.0829775390724052;
p.buf[3470 as i32]=-0.0986631816554431;
p.buf[3471 as i32]=0.09209657961626011;
p.buf[3472 as i32]=0.0839590832299764;
p.buf[3473 as i32]=-0.1074015698356927;
p.buf[3474 as i32]=0.05305182841179805;
p.buf[3475 as i32]=-0.00020879219899677063;
p.buf[3476 as i32]=-0.048445973841313925;
p.buf[3477 as i32]=-0.007717324487164489;
p.buf[3478 as i32]=0.016735545365211248;
p.buf[3479 as i32]=-0.004584933556774201;
p.buf[3480 as i32]=0.008664133609961069;
p.buf[3481 as i32]=-2.4315765926435462e-05;
p.buf[3482 as i32]=-0.05297545235018659;
p.buf[3483 as i32]=-0.08062766252648237;
p.buf[3484 as i32]=-0.04794036180392443;
p.buf[3485 as i32]=0.07495724304837857;
p.buf[3486 as i32]=0.05439439134250012;
p.buf[3487 as i32]=-0.042933725675264746;
p.buf[3488 as i32]=-0.10778809679826144;
p.buf[3489 as i32]=0.06281365886763436;
p.buf[3490 as i32]=0.07788628871922768;
p.buf[3491 as i32]=0.0689662679378653;
p.buf[3492 as i32]=-0.12620817203458734;
p.buf[3493 as i32]=0.062173920486100605;
p.buf[3494 as i32]=-0.06316354645329014;
p.buf[3495 as i32]=-0.06830488114412177;
p.buf[3496 as i32]=-0.01492855258179993;
p.buf[3497 as i32]=-0.09697757891305701;
p.buf[3498 as i32]=-0.002263918679809969;
p.buf[3499 as i32]=0.023574415266631014;
p.buf[3500 as i32]=0.04923140314179029;
p.buf[3501 as i32]=0.04608753661633548;
p.buf[3502 as i32]=0.01797011448334856;
p.buf[3503 as i32]=-0.06939819237941433;
p.buf[3504 as i32]=-0.03129045691898577;
p.buf[3505 as i32]=-0.08576376661005428;
p.buf[3506 as i32]=0.004859466816308288;
p.buf[3507 as i32]=0.013509203408822404;
p.buf[3508 as i32]=0.024604617559914565;
p.buf[3509 as i32]=-0.017804119649223366;
p.buf[3510 as i32]=0.0066945411306922;
p.buf[3511 as i32]=0.09324057721727398;
p.buf[3512 as i32]=-0.06376601195434228;
p.buf[3513 as i32]=0.011927046243035875;
p.buf[3514 as i32]=0.05808796923192578;
p.buf[3515 as i32]=-0.10227335888880211;
p.buf[3516 as i32]=-0.02099906881374306;
p.buf[3517 as i32]=0.0050421088375611515;
p.buf[3518 as i32]=0.06494711392783872;
p.buf[3519 as i32]=-0.0633385053691294;
p.buf[3520 as i32]=0.03755086473764806;
p.buf[3521 as i32]=-0.04257760155727385;
p.buf[3522 as i32]=-0.04161206165675707;
p.buf[3523 as i32]=0.02080921105444247;
p.buf[3524 as i32]=0.07643769245014038;
p.buf[3525 as i32]=-0.07850821231727592;
p.buf[3526 as i32]=-0.010511962329031196;
p.buf[3527 as i32]=-0.02209951795991317;
p.buf[3528 as i32]=0.029282381326926073;
p.buf[3529 as i32]=0.07906947541594354;
p.buf[3530 as i32]=-0.027692994003349704;
p.buf[3531 as i32]=-0.09913682959798939;
p.buf[3532 as i32]=-0.0093700045793537;
p.buf[3533 as i32]=-0.016455975985111112;
p.buf[3534 as i32]=-0.052325533972173495;
p.buf[3535 as i32]=-0.005594600355322781;
p.buf[3536 as i32]=-0.06910064282720639;
p.buf[3537 as i32]=-0.08489843692891609;
p.buf[3538 as i32]=-0.00616221653872766;
p.buf[3539 as i32]=-0.05363301568271803;
p.buf[3540 as i32]=-0.04885547567164174;
p.buf[3541 as i32]=-0.0018650541247510843;
p.buf[3542 as i32]=-0.05722387122608176;
p.buf[3543 as i32]=0.08205938003143451;
p.buf[3544 as i32]=0.008308371347924809;
p.buf[3545 as i32]=-0.08336029514186445;
p.buf[3546 as i32]=-0.03561072556160345;
p.buf[3547 as i32]=-0.04312721202661563;
p.buf[3548 as i32]=-0.09376957414354935;
p.buf[3549 as i32]=-0.04804869021920276;
p.buf[3550 as i32]=-0.042906782962271676;
p.buf[3551 as i32]=0.013679900484633592;
p.buf[3552 as i32]=0.04527878037589809;
p.buf[3553 as i32]=0.01935025189000065;
p.buf[3554 as i32]=-0.07753625566412026;
p.buf[3555 as i32]=-0.09939284718713702;
p.buf[3556 as i32]=-0.012341868054026452;
p.buf[3557 as i32]=0.002384024800286616;
p.buf[3558 as i32]=0.09829792646358503;
p.buf[3559 as i32]=-0.04719417467502729;
p.buf[3560 as i32]=-0.06777354728350776;
p.buf[3561 as i32]=0.07325627371950794;
p.buf[3562 as i32]=-0.06779371966947023;
p.buf[3563 as i32]=-0.043661265552278734;
p.buf[3564 as i32]=-0.032742336207778125;
p.buf[3565 as i32]=0.07328870860608977;
p.buf[3566 as i32]=-0.06147053889025296;
p.buf[3567 as i32]=0.058713212426477916;
p.buf[3568 as i32]=0.011831484141003526;
p.buf[3569 as i32]=0.13618120768563216;
p.buf[3570 as i32]=-0.030375124722532315;
p.buf[3571 as i32]=0.07929307644291497;
p.buf[3572 as i32]=-0.07142743564951198;
p.buf[3573 as i32]=0.0570799782614205;
p.buf[3574 as i32]=-0.06765615682201877;
p.buf[3575 as i32]=-0.010261582106186497;
p.buf[3576 as i32]=0.04706002193022696;
p.buf[3577 as i32]=0.060545068696879284;
p.buf[3578 as i32]=0.07084062469464295;
p.buf[3579 as i32]=0.04762315328870313;
p.buf[3580 as i32]=-0.04958438257273747;
p.buf[3581 as i32]=-0.12912591961714975;
p.buf[3582 as i32]=-0.05344315660525334;
p.buf[3583 as i32]=-0.09858085704603345;
p.buf[3584 as i32]=0.9986139750701117;
p.buf[3585 as i32]=1.0410884609458073;
p.buf[3586 as i32]=0.9909312838663941;
p.buf[3587 as i32]=1.0129208487614627;
p.buf[3588 as i32]=1.0169933535998321;
p.buf[3589 as i32]=0.9977308513464798;
p.buf[3590 as i32]=1.0160904396385013;
p.buf[3591 as i32]=1.0129326155734093;
p.buf[3592 as i32]=1.0070389735458296;
p.buf[3593 as i32]=1.0274970317377548;
p.buf[3594 as i32]=1.0340800288990377;
p.buf[3595 as i32]=1.002035162087598;
p.buf[3596 as i32]=0.9990277671541502;
p.buf[3597 as i32]=1.054271847124744;
p.buf[3598 as i32]=0.994094863392889;
p.buf[3599 as i32]=1.039517896320295;
p.buf[3600 as i32]=-0.00871669129708501;
p.buf[3601 as i32]=0.03892341088444005;
p.buf[3602 as i32]=-0.004117084943755155;
p.buf[3603 as i32]=0.02025808031526284;
p.buf[3604 as i32]=-0.02426003954893323;
p.buf[3605 as i32]=0.00947744067440267;
p.buf[3606 as i32]=-0.02349025192614752;
p.buf[3607 as i32]=0.00904057173980697;
p.buf[3608 as i32]=0.008971798265786219;
p.buf[3609 as i32]=0.021419840672639818;
p.buf[3610 as i32]=0.025623223866846342;
p.buf[3611 as i32]=0.013367743359012932;
p.buf[3612 as i32]=-0.004485542676508266;
p.buf[3613 as i32]=-0.03894806748889093;
p.buf[3614 as i32]=-0.013744313849011305;
p.buf[3615 as i32]=-0.03698956248193113;
p.buf[3616 as i32]=-0.04678643985049738;
p.buf[3617 as i32]=-0.07970411828170275;
p.buf[3618 as i32]=0.0005391021469783285;
p.buf[3619 as i32]=-0.013206504966607297;
p.buf[3620 as i32]=0.14726776120658056;
p.buf[3621 as i32]=0.06674131701783677;
p.buf[3622 as i32]=-0.00566003115153272;
p.buf[3623 as i32]=-0.04165384817507321;
p.buf[3624 as i32]=0.03067375207303697;
p.buf[3625 as i32]=-0.04120247490465066;
p.buf[3626 as i32]=-0.010549078880991682;
p.buf[3627 as i32]=0.010216877461557788;
p.buf[3628 as i32]=0.018329361420267202;
p.buf[3629 as i32]=0.12132763222470105;
p.buf[3630 as i32]=0.09950537764979081;
p.buf[3631 as i32]=0.08632624778016094;
p.buf[3632 as i32]=0.042172489144186955;
p.buf[3633 as i32]=0.059434491176655474;
p.buf[3634 as i32]=0.08274814440006716;
p.buf[3635 as i32]=0.04924949132126092;
p.buf[3636 as i32]=0.09219344731702869;
p.buf[3637 as i32]=-0.06739484304250122;
p.buf[3638 as i32]=0.07096922420693008;
p.buf[3639 as i32]=-0.08036248580760612;
p.buf[3640 as i32]=0.026659866175372842;
p.buf[3641 as i32]=-0.08234967223103265;
p.buf[3642 as i32]=-0.08013606925885791;
p.buf[3643 as i32]=-0.10127067034603805;
p.buf[3644 as i32]=0.10722846428381623;
p.buf[3645 as i32]=0.03347632450735991;
p.buf[3646 as i32]=0.0486034154707163;
p.buf[3647 as i32]=-0.025223546453951903;
p.buf[3648 as i32]=-0.12828845112536927;
p.buf[3649 as i32]=0.15001211850184215;
p.buf[3650 as i32]=-0.060493066163453124;
p.buf[3651 as i32]=0.17653751035665885;
p.buf[3652 as i32]=-0.20335868274738428;
p.buf[3653 as i32]=-0.013256836291686634;
p.buf[3654 as i32]=-0.18492396243178283;
p.buf[3655 as i32]=0.2829336870274499;
p.buf[3656 as i32]=-0.007023208569007121;
p.buf[3657 as i32]=0.06458016627461198;
p.buf[3658 as i32]=0.03740239975573427;
p.buf[3659 as i32]=0.05953559904471043;
p.buf[3660 as i32]=-0.16879981013822654;
p.buf[3661 as i32]=-0.10975964866758557;
p.buf[3662 as i32]=-0.004861275337161365;
p.buf[3663 as i32]=-0.11609087442348848;
p.buf[3664 as i32]=-0.09766221815070274;
p.buf[3665 as i32]=0.23104236819130025;
p.buf[3666 as i32]=-0.04326323368136725;
p.buf[3667 as i32]=0.09549769582386243;
p.buf[3668 as i32]=-0.11777250685997151;
p.buf[3669 as i32]=0.024253155188826897;
p.buf[3670 as i32]=-0.03563133033096958;
p.buf[3671 as i32]=0.028128954932767906;
p.buf[3672 as i32]=0.08141943364291637;
p.buf[3673 as i32]=0.191548979157641;
p.buf[3674 as i32]=0.22848277694458288;
p.buf[3675 as i32]=0.0700781980470284;
p.buf[3676 as i32]=-0.03628602827298508;
p.buf[3677 as i32]=-0.2980055624916091;
p.buf[3678 as i32]=0.020953936118006385;
p.buf[3679 as i32]=-0.2008855829657565;
p.buf[3680 as i32]=-0.05851990931923442;
p.buf[3681 as i32]=-0.04380149234267474;
p.buf[3682 as i32]=0.0628852870121704;
p.buf[3683 as i32]=-0.061831498198087045;
p.buf[3684 as i32]=0.014119186601703138;
p.buf[3685 as i32]=-0.10504483383184741;
p.buf[3686 as i32]=-0.047698661197536796;
p.buf[3687 as i32]=0.06368225663091906;
p.buf[3688 as i32]=-0.09212304905913388;
p.buf[3689 as i32]=-0.09434203950364511;
p.buf[3690 as i32]=-0.008669208217273097;
p.buf[3691 as i32]=-0.01707187401203485;
p.buf[3692 as i32]=-0.009855536488837668;
p.buf[3693 as i32]=0.03249507328010619;
p.buf[3694 as i32]=0.08805638919947156;
p.buf[3695 as i32]=0.01776094664593226;
p.buf[3696 as i32]=0.10890545917242118;
p.buf[3697 as i32]=-0.11190226687521841;
p.buf[3698 as i32]=-0.005005074903005801;
p.buf[3699 as i32]=-0.09055547844720696;
p.buf[3700 as i32]=-0.03821392353110452;
p.buf[3701 as i32]=0.00308028604510939;
p.buf[3702 as i32]=0.056308086886198455;
p.buf[3703 as i32]=-0.0652963180952722;
p.buf[3704 as i32]=0.019530744818675703;
p.buf[3705 as i32]=-0.08574382504963449;
p.buf[3706 as i32]=0.026846593875977397;
p.buf[3707 as i32]=-0.003339481797364425;
p.buf[3708 as i32]=0.09075717986310641;
p.buf[3709 as i32]=0.11201534285217243;
p.buf[3710 as i32]=0.06315186052476231;
p.buf[3711 as i32]=0.010235078397692375;
p.buf[3712 as i32]=-0.027684625448873054;
p.buf[3713 as i32]=-0.0712016639864887;
p.buf[3714 as i32]=-0.0810992036148275;
p.buf[3715 as i32]=-0.0036851812709911896;
p.buf[3716 as i32]=0.04349455961520303;
p.buf[3717 as i32]=-0.02935159091464133;
p.buf[3718 as i32]=0.03750241428048707;
p.buf[3719 as i32]=0.006235761355687954;
p.buf[3720 as i32]=0.007890335927537823;
p.buf[3721 as i32]=-0.010873750958895693;
p.buf[3722 as i32]=-0.06255776562475533;
p.buf[3723 as i32]=0.002345024552309048;
p.buf[3724 as i32]=0.026164011159860688;
p.buf[3725 as i32]=-0.13909865359707774;
p.buf[3726 as i32]=-0.1077205127174596;
p.buf[3727 as i32]=-0.022134301585472776;
p.buf[3728 as i32]=0.05767829652737096;
p.buf[3729 as i32]=0.13552554503250494;
p.buf[3730 as i32]=0.040428336715618754;
p.buf[3731 as i32]=0.10797870775934669;
p.buf[3732 as i32]=0.006939711989531953;
p.buf[3733 as i32]=-0.07755073518633455;
p.buf[3734 as i32]=-0.01943941710722226;
p.buf[3735 as i32]=0.031483931729884125;
p.buf[3736 as i32]=0.000722378498491372;
p.buf[3737 as i32]=-0.10046711934924983;
p.buf[3738 as i32]=0.03269105747792672;
p.buf[3739 as i32]=-0.09058353652856765;
p.buf[3740 as i32]=0.06804425301192195;
p.buf[3741 as i32]=-0.10966237044664101;
p.buf[3742 as i32]=0.14196162866645104;
p.buf[3743 as i32]=-0.023131777304752705;
p.buf[3744 as i32]=-0.030410532234343108;
p.buf[3745 as i32]=0.03815461555997781;
p.buf[3746 as i32]=0.010389245634362158;
p.buf[3747 as i32]=0.0035923115330400088;
p.buf[3748 as i32]=-0.027071901695895084;
p.buf[3749 as i32]=-0.02288961978641199;
p.buf[3750 as i32]=-0.01968952769547649;
p.buf[3751 as i32]=0.06608811439854892;
p.buf[3752 as i32]=-0.04965086709130668;
p.buf[3753 as i32]=-0.017009760612918867;
p.buf[3754 as i32]=0.047457862588595204;
p.buf[3755 as i32]=-0.014673590328840325;
p.buf[3756 as i32]=-0.07025228916314387;
p.buf[3757 as i32]=-0.017600270491485482;
p.buf[3758 as i32]=0.049835375443171216;
p.buf[3759 as i32]=-0.06305504056515546;
p.buf[3760 as i32]=0.09393025738017292;
p.buf[3761 as i32]=0.005750957618002219;
p.buf[3762 as i32]=-0.0399121425847063;
p.buf[3763 as i32]=-0.08675001725469508;
p.buf[3764 as i32]=-0.008858707434575045;
p.buf[3765 as i32]=-0.06540849441988895;
p.buf[3766 as i32]=0.10669572133360998;
p.buf[3767 as i32]=-0.05711915041233607;
p.buf[3768 as i32]=-0.04509729105024506;
p.buf[3769 as i32]=-0.09139881064327597;
p.buf[3770 as i32]=-0.003974199285078701;
p.buf[3771 as i32]=0.056875708952471835;
p.buf[3772 as i32]=-0.07279091767660101;
p.buf[3773 as i32]=-0.03700003351092143;
p.buf[3774 as i32]=0.1116010523748845;
p.buf[3775 as i32]=0.08560184361091062;
p.buf[3776 as i32]=-0.06411209681233472;
p.buf[3777 as i32]=0.011193584732555712;
p.buf[3778 as i32]=0.02939268546241543;
p.buf[3779 as i32]=0.028069643178149528;
p.buf[3780 as i32]=0.11520698455817947;
p.buf[3781 as i32]=-0.09745871458886135;
p.buf[3782 as i32]=0.036743756280588874;
p.buf[3783 as i32]=-0.01852534333984253;
p.buf[3784 as i32]=-0.05028020679766727;
p.buf[3785 as i32]=-0.04588522643006946;
p.buf[3786 as i32]=-0.05507799592637618;
p.buf[3787 as i32]=0.06449810449700846;
p.buf[3788 as i32]=-0.04526132040505902;
p.buf[3789 as i32]=0.13605814439184227;
p.buf[3790 as i32]=0.10403871395982785;
p.buf[3791 as i32]=0.06216372295850293;
p.buf[3792 as i32]=0.026561868596383636;
p.buf[3793 as i32]=-0.02572898442737385;
p.buf[3794 as i32]=-0.017773908662360213;
p.buf[3795 as i32]=0.07160537586436765;
p.buf[3796 as i32]=0.025811399069657556;
p.buf[3797 as i32]=0.056947537164772674;
p.buf[3798 as i32]=-0.09667366841799124;
p.buf[3799 as i32]=0.04093808316108261;
p.buf[3800 as i32]=0.037483020691048814;
p.buf[3801 as i32]=0.06254519031369463;
p.buf[3802 as i32]=0.05029348627013021;
p.buf[3803 as i32]=0.008743732273129388;
p.buf[3804 as i32]=-0.04056994040067904;
p.buf[3805 as i32]=0.07353400485300991;
p.buf[3806 as i32]=-0.06433575310075443;
p.buf[3807 as i32]=0.10542886417093675;
p.buf[3808 as i32]=-0.03889420564825826;
p.buf[3809 as i32]=-0.12093440025659774;
p.buf[3810 as i32]=-0.004451723816819018;
p.buf[3811 as i32]=0.054271693730456476;
p.buf[3812 as i32]=0.007032305483543565;
p.buf[3813 as i32]=-0.11698258151554565;
p.buf[3814 as i32]=0.08157973100643891;
p.buf[3815 as i32]=0.06632204646445915;
p.buf[3816 as i32]=-0.10510578184825645;
p.buf[3817 as i32]=-0.13586572462886162;
p.buf[3818 as i32]=0.014776181127512975;
p.buf[3819 as i32]=-0.10148851007871648;
p.buf[3820 as i32]=-0.020866307093472914;
p.buf[3821 as i32]=0.11883025402216921;
p.buf[3822 as i32]=0.09110287761105196;
p.buf[3823 as i32]=-0.012067550281295148;
p.buf[3824 as i32]=-0.1021378979004354;
p.buf[3825 as i32]=0.04361499294487979;
p.buf[3826 as i32]=0.12999579415524062;
p.buf[3827 as i32]=0.006080557358040317;
p.buf[3828 as i32]=-0.05949400274743038;
p.buf[3829 as i32]=-0.002115239418426262;
p.buf[3830 as i32]=-0.013163555289846729;
p.buf[3831 as i32]=-0.03398188553511501;
p.buf[3832 as i32]=-0.038185364843563455;
p.buf[3833 as i32]=0.06504787903665785;
p.buf[3834 as i32]=-0.10264863283035544;
p.buf[3835 as i32]=-0.0685260984843224;
p.buf[3836 as i32]=-0.03573139749983718;
p.buf[3837 as i32]=-0.015914465812507675;
p.buf[3838 as i32]=0.00855978325464273;
p.buf[3839 as i32]=-0.014393400716599272;
p.buf[3840 as i32]=0.05156472709967515;
p.buf[3841 as i32]=0.03818959110296298;
p.buf[3842 as i32]=0.007316221946499796;
p.buf[3843 as i32]=-0.006931233964729025;
p.buf[3844 as i32]=-0.07169994728970115;
p.buf[3845 as i32]=-0.04301710589529047;
p.buf[3846 as i32]=-0.06057117594352096;
p.buf[3847 as i32]=0.0850356951466049;
p.buf[3848 as i32]=-0.03856207007677121;
p.buf[3849 as i32]=0.15508005936451347;
p.buf[3850 as i32]=-0.05273754300442726;
p.buf[3851 as i32]=-0.002523020539445499;
p.buf[3852 as i32]=0.04201182887113568;
p.buf[3853 as i32]=-0.08745103940844116;
p.buf[3854 as i32]=0.06549172111032595;
p.buf[3855 as i32]=0.02714662254043141;
p.buf[3856 as i32]=0.07914230288296134;
p.buf[3857 as i32]=-0.10379746961724005;
p.buf[3858 as i32]=0.05640019120294391;
p.buf[3859 as i32]=0.03898801755543026;
p.buf[3860 as i32]=-0.009616233056813153;
p.buf[3861 as i32]=-0.025938360545167388;
p.buf[3862 as i32]=0.027278072210840387;
p.buf[3863 as i32]=0.05887576855272229;
p.buf[3864 as i32]=0.07023266354200851;
p.buf[3865 as i32]=-0.0826187553628517;
p.buf[3866 as i32]=-0.001400174997552161;
p.buf[3867 as i32]=-0.01764209743966261;
p.buf[3868 as i32]=0.05713238818428394;
p.buf[3869 as i32]=0.0645610989410645;
p.buf[3870 as i32]=-0.07612731576041548;
p.buf[3871 as i32]=-0.05243058050727556;
p.buf[3872 as i32]=-0.018188400916033864;
p.buf[3873 as i32]=-0.025269492410519824;
p.buf[3874 as i32]=0.0754960066299419;
p.buf[3875 as i32]=-0.009089474313315665;
p.buf[3876 as i32]=-0.036488609124152145;
p.buf[3877 as i32]=-0.04908234030296441;
p.buf[3878 as i32]=0.08065277674052106;
p.buf[3879 as i32]=-0.0397830137519174;
p.buf[3880 as i32]=-0.10506518623593236;
p.buf[3881 as i32]=-0.1058316681989461;
p.buf[3882 as i32]=-0.013454512667835056;
p.buf[3883 as i32]=-0.010922437897277424;
p.buf[3884 as i32]=0.08853043296951253;
p.buf[3885 as i32]=-0.07968259482763104;
p.buf[3886 as i32]=-0.05606810924390894;
p.buf[3887 as i32]=-0.06655819916237679;
p.buf[3888 as i32]=0.0826731474296821;
p.buf[3889 as i32]=-0.11126322372920053;
p.buf[3890 as i32]=-0.1015798542693526;
p.buf[3891 as i32]=-0.025298045917215857;
p.buf[3892 as i32]=-0.022244936936916496;
p.buf[3893 as i32]=-0.09039885887318114;
p.buf[3894 as i32]=-0.05316509939742095;
p.buf[3895 as i32]=-0.08174780319567988;
p.buf[3896 as i32]=0.01325372423804127;
p.buf[3897 as i32]=0.054709483830490006;
p.buf[3898 as i32]=-0.09479482714760361;
p.buf[3899 as i32]=0.004069360824507819;
p.buf[3900 as i32]=-0.017002319100550705;
p.buf[3901 as i32]=-0.04704780649993462;
p.buf[3902 as i32]=-0.01837378801387779;
p.buf[3903 as i32]=0.048630169874342065;
p.buf[3904 as i32]=0.01291561595885071;
p.buf[3905 as i32]=-0.0014046296787000735;
p.buf[3906 as i32]=-0.0706307298124171;
p.buf[3907 as i32]=-0.08335675628665565;
p.buf[3908 as i32]=0.04304721330550222;
p.buf[3909 as i32]=0.07138227797518194;
p.buf[3910 as i32]=-0.06889838473675089;
p.buf[3911 as i32]=0.07030857186989961;
p.buf[3912 as i32]=0.12780892355766985;
p.buf[3913 as i32]=0.02355669176650154;
p.buf[3914 as i32]=-0.00638498595047532;
p.buf[3915 as i32]=0.08555183629089567;
p.buf[3916 as i32]=0.020109230284759975;
p.buf[3917 as i32]=0.045485346360453205;
p.buf[3918 as i32]=-0.07113514860517141;
p.buf[3919 as i32]=0.06839550164248664;
p.buf[3920 as i32]=-0.06382186296438347;
p.buf[3921 as i32]=-0.06108861825076145;
p.buf[3922 as i32]=0.005612969071871698;
p.buf[3923 as i32]=-0.06146260488825684;
p.buf[3924 as i32]=-0.07909330426902247;
p.buf[3925 as i32]=0.05350883450937928;
p.buf[3926 as i32]=-0.06255234743132208;
p.buf[3927 as i32]=0.04677181170576682;
p.buf[3928 as i32]=-0.056375549980985255;
p.buf[3929 as i32]=0.07615647436862674;
p.buf[3930 as i32]=-0.03036643155759864;
p.buf[3931 as i32]=-0.058706474748461135;
p.buf[3932 as i32]=0.1313164360938643;
p.buf[3933 as i32]=-0.008532786019767773;
p.buf[3934 as i32]=-0.001540863657150897;
p.buf[3935 as i32]=-0.11625297854427415;
p.buf[3936 as i32]=-0.043910117530706665;
p.buf[3937 as i32]=0.05332731493831255;
p.buf[3938 as i32]=0.025433580691358624;
p.buf[3939 as i32]=0.06448101779770876;
p.buf[3940 as i32]=-0.08822078839225375;
p.buf[3941 as i32]=-0.015075531136005706;
p.buf[3942 as i32]=-0.08922357605818206;
p.buf[3943 as i32]=0.043915896942112044;
p.buf[3944 as i32]=-0.026892965387892834;
p.buf[3945 as i32]=0.10958323722528783;
p.buf[3946 as i32]=0.07311988673501153;
p.buf[3947 as i32]=0.008671621038515905;
p.buf[3948 as i32]=0.05212014223364608;
p.buf[3949 as i32]=-0.05269937652714148;
p.buf[3950 as i32]=0.0654823709847402;
p.buf[3951 as i32]=-0.13414470464651745;
p.buf[3952 as i32]=0.024472750042299613;
p.buf[3953 as i32]=-0.07595969632292501;
p.buf[3954 as i32]=-0.057416650473085515;
p.buf[3955 as i32]=0.053344017183813944;
p.buf[3956 as i32]=-0.0570559573878423;
p.buf[3957 as i32]=-0.03739140863102049;
p.buf[3958 as i32]=-0.048229935081982866;
p.buf[3959 as i32]=-0.09080902373360973;
p.buf[3960 as i32]=0.05500989111016296;
p.buf[3961 as i32]=0.09388446112230227;
p.buf[3962 as i32]=-0.06615500474745149;
p.buf[3963 as i32]=-0.09351200577309875;
p.buf[3964 as i32]=-0.09127678988816956;
p.buf[3965 as i32]=-0.07845172436905196;
p.buf[3966 as i32]=0.10929924617615364;
p.buf[3967 as i32]=0.03987093764648064;
p.buf[3968 as i32]=-0.026923204061537937;
p.buf[3969 as i32]=-0.08512482048743329;
p.buf[3970 as i32]=-0.08636849815906684;
p.buf[3971 as i32]=-0.06082321916723392;
p.buf[3972 as i32]=0.10621391008222249;
p.buf[3973 as i32]=-0.057453578062608444;
p.buf[3974 as i32]=0.0689647211724118;
p.buf[3975 as i32]=-0.11632214598849594;
p.buf[3976 as i32]=0.036000332324494407;
p.buf[3977 as i32]=-0.10790564803162259;
p.buf[3978 as i32]=-0.02831526726583693;
p.buf[3979 as i32]=0.026372507930169473;
p.buf[3980 as i32]=-0.06758165046002501;
p.buf[3981 as i32]=0.008819186002343257;
p.buf[3982 as i32]=-0.020095204315452017;
p.buf[3983 as i32]=0.10200650699992209;
p.buf[3984 as i32]=-0.09590435521914795;
p.buf[3985 as i32]=-0.03674848473563495;
p.buf[3986 as i32]=-0.0038570096715005667;
p.buf[3987 as i32]=0.007706934965587037;
p.buf[3988 as i32]=-0.05982751707098804;
p.buf[3989 as i32]=-0.02785514291897618;
p.buf[3990 as i32]=-0.004560159193022489;
p.buf[3991 as i32]=0.02830964362698084;
p.buf[3992 as i32]=0.06186219305167112;
p.buf[3993 as i32]=-0.06507223291674445;
p.buf[3994 as i32]=-0.07234691364844606;
p.buf[3995 as i32]=0.013644237277300332;
p.buf[3996 as i32]=0.066187608440289;
p.buf[3997 as i32]=0.0026296768168721997;
p.buf[3998 as i32]=-0.06650706410389418;
p.buf[3999 as i32]=0.06528176400774734;
p.buf[4000 as i32]=0.03879483613539713;
p.buf[4001 as i32]=0.012266276150374004;
p.buf[4002 as i32]=0.055546750645598615;
p.buf[4003 as i32]=-0.03098329788375976;
p.buf[4004 as i32]=-0.0280613534687568;
p.buf[4005 as i32]=0.014392597937671475;
p.buf[4006 as i32]=-0.08089071084350459;
p.buf[4007 as i32]=0.0255254122609711;
p.buf[4008 as i32]=-0.041342223139911524;
p.buf[4009 as i32]=-0.011121138988207538;
p.buf[4010 as i32]=0.03195162019249226;
p.buf[4011 as i32]=0.02997571146288316;
p.buf[4012 as i32]=0.09156238350292883;
p.buf[4013 as i32]=0.01675750454537106;
p.buf[4014 as i32]=-0.0013637133819781337;
p.buf[4015 as i32]=-0.09154208078323219;
p.buf[4016 as i32]=0.08238039455272599;
p.buf[4017 as i32]=-0.04549361544981638;
p.buf[4018 as i32]=0.0365290681143491;
p.buf[4019 as i32]=-0.07304299185857024;
p.buf[4020 as i32]=0.011606045643085997;
p.buf[4021 as i32]=0.0727343314246756;
p.buf[4022 as i32]=-0.04634086038803027;
p.buf[4023 as i32]=0.04880028459270938;
p.buf[4024 as i32]=0.05585622215080409;
p.buf[4025 as i32]=0.04769332723710869;
p.buf[4026 as i32]=-0.0032898748204221702;
p.buf[4027 as i32]=-0.05432727263418577;
p.buf[4028 as i32]=0.11622501016515806;
p.buf[4029 as i32]=0.0970033689848954;
p.buf[4030 as i32]=0.07961978318993815;
p.buf[4031 as i32]=-0.035830302943498885;
p.buf[4032 as i32]=0.08623633882265393;
p.buf[4033 as i32]=0.008468769843962852;
p.buf[4034 as i32]=-0.06294389455453941;
p.buf[4035 as i32]=0.04224790809358702;
p.buf[4036 as i32]=0.07545681983930749;
p.buf[4037 as i32]=-0.02306037043447319;
p.buf[4038 as i32]=0.044502069950864746;
p.buf[4039 as i32]=-0.022532752092666305;
p.buf[4040 as i32]=-0.10992220408066018;
p.buf[4041 as i32]=-0.11366949298186767;
p.buf[4042 as i32]=-0.08510054916731428;
p.buf[4043 as i32]=-0.05956328207324693;
p.buf[4044 as i32]=0.08973801079746775;
p.buf[4045 as i32]=0.10539399950942091;
p.buf[4046 as i32]=0.012144315683265294;
p.buf[4047 as i32]=0.0024292184785241395;
p.buf[4048 as i32]=0.011812924080111257;
p.buf[4049 as i32]=-0.047504211216138154;
p.buf[4050 as i32]=-0.07314364681301191;
p.buf[4051 as i32]=0.005792232914290035;
p.buf[4052 as i32]=0.007358724185181412;
p.buf[4053 as i32]=-0.05006169417207373;
p.buf[4054 as i32]=0.01885043451742514;
p.buf[4055 as i32]=-0.03361230757309324;
p.buf[4056 as i32]=0.03386699439236556;
p.buf[4057 as i32]=0.01061590234046052;
p.buf[4058 as i32]=0.03105957038364544;
p.buf[4059 as i32]=-0.006205143926470903;
p.buf[4060 as i32]=0.07618987490320608;
p.buf[4061 as i32]=0.0820265985537976;
p.buf[4062 as i32]=0.016281944083501407;
p.buf[4063 as i32]=0.10342545817658942;
p.buf[4064 as i32]=-0.0768884575900627;
p.buf[4065 as i32]=-0.03413044823198741;
p.buf[4066 as i32]=-0.04054610824734868;
p.buf[4067 as i32]=-0.05637757746330521;
p.buf[4068 as i32]=-0.033555461416460375;
p.buf[4069 as i32]=0.005958103548687465;
p.buf[4070 as i32]=0.010862454298175027;
p.buf[4071 as i32]=0.0038972675965618557;
p.buf[4072 as i32]=0.07554845078000763;
p.buf[4073 as i32]=-0.028636930868325305;
p.buf[4074 as i32]=0.03549435428185501;
p.buf[4075 as i32]=-0.10080579621727437;
p.buf[4076 as i32]=0.08500329367678505;
p.buf[4077 as i32]=0.02515358317284722;
p.buf[4078 as i32]=0.05412085693719818;
p.buf[4079 as i32]=0.0688324736471556;
p.buf[4080 as i32]=-0.07187121887133166;
p.buf[4081 as i32]=-0.11622278562093621;
p.buf[4082 as i32]=-0.005403765299759627;
p.buf[4083 as i32]=0.05528800718307305;
p.buf[4084 as i32]=0.03468002926719697;
p.buf[4085 as i32]=-0.03635419452977066;
p.buf[4086 as i32]=0.12009754354659814;
p.buf[4087 as i32]=-0.010434469351818838;
p.buf[4088 as i32]=0.020089578999637033;
p.buf[4089 as i32]=-0.018935523973045425;
p.buf[4090 as i32]=-0.04332284018893961;
p.buf[4091 as i32]=-0.09972038581997798;
p.buf[4092 as i32]=0.10154019430825277;
p.buf[4093 as i32]=0.018152021546745827;
p.buf[4094 as i32]=0.023914444923886342;
p.buf[4095 as i32]=0.10734177738558884;
p.buf[4096 as i32]=0.012204154277297808;
p.buf[4097 as i32]=-0.028216086404434217;
p.buf[4098 as i32]=0.04314503640899884;
p.buf[4099 as i32]=-0.10891274297613437;
p.buf[4100 as i32]=0.11159834308919218;
p.buf[4101 as i32]=-0.04725405829034077;
p.buf[4102 as i32]=-0.031078098779407877;
p.buf[4103 as i32]=-0.10600655759680155;
p.buf[4104 as i32]=0.011308774009006605;
p.buf[4105 as i32]=-0.009746924621506805;
p.buf[4106 as i32]=-0.11826802034553957;
p.buf[4107 as i32]=-0.03389233831213774;
p.buf[4108 as i32]=-0.012178604963324957;
p.buf[4109 as i32]=-0.0009487757840506879;
p.buf[4110 as i32]=0.0297929768513807;
p.buf[4111 as i32]=0.05629768884376721;
p.buf[4112 as i32]=0.008829873053123556;
p.buf[4113 as i32]=-0.021940696587582718;
p.buf[4114 as i32]=-0.05747553222168921;
p.buf[4115 as i32]=-0.040203716318296175;
p.buf[4116 as i32]=-0.045462508552348645;
p.buf[4117 as i32]=0.009114065523283256;
p.buf[4118 as i32]=-0.08149809069617742;
p.buf[4119 as i32]=0.0011766828465904443;
p.buf[4120 as i32]=0.10107808245853137;
p.buf[4121 as i32]=0.08925306705632276;
p.buf[4122 as i32]=0.06820250647654334;
p.buf[4123 as i32]=0.04106490915593364;
p.buf[4124 as i32]=-0.012458176892166722;
p.buf[4125 as i32]=0.01840014629749307;
p.buf[4126 as i32]=-0.06655448491534668;
p.buf[4127 as i32]=0.030841693114142137;
p.buf[4128 as i32]=-0.09521462561230114;
p.buf[4129 as i32]=0.10371484580923794;
p.buf[4130 as i32]=0.017243387975273018;
p.buf[4131 as i32]=-0.09122331397605232;
p.buf[4132 as i32]=-0.02201450686895165;
p.buf[4133 as i32]=0.10810036385493077;
p.buf[4134 as i32]=-0.03584899756364527;
p.buf[4135 as i32]=0.06849640638249749;
p.buf[4136 as i32]=0.07809297421582495;
p.buf[4137 as i32]=0.1395645077540225;
p.buf[4138 as i32]=-0.090363927311642;
p.buf[4139 as i32]=-0.017068481377230296;
p.buf[4140 as i32]=0.026698530605814945;
p.buf[4141 as i32]=-0.001972260034911738;
p.buf[4142 as i32]=-0.012144088943209435;
p.buf[4143 as i32]=-0.03756216069087605;
p.buf[4144 as i32]=0.02952118571077553;
p.buf[4145 as i32]=-0.04099217918208866;
p.buf[4146 as i32]=0.0427366366699657;
p.buf[4147 as i32]=0.06373609123835168;
p.buf[4148 as i32]=0.05100483155333287;
p.buf[4149 as i32]=-0.04189353763446999;
p.buf[4150 as i32]=0.014411798168429942;
p.buf[4151 as i32]=0.005675541586841477;
p.buf[4152 as i32]=0.0710303054088545;
p.buf[4153 as i32]=0.03430399573377946;
p.buf[4154 as i32]=-0.11257714190465115;
p.buf[4155 as i32]=0.049291357191954766;
p.buf[4156 as i32]=0.007386878763463061;
p.buf[4157 as i32]=0.047025669772249104;
p.buf[4158 as i32]=0.0927690808263988;
p.buf[4159 as i32]=0.038150552348253514;
p.buf[4160 as i32]=-0.016268289534814583;
p.buf[4161 as i32]=0.20692929353937964;
p.buf[4162 as i32]=-0.015598072317577642;
p.buf[4163 as i32]=0.1418804942108306;
p.buf[4164 as i32]=-0.24885897032418258;
p.buf[4165 as i32]=0.052581184029390916;
p.buf[4166 as i32]=-0.03704483394564671;
p.buf[4167 as i32]=-0.015733559579595286;
p.buf[4168 as i32]=0.1550295784232689;
p.buf[4169 as i32]=0.20705388984509668;
p.buf[4170 as i32]=0.2380859513485172;
p.buf[4171 as i32]=0.039329413543564236;
p.buf[4172 as i32]=0.00551526248696742;
p.buf[4173 as i32]=-0.2317350236122128;
p.buf[4174 as i32]=-0.08982643684151959;
p.buf[4175 as i32]=-0.15910514632793737;
p.buf[4176 as i32]=-0.0679269762539211;
p.buf[4177 as i32]=-0.004836594084959449;
p.buf[4178 as i32]=-0.07430351565954105;
p.buf[4179 as i32]=0.04138207574152657;
p.buf[4180 as i32]=0.08613990413590049;
p.buf[4181 as i32]=-0.053870455436488315;
p.buf[4182 as i32]=0.11438909698332977;
p.buf[4183 as i32]=0.05047475434423448;
p.buf[4184 as i32]=-0.08397815977003405;
p.buf[4185 as i32]=-0.039786130298091624;
p.buf[4186 as i32]=-0.024620797328300068;
p.buf[4187 as i32]=-0.021290432706619546;
p.buf[4188 as i32]=0.1060681708086855;
p.buf[4189 as i32]=0.12130241109270157;
p.buf[4190 as i32]=-0.0291527536706136;
p.buf[4191 as i32]=0.0642774412274119;
p.buf[4192 as i32]=-0.05822576669176131;
p.buf[4193 as i32]=-0.07632358610863303;
p.buf[4194 as i32]=0.017282698504331714;
p.buf[4195 as i32]=-0.0942351517961069;
p.buf[4196 as i32]=0.1513296004527629;
p.buf[4197 as i32]=0.03303687954099958;
p.buf[4198 as i32]=0.05408658283126323;
p.buf[4199 as i32]=-0.036728037941248494;
p.buf[4200 as i32]=0.07417212541874717;
p.buf[4201 as i32]=0.022979366817122947;
p.buf[4202 as i32]=-0.05599696522328474;
p.buf[4203 as i32]=-0.04536501868610254;
p.buf[4204 as i32]=-0.023516632362121943;
p.buf[4205 as i32]=0.03829465745539836;
p.buf[4206 as i32]=-0.04059248710636631;
p.buf[4207 as i32]=0.11232568915423433;
p.buf[4208 as i32]=-0.03624826113530708;
p.buf[4209 as i32]=-0.038536371614823976;
p.buf[4210 as i32]=0.12465543915084104;
p.buf[4211 as i32]=0.13956211839648364;
p.buf[4212 as i32]=-0.03526116278288307;
p.buf[4213 as i32]=-0.03839370641514371;
p.buf[4214 as i32]=0.020416756812558834;
p.buf[4215 as i32]=0.03739151158224972;
p.buf[4216 as i32]=0.01180228183595033;
p.buf[4217 as i32]=-0.04035972039649182;
p.buf[4218 as i32]=-0.036875610801043096;
p.buf[4219 as i32]=-0.01421626799449203;
p.buf[4220 as i32]=-0.024320846966466483;
p.buf[4221 as i32]=0.00668351179113072;
p.buf[4222 as i32]=0.021263360589605554;
p.buf[4223 as i32]=-0.018949149497733304;
p.buf[4224 as i32]=-0.016200693765154935;
p.buf[4225 as i32]=-0.016414744761851886;
p.buf[4226 as i32]=0.024341095491703164;
p.buf[4227 as i32]=0.028722030313717947;
p.buf[4228 as i32]=0.017381965804254215;
p.buf[4229 as i32]=-0.007073197263960495;
p.buf[4230 as i32]=-0.019386820332914053;
p.buf[4231 as i32]=0.004101835384215922;
p.buf[4232 as i32]=0.01636406964037617;
p.buf[4233 as i32]=-0.045069151856267926;
p.buf[4234 as i32]=-0.029534994793211602;
p.buf[4235 as i32]=-0.019693338639626044;
p.buf[4236 as i32]=-0.010801587518549456;
p.buf[4237 as i32]=-0.04211032797849827;
p.buf[4238 as i32]=-0.04053823567928662;
p.buf[4239 as i32]=0.015432627776629293;
p.buf[4240 as i32]=0.026456730220937714;
p.buf[4241 as i32]=-0.032150076817449684;
p.buf[4242 as i32]=0.1467429234543682;
p.buf[4243 as i32]=-0.03770668086102876;
p.buf[4244 as i32]=-0.041477310372838014;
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
