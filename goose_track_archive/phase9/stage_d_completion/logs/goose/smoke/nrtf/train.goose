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

fn tr_n() -> i64 { return 251; }
fn tr_total() -> i64 { return 2259; }
fn tr_off(i:i64) -> i64 {
  var a:i64[>..]=[];
  a.push(0);
  a.push(12);
  a.push(24);
  a.push(30);
  a.push(37);
  a.push(43);
  a.push(55);
  a.push(67);
  a.push(73);
  a.push(85);
  a.push(91);
  a.push(103);
  a.push(109);
  a.push(121);
  a.push(128);
  a.push(140);
  a.push(152);
  a.push(164);
  a.push(176);
  a.push(188);
  a.push(200);
  a.push(207);
  a.push(219);
  a.push(225);
  a.push(232);
  a.push(238);
  a.push(245);
  a.push(251);
  a.push(257);
  a.push(269);
  a.push(281);
  a.push(288);
  a.push(300);
  a.push(307);
  a.push(319);
  a.push(331);
  a.push(343);
  a.push(355);
  a.push(361);
  a.push(367);
  a.push(373);
  a.push(380);
  a.push(386);
  a.push(398);
  a.push(410);
  a.push(422);
  a.push(434);
  a.push(441);
  a.push(447);
  a.push(453);
  a.push(459);
  a.push(466);
  a.push(472);
  a.push(484);
  a.push(490);
  a.push(496);
  a.push(508);
  a.push(514);
  a.push(521);
  a.push(527);
  a.push(539);
  a.push(551);
  a.push(558);
  a.push(565);
  a.push(577);
  a.push(584);
  a.push(591);
  a.push(597);
  a.push(609);
  a.push(616);
  a.push(628);
  a.push(635);
  a.push(642);
  a.push(649);
  a.push(661);
  a.push(673);
  a.push(685);
  a.push(691);
  a.push(703);
  a.push(715);
  a.push(727);
  a.push(739);
  a.push(746);
  a.push(753);
  a.push(765);
  a.push(777);
  a.push(783);
  a.push(795);
  a.push(802);
  a.push(808);
  a.push(820);
  a.push(832);
  a.push(844);
  a.push(850);
  a.push(862);
  a.push(874);
  a.push(881);
  a.push(887);
  a.push(899);
  a.push(911);
  a.push(923);
  a.push(935);
  a.push(947);
  a.push(959);
  a.push(966);
  a.push(972);
  a.push(984);
  a.push(991);
  a.push(997);
  a.push(1003);
  a.push(1010);
  a.push(1022);
  a.push(1029);
  a.push(1036);
  a.push(1042);
  a.push(1048);
  a.push(1055);
  a.push(1062);
  a.push(1068);
  a.push(1075);
  a.push(1082);
  a.push(1089);
  a.push(1096);
  a.push(1108);
  a.push(1114);
  a.push(1121);
  a.push(1133);
  a.push(1139);
  a.push(1145);
  a.push(1151);
  a.push(1158);
  a.push(1164);
  a.push(1170);
  a.push(1182);
  a.push(1188);
  a.push(1194);
  a.push(1200);
  a.push(1207);
  a.push(1219);
  a.push(1231);
  a.push(1243);
  a.push(1255);
  a.push(1261);
  a.push(1268);
  a.push(1280);
  a.push(1287);
  a.push(1293);
  a.push(1305);
  a.push(1312);
  a.push(1324);
  a.push(1336);
  a.push(1342);
  a.push(1349);
  a.push(1356);
  a.push(1368);
  a.push(1374);
  a.push(1386);
  a.push(1392);
  a.push(1398);
  a.push(1410);
  a.push(1416);
  a.push(1422);
  a.push(1429);
  a.push(1441);
  a.push(1447);
  a.push(1459);
  a.push(1465);
  a.push(1472);
  a.push(1484);
  a.push(1491);
  a.push(1503);
  a.push(1509);
  a.push(1515);
  a.push(1522);
  a.push(1529);
  a.push(1535);
  a.push(1541);
  a.push(1548);
  a.push(1560);
  a.push(1566);
  a.push(1572);
  a.push(1584);
  a.push(1596);
  a.push(1602);
  a.push(1608);
  a.push(1620);
  a.push(1627);
  a.push(1633);
  a.push(1640);
  a.push(1652);
  a.push(1659);
  a.push(1665);
  a.push(1677);
  a.push(1689);
  a.push(1696);
  a.push(1708);
  a.push(1720);
  a.push(1732);
  a.push(1744);
  a.push(1750);
  a.push(1762);
  a.push(1768);
  a.push(1780);
  a.push(1792);
  a.push(1799);
  a.push(1805);
  a.push(1817);
  a.push(1824);
  a.push(1831);
  a.push(1837);
  a.push(1849);
  a.push(1855);
  a.push(1867);
  a.push(1879);
  a.push(1891);
  a.push(1903);
  a.push(1915);
  a.push(1927);
  a.push(1939);
  a.push(1951);
  a.push(1957);
  a.push(1969);
  a.push(1981);
  a.push(1987);
  a.push(1994);
  a.push(2006);
  a.push(2018);
  a.push(2025);
  a.push(2037);
  a.push(2049);
  a.push(2061);
  a.push(2073);
  a.push(2080);
  a.push(2092);
  a.push(2098);
  a.push(2104);
  a.push(2111);
  a.push(2118);
  a.push(2130);
  a.push(2137);
  a.push(2144);
  a.push(2156);
  a.push(2162);
  a.push(2168);
  a.push(2180);
  a.push(2192);
  a.push(2204);
  a.push(2216);
  a.push(2223);
  a.push(2235);
  a.push(2247);
  return a[i as i32]; }
fn tr_len(i:i64) -> i64 { var a:i64[>..]=[];
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(6);
  a.push(7);
  a.push(6);
  a.push(7);
  a.push(6);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(6);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(6);
  a.push(6);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(7);
  a.push(12);
  a.push(7);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(7);
  a.push(7);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(6);
  a.push(7);
  a.push(12);
  a.push(7);
  a.push(7);
  a.push(6);
  a.push(6);
  a.push(7);
  a.push(7);
  a.push(6);
  a.push(7);
  a.push(7);
  a.push(7);
  a.push(7);
  a.push(12);
  a.push(6);
  a.push(7);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(6);
  a.push(7);
  a.push(6);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(6);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(7);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(7);
  a.push(7);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(7);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(7);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(7);
  a.push(7);
  a.push(6);
  a.push(6);
  a.push(7);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(7);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(7);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(7);
  a.push(7);
  a.push(12);
  a.push(7);
  a.push(7);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(12);
  return a[i as i32]; }
fn tr_tok(i:i64) -> i64 { var a:i64[>..]=[];
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(12);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(22);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(3);
  a.push(16);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(33);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(16);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(3);
  a.push(26);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(3);
  a.push(15);
  a.push(30);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(4);
  a.push(12);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(34);
  a.push(9);
  a.push(30);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(33);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(3);
  a.push(5);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(34);
  a.push(21);
  a.push(33);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(3);
  a.push(16);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(9);
  a.push(12);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(5);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(34);
  a.push(10);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(25);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(3);
  a.push(4);
  a.push(30);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(3);
  a.push(4);
  a.push(35);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(15);
  a.push(33);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(25);
  a.push(29);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(3);
  a.push(25);
  a.push(35);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(9);
  a.push(33);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(24);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(9);
  a.push(35);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(34);
  a.push(9);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(25);
  a.push(12);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(34);
  a.push(21);
  a.push(12);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(3);
  a.push(26);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(3);
  a.push(16);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(26);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(21);
  a.push(12);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(34);
  a.push(9);
  a.push(29);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(34);
  a.push(22);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(16);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(34);
  a.push(9);
  a.push(29);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(26);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(22);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(5);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(34);
  a.push(22);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(25);
  a.push(33);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(28);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(22);
  a.push(34);
  a.push(31);
  a.push(24);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(10);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(3);
  a.push(15);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(5);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(28);
  a.push(3);
  a.push(25);
  a.push(29);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(4);
  a.push(12);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(26);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(3);
  a.push(15);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(34);
  a.push(9);
  a.push(29);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(3);
  a.push(25);
  a.push(30);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(34);
  a.push(9);
  a.push(30);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(15);
  a.push(29);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(30);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(25);
  a.push(30);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(33);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(25);
  a.push(35);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(4);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(4);
  a.push(12);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(28);
  a.push(34);
  a.push(22);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(34);
  a.push(10);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(5);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(34);
  a.push(21);
  a.push(29);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(15);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(25);
  a.push(33);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(10);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(3);
  a.push(4);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(29);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(24);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(34);
  a.push(10);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(15);
  a.push(33);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(5);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(25);
  a.push(30);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(34);
  a.push(10);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(34);
  a.push(21);
  a.push(29);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(28);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(25);
  a.push(30);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(9);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(25);
  a.push(30);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(22);
  a.push(3);
  a.push(14);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(34);
  a.push(21);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(34);
  a.push(9);
  a.push(29);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(9);
  a.push(29);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(26);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(3);
  a.push(4);
  a.push(35);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(5);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(34);
  a.push(22);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(25);
  a.push(29);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(31);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(15);
  a.push(12);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(34);
  a.push(9);
  a.push(30);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(26);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(22);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(26);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(22);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(34);
  a.push(10);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(5);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(9);
  a.push(29);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(26);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(4);
  a.push(29);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(26);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(31);
  a.push(24);
  a.push(3);
  a.push(5);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(33);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(3);
  a.push(15);
  a.push(33);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(3);
  a.push(25);
  a.push(35);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(34);
  a.push(22);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(25);
  a.push(35);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(30);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(10);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(16);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(9);
  a.push(30);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(5);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(26);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(6);
  a.push(2);
  return a[i as i32]; }
fn va_n() -> i64 { return 54; }
fn va_total() -> i64 { return 518; }
fn va_off(i:i64) -> i64 {
  var a:i64[>..]=[];
  a.push(0);
  a.push(7);
  a.push(14);
  a.push(26);
  a.push(32);
  a.push(44);
  a.push(51);
  a.push(58);
  a.push(65);
  a.push(72);
  a.push(84);
  a.push(96);
  a.push(108);
  a.push(115);
  a.push(127);
  a.push(139);
  a.push(145);
  a.push(151);
  a.push(163);
  a.push(175);
  a.push(187);
  a.push(199);
  a.push(205);
  a.push(217);
  a.push(229);
  a.push(241);
  a.push(248);
  a.push(260);
  a.push(272);
  a.push(284);
  a.push(290);
  a.push(302);
  a.push(314);
  a.push(326);
  a.push(338);
  a.push(350);
  a.push(362);
  a.push(368);
  a.push(380);
  a.push(392);
  a.push(399);
  a.push(405);
  a.push(417);
  a.push(423);
  a.push(429);
  a.push(436);
  a.push(442);
  a.push(449);
  a.push(461);
  a.push(468);
  a.push(480);
  a.push(492);
  a.push(504);
  a.push(511);
  return a[i as i32]; }
fn va_len(i:i64) -> i64 { var a:i64[>..]=[];
  a.push(7);
  a.push(7);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(7);
  a.push(7);
  a.push(7);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(7);
  a.push(6);
  a.push(7);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(7);
  return a[i as i32]; }
fn va_tok(i:i64) -> i64 { var a:i64[>..]=[];
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(25);
  a.push(29);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(29);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(34);
  a.push(22);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(15);
  a.push(30);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(28);
  a.push(34);
  a.push(9);
  a.push(29);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(25);
  a.push(29);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(15);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(34);
  a.push(9);
  a.push(30);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(5);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(34);
  a.push(22);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(16);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(16);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(25);
  a.push(12);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(3);
  a.push(26);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(31);
  a.push(24);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(22);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(24);
  a.push(34);
  a.push(9);
  a.push(12);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(3);
  a.push(16);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(28);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(25);
  a.push(33);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(15);
  a.push(33);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(34);
  a.push(9);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(33);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(30);
  a.push(2);
  return a[i as i32]; }
fn te_n() -> i64 { return 55; }
fn te_total() -> i64 { return 524; }
fn te_off(i:i64) -> i64 {
  var a:i64[>..]=[];
  a.push(0);
  a.push(6);
  a.push(18);
  a.push(25);
  a.push(31);
  a.push(43);
  a.push(49);
  a.push(56);
  a.push(62);
  a.push(69);
  a.push(81);
  a.push(93);
  a.push(105);
  a.push(117);
  a.push(123);
  a.push(135);
  a.push(141);
  a.push(147);
  a.push(153);
  a.push(165);
  a.push(171);
  a.push(177);
  a.push(189);
  a.push(201);
  a.push(213);
  a.push(225);
  a.push(237);
  a.push(249);
  a.push(261);
  a.push(273);
  a.push(285);
  a.push(297);
  a.push(309);
  a.push(316);
  a.push(328);
  a.push(335);
  a.push(341);
  a.push(353);
  a.push(365);
  a.push(372);
  a.push(384);
  a.push(390);
  a.push(397);
  a.push(403);
  a.push(415);
  a.push(427);
  a.push(439);
  a.push(451);
  a.push(463);
  a.push(469);
  a.push(481);
  a.push(493);
  a.push(499);
  a.push(506);
  a.push(512);
  return a[i as i32]; }
fn te_len(i:i64) -> i64 { var a:i64[>..]=[];
  a.push(6);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(7);
  a.push(6);
  a.push(7);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(6);
  a.push(12);
  a.push(6);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(7);
  a.push(12);
  a.push(6);
  a.push(7);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(12);
  a.push(12);
  a.push(6);
  a.push(7);
  a.push(6);
  a.push(12);
  return a[i as i32]; }
fn te_tok(i:i64) -> i64 { var a:i64[>..]=[];
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(34);
  a.push(22);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(25);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(28);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(9);
  a.push(29);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(33);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(34);
  a.push(22);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(34);
  a.push(22);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(34);
  a.push(10);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(3);
  a.push(25);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(32);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(34);
  a.push(22);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(32);
  a.push(3);
  a.push(16);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(24);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(3);
  a.push(5);
  a.push(3);
  a.push(8);
  a.push(20);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(10);
  a.push(34);
  a.push(18);
  a.push(28);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(24);
  a.push(34);
  a.push(21);
  a.push(29);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(34);
  a.push(10);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(4);
  a.push(29);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(18);
  a.push(20);
  a.push(3);
  a.push(26);
  a.push(34);
  a.push(18);
  a.push(19);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(33);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(3);
  a.push(15);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(3);
  a.push(6);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(28);
  a.push(3);
  a.push(15);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(24);
  a.push(34);
  a.push(9);
  a.push(7);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(18);
  a.push(24);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(20);
  a.push(3);
  a.push(4);
  a.push(7);
  a.push(3);
  a.push(8);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(16);
  a.push(3);
  a.push(8);
  a.push(28);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(34);
  a.push(10);
  a.push(3);
  a.push(14);
  a.push(24);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(19);
  a.push(34);
  a.push(23);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(32);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(34);
  a.push(21);
  a.push(7);
  a.push(34);
  a.push(13);
  a.push(20);
  a.push(3);
  a.push(17);
  a.push(2);
  a.push(3);
  a.push(14);
  a.push(20);
  a.push(34);
  a.push(11);
  a.push(2);
  a.push(34);
  a.push(31);
  a.push(32);
  a.push(34);
  a.push(9);
  a.push(35);
  a.push(2);
  a.push(34);
  a.push(13);
  a.push(28);
  a.push(3);
  a.push(27);
  a.push(2);
  a.push(36);
  a.push(34);
  a.push(13);
  a.push(19);
  a.push(3);
  a.push(26);
  a.push(3);
  a.push(8);
  a.push(19);
  a.push(3);
  a.push(17);
  a.push(2);
  return a[i as i32]; }

fn absf(x:f64)->f64 { if x<0.0 { return -x; } return x; }
fn grad_l2(g: TFParams&) -> f64 {
    var s:f64=0.0;
    for i in 0..g.n { let v=g.buf[i as i32]; s=s+v*v; }
    return sqrt(s);
}

fn eval_split(prefix:i64, nseq:i64, cfg: TFConfig&, p: TFParams&) -> f64, f64 {
    var total_loss:f64=0.0; var total_tok:i64=0; var correct:i64=0;
    for si in 0..nseq {
        var sl:i64=0;
        if prefix==0 { sl=tr_len(si); } else if prefix==1 { sl=va_len(si); } else { sl=te_len(si); }
        if sl < 2 { continue; }
        var tokens:i64[>..]=[]; var targets:i64[>..]=[];
        for j in 0..(sl-1) {
            var tok:i64=0;
            if prefix==0 { tok=tr_tok(tr_off(si)+j); } else if prefix==1 { tok=va_tok(va_off(si)+j); } else { tok=te_tok(te_off(si)+j); }
            tokens.push(tok);
        }
        for j in 1..sl {
            var tok:i64=0;
            if prefix==0 { tok=tr_tok(tr_off(si)+j); } else if prefix==1 { tok=va_tok(va_off(si)+j); } else { tok=te_tok(te_off(si)+j); }
            targets.push(tok);
        }
        let c,ok = tf_forward(tokens, sl-1, cfg, p);
        if !ok { continue; }
        for i in 0..(sl-1) {
            let tgt=targets[i as i32];
            var mval:f64=-1000000000.0;
            for j in 0..cfg.vocab { let lv=c.buf[(c.o_logits+i*cfg.vocab+j) as i32]; if lv>mval { mval=lv; } }
            var se:f64=0.0;
            for j in 0..cfg.vocab { se=se+exp(c.buf[(c.o_logits+i*cfg.vocab+j) as i32]-mval); }
            total_loss = total_loss + (mval+log(se) - c.buf[(c.o_logits+i*cfg.vocab+tgt) as i32]);
            var bi:i64=0; var bv:f64=-1000000000.0;
            for j in 0..cfg.vocab { let lv=c.buf[(c.o_logits+i*cfg.vocab+j) as i32]; if lv>bv { bv=lv; bi=j; } }
            if bi==tgt { correct=correct+1; }
            total_tok=total_tok+1;
        }
    }
    if total_tok>0 { return total_loss/(total_tok as f64), (correct as f64)/(total_tok as f64); }
    return 0.0,0.0;
}

fn main() {
    let cfg = TFConfig { vocab:37, seq:48, d_model:16, n_heads:2, d_ff:32 };
    var p = tf_init_params(cfg, 42);
    var v = tf_zero_grads_like(p);
    let lr:f64=0.03; let mom:f64=0.9; let wd:f64=0.0;
    let steps:i64=20;
    let train_n:i64=tr_n(); let val_n:i64=va_n(); let test_n:i64=te_n();
    let init_tl, init_ta = eval_split(0, train_n, cfg, p);
    print("init_train_loss=", init_tl, " init_train_acc=", init_ta);
    var grad_clip_count:i64=0;
    for step in 0..steps {
        let si = step % train_n;
        let sl = tr_len(si);
        if sl < 2 { continue; }
        var tokens:i64[>..]=[]; var targets:i64[>..]=[];
        for j in 0..(sl-1) { tokens.push(tr_tok(tr_off(si)+j)); }
        for j in 1..sl { targets.push(tr_tok(tr_off(si)+j)); }
        var g = tf_zero_grads_like(p);
        let c,okf = tf_forward(tokens, sl-1, cfg, p);
        let loss,okb = tf_backward(tokens, targets, sl-1, cfg, p, c, g);
        if !okf || !okb { print("FAIL_STEP", step); }
        let gn = grad_l2(g);
        let clipped = clip_grad_flat(g, 1.0);
        if clipped > 0.0 { grad_clip_count = grad_clip_count + 1; }
        sgd_step_flat(lr, mom, wd, p, g, v);
        if step==0 || step==49 || step==99 || step==149 || step==199 || step==299 || step==steps-1 {
            let tl, ta = eval_split(0, 64, cfg, p);
            let vl, va = eval_split(1, val_n, cfg, p);
            print("step=", step+1, " sample_loss=", loss, " train_loss=", tl, " train_acc=", ta, " val_loss=", vl, " val_acc=", va, " grad_l2=", gn, " grad_clipped=", clipped, " clip_count=", grad_clip_count);
        }
    }
    let ftl, fta = eval_split(0, train_n, cfg, p);
    let fvl, fva = eval_split(1, val_n, cfg, p);
    let tel, tea = eval_split(2, test_n, cfg, p);
    print("final_train_loss=", ftl, " final_train_acc=", fta);
    print("final_val_loss=", fvl, " final_val_acc=", fva);
    print("final_test_loss=", tel, " final_test_acc=", tea);
    print("grad_clip_count=", grad_clip_count);
    print("CKPT_BEGIN");
    print("ckpt.vocab=37");
    print("ckpt.seq=48");
    print("ckpt.d_model=16");
    print("ckpt.n_heads=2");
    print("ckpt.d_ff=32");
    print("ckpt.seed=42");
    print("ckpt.steps=20");
    print("ckpt.n=", p.n);
    for i in 0..p.n { print("p.", i, "=", p.buf[i as i32]); }
    print("CKPT_END");
}
