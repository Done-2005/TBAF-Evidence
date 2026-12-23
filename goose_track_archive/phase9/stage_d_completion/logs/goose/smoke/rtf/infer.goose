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
p.buf[64 as i32]=0.04879942145678176;
p.buf[65 as i32]=0.04163765171554172;
p.buf[66 as i32]=0.052785155727916;
p.buf[67 as i32]=-0.015914116144478477;
p.buf[68 as i32]=-0.031618263664885495;
p.buf[69 as i32]=-0.016517156649694328;
p.buf[70 as i32]=0.01617605153557033;
p.buf[71 as i32]=0.004119047720081956;
p.buf[72 as i32]=-0.0520961447618548;
p.buf[73 as i32]=0.039164461753662234;
p.buf[74 as i32]=0.027682306454808243;
p.buf[75 as i32]=0.027013419356885244;
p.buf[76 as i32]=0.046863529443332205;
p.buf[77 as i32]=-0.07603179102819599;
p.buf[78 as i32]=0.06820819574155121;
p.buf[79 as i32]=0.006179004075474465;
p.buf[80 as i32]=0.04291868751193721;
p.buf[81 as i32]=-0.040261705957620915;
p.buf[82 as i32]=0.04176741974533054;
p.buf[83 as i32]=0.1196125919513007;
p.buf[84 as i32]=-0.05750571699724647;
p.buf[85 as i32]=0.019064209474842386;
p.buf[86 as i32]=0.11698829840645518;
p.buf[87 as i32]=0.07659135428431156;
p.buf[88 as i32]=0.05616712984474456;
p.buf[89 as i32]=-0.061636443281620004;
p.buf[90 as i32]=-0.06856965372173983;
p.buf[91 as i32]=-0.15178944532474442;
p.buf[92 as i32]=0.057420728095390505;
p.buf[93 as i32]=0.025745876879913032;
p.buf[94 as i32]=-0.0662526215411209;
p.buf[95 as i32]=0.11980008781457256;
p.buf[96 as i32]=-0.0426513754120217;
p.buf[97 as i32]=-0.111658504701252;
p.buf[98 as i32]=0.04889730655544135;
p.buf[99 as i32]=0.09738650286410269;
p.buf[100 as i32]=0.14552500404103472;
p.buf[101 as i32]=-0.021614345317459403;
p.buf[102 as i32]=-0.036765244143141286;
p.buf[103 as i32]=0.02666364476735067;
p.buf[104 as i32]=0.10057525861093305;
p.buf[105 as i32]=0.06776079870450268;
p.buf[106 as i32]=0.08444181263188319;
p.buf[107 as i32]=0.03006645953106292;
p.buf[108 as i32]=-0.07053625264223395;
p.buf[109 as i32]=-0.02291700351753675;
p.buf[110 as i32]=-0.14098633021483944;
p.buf[111 as i32]=0.13338842435174472;
p.buf[112 as i32]=0.08512940356057477;
p.buf[113 as i32]=0.015313350748831563;
p.buf[114 as i32]=-0.010180753643960776;
p.buf[115 as i32]=-0.027626093903994238;
p.buf[116 as i32]=-0.03806584229112369;
p.buf[117 as i32]=-0.03883327583696273;
p.buf[118 as i32]=-0.05376584377629898;
p.buf[119 as i32]=-0.02100126835031098;
p.buf[120 as i32]=0.05115608038943615;
p.buf[121 as i32]=0.017471226999145467;
p.buf[122 as i32]=0.07081009374012862;
p.buf[123 as i32]=0.11658700649960142;
p.buf[124 as i32]=-0.006135192135448308;
p.buf[125 as i32]=-0.12187400339409402;
p.buf[126 as i32]=0.02787608383936055;
p.buf[127 as i32]=-0.04839146668779132;
p.buf[128 as i32]=-0.03701524733346976;
p.buf[129 as i32]=-0.06088378379953226;
p.buf[130 as i32]=-0.02849797285377647;
p.buf[131 as i32]=0.11364224033181454;
p.buf[132 as i32]=-0.009710198924133924;
p.buf[133 as i32]=0.008015489661869542;
p.buf[134 as i32]=-0.022042213953594892;
p.buf[135 as i32]=-0.024628683107169175;
p.buf[136 as i32]=-0.003346692102663823;
p.buf[137 as i32]=0.015114891856366776;
p.buf[138 as i32]=0.07411788875738004;
p.buf[139 as i32]=-0.046987617278379315;
p.buf[140 as i32]=0.02701261675456018;
p.buf[141 as i32]=-0.0020847718101542454;
p.buf[142 as i32]=-0.003923535165423342;
p.buf[143 as i32]=-0.06031890865642222;
p.buf[144 as i32]=0.009407027612871164;
p.buf[145 as i32]=0.05929568890987308;
p.buf[146 as i32]=-0.05911939832035806;
p.buf[147 as i32]=-0.019910900393320437;
p.buf[148 as i32]=-0.024975256459928777;
p.buf[149 as i32]=0.07158926944253335;
p.buf[150 as i32]=-0.0694141021318257;
p.buf[151 as i32]=0.054212957473289775;
p.buf[152 as i32]=-0.024324091943423127;
p.buf[153 as i32]=-0.06139393789819479;
p.buf[154 as i32]=0.014586548632205201;
p.buf[155 as i32]=-0.00026932381521449305;
p.buf[156 as i32]=-0.13170033272059442;
p.buf[157 as i32]=-0.14014616448427739;
p.buf[158 as i32]=0.11437662053746554;
p.buf[159 as i32]=0.027316197779005232;
p.buf[160 as i32]=0.00685963046698803;
p.buf[161 as i32]=-0.05964544698707819;
p.buf[162 as i32]=0.04296069450664939;
p.buf[163 as i32]=0.104168478569864;
p.buf[164 as i32]=0.07446991384814261;
p.buf[165 as i32]=-0.04534168079903312;
p.buf[166 as i32]=-0.06768207575732278;
p.buf[167 as i32]=-0.13792239715022014;
p.buf[168 as i32]=0.05625741201232549;
p.buf[169 as i32]=0.025453223756305446;
p.buf[170 as i32]=-0.0456752485193513;
p.buf[171 as i32]=0.09025741798546322;
p.buf[172 as i32]=-0.07693733998678202;
p.buf[173 as i32]=0.05184247079101087;
p.buf[174 as i32]=-0.02330084510175041;
p.buf[175 as i32]=-0.10587014609961427;
p.buf[176 as i32]=0.08445316908776761;
p.buf[177 as i32]=0.10521365308607365;
p.buf[178 as i32]=-0.05831448917934454;
p.buf[179 as i32]=-0.034775925483238365;
p.buf[180 as i32]=0.007024219614950162;
p.buf[181 as i32]=0.036231159900335;
p.buf[182 as i32]=0.10987461856447588;
p.buf[183 as i32]=-0.10140722359350561;
p.buf[184 as i32]=-0.011711057879621956;
p.buf[185 as i32]=0.08045100180061783;
p.buf[186 as i32]=-0.1155627757082214;
p.buf[187 as i32]=0.1028273207873943;
p.buf[188 as i32]=-0.061277917343168974;
p.buf[189 as i32]=0.02920503361905614;
p.buf[190 as i32]=0.11961675598955383;
p.buf[191 as i32]=-0.057821606689379745;
p.buf[192 as i32]=0.044539501239119456;
p.buf[193 as i32]=0.20672796212751957;
p.buf[194 as i32]=0.08939235527109278;
p.buf[195 as i32]=-0.19062498453192483;
p.buf[196 as i32]=-0.20731234042308577;
p.buf[197 as i32]=0.1759948099467752;
p.buf[198 as i32]=0.07041688441339514;
p.buf[199 as i32]=0.0896943577382289;
p.buf[200 as i32]=-0.0019410217611571384;
p.buf[201 as i32]=0.2746788120277453;
p.buf[202 as i32]=-0.19527073762567812;
p.buf[203 as i32]=-0.07921523953086171;
p.buf[204 as i32]=0.07373865454849064;
p.buf[205 as i32]=-0.24208016926276468;
p.buf[206 as i32]=-0.12765667509323533;
p.buf[207 as i32]=0.01156691450088762;
p.buf[208 as i32]=-0.016882876269074344;
p.buf[209 as i32]=-0.054520032407252755;
p.buf[210 as i32]=-0.08884162121309978;
p.buf[211 as i32]=0.0316066747492294;
p.buf[212 as i32]=0.054991330866585794;
p.buf[213 as i32]=-0.018024749596840292;
p.buf[214 as i32]=0.008738029032106676;
p.buf[215 as i32]=0.023089361138368198;
p.buf[216 as i32]=0.002838006888842712;
p.buf[217 as i32]=0.05056493329128703;
p.buf[218 as i32]=0.039636126829875135;
p.buf[219 as i32]=-0.05882107100792501;
p.buf[220 as i32]=-0.0031614835785248037;
p.buf[221 as i32]=0.004888444317508973;
p.buf[222 as i32]=-0.007875403977351252;
p.buf[223 as i32]=-0.005489510245729141;
p.buf[224 as i32]=0.0010693258741638597;
p.buf[225 as i32]=-0.039001577020167516;
p.buf[226 as i32]=0.00826411225283831;
p.buf[227 as i32]=0.06380939473496841;
p.buf[228 as i32]=-0.05303409300484804;
p.buf[229 as i32]=0.05135865804742645;
p.buf[230 as i32]=0.03611509795610999;
p.buf[231 as i32]=0.04596531392420187;
p.buf[232 as i32]=0.08871966393548157;
p.buf[233 as i32]=0.013073400564941438;
p.buf[234 as i32]=-0.067580825704289;
p.buf[235 as i32]=0.0643333107004934;
p.buf[236 as i32]=-0.01589725100679712;
p.buf[237 as i32]=0.05529805890642819;
p.buf[238 as i32]=0.07070298202378372;
p.buf[239 as i32]=0.07431424633938674;
p.buf[240 as i32]=-0.013882946438638506;
p.buf[241 as i32]=-0.023350501825304962;
p.buf[242 as i32]=-0.08202755903602463;
p.buf[243 as i32]=-0.0407014995252698;
p.buf[244 as i32]=-0.048289831918351574;
p.buf[245 as i32]=0.028884035076290247;
p.buf[246 as i32]=0.04200432843023896;
p.buf[247 as i32]=0.030182891086298808;
p.buf[248 as i32]=-0.10598308746287781;
p.buf[249 as i32]=0.007246937914565113;
p.buf[250 as i32]=0.04776129708198645;
p.buf[251 as i32]=-0.028264062675498774;
p.buf[252 as i32]=-0.01846228087600803;
p.buf[253 as i32]=0.00769777266718864;
p.buf[254 as i32]=0.0673763330221545;
p.buf[255 as i32]=-0.0637491065678544;
p.buf[256 as i32]=-0.035336378933602884;
p.buf[257 as i32]=-0.0003238832037842248;
p.buf[258 as i32]=0.06568682256453695;
p.buf[259 as i32]=-0.060382633502988566;
p.buf[260 as i32]=0.08455331892759994;
p.buf[261 as i32]=-0.030713601717566062;
p.buf[262 as i32]=0.06494930818862389;
p.buf[263 as i32]=0.06885234142219247;
p.buf[264 as i32]=0.024503579537112248;
p.buf[265 as i32]=0.06460702577001293;
p.buf[266 as i32]=-0.036295253033343015;
p.buf[267 as i32]=-0.05593407903711463;
p.buf[268 as i32]=0.03957381269280397;
p.buf[269 as i32]=0.08801244246780844;
p.buf[270 as i32]=0.04681529813994773;
p.buf[271 as i32]=0.026689396072083343;
p.buf[272 as i32]=0.00017019586356705483;
p.buf[273 as i32]=0.017721971047384752;
p.buf[274 as i32]=-0.053665250123369104;
p.buf[275 as i32]=-0.056134527307957593;
p.buf[276 as i32]=0.08264476259119123;
p.buf[277 as i32]=-0.0006369404089871266;
p.buf[278 as i32]=0.06490500321357136;
p.buf[279 as i32]=0.07111282143701005;
p.buf[280 as i32]=-0.03197907712889825;
p.buf[281 as i32]=-0.061711003147506445;
p.buf[282 as i32]=0.05017639515779395;
p.buf[283 as i32]=0.05952571268588796;
p.buf[284 as i32]=-0.02865240520381306;
p.buf[285 as i32]=-0.0267831263893287;
p.buf[286 as i32]=-0.06342174323205431;
p.buf[287 as i32]=0.042654077923915165;
p.buf[288 as i32]=-0.08845060132740377;
p.buf[289 as i32]=0.029279885541807313;
p.buf[290 as i32]=-0.07944414756024203;
p.buf[291 as i32]=0.020679846500514597;
p.buf[292 as i32]=0.04234496211603946;
p.buf[293 as i32]=-0.03356914177408126;
p.buf[294 as i32]=0.10142095108521369;
p.buf[295 as i32]=0.011121237192019;
p.buf[296 as i32]=-0.051578571722976474;
p.buf[297 as i32]=-0.0058796526483185;
p.buf[298 as i32]=-0.032953512071542075;
p.buf[299 as i32]=0.006207198067727082;
p.buf[300 as i32]=0.000649255872359305;
p.buf[301 as i32]=-0.07405640147186901;
p.buf[302 as i32]=-0.09218925226233098;
p.buf[303 as i32]=0.06309137153823127;
p.buf[304 as i32]=0.05190157770603115;
p.buf[305 as i32]=-0.00996727756240968;
p.buf[306 as i32]=-0.05231046610881882;
p.buf[307 as i32]=0.07475722385956782;
p.buf[308 as i32]=-0.05315913962873854;
p.buf[309 as i32]=0.009337384294663275;
p.buf[310 as i32]=0.042307496178516625;
p.buf[311 as i32]=-0.007822157804228002;
p.buf[312 as i32]=0.02387121072716387;
p.buf[313 as i32]=-0.06053838689147564;
p.buf[314 as i32]=0.10840352882925168;
p.buf[315 as i32]=-0.0024263136731064094;
p.buf[316 as i32]=0.07014568566157081;
p.buf[317 as i32]=0.004837573208386524;
p.buf[318 as i32]=-0.07456475989743457;
p.buf[319 as i32]=0.017196673995604515;
p.buf[320 as i32]=-0.08493641408110092;
p.buf[321 as i32]=0.048683308106436916;
p.buf[322 as i32]=-0.08261132081252415;
p.buf[323 as i32]=-0.016212369476496704;
p.buf[324 as i32]=0.08733079655699459;
p.buf[325 as i32]=-0.07150162060754847;
p.buf[326 as i32]=0.07268362671560569;
p.buf[327 as i32]=-0.013866077502596524;
p.buf[328 as i32]=-0.015160561247930754;
p.buf[329 as i32]=-0.05884956127949704;
p.buf[330 as i32]=0.027155923545520173;
p.buf[331 as i32]=0.06184916364161252;
p.buf[332 as i32]=0.08564846730657485;
p.buf[333 as i32]=-0.024209767057325002;
p.buf[334 as i32]=-0.052678019210294295;
p.buf[335 as i32]=0.06921322608916695;
p.buf[336 as i32]=0.0841751838658587;
p.buf[337 as i32]=-0.07613579923690737;
p.buf[338 as i32]=-0.027208423294676834;
p.buf[339 as i32]=0.051600208391780186;
p.buf[340 as i32]=0.046154824936447666;
p.buf[341 as i32]=-0.09840523232119841;
p.buf[342 as i32]=-0.059045716545698665;
p.buf[343 as i32]=-0.054422052545798974;
p.buf[344 as i32]=-0.022153825307857453;
p.buf[345 as i32]=-0.09066620050423702;
p.buf[346 as i32]=0.0262699817842385;
p.buf[347 as i32]=-0.08665818101822959;
p.buf[348 as i32]=0.04487230513121472;
p.buf[349 as i32]=-0.06748362491869662;
p.buf[350 as i32]=0.041784549531182894;
p.buf[351 as i32]=0.022674928753885545;
p.buf[352 as i32]=0.024393515865811847;
p.buf[353 as i32]=-0.015176361570399012;
p.buf[354 as i32]=-0.02472517720296014;
p.buf[355 as i32]=-0.04701898467445549;
p.buf[356 as i32]=0.0065140808045323255;
p.buf[357 as i32]=-0.007125675200655305;
p.buf[358 as i32]=-0.002305150815578125;
p.buf[359 as i32]=-0.0869555678820988;
p.buf[360 as i32]=0.050348899990447886;
p.buf[361 as i32]=0.06328466744099531;
p.buf[362 as i32]=0.09189536002181907;
p.buf[363 as i32]=0.07366672334364859;
p.buf[364 as i32]=0.020290156052272253;
p.buf[365 as i32]=0.06519884871359596;
p.buf[366 as i32]=0.04780866827943254;
p.buf[367 as i32]=0.0935408840222642;
p.buf[368 as i32]=0.04129573522080874;
p.buf[369 as i32]=-0.10878690841705754;
p.buf[370 as i32]=-0.0023822899363686346;
p.buf[371 as i32]=0.10125735269690908;
p.buf[372 as i32]=-0.019360506780314004;
p.buf[373 as i32]=-0.022144359721041625;
p.buf[374 as i32]=-0.05762302904950591;
p.buf[375 as i32]=0.0834583210761313;
p.buf[376 as i32]=-0.06098171066729034;
p.buf[377 as i32]=-0.0837835861124796;
p.buf[378 as i32]=-0.070889051736223;
p.buf[379 as i32]=-0.10163753663677344;
p.buf[380 as i32]=-0.070497620080889;
p.buf[381 as i32]=0.06693502557743675;
p.buf[382 as i32]=0.08918033349368845;
p.buf[383 as i32]=0.06281716947166376;
p.buf[384 as i32]=0.06510440151103067;
p.buf[385 as i32]=0.016939466166314632;
p.buf[386 as i32]=-0.0604362098732245;
p.buf[387 as i32]=0.04364135571930425;
p.buf[388 as i32]=0.004923832434516252;
p.buf[389 as i32]=0.0446338435845853;
p.buf[390 as i32]=0.03043976512665333;
p.buf[391 as i32]=0.013477311759446052;
p.buf[392 as i32]=0.038949966827968883;
p.buf[393 as i32]=-0.03547498280675445;
p.buf[394 as i32]=0.05163247636197623;
p.buf[395 as i32]=0.046093261374074476;
p.buf[396 as i32]=-0.04774512591819664;
p.buf[397 as i32]=-0.00844312238173532;
p.buf[398 as i32]=-0.04445600198311931;
p.buf[399 as i32]=0.07146269867853339;
p.buf[400 as i32]=0.011016373358382658;
p.buf[401 as i32]=-0.0818806756808459;
p.buf[402 as i32]=-0.08077426362303156;
p.buf[403 as i32]=0.012067109933655833;
p.buf[404 as i32]=0.029872597839865792;
p.buf[405 as i32]=0.061959254720972065;
p.buf[406 as i32]=0.029947965114392988;
p.buf[407 as i32]=0.030957023833780045;
p.buf[408 as i32]=-0.0185142314902879;
p.buf[409 as i32]=0.022266833971325246;
p.buf[410 as i32]=0.04360978097853581;
p.buf[411 as i32]=-0.00010291213231925723;
p.buf[412 as i32]=0.02005732483519477;
p.buf[413 as i32]=0.0029364892295843424;
p.buf[414 as i32]=0.09471897296307887;
p.buf[415 as i32]=-0.0008733058655761136;
p.buf[416 as i32]=0.011392996412164402;
p.buf[417 as i32]=0.007947176049691721;
p.buf[418 as i32]=-0.04684398522813701;
p.buf[419 as i32]=0.09523333901257029;
p.buf[420 as i32]=-0.013838898025177371;
p.buf[421 as i32]=0.04154656468486238;
p.buf[422 as i32]=-0.0033010944722174427;
p.buf[423 as i32]=-0.07404562148341885;
p.buf[424 as i32]=-0.005886243746196392;
p.buf[425 as i32]=0.0013093221680427782;
p.buf[426 as i32]=0.09331549746737443;
p.buf[427 as i32]=0.0020017399059860763;
p.buf[428 as i32]=-0.06658372345859806;
p.buf[429 as i32]=-0.014071498324598683;
p.buf[430 as i32]=-0.003353569565402415;
p.buf[431 as i32]=-0.010177802532247406;
p.buf[432 as i32]=-0.10028215896365991;
p.buf[433 as i32]=0.059220596099874546;
p.buf[434 as i32]=-0.0855795322287952;
p.buf[435 as i32]=0.07863535179905028;
p.buf[436 as i32]=0.09807424762477777;
p.buf[437 as i32]=0.05184969915117972;
p.buf[438 as i32]=0.029279193360661787;
p.buf[439 as i32]=0.02560760442345321;
p.buf[440 as i32]=-0.0686765781189097;
p.buf[441 as i32]=0.08525716562263883;
p.buf[442 as i32]=-0.047362910171150845;
p.buf[443 as i32]=0.02752478362509106;
p.buf[444 as i32]=-0.07633590717691491;
p.buf[445 as i32]=0.03297686107468864;
p.buf[446 as i32]=-0.08843128649358704;
p.buf[447 as i32]=-0.09440195416305279;
p.buf[448 as i32]=0.024130106967702947;
p.buf[449 as i32]=-0.0005861465611327096;
p.buf[450 as i32]=0.08504529111024987;
p.buf[451 as i32]=-0.08278282925853499;
p.buf[452 as i32]=-0.07386125652534288;
p.buf[453 as i32]=0.0281413916227568;
p.buf[454 as i32]=-0.09146289323974319;
p.buf[455 as i32]=-0.09328369247288802;
p.buf[456 as i32]=-0.050209383645280756;
p.buf[457 as i32]=-0.07849130123312813;
p.buf[458 as i32]=-0.04403370575233292;
p.buf[459 as i32]=-0.08959846659569702;
p.buf[460 as i32]=0.06406731131533865;
p.buf[461 as i32]=-0.005032775477972854;
p.buf[462 as i32]=-0.07954053759199164;
p.buf[463 as i32]=0.043618811376645424;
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
p.buf[496 as i32]=0.02257927143420557;
p.buf[497 as i32]=-0.08377588739009786;
p.buf[498 as i32]=0.03167066838989203;
p.buf[499 as i32]=-0.047455786575602926;
p.buf[500 as i32]=0.055516555385914254;
p.buf[501 as i32]=0.007276112597911935;
p.buf[502 as i32]=-0.057643253038338796;
p.buf[503 as i32]=0.04463898917338605;
p.buf[504 as i32]=-0.06355471780419462;
p.buf[505 as i32]=0.07895709567458872;
p.buf[506 as i32]=0.0010190286948027472;
p.buf[507 as i32]=-0.008667357220211799;
p.buf[508 as i32]=-0.05242849884599545;
p.buf[509 as i32]=-0.05174994323903911;
p.buf[510 as i32]=0.05630666974141077;
p.buf[511 as i32]=0.05702441711586423;
p.buf[512 as i32]=-0.09604864706408152;
p.buf[513 as i32]=0.014232492038312285;
p.buf[514 as i32]=-0.009078392290266264;
p.buf[515 as i32]=-0.0622948371870171;
p.buf[516 as i32]=0.07847579845664922;
p.buf[517 as i32]=0.024012839608898995;
p.buf[518 as i32]=0.008087488740402061;
p.buf[519 as i32]=0.045147000107117724;
p.buf[520 as i32]=-0.055449996200219974;
p.buf[521 as i32]=-0.011094474146601922;
p.buf[522 as i32]=0.027961871019383952;
p.buf[523 as i32]=0.06842368131902872;
p.buf[524 as i32]=-0.0024665657327986247;
p.buf[525 as i32]=-0.03773063375187029;
p.buf[526 as i32]=-0.03510607142866718;
p.buf[527 as i32]=0.0578482095701539;
p.buf[528 as i32]=0.0710378739368255;
p.buf[529 as i32]=-0.09431023317286678;
p.buf[530 as i32]=-0.02913367274199613;
p.buf[531 as i32]=0.08944793538482976;
p.buf[532 as i32]=-0.06244603943191665;
p.buf[533 as i32]=0.05730180544196631;
p.buf[534 as i32]=-0.022967479309554836;
p.buf[535 as i32]=-0.0019075878557593489;
p.buf[536 as i32]=-0.0798258169443566;
p.buf[537 as i32]=-0.09238192002662499;
p.buf[538 as i32]=0.04789643143294676;
p.buf[539 as i32]=0.025401106075589805;
p.buf[540 as i32]=-0.030622683044266154;
p.buf[541 as i32]=0.06267728203230183;
p.buf[542 as i32]=-0.03762490543286628;
p.buf[543 as i32]=-0.09899888109924376;
p.buf[544 as i32]=-0.10150400021204067;
p.buf[545 as i32]=-0.12238782838879471;
p.buf[546 as i32]=0.05558287802451054;
p.buf[547 as i32]=0.053660505940391005;
p.buf[548 as i32]=0.001583311853696198;
p.buf[549 as i32]=-0.01056052809599058;
p.buf[550 as i32]=-0.043951161445317875;
p.buf[551 as i32]=0.018005358168214646;
p.buf[552 as i32]=0.028930789974294838;
p.buf[553 as i32]=0.001564288527645806;
p.buf[554 as i32]=0.08894025515286366;
p.buf[555 as i32]=-0.045580336397864976;
p.buf[556 as i32]=-0.02765226105075108;
p.buf[557 as i32]=0.09042485602428359;
p.buf[558 as i32]=0.09356560167231695;
p.buf[559 as i32]=0.053184647156791914;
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
p.buf[576 as i32]=0.07179021872381655;
p.buf[577 as i32]=0.043993749959655104;
p.buf[578 as i32]=-0.04965931701340663;
p.buf[579 as i32]=0.08210330991379657;
p.buf[580 as i32]=0.0065946050405694;
p.buf[581 as i32]=-0.06571171170694338;
p.buf[582 as i32]=-0.08742347961827956;
p.buf[583 as i32]=-0.07450523810105232;
p.buf[584 as i32]=-0.03442216597619815;
p.buf[585 as i32]=-0.08821179071137476;
p.buf[586 as i32]=0.0043955850547810075;
p.buf[587 as i32]=0.055341437278367864;
p.buf[588 as i32]=0.008229611648166046;
p.buf[589 as i32]=-0.0853948027893781;
p.buf[590 as i32]=-0.09380916144110849;
p.buf[591 as i32]=-0.0799183966207118;
p.buf[592 as i32]=0.050570018430789655;
p.buf[593 as i32]=0.02327415147684455;
p.buf[594 as i32]=0.05717801952723086;
p.buf[595 as i32]=0.00750008475306508;
p.buf[596 as i32]=-0.01203143743013264;
p.buf[597 as i32]=-0.09401865801250524;
p.buf[598 as i32]=0.09673381170651509;
p.buf[599 as i32]=-0.20137293020871452;
p.buf[600 as i32]=0.12283244271542308;
p.buf[601 as i32]=-0.05733552593479348;
p.buf[602 as i32]=-0.04429195686878782;
p.buf[603 as i32]=0.11493542931717049;
p.buf[604 as i32]=0.04388435029320843;
p.buf[605 as i32]=0.0024802338777172575;
p.buf[606 as i32]=0.015577924046390737;
p.buf[607 as i32]=-0.044060728401081925;
p.buf[608 as i32]=-0.05973111645412905;
p.buf[609 as i32]=-0.13227614537164095;
p.buf[610 as i32]=0.05319109450050327;
p.buf[611 as i32]=-0.04644044365893783;
p.buf[612 as i32]=0.015550032050002357;
p.buf[613 as i32]=0.11783343994455903;
p.buf[614 as i32]=-0.11864157375512817;
p.buf[615 as i32]=-0.10480880712439944;
p.buf[616 as i32]=-0.059500063462019935;
p.buf[617 as i32]=0.011972176746157491;
p.buf[618 as i32]=0.05586615727955896;
p.buf[619 as i32]=-0.08708919361410135;
p.buf[620 as i32]=0.04584279798884215;
p.buf[621 as i32]=-0.05289765918397749;
p.buf[622 as i32]=-0.12399930550153182;
p.buf[623 as i32]=0.07171513639756327;
p.buf[624 as i32]=0.02757632464066149;
p.buf[625 as i32]=0.17033845025519276;
p.buf[626 as i32]=0.04534130256897056;
p.buf[627 as i32]=-0.007965014092307954;
p.buf[628 as i32]=0.05926008641862606;
p.buf[629 as i32]=-0.010123073480072105;
p.buf[630 as i32]=0.10430750497498047;
p.buf[631 as i32]=-0.01806209192431211;
p.buf[632 as i32]=-0.01822372688784717;
p.buf[633 as i32]=-0.05576453961802398;
p.buf[634 as i32]=-0.07696293543600345;
p.buf[635 as i32]=0.09778482157670881;
p.buf[636 as i32]=-0.013169824182033066;
p.buf[637 as i32]=0.04039875396351019;
p.buf[638 as i32]=-0.032011548562733;
p.buf[639 as i32]=0.09522694001601527;
p.buf[640 as i32]=0.06377843540624388;
p.buf[641 as i32]=-2.9202864427291773e-05;
p.buf[642 as i32]=-0.04447858577898691;
p.buf[643 as i32]=-0.06647137298716427;
p.buf[644 as i32]=-0.049279047047458675;
p.buf[645 as i32]=0.03962775228672247;
p.buf[646 as i32]=0.07170446169939296;
p.buf[647 as i32]=0.07642328978044984;
p.buf[648 as i32]=-0.07286379851936689;
p.buf[649 as i32]=0.10173513500785868;
p.buf[650 as i32]=-0.07410859722555449;
p.buf[651 as i32]=-0.08339393361083527;
p.buf[652 as i32]=0.029623079348103216;
p.buf[653 as i32]=-0.0660006421640106;
p.buf[654 as i32]=0.03982186114223024;
p.buf[655 as i32]=0.01081813641517933;
p.buf[656 as i32]=-0.03874371823635973;
p.buf[657 as i32]=-0.052761776902649;
p.buf[658 as i32]=0.0022078357149693927;
p.buf[659 as i32]=-0.020695081988974566;
p.buf[660 as i32]=0.03682025018688069;
p.buf[661 as i32]=-0.04128319677916454;
p.buf[662 as i32]=-0.0681981132510409;
p.buf[663 as i32]=0.053954852537987916;
p.buf[664 as i32]=-0.012914923189841816;
p.buf[665 as i32]=-0.05726894619742595;
p.buf[666 as i32]=0.09014649760478953;
p.buf[667 as i32]=-0.027729369869363422;
p.buf[668 as i32]=0.034843406160412725;
p.buf[669 as i32]=0.08765801621036717;
p.buf[670 as i32]=0.10552520518652184;
p.buf[671 as i32]=0.06409924281534161;
p.buf[672 as i32]=-0.10191766765117369;
p.buf[673 as i32]=0.059133875049354925;
p.buf[674 as i32]=-0.05208154628023;
p.buf[675 as i32]=-0.038401023060729;
p.buf[676 as i32]=-0.05671842500478435;
p.buf[677 as i32]=-0.0014525832069270878;
p.buf[678 as i32]=0.06602972466758422;
p.buf[679 as i32]=0.09194227536973569;
p.buf[680 as i32]=-0.03348952614620954;
p.buf[681 as i32]=0.0899084070979434;
p.buf[682 as i32]=0.055474225351661494;
p.buf[683 as i32]=-0.1146711923457916;
p.buf[684 as i32]=0.004962591806993242;
p.buf[685 as i32]=0.0305362763630308;
p.buf[686 as i32]=-0.021050483985990506;
p.buf[687 as i32]=0.059463160799088845;
p.buf[688 as i32]=-0.06700500407826689;
p.buf[689 as i32]=-0.114466371349607;
p.buf[690 as i32]=-0.0035347508235900257;
p.buf[691 as i32]=-0.014258986687467133;
p.buf[692 as i32]=0.08579452003025724;
p.buf[693 as i32]=0.021709921517845853;
p.buf[694 as i32]=0.03725251952020303;
p.buf[695 as i32]=0.07993360260565716;
p.buf[696 as i32]=-0.03904267166653871;
p.buf[697 as i32]=-0.018962102983839803;
p.buf[698 as i32]=0.1020129993423067;
p.buf[699 as i32]=0.02121879332186364;
p.buf[700 as i32]=0.0680086555370698;
p.buf[701 as i32]=0.05832811471935259;
p.buf[702 as i32]=-0.05439788165811359;
p.buf[703 as i32]=-0.014953628745438841;
p.buf[704 as i32]=0.04022079649360997;
p.buf[705 as i32]=0.04692656127902965;
p.buf[706 as i32]=-0.046477842681864126;
p.buf[707 as i32]=-0.0943386047088073;
p.buf[708 as i32]=-0.1198831645346811;
p.buf[709 as i32]=-0.06786837965299453;
p.buf[710 as i32]=-0.023524956378268874;
p.buf[711 as i32]=0.010249175017300143;
p.buf[712 as i32]=0.062392165162181545;
p.buf[713 as i32]=0.07402131479839151;
p.buf[714 as i32]=0.10515988624850398;
p.buf[715 as i32]=0.07991966957211641;
p.buf[716 as i32]=-0.017795528785985195;
p.buf[717 as i32]=0.03786123032630342;
p.buf[718 as i32]=-0.005327861093908144;
p.buf[719 as i32]=-0.04000833047406485;
p.buf[720 as i32]=-0.06299591827604119;
p.buf[721 as i32]=-0.13023949191577067;
p.buf[722 as i32]=-0.0227785732782575;
p.buf[723 as i32]=0.01410524869240892;
p.buf[724 as i32]=-0.007051440288267239;
p.buf[725 as i32]=-0.056488946441013196;
p.buf[726 as i32]=-0.10141247974458953;
p.buf[727 as i32]=-0.0008242748244177002;
p.buf[728 as i32]=-0.06790991554567133;
p.buf[729 as i32]=-0.0901588319497027;
p.buf[730 as i32]=0.10372679464458162;
p.buf[731 as i32]=-0.10421782350980786;
p.buf[732 as i32]=0.07005206541905977;
p.buf[733 as i32]=-0.015877249127536183;
p.buf[734 as i32]=0.05738179364001823;
p.buf[735 as i32]=-0.07877063146593125;
p.buf[736 as i32]=0.03729105130276746;
p.buf[737 as i32]=-0.04014382819329104;
p.buf[738 as i32]=-0.0071579226163053095;
p.buf[739 as i32]=0.009263486407842542;
p.buf[740 as i32]=-0.05873796610665654;
p.buf[741 as i32]=0.09815883933754084;
p.buf[742 as i32]=-0.06071942142944115;
p.buf[743 as i32]=0.10590287444652748;
p.buf[744 as i32]=-0.010573352086260968;
p.buf[745 as i32]=0.09625002232269797;
p.buf[746 as i32]=-0.11887902439239836;
p.buf[747 as i32]=0.08281377775619696;
p.buf[748 as i32]=-0.035260651606875464;
p.buf[749 as i32]=-0.08766340400706861;
p.buf[750 as i32]=-0.065822850706003;
p.buf[751 as i32]=0.016415715749020395;
p.buf[752 as i32]=-0.09543339781976758;
p.buf[753 as i32]=-0.021321024286782723;
p.buf[754 as i32]=-0.08304432644698877;
p.buf[755 as i32]=0.019727474206616063;
p.buf[756 as i32]=0.06640217362819398;
p.buf[757 as i32]=0.05185253868776465;
p.buf[758 as i32]=0.01554173923438893;
p.buf[759 as i32]=0.08898332419429458;
p.buf[760 as i32]=-0.018416150703805454;
p.buf[761 as i32]=-0.03409871711738549;
p.buf[762 as i32]=-0.0014163485750710728;
p.buf[763 as i32]=-0.07606422273744365;
p.buf[764 as i32]=0.035360723510043754;
p.buf[765 as i32]=-0.02484235177040549;
p.buf[766 as i32]=-0.053802261287815054;
p.buf[767 as i32]=-0.014404950431281245;
p.buf[768 as i32]=-0.007284135677016883;
p.buf[769 as i32]=-0.04328095658084976;
p.buf[770 as i32]=-0.0872404573832955;
p.buf[771 as i32]=-0.053426793839938216;
p.buf[772 as i32]=-0.02155455788522017;
p.buf[773 as i32]=-0.060846165566259214;
p.buf[774 as i32]=0.0032172381778813137;
p.buf[775 as i32]=0.02453333364478809;
p.buf[776 as i32]=-0.02043732586071903;
p.buf[777 as i32]=0.14930111240624297;
p.buf[778 as i32]=-0.07643710596347014;
p.buf[779 as i32]=0.02390636796940208;
p.buf[780 as i32]=0.018293791803081598;
p.buf[781 as i32]=-0.0589662840157927;
p.buf[782 as i32]=0.01847452825670634;
p.buf[783 as i32]=0.06090539611230812;
p.buf[784 as i32]=-0.057658856322611224;
p.buf[785 as i32]=-0.0688128938727213;
p.buf[786 as i32]=-0.03995521625036509;
p.buf[787 as i32]=0.1100387169187112;
p.buf[788 as i32]=0.03689563019672708;
p.buf[789 as i32]=-0.002755214136516913;
p.buf[790 as i32]=-0.06503983574320212;
p.buf[791 as i32]=-0.023887773742772216;
p.buf[792 as i32]=-0.0923976295936535;
p.buf[793 as i32]=-0.042034209880183304;
p.buf[794 as i32]=0.09314585255872511;
p.buf[795 as i32]=-0.028690273004492332;
p.buf[796 as i32]=0.062051129196617545;
p.buf[797 as i32]=0.0724025098258129;
p.buf[798 as i32]=-0.07595237136184084;
p.buf[799 as i32]=0.038396102579938675;
p.buf[800 as i32]=-0.05056496786484707;
p.buf[801 as i32]=-0.06442637568188678;
p.buf[802 as i32]=-0.02827553647544744;
p.buf[803 as i32]=0.008570689775963716;
p.buf[804 as i32]=-0.057297574073224236;
p.buf[805 as i32]=0.042652045034030195;
p.buf[806 as i32]=-0.11244377053275804;
p.buf[807 as i32]=0.08405553184570491;
p.buf[808 as i32]=-0.01624398910926016;
p.buf[809 as i32]=0.06725927297757825;
p.buf[810 as i32]=0.057617243996150855;
p.buf[811 as i32]=0.03288260319831458;
p.buf[812 as i32]=0.09524500706041426;
p.buf[813 as i32]=-0.11145430383180396;
p.buf[814 as i32]=-0.06865308110347883;
p.buf[815 as i32]=0.059321503630079354;
p.buf[816 as i32]=0.047214134612012515;
p.buf[817 as i32]=-0.06536519079427755;
p.buf[818 as i32]=-0.0865505305596724;
p.buf[819 as i32]=0.0056577974057043495;
p.buf[820 as i32]=0.04178304211734202;
p.buf[821 as i32]=-0.0021813286616141044;
p.buf[822 as i32]=0.05501778165561788;
p.buf[823 as i32]=0.008640256904981925;
p.buf[824 as i32]=-0.015501042756528114;
p.buf[825 as i32]=0.03734785897681295;
p.buf[826 as i32]=0.03219387973073309;
p.buf[827 as i32]=0.05350322188459133;
p.buf[828 as i32]=0.08582704961512552;
p.buf[829 as i32]=0.026976428738557195;
p.buf[830 as i32]=-0.08430874124981566;
p.buf[831 as i32]=-0.02889370633965417;
p.buf[832 as i32]=0.12852905393092015;
p.buf[833 as i32]=-0.040003754658527034;
p.buf[834 as i32]=-0.08035887210869949;
p.buf[835 as i32]=0.03752339414227921;
p.buf[836 as i32]=-0.03774568129695423;
p.buf[837 as i32]=-0.0350978086005988;
p.buf[838 as i32]=0.024719250833919505;
p.buf[839 as i32]=0.0793206956315432;
p.buf[840 as i32]=0.024712877637614934;
p.buf[841 as i32]=0.05121176285459969;
p.buf[842 as i32]=0.018756294982398593;
p.buf[843 as i32]=0.10135433471664013;
p.buf[844 as i32]=-0.08227574665847392;
p.buf[845 as i32]=-0.09554191093352354;
p.buf[846 as i32]=-0.07312894598256325;
p.buf[847 as i32]=0.019077591430760127;
p.buf[848 as i32]=0.06161570369655367;
p.buf[849 as i32]=-0.004938203770017388;
p.buf[850 as i32]=0.01643881671930793;
p.buf[851 as i32]=0.08360129340203493;
p.buf[852 as i32]=-0.057002905647344365;
p.buf[853 as i32]=0.019060710679375894;
p.buf[854 as i32]=0.034996721423021834;
p.buf[855 as i32]=-0.03189842340190809;
p.buf[856 as i32]=0.014007932158025633;
p.buf[857 as i32]=-0.01580918280688053;
p.buf[858 as i32]=0.021289533750444338;
p.buf[859 as i32]=0.012387653836894483;
p.buf[860 as i32]=0.08303146859100231;
p.buf[861 as i32]=0.05725712999627107;
p.buf[862 as i32]=-0.012698232630829488;
p.buf[863 as i32]=0.0831861880238327;
p.buf[864 as i32]=0.07505423018740129;
p.buf[865 as i32]=-0.04192311317932368;
p.buf[866 as i32]=0.09592001585903166;
p.buf[867 as i32]=-0.059117708122617775;
p.buf[868 as i32]=-0.0710379915397472;
p.buf[869 as i32]=-0.06022721362573139;
p.buf[870 as i32]=0.011545221583954823;
p.buf[871 as i32]=-0.03038342229403329;
p.buf[872 as i32]=-0.030131382364529464;
p.buf[873 as i32]=0.006609390439274624;
p.buf[874 as i32]=-0.10487383069946572;
p.buf[875 as i32]=0.006909493882374503;
p.buf[876 as i32]=-0.08213509084917367;
p.buf[877 as i32]=-0.006388272103362719;
p.buf[878 as i32]=-0.028394041018077014;
p.buf[879 as i32]=0.06881266066929101;
p.buf[880 as i32]=-0.11090908185288487;
p.buf[881 as i32]=-0.0342689666209365;
p.buf[882 as i32]=-0.04986442669417297;
p.buf[883 as i32]=-0.018425938440173737;
p.buf[884 as i32]=0.0620786892243817;
p.buf[885 as i32]=0.02305901025861161;
p.buf[886 as i32]=-0.035814549120531426;
p.buf[887 as i32]=-0.020620921327137266;
p.buf[888 as i32]=0.033620617183287516;
p.buf[889 as i32]=0.05476657908444019;
p.buf[890 as i32]=0.11286067255486044;
p.buf[891 as i32]=0.08375911621016702;
p.buf[892 as i32]=-0.06612292460543893;
p.buf[893 as i32]=-0.0953971234811974;
p.buf[894 as i32]=-0.05129041395177536;
p.buf[895 as i32]=0.010467457166277989;
p.buf[896 as i32]=0.09766169335360374;
p.buf[897 as i32]=-0.013607712370028724;
p.buf[898 as i32]=-0.07172117960972459;
p.buf[899 as i32]=0.013718355280117167;
p.buf[900 as i32]=-0.02655042738330297;
p.buf[901 as i32]=-0.06117848109824835;
p.buf[902 as i32]=0.04632291566037662;
p.buf[903 as i32]=0.01831296795687377;
p.buf[904 as i32]=-0.05449596312959316;
p.buf[905 as i32]=0.09595977706603379;
p.buf[906 as i32]=-0.05740884749014621;
p.buf[907 as i32]=0.05921538357477206;
p.buf[908 as i32]=0.021949387599617277;
p.buf[909 as i32]=-0.09367735725325564;
p.buf[910 as i32]=0.055164638348248834;
p.buf[911 as i32]=-0.09120536894802207;
p.buf[912 as i32]=-0.08680391929491099;
p.buf[913 as i32]=0.01736387431525169;
p.buf[914 as i32]=0.047217424482845716;
p.buf[915 as i32]=0.07210954816230468;
p.buf[916 as i32]=0.10169060623703062;
p.buf[917 as i32]=-0.02244456898294293;
p.buf[918 as i32]=-0.057861491542604324;
p.buf[919 as i32]=-0.04380679695242924;
p.buf[920 as i32]=0.021046446055065022;
p.buf[921 as i32]=0.03834755065603258;
p.buf[922 as i32]=0.09559309304209067;
p.buf[923 as i32]=-0.06927628634127667;
p.buf[924 as i32]=-0.011881500662543667;
p.buf[925 as i32]=-0.052526695516983274;
p.buf[926 as i32]=-0.07839679576035943;
p.buf[927 as i32]=0.0637614480873257;
p.buf[928 as i32]=-0.0072126962780528275;
p.buf[929 as i32]=0.005181353397565685;
p.buf[930 as i32]=0.08684502839672881;
p.buf[931 as i32]=-0.09376796252051607;
p.buf[932 as i32]=-0.047106982531975185;
p.buf[933 as i32]=0.03998680199119464;
p.buf[934 as i32]=0.09290415735838398;
p.buf[935 as i32]=0.06220861477431989;
p.buf[936 as i32]=-0.004955821396251626;
p.buf[937 as i32]=-0.06323883411688895;
p.buf[938 as i32]=-0.0071258942790672335;
p.buf[939 as i32]=0.06845852161510176;
p.buf[940 as i32]=-0.03811908840670905;
p.buf[941 as i32]=-0.08570706391639688;
p.buf[942 as i32]=0.005100234323216068;
p.buf[943 as i32]=-0.035079078293150844;
p.buf[944 as i32]=-0.08698987007868829;
p.buf[945 as i32]=-0.06687639857957989;
p.buf[946 as i32]=-0.08255908106717517;
p.buf[947 as i32]=-0.059154798522469285;
p.buf[948 as i32]=-0.02696539849848214;
p.buf[949 as i32]=0.030541845788016598;
p.buf[950 as i32]=0.003740048369930807;
p.buf[951 as i32]=-0.0294002062438335;
p.buf[952 as i32]=0.035972819566640134;
p.buf[953 as i32]=-0.008481569430329485;
p.buf[954 as i32]=0.04495082339505553;
p.buf[955 as i32]=0.0591100193642456;
p.buf[956 as i32]=-0.037321433780791335;
p.buf[957 as i32]=0.042668364424638006;
p.buf[958 as i32]=-0.011452153677947528;
p.buf[959 as i32]=-0.011898135821090635;
p.buf[960 as i32]=-0.01269379040531712;
p.buf[961 as i32]=0.08699601968186389;
p.buf[962 as i32]=0.03388308427432147;
p.buf[963 as i32]=0.07952410805098732;
p.buf[964 as i32]=-0.051274004640256575;
p.buf[965 as i32]=0.038700579543146985;
p.buf[966 as i32]=0.07281685594085822;
p.buf[967 as i32]=0.042871315111251244;
p.buf[968 as i32]=-0.06222600002496406;
p.buf[969 as i32]=0.02908665323839666;
p.buf[970 as i32]=-0.0828393529802026;
p.buf[971 as i32]=-0.08937860236742849;
p.buf[972 as i32]=-0.04933088533320685;
p.buf[973 as i32]=0.05515643405248095;
p.buf[974 as i32]=0.08087822267623482;
p.buf[975 as i32]=-0.029540914312358033;
p.buf[976 as i32]=0.001890524375991804;
p.buf[977 as i32]=-0.09311428886552912;
p.buf[978 as i32]=-0.053780169018695013;
p.buf[979 as i32]=0.05917487591565419;
p.buf[980 as i32]=-0.06364878723930228;
p.buf[981 as i32]=0.06331793245432411;
p.buf[982 as i32]=-0.06879034247649556;
p.buf[983 as i32]=0.0077054143662765385;
p.buf[984 as i32]=0.03851120620309016;
p.buf[985 as i32]=-0.009197059334886659;
p.buf[986 as i32]=0.05052743874705889;
p.buf[987 as i32]=0.007231707088165213;
p.buf[988 as i32]=-0.05221315315242801;
p.buf[989 as i32]=0.004845209197680944;
p.buf[990 as i32]=0.011722437638875281;
p.buf[991 as i32]=0.0016299173607270245;
p.buf[992 as i32]=0.041639250804979204;
p.buf[993 as i32]=0.1029834874579328;
p.buf[994 as i32]=-0.07765480029853664;
p.buf[995 as i32]=-0.08729590654051464;
p.buf[996 as i32]=0.0498622645072285;
p.buf[997 as i32]=0.05001897363346386;
p.buf[998 as i32]=0.008287152666637765;
p.buf[999 as i32]=-0.0073613316341874;
p.buf[1000 as i32]=0.08621771318821268;
p.buf[1001 as i32]=0.035272488760981206;
p.buf[1002 as i32]=0.06766705034950653;
p.buf[1003 as i32]=0.07798842774422196;
p.buf[1004 as i32]=0.007787898709649877;
p.buf[1005 as i32]=-0.07732676106578475;
p.buf[1006 as i32]=0.07401464886105404;
p.buf[1007 as i32]=0.05179077157739363;
p.buf[1008 as i32]=-0.01463587022710836;
p.buf[1009 as i32]=-0.07291780055895947;
p.buf[1010 as i32]=0.020032868215491093;
p.buf[1011 as i32]=-0.04438406492420969;
p.buf[1012 as i32]=0.06840031408130401;
p.buf[1013 as i32]=0.03547820782949217;
p.buf[1014 as i32]=-0.004527070486585221;
p.buf[1015 as i32]=-0.08035920909955498;
p.buf[1016 as i32]=0.07157205255890454;
p.buf[1017 as i32]=-0.08087373128509055;
p.buf[1018 as i32]=0.08082681421745358;
p.buf[1019 as i32]=0.01562393992555135;
p.buf[1020 as i32]=0.051511835309106344;
p.buf[1021 as i32]=-0.01929122656400937;
p.buf[1022 as i32]=-0.051249012942086135;
p.buf[1023 as i32]=0.01136410409130137;
p.buf[1024 as i32]=0.00958097111900405;
p.buf[1025 as i32]=-0.02276372523458073;
p.buf[1026 as i32]=-0.03708495234164261;
p.buf[1027 as i32]=-0.03512189433121936;
p.buf[1028 as i32]=-0.07060822715865006;
p.buf[1029 as i32]=-0.07131514581858;
p.buf[1030 as i32]=-0.09793535896825235;
p.buf[1031 as i32]=0.004944551204842538;
p.buf[1032 as i32]=0.008450415100221422;
p.buf[1033 as i32]=0.007971799120941193;
p.buf[1034 as i32]=0.008664381767609159;
p.buf[1035 as i32]=0.011113524242213372;
p.buf[1036 as i32]=-0.054174156097710015;
p.buf[1037 as i32]=0.03973291857911772;
p.buf[1038 as i32]=0.10973852756633422;
p.buf[1039 as i32]=0.02361873001714561;
p.buf[1040 as i32]=-0.027489586803688855;
p.buf[1041 as i32]=0.05751166514913625;
p.buf[1042 as i32]=0.06183993593255753;
p.buf[1043 as i32]=0.05733114069426053;
p.buf[1044 as i32]=0.060362460496277685;
p.buf[1045 as i32]=0.040915042734058424;
p.buf[1046 as i32]=0.09756780486781277;
p.buf[1047 as i32]=0.01095192581147581;
p.buf[1048 as i32]=0.09232191395377039;
p.buf[1049 as i32]=0.05813156454948448;
p.buf[1050 as i32]=-0.09040309517345022;
p.buf[1051 as i32]=-0.10633416188316022;
p.buf[1052 as i32]=-0.02567900260854166;
p.buf[1053 as i32]=-0.019521741523795967;
p.buf[1054 as i32]=-0.0907820967997415;
p.buf[1055 as i32]=-0.015904783546836592;
p.buf[1056 as i32]=-0.004384024532718134;
p.buf[1057 as i32]=0.08321019969833227;
p.buf[1058 as i32]=-0.02899905065872353;
p.buf[1059 as i32]=0.028950019854039426;
p.buf[1060 as i32]=-0.0991224126703806;
p.buf[1061 as i32]=-0.01073252607601649;
p.buf[1062 as i32]=0.08633491972488952;
p.buf[1063 as i32]=0.01652968724784805;
p.buf[1064 as i32]=-2.5265303259742306e-05;
p.buf[1065 as i32]=-0.08693401283939352;
p.buf[1066 as i32]=-0.07314982130388517;
p.buf[1067 as i32]=0.09276717290201024;
p.buf[1068 as i32]=-0.07386583246869514;
p.buf[1069 as i32]=-0.04772111638132952;
p.buf[1070 as i32]=0.09638695489774854;
p.buf[1071 as i32]=0.028804170549008735;
p.buf[1072 as i32]=0.10250932125375936;
p.buf[1073 as i32]=0.10428601819708602;
p.buf[1074 as i32]=-0.012215174237203636;
p.buf[1075 as i32]=-0.011353692564114058;
p.buf[1076 as i32]=-0.0476709958408707;
p.buf[1077 as i32]=-0.07742765634683826;
p.buf[1078 as i32]=0.020826313287417384;
p.buf[1079 as i32]=-0.09438600560645788;
p.buf[1080 as i32]=0.11071559068401607;
p.buf[1081 as i32]=-0.00473145568522541;
p.buf[1082 as i32]=-0.005121401621576892;
p.buf[1083 as i32]=0.06853527320110712;
p.buf[1084 as i32]=-0.018261637729635703;
p.buf[1085 as i32]=0.01979464942201544;
p.buf[1086 as i32]=-0.014479812592731643;
p.buf[1087 as i32]=-0.08980971343438515;
p.buf[1088 as i32]=0.04381235964576226;
p.buf[1089 as i32]=-0.07159044860125344;
p.buf[1090 as i32]=0.02192669081364194;
p.buf[1091 as i32]=-0.013497157761621723;
p.buf[1092 as i32]=-0.011006465696159493;
p.buf[1093 as i32]=-0.04612644134685078;
p.buf[1094 as i32]=-0.003673305293513523;
p.buf[1095 as i32]=0.0850637359960452;
p.buf[1096 as i32]=0.05646548925364674;
p.buf[1097 as i32]=0.08197780861288197;
p.buf[1098 as i32]=-0.08195627273754617;
p.buf[1099 as i32]=0.08179495151395591;
p.buf[1100 as i32]=-0.030091041444504574;
p.buf[1101 as i32]=0.03609706428992854;
p.buf[1102 as i32]=0.0406415657666269;
p.buf[1103 as i32]=0.006419157329240801;
p.buf[1104 as i32]=0.07776455806907856;
p.buf[1105 as i32]=0.10350011121895618;
p.buf[1106 as i32]=-0.00645748727259947;
p.buf[1107 as i32]=-0.03128590478911622;
p.buf[1108 as i32]=0.03050518675621172;
p.buf[1109 as i32]=-0.007553590394236531;
p.buf[1110 as i32]=-0.0983918246450405;
p.buf[1111 as i32]=0.06099947629507776;
p.buf[1112 as i32]=0.03778344521025901;
p.buf[1113 as i32]=0.012778881077125388;
p.buf[1114 as i32]=0.02438706499802561;
p.buf[1115 as i32]=0.06983173002908061;
p.buf[1116 as i32]=0.0014839523056698167;
p.buf[1117 as i32]=0.021643122056288204;
p.buf[1118 as i32]=-0.06127586165337629;
p.buf[1119 as i32]=-0.05531255551017364;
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
p.buf[1360 as i32]=0.9991609008521679;
p.buf[1361 as i32]=0.9989868488868507;
p.buf[1362 as i32]=1.0017739908000813;
p.buf[1363 as i32]=1.00361894535943;
p.buf[1364 as i32]=0.9981189562392766;
p.buf[1365 as i32]=1.003651294295558;
p.buf[1366 as i32]=0.9942734758989858;
p.buf[1367 as i32]=1.0247501497116163;
p.buf[1368 as i32]=1.0030113312882154;
p.buf[1369 as i32]=0.9961775091395467;
p.buf[1370 as i32]=1.002845604535532;
p.buf[1371 as i32]=1.0056163848277713;
p.buf[1372 as i32]=1.0032554993057574;
p.buf[1373 as i32]=0.9954380139139313;
p.buf[1374 as i32]=1.0002264043220932;
p.buf[1375 as i32]=1.0009556286942691;
p.buf[1376 as i32]=0.005180244583170713;
p.buf[1377 as i32]=-0.004756905130964911;
p.buf[1378 as i32]=-0.0008311536930877754;
p.buf[1379 as i32]=0.006671653067850686;
p.buf[1380 as i32]=0.007623699493397197;
p.buf[1381 as i32]=-0.00749626999742921;
p.buf[1382 as i32]=-0.0140470870660747;
p.buf[1383 as i32]=-0.010773659779100074;
p.buf[1384 as i32]=0.006292509555602703;
p.buf[1385 as i32]=0.006442429741760801;
p.buf[1386 as i32]=0.0009367605036515751;
p.buf[1387 as i32]=-0.0006032143997322847;
p.buf[1388 as i32]=-0.0038338975608758204;
p.buf[1389 as i32]=0.002357854648999349;
p.buf[1390 as i32]=0.005663888587112922;
p.buf[1391 as i32]=-0.0037199439079489685;
p.buf[1392 as i32]=-0.07540053259298293;
p.buf[1393 as i32]=-0.08290950676262487;
p.buf[1394 as i32]=-0.004233178328537092;
p.buf[1395 as i32]=-0.02962919419362191;
p.buf[1396 as i32]=0.08784669776230375;
p.buf[1397 as i32]=0.10039415043119031;
p.buf[1398 as i32]=-0.0884808396623583;
p.buf[1399 as i32]=0.03717877117492953;
p.buf[1400 as i32]=0.09695513768407281;
p.buf[1401 as i32]=-0.03464170610395081;
p.buf[1402 as i32]=-0.03831340256163984;
p.buf[1403 as i32]=-0.05840136237693929;
p.buf[1404 as i32]=0.07496422626411649;
p.buf[1405 as i32]=-0.009463119129304278;
p.buf[1406 as i32]=0.08692808674516067;
p.buf[1407 as i32]=-0.029417280754406902;
p.buf[1408 as i32]=0.09846539789658468;
p.buf[1409 as i32]=0.07348187256379277;
p.buf[1410 as i32]=-0.08181183472751855;
p.buf[1411 as i32]=-0.0210241425457467;
p.buf[1412 as i32]=0.00200765047761436;
p.buf[1413 as i32]=0.06773443702223415;
p.buf[1414 as i32]=-0.06422245008902219;
p.buf[1415 as i32]=0.02880039002917932;
p.buf[1416 as i32]=0.002266474782118852;
p.buf[1417 as i32]=0.05940219085585414;
p.buf[1418 as i32]=0.05728312302029676;
p.buf[1419 as i32]=0.07635935719395703;
p.buf[1420 as i32]=0.04987969529532308;
p.buf[1421 as i32]=0.048474959805323736;
p.buf[1422 as i32]=-0.05446168014241503;
p.buf[1423 as i32]=0.0424525218018181;
p.buf[1424 as i32]=-0.06299742844096064;
p.buf[1425 as i32]=-0.08485621177010887;
p.buf[1426 as i32]=-0.03722450076302369;
p.buf[1427 as i32]=0.039934805543057755;
p.buf[1428 as i32]=0.0692463151180587;
p.buf[1429 as i32]=0.0019840246619970536;
p.buf[1430 as i32]=0.09591981499876572;
p.buf[1431 as i32]=0.05811035029121931;
p.buf[1432 as i32]=-0.06255804020324718;
p.buf[1433 as i32]=-0.012373717207153998;
p.buf[1434 as i32]=-0.03839963057346694;
p.buf[1435 as i32]=0.09519840522111964;
p.buf[1436 as i32]=-0.019679906015570736;
p.buf[1437 as i32]=-0.0761016404693586;
p.buf[1438 as i32]=0.03358853506790363;
p.buf[1439 as i32]=0.03178085907883473;
p.buf[1440 as i32]=0.08931024642433501;
p.buf[1441 as i32]=-0.037739864057049356;
p.buf[1442 as i32]=-0.042919035272134726;
p.buf[1443 as i32]=0.060172384499543104;
p.buf[1444 as i32]=0.04282764817218854;
p.buf[1445 as i32]=0.07029147406572107;
p.buf[1446 as i32]=-0.05544799499353572;
p.buf[1447 as i32]=-0.09377171822610189;
p.buf[1448 as i32]=-0.07338746777617614;
p.buf[1449 as i32]=-0.02551521604426001;
p.buf[1450 as i32]=-0.08534129030675015;
p.buf[1451 as i32]=-0.08486145071693695;
p.buf[1452 as i32]=0.0045210121980578085;
p.buf[1453 as i32]=-0.10047196354161461;
p.buf[1454 as i32]=0.09578742917649055;
p.buf[1455 as i32]=0.036851304701742485;
p.buf[1456 as i32]=-0.07805814251280173;
p.buf[1457 as i32]=-0.06485931745111785;
p.buf[1458 as i32]=0.060920437654877896;
p.buf[1459 as i32]=-0.08068205307814125;
p.buf[1460 as i32]=-0.08770372938737599;
p.buf[1461 as i32]=-0.033928729547598645;
p.buf[1462 as i32]=0.042396549154372194;
p.buf[1463 as i32]=0.024944488934509793;
p.buf[1464 as i32]=0.04421396829543916;
p.buf[1465 as i32]=0.019695005047424212;
p.buf[1466 as i32]=-0.08010822027207114;
p.buf[1467 as i32]=-0.07726878463071864;
p.buf[1468 as i32]=0.025908583426815332;
p.buf[1469 as i32]=-0.01764227930388172;
p.buf[1470 as i32]=-0.07760762170184585;
p.buf[1471 as i32]=-0.09531714012974483;
p.buf[1472 as i32]=-0.011226507642198047;
p.buf[1473 as i32]=-0.08583497344078195;
p.buf[1474 as i32]=0.04897787106304609;
p.buf[1475 as i32]=0.047577759828842534;
p.buf[1476 as i32]=-0.031091377654423352;
p.buf[1477 as i32]=0.09512855669171935;
p.buf[1478 as i32]=0.025151078179010043;
p.buf[1479 as i32]=-0.09185980987340636;
p.buf[1480 as i32]=0.09194874599730377;
p.buf[1481 as i32]=0.07763350638797968;
p.buf[1482 as i32]=0.0359146106198586;
p.buf[1483 as i32]=-0.062330618806154044;
p.buf[1484 as i32]=-0.004373215286348223;
p.buf[1485 as i32]=0.07322640291049835;
p.buf[1486 as i32]=0.019300943928460185;
p.buf[1487 as i32]=0.017173756247446884;
p.buf[1488 as i32]=-0.09250799173763506;
p.buf[1489 as i32]=-0.07983030460816073;
p.buf[1490 as i32]=-0.021949319739644653;
p.buf[1491 as i32]=-7.829555398287475e-05;
p.buf[1492 as i32]=0.09254637862075386;
p.buf[1493 as i32]=-0.05349356768403185;
p.buf[1494 as i32]=0.08476529543145223;
p.buf[1495 as i32]=0.06661909756889539;
p.buf[1496 as i32]=0.07235651509823936;
p.buf[1497 as i32]=0.027295289660659423;
p.buf[1498 as i32]=0.04145963968665331;
p.buf[1499 as i32]=-0.007115933183926429;
p.buf[1500 as i32]=-0.01584545360935417;
p.buf[1501 as i32]=-0.05167711505131506;
p.buf[1502 as i32]=0.08557613511462188;
p.buf[1503 as i32]=0.05954760295928224;
p.buf[1504 as i32]=0.0336031918909337;
p.buf[1505 as i32]=0.0915215315884731;
p.buf[1506 as i32]=0.07053142851774395;
p.buf[1507 as i32]=0.027942773910449695;
p.buf[1508 as i32]=0.010230093482633902;
p.buf[1509 as i32]=0.07310714798343454;
p.buf[1510 as i32]=0.0426814487849149;
p.buf[1511 as i32]=0.010320743638612531;
p.buf[1512 as i32]=0.062445622268744186;
p.buf[1513 as i32]=0.059823002390430126;
p.buf[1514 as i32]=-0.0867191754611317;
p.buf[1515 as i32]=-0.09407315629018695;
p.buf[1516 as i32]=0.05693108243685349;
p.buf[1517 as i32]=0.01983071122035818;
p.buf[1518 as i32]=0.08091953821874374;
p.buf[1519 as i32]=0.005454805202161378;
p.buf[1520 as i32]=-0.06523960207449003;
p.buf[1521 as i32]=0.05388579510734632;
p.buf[1522 as i32]=-0.02063838171285634;
p.buf[1523 as i32]=0.059716189935834545;
p.buf[1524 as i32]=-0.010589069242098032;
p.buf[1525 as i32]=0.05590663491528216;
p.buf[1526 as i32]=0.0261096150059214;
p.buf[1527 as i32]=0.01603068984272458;
p.buf[1528 as i32]=0.0919992025292707;
p.buf[1529 as i32]=0.03799937762741213;
p.buf[1530 as i32]=-0.09794791917799472;
p.buf[1531 as i32]=0.059504597351099774;
p.buf[1532 as i32]=-0.05073952582484055;
p.buf[1533 as i32]=-0.070684140559835;
p.buf[1534 as i32]=-0.09022084990533646;
p.buf[1535 as i32]=0.07950346430172625;
p.buf[1536 as i32]=0.0715980374443847;
p.buf[1537 as i32]=0.09933939664235442;
p.buf[1538 as i32]=0.07008412576885911;
p.buf[1539 as i32]=0.07774617337850012;
p.buf[1540 as i32]=-0.09206633638600971;
p.buf[1541 as i32]=0.08824185762223244;
p.buf[1542 as i32]=-0.06533909454863379;
p.buf[1543 as i32]=0.0938923233844984;
p.buf[1544 as i32]=0.017251374385272387;
p.buf[1545 as i32]=0.0731473704958723;
p.buf[1546 as i32]=0.008861944286052257;
p.buf[1547 as i32]=-0.028618177960137065;
p.buf[1548 as i32]=-0.05963162462348494;
p.buf[1549 as i32]=-0.08349752389961089;
p.buf[1550 as i32]=0.09821442598767065;
p.buf[1551 as i32]=-0.06644845545337208;
p.buf[1552 as i32]=0.06595360126867367;
p.buf[1553 as i32]=-0.03955635300482246;
p.buf[1554 as i32]=0.09241812911248819;
p.buf[1555 as i32]=0.08072656321431834;
p.buf[1556 as i32]=-0.08232131517472721;
p.buf[1557 as i32]=-0.05761069472277245;
p.buf[1558 as i32]=-0.06644026298585408;
p.buf[1559 as i32]=-0.013489036530847763;
p.buf[1560 as i32]=-0.005141216505089859;
p.buf[1561 as i32]=-0.09229618263230077;
p.buf[1562 as i32]=0.051800533118426986;
p.buf[1563 as i32]=0.07338707307263566;
p.buf[1564 as i32]=-0.06745847832889088;
p.buf[1565 as i32]=-0.008357521975551613;
p.buf[1566 as i32]=0.06009299274243856;
p.buf[1567 as i32]=0.028456087742011252;
p.buf[1568 as i32]=-0.023797096436911597;
p.buf[1569 as i32]=-0.019328311654652392;
p.buf[1570 as i32]=0.05911999312564575;
p.buf[1571 as i32]=0.07657963811403366;
p.buf[1572 as i32]=-0.06201625842690042;
p.buf[1573 as i32]=-0.04276378150672019;
p.buf[1574 as i32]=-0.0976662360299632;
p.buf[1575 as i32]=-0.08318824211310039;
p.buf[1576 as i32]=-0.04077013243641616;
p.buf[1577 as i32]=0.08786962894551588;
p.buf[1578 as i32]=-0.04162302134635631;
p.buf[1579 as i32]=0.08119319892119983;
p.buf[1580 as i32]=-0.08020405782192196;
p.buf[1581 as i32]=-0.09224103812747088;
p.buf[1582 as i32]=-0.024690057898723083;
p.buf[1583 as i32]=0.007846715358340108;
p.buf[1584 as i32]=-0.02170793880052495;
p.buf[1585 as i32]=-0.09997404707630292;
p.buf[1586 as i32]=-0.08459975609860353;
p.buf[1587 as i32]=0.035938031489952886;
p.buf[1588 as i32]=-0.0915908750405413;
p.buf[1589 as i32]=-0.0003514372036778206;
p.buf[1590 as i32]=-0.05964481803098619;
p.buf[1591 as i32]=-0.010239666586376865;
p.buf[1592 as i32]=0.09393528200787893;
p.buf[1593 as i32]=-0.06238807737734332;
p.buf[1594 as i32]=0.015795860662385947;
p.buf[1595 as i32]=-0.024439285368114655;
p.buf[1596 as i32]=0.0692535592013518;
p.buf[1597 as i32]=-0.05834781826352077;
p.buf[1598 as i32]=0.06757540980652883;
p.buf[1599 as i32]=0.06961334063739344;
p.buf[1600 as i32]=0.03491011590918394;
p.buf[1601 as i32]=0.02174366653610843;
p.buf[1602 as i32]=0.021193528454128776;
p.buf[1603 as i32]=0.09021381749807168;
p.buf[1604 as i32]=0.08512756060518573;
p.buf[1605 as i32]=0.047462916219348304;
p.buf[1606 as i32]=0.014907312232099611;
p.buf[1607 as i32]=-0.058002863563160714;
p.buf[1608 as i32]=-0.09021167330634908;
p.buf[1609 as i32]=-0.06705151441409639;
p.buf[1610 as i32]=-0.033120192791931985;
p.buf[1611 as i32]=-0.02621139924566208;
p.buf[1612 as i32]=-0.011651093969750509;
p.buf[1613 as i32]=0.06725123458835326;
p.buf[1614 as i32]=0.07652481593037758;
p.buf[1615 as i32]=-0.0593889756095179;
p.buf[1616 as i32]=-0.024940473827238845;
p.buf[1617 as i32]=0.0027321134721245734;
p.buf[1618 as i32]=0.017502830856193856;
p.buf[1619 as i32]=0.08140419907350618;
p.buf[1620 as i32]=0.09348659490252721;
p.buf[1621 as i32]=-0.035303952217147085;
p.buf[1622 as i32]=0.0650148062615028;
p.buf[1623 as i32]=-0.0577072996321739;
p.buf[1624 as i32]=-0.08706959762317669;
p.buf[1625 as i32]=0.08885288361370262;
p.buf[1626 as i32]=0.059893768008251885;
p.buf[1627 as i32]=-0.08984857770322818;
p.buf[1628 as i32]=0.0018359736094615915;
p.buf[1629 as i32]=-0.07828160133002046;
p.buf[1630 as i32]=-0.07182485815723155;
p.buf[1631 as i32]=0.05950450537806102;
p.buf[1632 as i32]=-0.041340567380182915;
p.buf[1633 as i32]=-0.024755781862917704;
p.buf[1634 as i32]=-0.09166362923267862;
p.buf[1635 as i32]=-0.025459670743853583;
p.buf[1636 as i32]=0.045015780213537186;
p.buf[1637 as i32]=0.07008129371267;
p.buf[1638 as i32]=0.02553873594777423;
p.buf[1639 as i32]=-0.07021287316399182;
p.buf[1640 as i32]=-0.0998491409750406;
p.buf[1641 as i32]=0.0925954257754583;
p.buf[1642 as i32]=-0.014384945304433901;
p.buf[1643 as i32]=-0.00889898004251892;
p.buf[1644 as i32]=0.04582857655838669;
p.buf[1645 as i32]=0.00735797504026234;
p.buf[1646 as i32]=0.02860663365833099;
p.buf[1647 as i32]=-0.06277267505977593;
p.buf[1648 as i32]=0.0003420212393320288;
p.buf[1649 as i32]=9.004620253024266e-05;
p.buf[1650 as i32]=-0.0005781657206711265;
p.buf[1651 as i32]=-0.00039386486038132923;
p.buf[1652 as i32]=0.0005772746712694966;
p.buf[1653 as i32]=0.0008797513569693324;
p.buf[1654 as i32]=0.00018922974308240397;
p.buf[1655 as i32]=-0.0005145834053807705;
p.buf[1656 as i32]=-0.0007635988117145013;
p.buf[1657 as i32]=0.0002346180322818757;
p.buf[1658 as i32]=-0.001318470921577425;
p.buf[1659 as i32]=-0.000505976916079846;
p.buf[1660 as i32]=0.00040414205277554654;
p.buf[1661 as i32]=-0.0001556096296326853;
p.buf[1662 as i32]=-0.0006669846321276575;
p.buf[1663 as i32]=0.0011693333971715724;
p.buf[1664 as i32]=0.029243273781670062;
p.buf[1665 as i32]=0.020005366835098546;
p.buf[1666 as i32]=-0.006014583493163215;
p.buf[1667 as i32]=-0.05662444046510145;
p.buf[1668 as i32]=0.055146124324489044;
p.buf[1669 as i32]=0.030776975397388467;
p.buf[1670 as i32]=-0.04687518745363778;
p.buf[1671 as i32]=-0.03817774544544652;
p.buf[1672 as i32]=-0.07709367797286759;
p.buf[1673 as i32]=-0.0612398025357176;
p.buf[1674 as i32]=-0.09569799277912923;
p.buf[1675 as i32]=0.054552499524864934;
p.buf[1676 as i32]=0.09639018507828699;
p.buf[1677 as i32]=0.004383590419717053;
p.buf[1678 as i32]=-0.042383105262456124;
p.buf[1679 as i32]=-0.08154680382953704;
p.buf[1680 as i32]=0.05374781350571718;
p.buf[1681 as i32]=0.04273838725617681;
p.buf[1682 as i32]=-0.02010514392661674;
p.buf[1683 as i32]=0.027384449791994763;
p.buf[1684 as i32]=0.04235139460455016;
p.buf[1685 as i32]=0.04745338311727306;
p.buf[1686 as i32]=-0.08041453264763944;
p.buf[1687 as i32]=-0.05248004539419942;
p.buf[1688 as i32]=0.07598489403507029;
p.buf[1689 as i32]=-0.023274743360217707;
p.buf[1690 as i32]=0.07233218560228488;
p.buf[1691 as i32]=0.015411981824929609;
p.buf[1692 as i32]=0.02299935707271674;
p.buf[1693 as i32]=-0.02862149779063163;
p.buf[1694 as i32]=-0.07159597850768816;
p.buf[1695 as i32]=0.059681221905321206;
p.buf[1696 as i32]=-0.09932926162418944;
p.buf[1697 as i32]=-0.0715630555881545;
p.buf[1698 as i32]=0.06661105476359491;
p.buf[1699 as i32]=0.045368234635564615;
p.buf[1700 as i32]=0.044735994007608595;
p.buf[1701 as i32]=-0.0055872357688080306;
p.buf[1702 as i32]=0.09843485571305362;
p.buf[1703 as i32]=0.09359608953472148;
p.buf[1704 as i32]=0.07747864426939194;
p.buf[1705 as i32]=0.01910340799310036;
p.buf[1706 as i32]=-0.03448369393366887;
p.buf[1707 as i32]=-0.0476066193326076;
p.buf[1708 as i32]=-0.054235539860055124;
p.buf[1709 as i32]=-0.025751127204389965;
p.buf[1710 as i32]=-0.04480310691994498;
p.buf[1711 as i32]=-0.006736654924834427;
p.buf[1712 as i32]=-0.0639691615581985;
p.buf[1713 as i32]=-0.026545933237808527;
p.buf[1714 as i32]=-0.03348149392429632;
p.buf[1715 as i32]=-0.013306327078196433;
p.buf[1716 as i32]=-0.059502749659557604;
p.buf[1717 as i32]=0.09792681425105239;
p.buf[1718 as i32]=-0.009876701589355798;
p.buf[1719 as i32]=-0.05066559587798569;
p.buf[1720 as i32]=-0.08649082952948593;
p.buf[1721 as i32]=0.05348086404031539;
p.buf[1722 as i32]=-0.0957055799927752;
p.buf[1723 as i32]=0.09732498188713523;
p.buf[1724 as i32]=-0.0679494789092163;
p.buf[1725 as i32]=0.06774526312464287;
p.buf[1726 as i32]=-0.006555115515337179;
p.buf[1727 as i32]=0.021244123076050694;
p.buf[1728 as i32]=0.056823014322418826;
p.buf[1729 as i32]=0.07624793381106978;
p.buf[1730 as i32]=0.06256024371708804;
p.buf[1731 as i32]=0.09203777647125039;
p.buf[1732 as i32]=-0.010377704322997684;
p.buf[1733 as i32]=-0.04549046281159551;
p.buf[1734 as i32]=-0.0443523590781822;
p.buf[1735 as i32]=0.03218987252321594;
p.buf[1736 as i32]=0.09229026901731377;
p.buf[1737 as i32]=-0.09476166762870938;
p.buf[1738 as i32]=-0.030919974599118567;
p.buf[1739 as i32]=0.07004963471769272;
p.buf[1740 as i32]=0.016499592845136562;
p.buf[1741 as i32]=-0.0800728201785125;
p.buf[1742 as i32]=-0.049251202194847486;
p.buf[1743 as i32]=-0.049421418989299845;
p.buf[1744 as i32]=0.07672662745839827;
p.buf[1745 as i32]=0.014024133181890329;
p.buf[1746 as i32]=-0.029404636129475088;
p.buf[1747 as i32]=-0.0718199437590372;
p.buf[1748 as i32]=-0.008651773740659239;
p.buf[1749 as i32]=0.014682287751305782;
p.buf[1750 as i32]=-0.007905170893365794;
p.buf[1751 as i32]=-0.08461491714281996;
p.buf[1752 as i32]=0.017453367993347006;
p.buf[1753 as i32]=-0.07508083900876653;
p.buf[1754 as i32]=-0.02933098741692798;
p.buf[1755 as i32]=-0.04915027616147546;
p.buf[1756 as i32]=-0.025313013167195586;
p.buf[1757 as i32]=0.07244669730413582;
p.buf[1758 as i32]=0.06279022367343053;
p.buf[1759 as i32]=-0.023979229694579062;
p.buf[1760 as i32]=0.0821522891184635;
p.buf[1761 as i32]=-0.07990165450654049;
p.buf[1762 as i32]=-0.059868514320223776;
p.buf[1763 as i32]=0.06156534944712003;
p.buf[1764 as i32]=0.08948735946206537;
p.buf[1765 as i32]=0.046280891886727044;
p.buf[1766 as i32]=-0.08863356133688158;
p.buf[1767 as i32]=0.08074025807497602;
p.buf[1768 as i32]=-0.036286464919660276;
p.buf[1769 as i32]=0.0445965483833184;
p.buf[1770 as i32]=0.02486778840266805;
p.buf[1771 as i32]=-0.03787426150698098;
p.buf[1772 as i32]=0.09605829380855825;
p.buf[1773 as i32]=0.04223368462288012;
p.buf[1774 as i32]=0.056175506896826495;
p.buf[1775 as i32]=-0.05384367766225303;
p.buf[1776 as i32]=0.030062465136592255;
p.buf[1777 as i32]=-0.04433929818071906;
p.buf[1778 as i32]=0.0020224507273595644;
p.buf[1779 as i32]=-0.0630461031892067;
p.buf[1780 as i32]=-0.08168842169408995;
p.buf[1781 as i32]=0.019445974382605327;
p.buf[1782 as i32]=-0.08901725889181343;
p.buf[1783 as i32]=0.009271245255458868;
p.buf[1784 as i32]=0.054514921337537936;
p.buf[1785 as i32]=0.07164082755516886;
p.buf[1786 as i32]=-0.07403734579206815;
p.buf[1787 as i32]=-0.05908567911132387;
p.buf[1788 as i32]=-0.04126110085841393;
p.buf[1789 as i32]=-0.028954233626291924;
p.buf[1790 as i32]=-0.06147925606338453;
p.buf[1791 as i32]=0.04357777077020977;
p.buf[1792 as i32]=-0.09127348962197834;
p.buf[1793 as i32]=-0.007733492651841276;
p.buf[1794 as i32]=-0.048164897328474884;
p.buf[1795 as i32]=-0.05211977595750964;
p.buf[1796 as i32]=-0.009961413613882298;
p.buf[1797 as i32]=-0.025625481553807533;
p.buf[1798 as i32]=-0.04569036371867681;
p.buf[1799 as i32]=0.055342951310745736;
p.buf[1800 as i32]=0.03158012611899604;
p.buf[1801 as i32]=-0.04566021661233785;
p.buf[1802 as i32]=-0.07802150238578753;
p.buf[1803 as i32]=0.010322113847639468;
p.buf[1804 as i32]=0.008756651194998157;
p.buf[1805 as i32]=-0.08523852926636766;
p.buf[1806 as i32]=-0.027478700587781662;
p.buf[1807 as i32]=0.053626006534523;
p.buf[1808 as i32]=-0.09147834297195563;
p.buf[1809 as i32]=0.06332241741139848;
p.buf[1810 as i32]=-0.05199287010119266;
p.buf[1811 as i32]=-0.07873168781913184;
p.buf[1812 as i32]=0.07562793127749444;
p.buf[1813 as i32]=0.09899884214526997;
p.buf[1814 as i32]=-0.07281096191252523;
p.buf[1815 as i32]=-0.09168495234643759;
p.buf[1816 as i32]=0.04136715415184034;
p.buf[1817 as i32]=0.054417748198346876;
p.buf[1818 as i32]=-0.0902230643069296;
p.buf[1819 as i32]=0.05678620442719566;
p.buf[1820 as i32]=-0.06679747160888648;
p.buf[1821 as i32]=-0.08465591669850607;
p.buf[1822 as i32]=0.03183858342513199;
p.buf[1823 as i32]=0.05036269801515464;
p.buf[1824 as i32]=0.00657368571261598;
p.buf[1825 as i32]=0.06711840327041334;
p.buf[1826 as i32]=0.04995612670622123;
p.buf[1827 as i32]=-0.01999121286354126;
p.buf[1828 as i32]=-0.021412941766489137;
p.buf[1829 as i32]=0.004601635600879357;
p.buf[1830 as i32]=0.03933470486042696;
p.buf[1831 as i32]=0.08588623348931365;
p.buf[1832 as i32]=-0.006453655821898213;
p.buf[1833 as i32]=0.021722483867922096;
p.buf[1834 as i32]=-0.020057146498491295;
p.buf[1835 as i32]=0.005320351374594056;
p.buf[1836 as i32]=0.03414316911337305;
p.buf[1837 as i32]=0.07615520057270121;
p.buf[1838 as i32]=-0.0003798118168048553;
p.buf[1839 as i32]=0.06280230062333211;
p.buf[1840 as i32]=-0.04962875077331662;
p.buf[1841 as i32]=0.05359426865523808;
p.buf[1842 as i32]=0.008587329721918262;
p.buf[1843 as i32]=0.011067642553757227;
p.buf[1844 as i32]=0.0865874493148445;
p.buf[1845 as i32]=0.006928150642143688;
p.buf[1846 as i32]=0.004735636912062366;
p.buf[1847 as i32]=0.004642498729750955;
p.buf[1848 as i32]=-0.061930530028790697;
p.buf[1849 as i32]=0.0843145824439611;
p.buf[1850 as i32]=-0.02339041723607859;
p.buf[1851 as i32]=0.10146269740034178;
p.buf[1852 as i32]=-0.0038906311417314923;
p.buf[1853 as i32]=0.03234412888429477;
p.buf[1854 as i32]=-0.06706058562487077;
p.buf[1855 as i32]=-0.048953263760068394;
p.buf[1856 as i32]=0.0028494502295997952;
p.buf[1857 as i32]=0.029407405430036154;
p.buf[1858 as i32]=0.060529335526411196;
p.buf[1859 as i32]=-0.022441949481068243;
p.buf[1860 as i32]=-0.01666093239185277;
p.buf[1861 as i32]=-0.016060983909200435;
p.buf[1862 as i32]=-0.04212263707704114;
p.buf[1863 as i32]=0.03891167943505669;
p.buf[1864 as i32]=0.06546367284153924;
p.buf[1865 as i32]=-0.0986939783756016;
p.buf[1866 as i32]=-0.042104219018395124;
p.buf[1867 as i32]=-0.033656710073621365;
p.buf[1868 as i32]=0.0838033687717879;
p.buf[1869 as i32]=0.03172162082682173;
p.buf[1870 as i32]=0.03420995258650422;
p.buf[1871 as i32]=0.08677607036832141;
p.buf[1872 as i32]=-0.05180732881526997;
p.buf[1873 as i32]=-0.07053445353469662;
p.buf[1874 as i32]=0.06970688289859524;
p.buf[1875 as i32]=-0.05357147888750078;
p.buf[1876 as i32]=-0.003544894176668834;
p.buf[1877 as i32]=0.07056128536619699;
p.buf[1878 as i32]=-0.0874628397845446;
p.buf[1879 as i32]=0.017690846280770813;
p.buf[1880 as i32]=0.043293050588113335;
p.buf[1881 as i32]=0.05562223414380693;
p.buf[1882 as i32]=0.05684559676062677;
p.buf[1883 as i32]=0.0970482285291192;
p.buf[1884 as i32]=0.0853159300019418;
p.buf[1885 as i32]=0.013374298136918495;
p.buf[1886 as i32]=0.03130500269480067;
p.buf[1887 as i32]=0.01545576985425727;
p.buf[1888 as i32]=0.05605876618833387;
p.buf[1889 as i32]=0.009823438898370956;
p.buf[1890 as i32]=-0.07904342745276027;
p.buf[1891 as i32]=-0.0009337903057082056;
p.buf[1892 as i32]=-0.02038849172584196;
p.buf[1893 as i32]=-0.08022255658573842;
p.buf[1894 as i32]=0.06935755599515117;
p.buf[1895 as i32]=0.08430236652168824;
p.buf[1896 as i32]=0.02462406675209526;
p.buf[1897 as i32]=-0.0815319693999393;
p.buf[1898 as i32]=-0.058712063731484375;
p.buf[1899 as i32]=-0.07292392309741885;
p.buf[1900 as i32]=-0.08360608501938109;
p.buf[1901 as i32]=0.06285929903763247;
p.buf[1902 as i32]=-0.04144771822084819;
p.buf[1903 as i32]=-0.04920406084954205;
p.buf[1904 as i32]=0.042987419613728636;
p.buf[1905 as i32]=-0.0326414583462029;
p.buf[1906 as i32]=-0.09841449220006476;
p.buf[1907 as i32]=0.08688743603236469;
p.buf[1908 as i32]=0.0961517030101182;
p.buf[1909 as i32]=-0.013745780646993774;
p.buf[1910 as i32]=0.020456605228061194;
p.buf[1911 as i32]=-0.016249097553189873;
p.buf[1912 as i32]=-7.381673001181092e-05;
p.buf[1913 as i32]=-0.070153110549142;
p.buf[1914 as i32]=-0.03892516019709529;
p.buf[1915 as i32]=0.0928932703805892;
p.buf[1916 as i32]=-0.02155172064796151;
p.buf[1917 as i32]=-0.08403397064855792;
p.buf[1918 as i32]=-0.08654748168779347;
p.buf[1919 as i32]=0.0332144490922473;
p.buf[1920 as i32]=4.999983554066308e-20;
p.buf[1921 as i32]=2.4283742522864277e-20;
p.buf[1922 as i32]=-1.0307235549541808e-19;
p.buf[1923 as i32]=-7.246968076232759e-20;
p.buf[1924 as i32]=-9.0873275889909e-20;
p.buf[1925 as i32]=8.401230022396287e-20;
p.buf[1926 as i32]=-5.906364526848275e-20;
p.buf[1927 as i32]=-7.196246356827155e-20;
p.buf[1928 as i32]=3.3600125237678677e-19;
p.buf[1929 as i32]=9.063044056724675e-20;
p.buf[1930 as i32]=1.3560865825085487e-19;
p.buf[1931 as i32]=1.1160636611078956e-19;
p.buf[1932 as i32]=-2.51351538475318e-19;
p.buf[1933 as i32]=-2.6600361066842702e-20;
p.buf[1934 as i32]=-1.5717130328900203e-19;
p.buf[1935 as i32]=-8.227105138367179e-20;
p.buf[1936 as i32]=-0.0788701287104775;
p.buf[1937 as i32]=-0.06107145181425928;
p.buf[1938 as i32]=-0.006073962794515219;
p.buf[1939 as i32]=-0.09878952790270262;
p.buf[1940 as i32]=0.018294296386011235;
p.buf[1941 as i32]=-0.03237195695870438;
p.buf[1942 as i32]=0.006732086133580652;
p.buf[1943 as i32]=0.11513049538740766;
p.buf[1944 as i32]=-0.06760810886119994;
p.buf[1945 as i32]=-0.09444204073720196;
p.buf[1946 as i32]=0.04293317108066583;
p.buf[1947 as i32]=-0.04215194487674297;
p.buf[1948 as i32]=-0.07887679886335901;
p.buf[1949 as i32]=0.028782347209212487;
p.buf[1950 as i32]=0.01939550264319976;
p.buf[1951 as i32]=0.06516178768908637;
p.buf[1952 as i32]=-0.010845305924921438;
p.buf[1953 as i32]=0.02636181276409744;
p.buf[1954 as i32]=0.040594710826681056;
p.buf[1955 as i32]=0.04796237310922235;
p.buf[1956 as i32]=0.07967170040458425;
p.buf[1957 as i32]=0.047503985292731817;
p.buf[1958 as i32]=-0.07741528906641366;
p.buf[1959 as i32]=0.1231375159747578;
p.buf[1960 as i32]=-0.08299748231730514;
p.buf[1961 as i32]=0.07697432171156553;
p.buf[1962 as i32]=0.08355316013479026;
p.buf[1963 as i32]=-0.06453677544457291;
p.buf[1964 as i32]=0.007549125257346704;
p.buf[1965 as i32]=0.09377127388341977;
p.buf[1966 as i32]=-0.1010007462571495;
p.buf[1967 as i32]=0.09167637272227154;
p.buf[1968 as i32]=0.05822703070458613;
p.buf[1969 as i32]=-0.10099035290376072;
p.buf[1970 as i32]=-0.03288350501188347;
p.buf[1971 as i32]=0.07611668257680759;
p.buf[1972 as i32]=0.017221542393575866;
p.buf[1973 as i32]=-0.023557454558503582;
p.buf[1974 as i32]=-0.11019353948965527;
p.buf[1975 as i32]=-0.11063215392479901;
p.buf[1976 as i32]=0.04689139679723166;
p.buf[1977 as i32]=0.07361598658750856;
p.buf[1978 as i32]=-0.008228722580738746;
p.buf[1979 as i32]=0.023118495444881697;
p.buf[1980 as i32]=-0.0772865765747264;
p.buf[1981 as i32]=0.013654712905170925;
p.buf[1982 as i32]=0.07335667077580353;
p.buf[1983 as i32]=-0.03959641921912392;
p.buf[1984 as i32]=-0.015537931339643613;
p.buf[1985 as i32]=-0.017754964389574805;
p.buf[1986 as i32]=-0.025591097885754668;
p.buf[1987 as i32]=-0.08139635247391355;
p.buf[1988 as i32]=0.038025958324606014;
p.buf[1989 as i32]=-0.08071030063416565;
p.buf[1990 as i32]=0.03252896360315055;
p.buf[1991 as i32]=-0.018018615389793827;
p.buf[1992 as i32]=-0.09265607772420549;
p.buf[1993 as i32]=-0.06131118819324;
p.buf[1994 as i32]=0.09605414106885186;
p.buf[1995 as i32]=0.08390169714500213;
p.buf[1996 as i32]=0.06024742189416785;
p.buf[1997 as i32]=0.03901705731219849;
p.buf[1998 as i32]=0.091255540607686;
p.buf[1999 as i32]=-0.0011219877829764656;
p.buf[2000 as i32]=-0.023822346206963024;
p.buf[2001 as i32]=0.0011346484399474594;
p.buf[2002 as i32]=0.06308832665168575;
p.buf[2003 as i32]=0.06504559205719986;
p.buf[2004 as i32]=0.05881896871890947;
p.buf[2005 as i32]=-0.05098168812688137;
p.buf[2006 as i32]=0.06993575004210456;
p.buf[2007 as i32]=0.0515120863894083;
p.buf[2008 as i32]=-0.05996379753366986;
p.buf[2009 as i32]=-0.001870494763372802;
p.buf[2010 as i32]=0.03151538339032274;
p.buf[2011 as i32]=0.014545888706501114;
p.buf[2012 as i32]=0.018839900401120612;
p.buf[2013 as i32]=0.04692655287600693;
p.buf[2014 as i32]=-0.0317598855833177;
p.buf[2015 as i32]=0.010236744581337298;
p.buf[2016 as i32]=-0.04522445310642509;
p.buf[2017 as i32]=-0.08732690866934703;
p.buf[2018 as i32]=0.09302445649656989;
p.buf[2019 as i32]=0.007201501739540803;
p.buf[2020 as i32]=0.019431058813627326;
p.buf[2021 as i32]=-0.05750918735029606;
p.buf[2022 as i32]=-0.027176709062963593;
p.buf[2023 as i32]=-0.07785227354920904;
p.buf[2024 as i32]=-0.05704708533586454;
p.buf[2025 as i32]=-0.014506898324934053;
p.buf[2026 as i32]=-0.10594286673238544;
p.buf[2027 as i32]=-0.030433250308958906;
p.buf[2028 as i32]=-0.051547889582536977;
p.buf[2029 as i32]=0.060167969124022405;
p.buf[2030 as i32]=-0.11669596555436547;
p.buf[2031 as i32]=-0.047642147302857124;
p.buf[2032 as i32]=0.033762625151302204;
p.buf[2033 as i32]=-0.05940724575725085;
p.buf[2034 as i32]=-0.09755942250702826;
p.buf[2035 as i32]=-0.10085623218357691;
p.buf[2036 as i32]=0.08285036849560133;
p.buf[2037 as i32]=-0.030648351149220127;
p.buf[2038 as i32]=-0.027381243018804926;
p.buf[2039 as i32]=0.1389717515117289;
p.buf[2040 as i32]=0.025342999593636072;
p.buf[2041 as i32]=0.04499586275836173;
p.buf[2042 as i32]=-0.008764392218842412;
p.buf[2043 as i32]=-0.08294506344372951;
p.buf[2044 as i32]=0.012576968342086587;
p.buf[2045 as i32]=-0.052965377727371754;
p.buf[2046 as i32]=0.005887241306598584;
p.buf[2047 as i32]=0.04361075540721877;
p.buf[2048 as i32]=0.022561114339484694;
p.buf[2049 as i32]=0.007911466090357151;
p.buf[2050 as i32]=-0.0614993840506008;
p.buf[2051 as i32]=0.056761882073409986;
p.buf[2052 as i32]=0.02459024005726859;
p.buf[2053 as i32]=-0.036730607648509606;
p.buf[2054 as i32]=-0.02467961765914992;
p.buf[2055 as i32]=-0.0021864108338294375;
p.buf[2056 as i32]=0.05584916195689519;
p.buf[2057 as i32]=0.0760455285433301;
p.buf[2058 as i32]=-0.05073669493794755;
p.buf[2059 as i32]=-0.02196095128974639;
p.buf[2060 as i32]=0.06497753646154938;
p.buf[2061 as i32]=-0.07034606603684646;
p.buf[2062 as i32]=-0.007436467774275841;
p.buf[2063 as i32]=0.0770783195311856;
p.buf[2064 as i32]=0.06772564169996025;
p.buf[2065 as i32]=-0.06635949795948873;
p.buf[2066 as i32]=-0.06863776264671954;
p.buf[2067 as i32]=0.02320029421253095;
p.buf[2068 as i32]=-0.011633929444444625;
p.buf[2069 as i32]=0.10180889047600446;
p.buf[2070 as i32]=0.08622710685658207;
p.buf[2071 as i32]=0.12573465686539922;
p.buf[2072 as i32]=-0.04525489215929898;
p.buf[2073 as i32]=0.058324276407066965;
p.buf[2074 as i32]=-0.04735482729034656;
p.buf[2075 as i32]=-0.05731106314881835;
p.buf[2076 as i32]=0.07453632861969715;
p.buf[2077 as i32]=-0.09620640236903932;
p.buf[2078 as i32]=0.030526024652628617;
p.buf[2079 as i32]=0.03544460404834641;
p.buf[2080 as i32]=-0.061226303160168874;
p.buf[2081 as i32]=0.001813395008138256;
p.buf[2082 as i32]=0.02964277854732627;
p.buf[2083 as i32]=-0.021957795340228667;
p.buf[2084 as i32]=0.04785340512323742;
p.buf[2085 as i32]=-0.09414026855894032;
p.buf[2086 as i32]=-0.08987750394722621;
p.buf[2087 as i32]=-0.09581878260337351;
p.buf[2088 as i32]=0.07900756695351496;
p.buf[2089 as i32]=0.04168822803834794;
p.buf[2090 as i32]=0.02812415513727639;
p.buf[2091 as i32]=-0.05562392015261407;
p.buf[2092 as i32]=-0.06788788341782383;
p.buf[2093 as i32]=-0.08880835737695983;
p.buf[2094 as i32]=-0.03704962556988463;
p.buf[2095 as i32]=-0.029899524644083356;
p.buf[2096 as i32]=-0.05794194525798265;
p.buf[2097 as i32]=-0.014438302262434153;
p.buf[2098 as i32]=0.0027737613133842817;
p.buf[2099 as i32]=0.06711903991809776;
p.buf[2100 as i32]=0.02360493212450917;
p.buf[2101 as i32]=0.06568968260790463;
p.buf[2102 as i32]=-0.03761991408526337;
p.buf[2103 as i32]=0.008765457786259949;
p.buf[2104 as i32]=-0.01843262075807077;
p.buf[2105 as i32]=-0.07341510533165335;
p.buf[2106 as i32]=0.09800544839075538;
p.buf[2107 as i32]=-0.06158620854496607;
p.buf[2108 as i32]=-0.05109995537911619;
p.buf[2109 as i32]=-0.029711696335075123;
p.buf[2110 as i32]=-0.06316519676483819;
p.buf[2111 as i32]=0.09105881118716389;
p.buf[2112 as i32]=-0.11102801921510841;
p.buf[2113 as i32]=-0.0697643637872456;
p.buf[2114 as i32]=-0.04198496184194312;
p.buf[2115 as i32]=-0.08002876516329319;
p.buf[2116 as i32]=0.023707642436527426;
p.buf[2117 as i32]=0.08379553473620377;
p.buf[2118 as i32]=-0.06035187023053731;
p.buf[2119 as i32]=0.14853669961732113;
p.buf[2120 as i32]=-0.11496836214494886;
p.buf[2121 as i32]=0.07007628845681632;
p.buf[2122 as i32]=-0.003340467354946017;
p.buf[2123 as i32]=-0.10182218991525678;
p.buf[2124 as i32]=0.08799078620728816;
p.buf[2125 as i32]=-0.0461628594714806;
p.buf[2126 as i32]=0.06831793804193435;
p.buf[2127 as i32]=0.12147023853379615;
p.buf[2128 as i32]=0.02369494403434102;
p.buf[2129 as i32]=-0.03781675459501284;
p.buf[2130 as i32]=0.012095619040717242;
p.buf[2131 as i32]=-0.08804018596248044;
p.buf[2132 as i32]=0.059562214273405016;
p.buf[2133 as i32]=-0.02889462685425082;
p.buf[2134 as i32]=-0.019744154171788004;
p.buf[2135 as i32]=0.09924730696344099;
p.buf[2136 as i32]=0.02790728964244534;
p.buf[2137 as i32]=0.048029561831433275;
p.buf[2138 as i32]=0.10270082112478975;
p.buf[2139 as i32]=-0.050398596706766864;
p.buf[2140 as i32]=0.10461162820348696;
p.buf[2141 as i32]=-0.0693807211621571;
p.buf[2142 as i32]=0.00012143649186606919;
p.buf[2143 as i32]=-0.09912918710768769;
p.buf[2144 as i32]=0.0745872360253533;
p.buf[2145 as i32]=0.0521094274088786;
p.buf[2146 as i32]=-0.09369392102982539;
p.buf[2147 as i32]=-0.0005132647285360954;
p.buf[2148 as i32]=-0.10230178671673217;
p.buf[2149 as i32]=0.09099094537807498;
p.buf[2150 as i32]=0.014159128545257966;
p.buf[2151 as i32]=0.09989112995712818;
p.buf[2152 as i32]=-0.022867049366110666;
p.buf[2153 as i32]=-0.01937537481887913;
p.buf[2154 as i32]=-0.06917386522798949;
p.buf[2155 as i32]=0.022813176654738056;
p.buf[2156 as i32]=-0.026889292547632764;
p.buf[2157 as i32]=-0.032584780480005675;
p.buf[2158 as i32]=-0.0038906181219250657;
p.buf[2159 as i32]=0.081563873304053;
p.buf[2160 as i32]=-0.05900722641914206;
p.buf[2161 as i32]=0.045309717480135174;
p.buf[2162 as i32]=0.024069680892630358;
p.buf[2163 as i32]=-0.09610945027330617;
p.buf[2164 as i32]=0.05597146130541738;
p.buf[2165 as i32]=0.08480227944263675;
p.buf[2166 as i32]=0.0830407924380777;
p.buf[2167 as i32]=0.051992680241291216;
p.buf[2168 as i32]=-0.07854135427630315;
p.buf[2169 as i32]=-0.052954583657980045;
p.buf[2170 as i32]=0.003082862906519056;
p.buf[2171 as i32]=-0.06132665534755218;
p.buf[2172 as i32]=0.015258059405759387;
p.buf[2173 as i32]=0.006119866977848327;
p.buf[2174 as i32]=-0.01409109589348976;
p.buf[2175 as i32]=0.04550281015626531;
p.buf[2176 as i32]=-0.04308570822317887;
p.buf[2177 as i32]=-0.05122067315906094;
p.buf[2178 as i32]=0.10392273033052045;
p.buf[2179 as i32]=0.033700915639705425;
p.buf[2180 as i32]=-0.04081237793281481;
p.buf[2181 as i32]=-0.1125545135851982;
p.buf[2182 as i32]=-0.011131453366409451;
p.buf[2183 as i32]=-0.027463974195142845;
p.buf[2184 as i32]=-0.06413853118028928;
p.buf[2185 as i32]=-0.020294867072587677;
p.buf[2186 as i32]=-0.06692402528626736;
p.buf[2187 as i32]=0.018008539424820506;
p.buf[2188 as i32]=-0.11968367939803329;
p.buf[2189 as i32]=0.0192630842474515;
p.buf[2190 as i32]=0.006216806512922362;
p.buf[2191 as i32]=-0.07850965324943278;
p.buf[2192 as i32]=-0.0031375006848709973;
p.buf[2193 as i32]=0.003907651646249762;
p.buf[2194 as i32]=0.03795099807888028;
p.buf[2195 as i32]=0.0016576675125260657;
p.buf[2196 as i32]=0.020507934242244053;
p.buf[2197 as i32]=0.014242229194220218;
p.buf[2198 as i32]=0.012556797449920228;
p.buf[2199 as i32]=0.002865191887297649;
p.buf[2200 as i32]=-0.002388881664569792;
p.buf[2201 as i32]=0.016907918998229802;
p.buf[2202 as i32]=0.006395150574625147;
p.buf[2203 as i32]=0.022176889376105187;
p.buf[2204 as i32]=-0.006084558073963126;
p.buf[2205 as i32]=-0.021303952153575653;
p.buf[2206 as i32]=-0.026730918239111296;
p.buf[2207 as i32]=-0.026700071458252227;
p.buf[2208 as i32]=0.02360331995023103;
p.buf[2209 as i32]=0.030768462590156902;
p.buf[2210 as i32]=0.0024564182368770455;
p.buf[2211 as i32]=0.07284659018606696;
p.buf[2212 as i32]=-0.006547804247577697;
p.buf[2213 as i32]=0.09781018112278593;
p.buf[2214 as i32]=0.03746789422793545;
p.buf[2215 as i32]=0.01889795012281443;
p.buf[2216 as i32]=-0.025186340864167458;
p.buf[2217 as i32]=0.09026269122161423;
p.buf[2218 as i32]=-0.010217003761613054;
p.buf[2219 as i32]=0.07190936329650098;
p.buf[2220 as i32]=-0.07201097679421589;
p.buf[2221 as i32]=0.035116807132284496;
p.buf[2222 as i32]=0.08469496266118402;
p.buf[2223 as i32]=0.01001964294639274;
p.buf[2224 as i32]=-0.022618359897184116;
p.buf[2225 as i32]=-0.01528180541574899;
p.buf[2226 as i32]=-0.1127266940364933;
p.buf[2227 as i32]=-0.0835557461663968;
p.buf[2228 as i32]=-0.07214473546540866;
p.buf[2229 as i32]=0.00900941072319701;
p.buf[2230 as i32]=0.08978933567791393;
p.buf[2231 as i32]=-0.015126329610381748;
p.buf[2232 as i32]=0.03159962344592109;
p.buf[2233 as i32]=0.002248594924373187;
p.buf[2234 as i32]=-0.09252347633283824;
p.buf[2235 as i32]=0.09810814748263218;
p.buf[2236 as i32]=-0.04450158029154987;
p.buf[2237 as i32]=0.03578557038813684;
p.buf[2238 as i32]=0.11741032693639876;
p.buf[2239 as i32]=0.09201166301504618;
p.buf[2240 as i32]=0.034262289583827536;
p.buf[2241 as i32]=-0.035470941724498266;
p.buf[2242 as i32]=0.06843481905011072;
p.buf[2243 as i32]=0.053321650915726604;
p.buf[2244 as i32]=-0.005947293556757939;
p.buf[2245 as i32]=-0.032402316139284404;
p.buf[2246 as i32]=-0.07991748324901257;
p.buf[2247 as i32]=-0.024943167195152764;
p.buf[2248 as i32]=-0.0275881552160274;
p.buf[2249 as i32]=0.07874625338038256;
p.buf[2250 as i32]=-0.032173683227217344;
p.buf[2251 as i32]=0.08413325338693017;
p.buf[2252 as i32]=0.08025135063051927;
p.buf[2253 as i32]=0.08765795396501454;
p.buf[2254 as i32]=0.00448878564619257;
p.buf[2255 as i32]=-0.09589330222181731;
p.buf[2256 as i32]=0.050199571605009485;
p.buf[2257 as i32]=0.003622924166349377;
p.buf[2258 as i32]=-0.048890958954655984;
p.buf[2259 as i32]=0.051810926346038566;
p.buf[2260 as i32]=-0.059470424159799716;
p.buf[2261 as i32]=-0.05117693821051998;
p.buf[2262 as i32]=0.07922003732680068;
p.buf[2263 as i32]=0.02476755550625656;
p.buf[2264 as i32]=0.09827201426186359;
p.buf[2265 as i32]=-0.004915186207835077;
p.buf[2266 as i32]=0.09685156722085272;
p.buf[2267 as i32]=0.0840421537087169;
p.buf[2268 as i32]=0.0008474213407320444;
p.buf[2269 as i32]=0.013348348419074289;
p.buf[2270 as i32]=0.01994310075721606;
p.buf[2271 as i32]=-0.0024376633871267504;
p.buf[2272 as i32]=-0.13336156934415405;
p.buf[2273 as i32]=-0.07006538902563872;
p.buf[2274 as i32]=0.14991782362764988;
p.buf[2275 as i32]=0.021557264396772052;
p.buf[2276 as i32]=-0.07964386371665695;
p.buf[2277 as i32]=-0.04180315339821124;
p.buf[2278 as i32]=-0.03877475358200576;
p.buf[2279 as i32]=0.06576370354597423;
p.buf[2280 as i32]=-0.058384837689582025;
p.buf[2281 as i32]=0.12417408895274167;
p.buf[2282 as i32]=0.049665446113678215;
p.buf[2283 as i32]=-0.11188721005417047;
p.buf[2284 as i32]=-0.022492602028008835;
p.buf[2285 as i32]=-0.06137365493457249;
p.buf[2286 as i32]=-0.08024758920764649;
p.buf[2287 as i32]=0.046288036295546474;
p.buf[2288 as i32]=0.04997077324379396;
p.buf[2289 as i32]=0.019380029077256382;
p.buf[2290 as i32]=0.028952021781363427;
p.buf[2291 as i32]=0.09083256832381491;
p.buf[2292 as i32]=0.04122144009249694;
p.buf[2293 as i32]=0.05788699569275581;
p.buf[2294 as i32]=-0.06286347776310218;
p.buf[2295 as i32]=-0.06204141849028073;
p.buf[2296 as i32]=0.06119844434461991;
p.buf[2297 as i32]=0.02818404249560093;
p.buf[2298 as i32]=0.050427930977636294;
p.buf[2299 as i32]=-0.020100386234196684;
p.buf[2300 as i32]=-0.058355125410608465;
p.buf[2301 as i32]=0.062458377506349916;
p.buf[2302 as i32]=-0.062379024622112464;
p.buf[2303 as i32]=-0.10209874615570314;
p.buf[2304 as i32]=0.029871410174700557;
p.buf[2305 as i32]=-0.0867612556063492;
p.buf[2306 as i32]=0.0444942945190574;
p.buf[2307 as i32]=-0.0182079896954409;
p.buf[2308 as i32]=0.08340815784068834;
p.buf[2309 as i32]=0.03939278772746906;
p.buf[2310 as i32]=-0.04080637550814228;
p.buf[2311 as i32]=-0.08482634309587164;
p.buf[2312 as i32]=-0.035943749045500996;
p.buf[2313 as i32]=0.06354259032386066;
p.buf[2314 as i32]=-0.004200299748023117;
p.buf[2315 as i32]=0.10780583410213336;
p.buf[2316 as i32]=-0.08250581408328744;
p.buf[2317 as i32]=0.04549851751022223;
p.buf[2318 as i32]=0.005015014952854066;
p.buf[2319 as i32]=-0.07819333551756862;
p.buf[2320 as i32]=0.06865495042658333;
p.buf[2321 as i32]=0.09555118316852183;
p.buf[2322 as i32]=0.0043920757866853476;
p.buf[2323 as i32]=-0.02012578578635463;
p.buf[2324 as i32]=-0.05778892644912415;
p.buf[2325 as i32]=-0.10825759237570473;
p.buf[2326 as i32]=0.05411849224518491;
p.buf[2327 as i32]=-0.010191558452949594;
p.buf[2328 as i32]=0.06434342421735105;
p.buf[2329 as i32]=0.05941774787704276;
p.buf[2330 as i32]=-0.03721536036392066;
p.buf[2331 as i32]=0.05870672893773142;
p.buf[2332 as i32]=-0.014220195003662188;
p.buf[2333 as i32]=0.10587329724324092;
p.buf[2334 as i32]=0.11672488044652528;
p.buf[2335 as i32]=-0.07490866180467937;
p.buf[2336 as i32]=0.02463825307951107;
p.buf[2337 as i32]=0.0399959950449214;
p.buf[2338 as i32]=-0.04334191596228097;
p.buf[2339 as i32]=-0.0758336221372005;
p.buf[2340 as i32]=-0.014967554178574625;
p.buf[2341 as i32]=0.015333876065643884;
p.buf[2342 as i32]=-0.003091557142896189;
p.buf[2343 as i32]=-0.06150105352422144;
p.buf[2344 as i32]=-0.10661384502389074;
p.buf[2345 as i32]=0.011737765845729805;
p.buf[2346 as i32]=-0.03937121953433761;
p.buf[2347 as i32]=-0.1266910140751055;
p.buf[2348 as i32]=-0.0772812888957837;
p.buf[2349 as i32]=0.06450129707414717;
p.buf[2350 as i32]=0.05018419236131498;
p.buf[2351 as i32]=0.0003149827797040829;
p.buf[2352 as i32]=-0.011350144452362964;
p.buf[2353 as i32]=-0.005024213038926763;
p.buf[2354 as i32]=-0.09045582995768676;
p.buf[2355 as i32]=0.014558394710525151;
p.buf[2356 as i32]=0.018429883584663985;
p.buf[2357 as i32]=-0.0942408107424948;
p.buf[2358 as i32]=-0.07396731379435864;
p.buf[2359 as i32]=-0.051820598337606785;
p.buf[2360 as i32]=0.10670196324830514;
p.buf[2361 as i32]=0.019119020636190327;
p.buf[2362 as i32]=-0.05957831028419979;
p.buf[2363 as i32]=0.0558736851398117;
p.buf[2364 as i32]=-0.06422709179650718;
p.buf[2365 as i32]=-0.0850513073797496;
p.buf[2366 as i32]=0.10005636804146316;
p.buf[2367 as i32]=0.07157187466395598;
p.buf[2368 as i32]=0.11640391484912405;
p.buf[2369 as i32]=0.10861269148507391;
p.buf[2370 as i32]=-0.0809008733003516;
p.buf[2371 as i32]=-0.028537146922103185;
p.buf[2372 as i32]=0.0960847203938416;
p.buf[2373 as i32]=-0.0779745290218504;
p.buf[2374 as i32]=0.06996634632990655;
p.buf[2375 as i32]=0.08852022329941113;
p.buf[2376 as i32]=-0.0020611127589103355;
p.buf[2377 as i32]=0.03316864933695335;
p.buf[2378 as i32]=0.02423757400417119;
p.buf[2379 as i32]=0.09941615887704112;
p.buf[2380 as i32]=0.049959265695715224;
p.buf[2381 as i32]=0.05864593110140827;
p.buf[2382 as i32]=0.10956152230263488;
p.buf[2383 as i32]=-0.060704849789835355;
p.buf[2384 as i32]=0.0625735267392072;
p.buf[2385 as i32]=-0.014175172951509146;
p.buf[2386 as i32]=-0.040688360971729;
p.buf[2387 as i32]=0.06088588273995148;
p.buf[2388 as i32]=-0.022689971280498964;
p.buf[2389 as i32]=-0.0717616387925012;
p.buf[2390 as i32]=-0.009311852139063175;
p.buf[2391 as i32]=-0.013042003969640706;
p.buf[2392 as i32]=0.0663835853819977;
p.buf[2393 as i32]=0.10400326929304865;
p.buf[2394 as i32]=0.007262024472905392;
p.buf[2395 as i32]=-0.10838641849401205;
p.buf[2396 as i32]=-0.0746451996224521;
p.buf[2397 as i32]=0.04885433932306746;
p.buf[2398 as i32]=0.0022945330432802575;
p.buf[2399 as i32]=0.03670142958491563;
p.buf[2400 as i32]=0.03480337897584314;
p.buf[2401 as i32]=-0.10885723260190819;
p.buf[2402 as i32]=-0.02560930635935283;
p.buf[2403 as i32]=0.053755054568112776;
p.buf[2404 as i32]=-0.0722759323112685;
p.buf[2405 as i32]=-0.04496608927893973;
p.buf[2406 as i32]=0.006901772990273914;
p.buf[2407 as i32]=-0.05557986510266668;
p.buf[2408 as i32]=-0.013889473402202568;
p.buf[2409 as i32]=0.03748039239028787;
p.buf[2410 as i32]=0.0028405564952579793;
p.buf[2411 as i32]=-0.07000444661805381;
p.buf[2412 as i32]=-0.08789368340771334;
p.buf[2413 as i32]=0.004693204659407652;
p.buf[2414 as i32]=-0.06016788487060334;
p.buf[2415 as i32]=-0.07887337862600373;
p.buf[2416 as i32]=-0.00556949974993321;
p.buf[2417 as i32]=-0.0585374301968799;
p.buf[2418 as i32]=-0.05886772246711527;
p.buf[2419 as i32]=0.07311365329109305;
p.buf[2420 as i32]=0.02221588219457785;
p.buf[2421 as i32]=-0.07477324153562781;
p.buf[2422 as i32]=-0.09794435454870111;
p.buf[2423 as i32]=-0.04537445971221455;
p.buf[2424 as i32]=-0.09847154634661509;
p.buf[2425 as i32]=0.09038079312311477;
p.buf[2426 as i32]=0.03354096321239159;
p.buf[2427 as i32]=-0.051880332961280286;
p.buf[2428 as i32]=0.08703470399477353;
p.buf[2429 as i32]=-0.1004357706789019;
p.buf[2430 as i32]=-0.03132176896612223;
p.buf[2431 as i32]=-0.018643110971931918;
p.buf[2432 as i32]=0.051565358653690004;
p.buf[2433 as i32]=0.04122636382879197;
p.buf[2434 as i32]=-0.1478869228628505;
p.buf[2435 as i32]=0.0323517655207703;
p.buf[2436 as i32]=-0.0472056082420635;
p.buf[2437 as i32]=0.016217469345036373;
p.buf[2438 as i32]=0.08813882452151359;
p.buf[2439 as i32]=-0.02411510798182142;
p.buf[2440 as i32]=0.07819735246214662;
p.buf[2441 as i32]=-0.056951903097469635;
p.buf[2442 as i32]=0.09356089559138307;
p.buf[2443 as i32]=-0.0027256024807651457;
p.buf[2444 as i32]=-0.05362200834796537;
p.buf[2445 as i32]=-0.0055248411508146255;
p.buf[2446 as i32]=0.07958635274740623;
p.buf[2447 as i32]=-0.05139214129475052;
p.buf[2448 as i32]=-0.011604387656913955;
p.buf[2449 as i32]=-0.05198672042013408;
p.buf[2450 as i32]=0.12420434714319903;
p.buf[2451 as i32]=-0.09401547779892895;
p.buf[2452 as i32]=-0.006801324158644633;
p.buf[2453 as i32]=0.03726973784034855;
p.buf[2454 as i32]=0.0024346516402473433;
p.buf[2455 as i32]=0.09774274777099569;
p.buf[2456 as i32]=-0.025887341157364113;
p.buf[2457 as i32]=0.03790063243935393;
p.buf[2458 as i32]=-0.08032027855982432;
p.buf[2459 as i32]=0.0703871932916129;
p.buf[2460 as i32]=0.03518084256373455;
p.buf[2461 as i32]=-0.1048416849234552;
p.buf[2462 as i32]=0.04425576007620856;
p.buf[2463 as i32]=0.02351137993041935;
p.buf[2464 as i32]=0.010168834988088219;
p.buf[2465 as i32]=-0.04819011152642763;
p.buf[2466 as i32]=-0.0007751346868618346;
p.buf[2467 as i32]=0.09231776678052742;
p.buf[2468 as i32]=-0.0957245106265676;
p.buf[2469 as i32]=-0.03468314601521353;
p.buf[2470 as i32]=0.1654142901890037;
p.buf[2471 as i32]=0.048575497164918546;
p.buf[2472 as i32]=-0.15772277569215234;
p.buf[2473 as i32]=0.009167178761532087;
p.buf[2474 as i32]=0.07757552721015401;
p.buf[2475 as i32]=-0.0358667835430356;
p.buf[2476 as i32]=-0.10165859692680779;
p.buf[2477 as i32]=-0.006681804975397513;
p.buf[2478 as i32]=0.1173612152381267;
p.buf[2479 as i32]=-0.03927744633988696;
p.buf[2480 as i32]=0.9965588210821955;
p.buf[2481 as i32]=1.0112079284561966;
p.buf[2482 as i32]=0.9992586876818335;
p.buf[2483 as i32]=0.995506459737288;
p.buf[2484 as i32]=0.9984713421147016;
p.buf[2485 as i32]=0.9985687450348778;
p.buf[2486 as i32]=0.9932894526492643;
p.buf[2487 as i32]=1.0147608760038267;
p.buf[2488 as i32]=0.9979608418877158;
p.buf[2489 as i32]=0.9984889997070264;
p.buf[2490 as i32]=0.9959749983354012;
p.buf[2491 as i32]=0.9955087294660251;
p.buf[2492 as i32]=0.99771865058448;
p.buf[2493 as i32]=1.002126833122264;
p.buf[2494 as i32]=1.0035411765859503;
p.buf[2495 as i32]=0.9974924268658613;
p.buf[2496 as i32]=0.0010903357242916091;
p.buf[2497 as i32]=0.0036664994132822822;
p.buf[2498 as i32]=0.0007239701971479564;
p.buf[2499 as i32]=-0.0003805078336184812;
p.buf[2500 as i32]=0.001728139955937842;
p.buf[2501 as i32]=0.00018480926534507927;
p.buf[2502 as i32]=0.0028188542428553842;
p.buf[2503 as i32]=-0.0021410762501013958;
p.buf[2504 as i32]=-0.004751560457290393;
p.buf[2505 as i32]=0.007033953307979038;
p.buf[2506 as i32]=-0.004351170745802623;
p.buf[2507 as i32]=0.003521630359140827;
p.buf[2508 as i32]=0.0037343265215251773;
p.buf[2509 as i32]=0.0023503141913667524;
p.buf[2510 as i32]=0.007852421310295125;
p.buf[2511 as i32]=-0.001580423111605471;
p.buf[2512 as i32]=-0.0515870888107174;
p.buf[2513 as i32]=-0.04443490603095988;
p.buf[2514 as i32]=0.01433952654667276;
p.buf[2515 as i32]=0.018763245864420124;
p.buf[2516 as i32]=-0.0022644694965217966;
p.buf[2517 as i32]=0.01779316498393362;
p.buf[2518 as i32]=0.06958963111561937;
p.buf[2519 as i32]=-0.08625977379911333;
p.buf[2520 as i32]=0.0008140608459289826;
p.buf[2521 as i32]=0.0533670362550491;
p.buf[2522 as i32]=-0.09290273026372209;
p.buf[2523 as i32]=0.005009635119258256;
p.buf[2524 as i32]=-0.033849698885606745;
p.buf[2525 as i32]=0.04296276945242165;
p.buf[2526 as i32]=-0.03258156980434565;
p.buf[2527 as i32]=-0.03943733586195766;
p.buf[2528 as i32]=-0.07331292991547082;
p.buf[2529 as i32]=-0.017537928414132205;
p.buf[2530 as i32]=-0.04447084472459997;
p.buf[2531 as i32]=-0.03824011819178209;
p.buf[2532 as i32]=-0.0442498182647111;
p.buf[2533 as i32]=-0.00935398438861152;
p.buf[2534 as i32]=0.08311536404068524;
p.buf[2535 as i32]=-0.08799891052186513;
p.buf[2536 as i32]=0.08825240325396486;
p.buf[2537 as i32]=-0.07114745474669648;
p.buf[2538 as i32]=-0.09701060383453465;
p.buf[2539 as i32]=0.035410825114373476;
p.buf[2540 as i32]=-0.06574168175712251;
p.buf[2541 as i32]=-0.06207012439844448;
p.buf[2542 as i32]=0.0802075055949363;
p.buf[2543 as i32]=-0.09663789883054033;
p.buf[2544 as i32]=0.0027538611744826317;
p.buf[2545 as i32]=-0.014417497111766646;
p.buf[2546 as i32]=-0.021546365179091056;
p.buf[2547 as i32]=0.03271304780403915;
p.buf[2548 as i32]=-0.02238371096637183;
p.buf[2549 as i32]=-0.030741168986559295;
p.buf[2550 as i32]=-0.07772892326891406;
p.buf[2551 as i32]=-0.008743572545795953;
p.buf[2552 as i32]=0.1035447237414523;
p.buf[2553 as i32]=-0.08413765548004937;
p.buf[2554 as i32]=-0.06353857101747336;
p.buf[2555 as i32]=-0.0684682207745103;
p.buf[2556 as i32]=0.04433549116992218;
p.buf[2557 as i32]=-0.04509269054286774;
p.buf[2558 as i32]=-0.07726237869079743;
p.buf[2559 as i32]=0.05688889549417316;
p.buf[2560 as i32]=0.08874153933974029;
p.buf[2561 as i32]=0.017227083719535054;
p.buf[2562 as i32]=0.003284159313514192;
p.buf[2563 as i32]=-0.027415470869896638;
p.buf[2564 as i32]=0.005428030728622583;
p.buf[2565 as i32]=-0.02197947310041049;
p.buf[2566 as i32]=-0.07014730897458311;
p.buf[2567 as i32]=0.11067759745216088;
p.buf[2568 as i32]=0.05794062891918156;
p.buf[2569 as i32]=0.0974715292458285;
p.buf[2570 as i32]=0.06986022316127669;
p.buf[2571 as i32]=0.047205836347986155;
p.buf[2572 as i32]=-0.09556828239838812;
p.buf[2573 as i32]=-0.058838003186958324;
p.buf[2574 as i32]=0.09210294529576922;
p.buf[2575 as i32]=-0.021902207115902905;
p.buf[2576 as i32]=0.04048487246445514;
p.buf[2577 as i32]=0.10436290866452029;
p.buf[2578 as i32]=0.0677622431619188;
p.buf[2579 as i32]=-0.004422619840310069;
p.buf[2580 as i32]=-0.021246787384536246;
p.buf[2581 as i32]=-0.06770346282252336;
p.buf[2582 as i32]=0.08168770058120055;
p.buf[2583 as i32]=0.08932525292327802;
p.buf[2584 as i32]=0.04547601658178364;
p.buf[2585 as i32]=-0.011712873057342041;
p.buf[2586 as i32]=-0.0691607113388832;
p.buf[2587 as i32]=-0.11095151830762419;
p.buf[2588 as i32]=0.020935433005806886;
p.buf[2589 as i32]=-0.08341778088686432;
p.buf[2590 as i32]=0.005781337151703291;
p.buf[2591 as i32]=0.1144479260733123;
p.buf[2592 as i32]=-0.06666485816689084;
p.buf[2593 as i32]=-0.12433772774175104;
p.buf[2594 as i32]=-0.04006633700352423;
p.buf[2595 as i32]=-0.016618664727004615;
p.buf[2596 as i32]=0.06095973427897052;
p.buf[2597 as i32]=-0.032910523846822616;
p.buf[2598 as i32]=0.09055425434728201;
p.buf[2599 as i32]=-0.049689957048117066;
p.buf[2600 as i32]=-0.01929728603130262;
p.buf[2601 as i32]=0.05307762567563536;
p.buf[2602 as i32]=0.0022326805637066824;
p.buf[2603 as i32]=-0.02380895267338093;
p.buf[2604 as i32]=-0.07881120533291257;
p.buf[2605 as i32]=0.056113210460523165;
p.buf[2606 as i32]=-0.013516734811657412;
p.buf[2607 as i32]=0.078531162825958;
p.buf[2608 as i32]=-0.008424566867732897;
p.buf[2609 as i32]=-0.1146416186413454;
p.buf[2610 as i32]=0.008346030759153902;
p.buf[2611 as i32]=0.07222321725370645;
p.buf[2612 as i32]=0.10964728532772838;
p.buf[2613 as i32]=-0.05293384732099306;
p.buf[2614 as i32]=0.002455109877032806;
p.buf[2615 as i32]=-0.0907667367925178;
p.buf[2616 as i32]=0.02485070631309267;
p.buf[2617 as i32]=0.09579501886501457;
p.buf[2618 as i32]=-0.0005406382592118661;
p.buf[2619 as i32]=0.06472288329074703;
p.buf[2620 as i32]=0.025376060574631775;
p.buf[2621 as i32]=-0.06741480764999519;
p.buf[2622 as i32]=-0.033294012891683156;
p.buf[2623 as i32]=0.01252796351653342;
p.buf[2624 as i32]=0.0295472050960627;
p.buf[2625 as i32]=-0.0372232717572073;
p.buf[2626 as i32]=-0.011083303648569574;
p.buf[2627 as i32]=0.06255255895758811;
p.buf[2628 as i32]=0.031197752557763987;
p.buf[2629 as i32]=0.05099289791919805;
p.buf[2630 as i32]=-0.09375741332213217;
p.buf[2631 as i32]=0.010159554798030353;
p.buf[2632 as i32]=0.036232344899463316;
p.buf[2633 as i32]=-0.08807037404694659;
p.buf[2634 as i32]=-0.03753060441505667;
p.buf[2635 as i32]=0.047851223400809134;
p.buf[2636 as i32]=0.06293837650235705;
p.buf[2637 as i32]=0.02726818716512641;
p.buf[2638 as i32]=-0.0789845360769677;
p.buf[2639 as i32]=-0.05525540157600024;
p.buf[2640 as i32]=0.02582223644742529;
p.buf[2641 as i32]=-0.011987439590758856;
p.buf[2642 as i32]=0.08437846657924573;
p.buf[2643 as i32]=0.017465680731487937;
p.buf[2644 as i32]=-0.01204366003349544;
p.buf[2645 as i32]=-0.07840683127332301;
p.buf[2646 as i32]=-0.07739377121151114;
p.buf[2647 as i32]=-0.021857120851609384;
p.buf[2648 as i32]=0.0602949190146433;
p.buf[2649 as i32]=-0.09200574240400676;
p.buf[2650 as i32]=0.0012540969984653114;
p.buf[2651 as i32]=0.05842336498519195;
p.buf[2652 as i32]=-0.006324357495137548;
p.buf[2653 as i32]=0.068438232574078;
p.buf[2654 as i32]=-0.04498003217766659;
p.buf[2655 as i32]=-0.024133795559913865;
p.buf[2656 as i32]=0.01991806995020571;
p.buf[2657 as i32]=-0.04132357492384407;
p.buf[2658 as i32]=-0.0226720589405738;
p.buf[2659 as i32]=0.041908636250022335;
p.buf[2660 as i32]=-0.005368682745475464;
p.buf[2661 as i32]=-0.061701271270529746;
p.buf[2662 as i32]=0.07439416087114464;
p.buf[2663 as i32]=-0.049538920769672264;
p.buf[2664 as i32]=-0.06950271368084154;
p.buf[2665 as i32]=-0.0015507095501816619;
p.buf[2666 as i32]=0.012666746475320876;
p.buf[2667 as i32]=-0.06736708741137319;
p.buf[2668 as i32]=-0.07899557231317698;
p.buf[2669 as i32]=-0.11041926412527077;
p.buf[2670 as i32]=0.014092706315994252;
p.buf[2671 as i32]=0.014423290501538741;
p.buf[2672 as i32]=0.029797488772033885;
p.buf[2673 as i32]=0.0192223793705086;
p.buf[2674 as i32]=-0.07124011599279031;
p.buf[2675 as i32]=0.045694324176464504;
p.buf[2676 as i32]=-0.045029695501627956;
p.buf[2677 as i32]=-0.013578079272372593;
p.buf[2678 as i32]=-0.02269424561091702;
p.buf[2679 as i32]=0.008718013355942262;
p.buf[2680 as i32]=-0.03213395881563169;
p.buf[2681 as i32]=-0.03097809819886014;
p.buf[2682 as i32]=-0.06610440278522818;
p.buf[2683 as i32]=0.012724902977693719;
p.buf[2684 as i32]=-0.06767265255235959;
p.buf[2685 as i32]=-0.08362981743494867;
p.buf[2686 as i32]=0.028284836234238414;
p.buf[2687 as i32]=-0.03063865714422742;
p.buf[2688 as i32]=0.06764557282390661;
p.buf[2689 as i32]=0.08360105990807747;
p.buf[2690 as i32]=0.055192454094488;
p.buf[2691 as i32]=-0.004350606865003555;
p.buf[2692 as i32]=-0.06913364326947533;
p.buf[2693 as i32]=-0.027112341944203127;
p.buf[2694 as i32]=-0.06444122201689319;
p.buf[2695 as i32]=0.07271398069417848;
p.buf[2696 as i32]=0.06906704047164215;
p.buf[2697 as i32]=0.07794919458169898;
p.buf[2698 as i32]=0.006599580310865322;
p.buf[2699 as i32]=-0.04148124112613662;
p.buf[2700 as i32]=0.02255879362321049;
p.buf[2701 as i32]=0.019721942801793454;
p.buf[2702 as i32]=-0.006794854113722659;
p.buf[2703 as i32]=-0.016772393018598206;
p.buf[2704 as i32]=0.0727470829184653;
p.buf[2705 as i32]=0.0378647366074846;
p.buf[2706 as i32]=0.09827647275373153;
p.buf[2707 as i32]=-0.016228951626187225;
p.buf[2708 as i32]=-0.015820579710049108;
p.buf[2709 as i32]=-0.05240853649780116;
p.buf[2710 as i32]=0.03198298806096703;
p.buf[2711 as i32]=0.004851881151116015;
p.buf[2712 as i32]=-0.02871198525062773;
p.buf[2713 as i32]=0.001485706905636314;
p.buf[2714 as i32]=-0.04372330403456456;
p.buf[2715 as i32]=-0.0648448791635477;
p.buf[2716 as i32]=-0.07837538034961312;
p.buf[2717 as i32]=-0.09291320278494763;
p.buf[2718 as i32]=-0.06368918235842153;
p.buf[2719 as i32]=-0.0590254687217534;
p.buf[2720 as i32]=0.09399441959225215;
p.buf[2721 as i32]=0.051438830709179505;
p.buf[2722 as i32]=0.002141397108224187;
p.buf[2723 as i32]=-0.08843634215976146;
p.buf[2724 as i32]=-0.06877206805632273;
p.buf[2725 as i32]=-0.05362964416924514;
p.buf[2726 as i32]=0.005986201741007516;
p.buf[2727 as i32]=0.04234292205784681;
p.buf[2728 as i32]=0.04311268290712964;
p.buf[2729 as i32]=0.013317941339003249;
p.buf[2730 as i32]=-0.07314560095635672;
p.buf[2731 as i32]=0.06715387205685526;
p.buf[2732 as i32]=-0.019692443705496325;
p.buf[2733 as i32]=0.05505512851672919;
p.buf[2734 as i32]=-0.09533282042090892;
p.buf[2735 as i32]=0.040221652545294986;
p.buf[2736 as i32]=0.09849122401057514;
p.buf[2737 as i32]=0.06217528747699606;
p.buf[2738 as i32]=0.015235515956446212;
p.buf[2739 as i32]=-0.06070829962383624;
p.buf[2740 as i32]=0.03271804814616771;
p.buf[2741 as i32]=-0.0007524889206609956;
p.buf[2742 as i32]=0.1268142736144395;
p.buf[2743 as i32]=-0.07697532755435213;
p.buf[2744 as i32]=-0.0695367637432255;
p.buf[2745 as i32]=0.020258648891236523;
p.buf[2746 as i32]=-0.05241847822419479;
p.buf[2747 as i32]=-0.021691049010791857;
p.buf[2748 as i32]=0.03997484894444705;
p.buf[2749 as i32]=0.0937998139388772;
p.buf[2750 as i32]=0.04926626641773324;
p.buf[2751 as i32]=0.0239872490915432;
p.buf[2752 as i32]=0.09531567823580242;
p.buf[2753 as i32]=-0.06309905595864403;
p.buf[2754 as i32]=0.08027037697751918;
p.buf[2755 as i32]=0.023496038996797163;
p.buf[2756 as i32]=0.05480717012686324;
p.buf[2757 as i32]=-0.06160922039012082;
p.buf[2758 as i32]=0.025880956660935765;
p.buf[2759 as i32]=-0.05325947330876195;
p.buf[2760 as i32]=0.09566458816824287;
p.buf[2761 as i32]=0.03865052081790386;
p.buf[2762 as i32]=0.061485646919878574;
p.buf[2763 as i32]=-0.0015116559940030736;
p.buf[2764 as i32]=-0.024330978855533657;
p.buf[2765 as i32]=0.04944598598404091;
p.buf[2766 as i32]=-0.03645184847328951;
p.buf[2767 as i32]=-0.07067497124943585;
p.buf[2768 as i32]=-0.03185523042502103;
p.buf[2769 as i32]=-0.002365689051138867;
p.buf[2770 as i32]=0.02923625697722265;
p.buf[2771 as i32]=-0.0780815966452342;
p.buf[2772 as i32]=0.05677487759488047;
p.buf[2773 as i32]=0.0073184499563238165;
p.buf[2774 as i32]=0.006930935679386189;
p.buf[2775 as i32]=-0.002865884228724718;
p.buf[2776 as i32]=-0.0686815397081303;
p.buf[2777 as i32]=0.06482241045823486;
p.buf[2778 as i32]=0.05830807582618056;
p.buf[2779 as i32]=-0.050123978345684085;
p.buf[2780 as i32]=0.025624140826139258;
p.buf[2781 as i32]=-0.054862795296724144;
p.buf[2782 as i32]=0.04060371426371006;
p.buf[2783 as i32]=0.010126471325710951;
p.buf[2784 as i32]=-0.0002797075958215354;
p.buf[2785 as i32]=-0.042388147588537387;
p.buf[2786 as i32]=0.02993406960592278;
p.buf[2787 as i32]=-0.08826991238460795;
p.buf[2788 as i32]=-0.02533021724928774;
p.buf[2789 as i32]=0.03103789574407345;
p.buf[2790 as i32]=0.0687636235285428;
p.buf[2791 as i32]=0.04616953599642329;
p.buf[2792 as i32]=0.029350529834668227;
p.buf[2793 as i32]=-0.06878451928793164;
p.buf[2794 as i32]=0.0170901412139522;
p.buf[2795 as i32]=0.011752642619198417;
p.buf[2796 as i32]=0.027789901444574064;
p.buf[2797 as i32]=-0.01139154393340923;
p.buf[2798 as i32]=-0.0201142829564035;
p.buf[2799 as i32]=-0.03344352177037728;
p.buf[2800 as i32]=0.08148453265567665;
p.buf[2801 as i32]=-0.09971045806035521;
p.buf[2802 as i32]=0.07230451252718623;
p.buf[2803 as i32]=0.03844660822395992;
p.buf[2804 as i32]=0.07448025759806502;
p.buf[2805 as i32]=-0.07962145337322195;
p.buf[2806 as i32]=0.03037349083319873;
p.buf[2807 as i32]=-0.10225580954212528;
p.buf[2808 as i32]=0.09793236079611085;
p.buf[2809 as i32]=0.028384346724723387;
p.buf[2810 as i32]=-0.07392765223742492;
p.buf[2811 as i32]=-0.09111302154845803;
p.buf[2812 as i32]=-0.00032994140311952175;
p.buf[2813 as i32]=0.061182222115189186;
p.buf[2814 as i32]=0.08273256780181333;
p.buf[2815 as i32]=-0.016385733357182283;
p.buf[2816 as i32]=0.05532167083436168;
p.buf[2817 as i32]=0.03600111456535525;
p.buf[2818 as i32]=0.0163127569664853;
p.buf[2819 as i32]=0.014171282391510389;
p.buf[2820 as i32]=0.016034361086259632;
p.buf[2821 as i32]=-0.04627634778271836;
p.buf[2822 as i32]=0.0029661661411671232;
p.buf[2823 as i32]=0.017139240423075172;
p.buf[2824 as i32]=-0.0710375727512171;
p.buf[2825 as i32]=-0.006556457666621648;
p.buf[2826 as i32]=0.02560732974122706;
p.buf[2827 as i32]=0.07459083291583439;
p.buf[2828 as i32]=-0.02249262638319071;
p.buf[2829 as i32]=-0.02595850728943043;
p.buf[2830 as i32]=-0.0876368620143356;
p.buf[2831 as i32]=-0.0771727721571072;
p.buf[2832 as i32]=-0.05902116265653956;
p.buf[2833 as i32]=0.0890396204984127;
p.buf[2834 as i32]=-0.055449960648626034;
p.buf[2835 as i32]=0.08452289909023068;
p.buf[2836 as i32]=-0.10483240776106466;
p.buf[2837 as i32]=0.07459722964605889;
p.buf[2838 as i32]=0.06084497936920956;
p.buf[2839 as i32]=0.10146150085428274;
p.buf[2840 as i32]=0.027912374208053703;
p.buf[2841 as i32]=0.0418302003366548;
p.buf[2842 as i32]=-0.054712018231140865;
p.buf[2843 as i32]=-0.07336593142798528;
p.buf[2844 as i32]=0.07668681127483494;
p.buf[2845 as i32]=-0.02085506814899419;
p.buf[2846 as i32]=-0.06103641333093969;
p.buf[2847 as i32]=-0.08545621037238481;
p.buf[2848 as i32]=0.03594844169147628;
p.buf[2849 as i32]=0.0397833302544831;
p.buf[2850 as i32]=-0.08262721883073355;
p.buf[2851 as i32]=-0.08967640660664346;
p.buf[2852 as i32]=-0.0846321005923567;
p.buf[2853 as i32]=0.11526754468028119;
p.buf[2854 as i32]=0.046170257330793815;
p.buf[2855 as i32]=0.09004091026457789;
p.buf[2856 as i32]=0.013895416244811113;
p.buf[2857 as i32]=0.052732876799307216;
p.buf[2858 as i32]=-0.012304728552761454;
p.buf[2859 as i32]=0.009208300227897299;
p.buf[2860 as i32]=-0.0700691427524331;
p.buf[2861 as i32]=-0.10800128988072492;
p.buf[2862 as i32]=-0.09179832409542864;
p.buf[2863 as i32]=-0.070639023109106;
p.buf[2864 as i32]=-0.009681494296173394;
p.buf[2865 as i32]=-0.007875543147090488;
p.buf[2866 as i32]=0.018446850394934548;
p.buf[2867 as i32]=0.004384340469673391;
p.buf[2868 as i32]=-0.011583647612345312;
p.buf[2869 as i32]=0.06234405929716418;
p.buf[2870 as i32]=0.08002810358432057;
p.buf[2871 as i32]=-0.012046906372547002;
p.buf[2872 as i32]=0.022873031652944128;
p.buf[2873 as i32]=0.05369210995842066;
p.buf[2874 as i32]=-0.10901489030020736;
p.buf[2875 as i32]=0.03769121072918872;
p.buf[2876 as i32]=0.04037901861569407;
p.buf[2877 as i32]=0.06512118969945713;
p.buf[2878 as i32]=0.0915565570746507;
p.buf[2879 as i32]=0.08087159517831079;
p.buf[2880 as i32]=0.03087523517532582;
p.buf[2881 as i32]=0.08069778153141922;
p.buf[2882 as i32]=-0.037363738035817586;
p.buf[2883 as i32]=0.023759949844305805;
p.buf[2884 as i32]=0.02427869396177899;
p.buf[2885 as i32]=0.05775510957032543;
p.buf[2886 as i32]=-0.04934793403931671;
p.buf[2887 as i32]=0.08724353551665112;
p.buf[2888 as i32]=0.0660596014595025;
p.buf[2889 as i32]=-0.09119127166449383;
p.buf[2890 as i32]=0.06855123643065666;
p.buf[2891 as i32]=-0.011769184507940948;
p.buf[2892 as i32]=0.05301268749049332;
p.buf[2893 as i32]=-0.02256137438922649;
p.buf[2894 as i32]=-0.09991142439242628;
p.buf[2895 as i32]=0.04142105963231249;
p.buf[2896 as i32]=-0.041758111129771465;
p.buf[2897 as i32]=0.04082381172043801;
p.buf[2898 as i32]=0.013688652418962027;
p.buf[2899 as i32]=-0.09627085425738394;
p.buf[2900 as i32]=-0.06028299919519273;
p.buf[2901 as i32]=-0.05706021651522989;
p.buf[2902 as i32]=-0.031489607393573746;
p.buf[2903 as i32]=0.11224963035939374;
p.buf[2904 as i32]=-0.09024869293246605;
p.buf[2905 as i32]=-0.0709677182737091;
p.buf[2906 as i32]=0.011048020297123248;
p.buf[2907 as i32]=0.09469293696953755;
p.buf[2908 as i32]=-0.09697957935526631;
p.buf[2909 as i32]=0.0002615347761119465;
p.buf[2910 as i32]=0.08720598383188692;
p.buf[2911 as i32]=0.0664642104966866;
p.buf[2912 as i32]=0.052815490278609926;
p.buf[2913 as i32]=0.08319673269463933;
p.buf[2914 as i32]=-0.0013560763967617614;
p.buf[2915 as i32]=-0.08675109671410389;
p.buf[2916 as i32]=0.07144319843035486;
p.buf[2917 as i32]=-0.05604386883468345;
p.buf[2918 as i32]=-0.022287888115876946;
p.buf[2919 as i32]=-0.08943863736141285;
p.buf[2920 as i32]=-0.112080438198413;
p.buf[2921 as i32]=-0.07176544786653628;
p.buf[2922 as i32]=-0.08535439200461749;
p.buf[2923 as i32]=0.021163416347221343;
p.buf[2924 as i32]=-0.09063214405787365;
p.buf[2925 as i32]=-0.055585642253888005;
p.buf[2926 as i32]=-0.06478996673166021;
p.buf[2927 as i32]=0.04455685531121409;
p.buf[2928 as i32]=-0.08013325663619297;
p.buf[2929 as i32]=0.0035757666722382162;
p.buf[2930 as i32]=-0.006441825342981959;
p.buf[2931 as i32]=-0.05415025514748396;
p.buf[2932 as i32]=0.025548900640441984;
p.buf[2933 as i32]=0.002165772102928856;
p.buf[2934 as i32]=0.003865322075888391;
p.buf[2935 as i32]=0.05345448110954295;
p.buf[2936 as i32]=-0.0714876109969063;
p.buf[2937 as i32]=0.10699418046285218;
p.buf[2938 as i32]=-0.029177391873478658;
p.buf[2939 as i32]=-0.07524528295577933;
p.buf[2940 as i32]=0.0500961858722564;
p.buf[2941 as i32]=0.06466575994508873;
p.buf[2942 as i32]=-0.09750724913549791;
p.buf[2943 as i32]=-0.04982642344806721;
p.buf[2944 as i32]=0.011329175161056693;
p.buf[2945 as i32]=-0.07622355043880864;
p.buf[2946 as i32]=0.03654585218407959;
p.buf[2947 as i32]=-0.00998770496606835;
p.buf[2948 as i32]=0.06807014395526124;
p.buf[2949 as i32]=0.02116556844734527;
p.buf[2950 as i32]=0.0551709337184661;
p.buf[2951 as i32]=-0.0339139548646862;
p.buf[2952 as i32]=-0.06710285445799695;
p.buf[2953 as i32]=-0.013294520533190022;
p.buf[2954 as i32]=-0.048751157540343586;
p.buf[2955 as i32]=0.03950901232668753;
p.buf[2956 as i32]=0.042145118687691226;
p.buf[2957 as i32]=0.059699771958874985;
p.buf[2958 as i32]=0.05162046233616542;
p.buf[2959 as i32]=0.03610799146354763;
p.buf[2960 as i32]=0.06227004500646063;
p.buf[2961 as i32]=0.09132600919176788;
p.buf[2962 as i32]=0.041269304178455576;
p.buf[2963 as i32]=0.09451763608426987;
p.buf[2964 as i32]=-0.10269104406059505;
p.buf[2965 as i32]=-0.03444707169898307;
p.buf[2966 as i32]=0.043141566754556986;
p.buf[2967 as i32]=-0.010023125421140094;
p.buf[2968 as i32]=-0.014741485301817996;
p.buf[2969 as i32]=0.0499542040518902;
p.buf[2970 as i32]=-0.10946317757183971;
p.buf[2971 as i32]=-0.08633309800055552;
p.buf[2972 as i32]=0.06662858453191199;
p.buf[2973 as i32]=-0.006221144327989993;
p.buf[2974 as i32]=0.08709053410010427;
p.buf[2975 as i32]=0.011978836648499377;
p.buf[2976 as i32]=-0.03902486539672813;
p.buf[2977 as i32]=0.014449443634131576;
p.buf[2978 as i32]=-0.05432385186213218;
p.buf[2979 as i32]=-0.05691041879274457;
p.buf[2980 as i32]=-0.011425876675742783;
p.buf[2981 as i32]=0.06408700996501514;
p.buf[2982 as i32]=-0.08703147649380069;
p.buf[2983 as i32]=-0.0923640745142317;
p.buf[2984 as i32]=0.03177461851832567;
p.buf[2985 as i32]=-0.07487059555107173;
p.buf[2986 as i32]=-0.045018133411320736;
p.buf[2987 as i32]=0.09180265179800731;
p.buf[2988 as i32]=-0.06309695608280043;
p.buf[2989 as i32]=0.03208824308880516;
p.buf[2990 as i32]=0.06014020491854616;
p.buf[2991 as i32]=0.08845300214409749;
p.buf[2992 as i32]=0.05329821476730569;
p.buf[2993 as i32]=0.06252347049108486;
p.buf[2994 as i32]=-0.04240488106843982;
p.buf[2995 as i32]=-0.02127259321146039;
p.buf[2996 as i32]=0.04234585893075728;
p.buf[2997 as i32]=0.024491058245859888;
p.buf[2998 as i32]=-0.0420104795180972;
p.buf[2999 as i32]=0.07560383687850428;
p.buf[3000 as i32]=-0.015387052536854596;
p.buf[3001 as i32]=0.011218853149724843;
p.buf[3002 as i32]=0.053098044191492215;
p.buf[3003 as i32]=-0.052186135280747045;
p.buf[3004 as i32]=0.08397740435659572;
p.buf[3005 as i32]=-0.04693548242173734;
p.buf[3006 as i32]=0.08714237422958425;
p.buf[3007 as i32]=0.0038566183429147504;
p.buf[3008 as i32]=0.04647541433294824;
p.buf[3009 as i32]=0.02941474086965117;
p.buf[3010 as i32]=-0.07403821779028809;
p.buf[3011 as i32]=0.06931989017925493;
p.buf[3012 as i32]=0.0784855514275257;
p.buf[3013 as i32]=0.08883293104349504;
p.buf[3014 as i32]=0.02441697549966414;
p.buf[3015 as i32]=-0.04726165646622775;
p.buf[3016 as i32]=0.03019597795398758;
p.buf[3017 as i32]=0.0865548285548275;
p.buf[3018 as i32]=0.043591033217332785;
p.buf[3019 as i32]=0.07271818971868181;
p.buf[3020 as i32]=-0.05597734929830325;
p.buf[3021 as i32]=-0.04401213599045624;
p.buf[3022 as i32]=-0.05664470487829475;
p.buf[3023 as i32]=-0.06329346223318566;
p.buf[3024 as i32]=-0.025163334791320817;
p.buf[3025 as i32]=-0.00155679860788633;
p.buf[3026 as i32]=-0.03241872796365678;
p.buf[3027 as i32]=0.008121851213144652;
p.buf[3028 as i32]=-0.010498454234146973;
p.buf[3029 as i32]=0.0021327480814978365;
p.buf[3030 as i32]=0.026806748764413767;
p.buf[3031 as i32]=-0.007006696082737438;
p.buf[3032 as i32]=-0.005505793891755389;
p.buf[3033 as i32]=-0.010369503038457675;
p.buf[3034 as i32]=-0.004821366783496879;
p.buf[3035 as i32]=-0.018187291657325418;
p.buf[3036 as i32]=-0.013698228245755374;
p.buf[3037 as i32]=-0.006041540307232509;
p.buf[3038 as i32]=0.011621540281239347;
p.buf[3039 as i32]=-0.00915625829314445;
p.buf[3040 as i32]=-0.010359704454694509;
p.buf[3041 as i32]=-0.011715894222782412;
p.buf[3042 as i32]=-0.00048790830819649415;
p.buf[3043 as i32]=0.002504506912913002;
p.buf[3044 as i32]=0.02140886464704512;
p.buf[3045 as i32]=0.007672054984080355;
p.buf[3046 as i32]=0.006215993414235857;
p.buf[3047 as i32]=-0.01604022266908054;
p.buf[3048 as i32]=0.005865654119353811;
p.buf[3049 as i32]=0.01593314433043817;
p.buf[3050 as i32]=-0.009527170199109904;
p.buf[3051 as i32]=0.001764962255875214;
p.buf[3052 as i32]=0.026308259544797;
p.buf[3053 as i32]=-0.014141240844924689;
p.buf[3054 as i32]=0.011001819831083882;
p.buf[3055 as i32]=-0.005325929122383159;
p.buf[3056 as i32]=0.05560301393299801;
p.buf[3057 as i32]=0.05177646887492764;
p.buf[3058 as i32]=-0.0009466202593443234;
p.buf[3059 as i32]=0.04797527091575072;
p.buf[3060 as i32]=-0.035597187753513296;
p.buf[3061 as i32]=-0.02996819921009171;
p.buf[3062 as i32]=-0.07993926424272742;
p.buf[3063 as i32]=0.055616098824927074;
p.buf[3064 as i32]=0.02265322377242946;
p.buf[3065 as i32]=0.03972341562652402;
p.buf[3066 as i32]=0.08676410644455423;
p.buf[3067 as i32]=-0.08222935298171288;
p.buf[3068 as i32]=0.0029906865756887404;
p.buf[3069 as i32]=0.07264256845605103;
p.buf[3070 as i32]=0.0526905823071165;
p.buf[3071 as i32]=-0.08510598071562829;
p.buf[3072 as i32]=0.05871758837954651;
p.buf[3073 as i32]=-0.08363615425045351;
p.buf[3074 as i32]=0.02637397788330118;
p.buf[3075 as i32]=0.021809364976658828;
p.buf[3076 as i32]=0.013099181530988907;
p.buf[3077 as i32]=-0.004998265492448977;
p.buf[3078 as i32]=0.06696204127713411;
p.buf[3079 as i32]=0.021919913302683877;
p.buf[3080 as i32]=-0.01168388718195858;
p.buf[3081 as i32]=0.05322911416194491;
p.buf[3082 as i32]=-0.06353231678069701;
p.buf[3083 as i32]=-0.01040034221547224;
p.buf[3084 as i32]=-0.06604654589006423;
p.buf[3085 as i32]=0.05067738573165967;
p.buf[3086 as i32]=0.044244110576265594;
p.buf[3087 as i32]=-0.07105201568723074;
p.buf[3088 as i32]=-0.029537435249550836;
p.buf[3089 as i32]=0.0012694309451855576;
p.buf[3090 as i32]=0.06665149275790902;
p.buf[3091 as i32]=0.08158906045930035;
p.buf[3092 as i32]=-0.011401574403016488;
p.buf[3093 as i32]=-0.04828470448506094;
p.buf[3094 as i32]=-0.10742846513017422;
p.buf[3095 as i32]=0.028928187625869194;
p.buf[3096 as i32]=0.03396026085921281;
p.buf[3097 as i32]=-0.048209080787246505;
p.buf[3098 as i32]=-0.005697801336571659;
p.buf[3099 as i32]=-0.010359960060939035;
p.buf[3100 as i32]=0.022046131822064875;
p.buf[3101 as i32]=-0.02391145708308349;
p.buf[3102 as i32]=0.06547852983417288;
p.buf[3103 as i32]=0.023841435680184566;
p.buf[3104 as i32]=-0.10367058761843057;
p.buf[3105 as i32]=0.016985921462528704;
p.buf[3106 as i32]=-0.0031689774015448246;
p.buf[3107 as i32]=0.07377454019071407;
p.buf[3108 as i32]=-0.03341822896966998;
p.buf[3109 as i32]=0.05123253782257596;
p.buf[3110 as i32]=-0.01762159989903629;
p.buf[3111 as i32]=-0.10684968415584804;
p.buf[3112 as i32]=0.08061706433071418;
p.buf[3113 as i32]=-0.029376706110009813;
p.buf[3114 as i32]=0.061884858283587585;
p.buf[3115 as i32]=0.034631441317580086;
p.buf[3116 as i32]=0.09027316655943801;
p.buf[3117 as i32]=-0.06543836756023956;
p.buf[3118 as i32]=-0.021094258816709233;
p.buf[3119 as i32]=-0.05886679620929133;
p.buf[3120 as i32]=-0.012287583675711389;
p.buf[3121 as i32]=0.030203610047726974;
p.buf[3122 as i32]=0.06622754581919062;
p.buf[3123 as i32]=-0.018728504013279655;
p.buf[3124 as i32]=0.11115569891479246;
p.buf[3125 as i32]=-0.09482679306575105;
p.buf[3126 as i32]=0.0007354620913770113;
p.buf[3127 as i32]=0.07011082206285256;
p.buf[3128 as i32]=0.07527295905643878;
p.buf[3129 as i32]=0.07264906710140119;
p.buf[3130 as i32]=-0.01593645325620113;
p.buf[3131 as i32]=0.04874821309604663;
p.buf[3132 as i32]=-0.012874338402554732;
p.buf[3133 as i32]=0.06074259153580108;
p.buf[3134 as i32]=0.04968514295191203;
p.buf[3135 as i32]=-0.06463177435413357;
p.buf[3136 as i32]=0.007064629771101963;
p.buf[3137 as i32]=0.01605220043791218;
p.buf[3138 as i32]=0.055352955786453134;
p.buf[3139 as i32]=0.04692617006973784;
p.buf[3140 as i32]=0.11220878755423473;
p.buf[3141 as i32]=0.13286066951159925;
p.buf[3142 as i32]=0.05736455323630261;
p.buf[3143 as i32]=-0.044958117882405495;
p.buf[3144 as i32]=-0.07005265748642986;
p.buf[3145 as i32]=-0.08909908809948895;
p.buf[3146 as i32]=-0.08140804545040427;
p.buf[3147 as i32]=-0.017263705309343888;
p.buf[3148 as i32]=0.11020222599078222;
p.buf[3149 as i32]=0.06613188600483301;
p.buf[3150 as i32]=0.02451597903216752;
p.buf[3151 as i32]=0.020726922178695803;
p.buf[3152 as i32]=-0.02567126915864178;
p.buf[3153 as i32]=-0.09656919482933612;
p.buf[3154 as i32]=0.01033848759534261;
p.buf[3155 as i32]=-0.10521081871807939;
p.buf[3156 as i32]=0.05804634724282137;
p.buf[3157 as i32]=0.05460008837951908;
p.buf[3158 as i32]=0.028673918368531944;
p.buf[3159 as i32]=-0.054518192728616154;
p.buf[3160 as i32]=-0.06783207173617548;
p.buf[3161 as i32]=-0.10063231149304395;
p.buf[3162 as i32]=-0.054965358011276944;
p.buf[3163 as i32]=0.03259878986081007;
p.buf[3164 as i32]=-0.07713098580691687;
p.buf[3165 as i32]=0.028883286013817837;
p.buf[3166 as i32]=-0.0846195871311309;
p.buf[3167 as i32]=0.10337845549655783;
p.buf[3168 as i32]=0.05163966638728213;
p.buf[3169 as i32]=0.02367596946204522;
p.buf[3170 as i32]=-0.08340432050178855;
p.buf[3171 as i32]=-0.01972988552310734;
p.buf[3172 as i32]=-0.05840620178225137;
p.buf[3173 as i32]=-0.02983276375385975;
p.buf[3174 as i32]=-0.020852457403410782;
p.buf[3175 as i32]=0.029573771710782848;
p.buf[3176 as i32]=0.003890529123795323;
p.buf[3177 as i32]=-0.08339463562943868;
p.buf[3178 as i32]=-0.005270257035138344;
p.buf[3179 as i32]=0.06428399785455197;
p.buf[3180 as i32]=-0.052534479539541774;
p.buf[3181 as i32]=-0.007538386349724435;
p.buf[3182 as i32]=-0.013985940307926428;
p.buf[3183 as i32]=0.0008810601255052889;
p.buf[3184 as i32]=0.014132107069438743;
p.buf[3185 as i32]=-0.07804180519806059;
p.buf[3186 as i32]=0.05079449924695494;
p.buf[3187 as i32]=-0.11687069543849692;
p.buf[3188 as i32]=-0.0497053156890077;
p.buf[3189 as i32]=0.07217191918764858;
p.buf[3190 as i32]=0.0706200944498957;
p.buf[3191 as i32]=0.01645464871786659;
p.buf[3192 as i32]=0.0016503206596236537;
p.buf[3193 as i32]=0.00644782554868208;
p.buf[3194 as i32]=0.002687550872912765;
p.buf[3195 as i32]=-0.008811424896281995;
p.buf[3196 as i32]=0.03598387697569066;
p.buf[3197 as i32]=0.04084856692051667;
p.buf[3198 as i32]=0.018270054155610355;
p.buf[3199 as i32]=-0.04702066374232988;
p.buf[3200 as i32]=0.0340746004277465;
p.buf[3201 as i32]=-0.10716720968928334;
p.buf[3202 as i32]=0.10734592427008328;
p.buf[3203 as i32]=-0.1170272912460627;
p.buf[3204 as i32]=-0.06959115419370003;
p.buf[3205 as i32]=-0.12179620779795097;
p.buf[3206 as i32]=0.08220548414206025;
p.buf[3207 as i32]=-0.049697674508087944;
p.buf[3208 as i32]=-0.10593280949956776;
p.buf[3209 as i32]=-0.024948531688035326;
p.buf[3210 as i32]=-0.07379750199449456;
p.buf[3211 as i32]=0.016277467272641476;
p.buf[3212 as i32]=-0.1127685844638269;
p.buf[3213 as i32]=-0.09634034580021801;
p.buf[3214 as i32]=-0.060539905079533336;
p.buf[3215 as i32]=-0.09308751993215696;
p.buf[3216 as i32]=-0.030947223296452355;
p.buf[3217 as i32]=-0.0817222556060695;
p.buf[3218 as i32]=0.058986045684571144;
p.buf[3219 as i32]=-0.048860976060873154;
p.buf[3220 as i32]=0.018850107849221667;
p.buf[3221 as i32]=0.049308980524078914;
p.buf[3222 as i32]=0.09149448126572524;
p.buf[3223 as i32]=-0.09905482261144787;
p.buf[3224 as i32]=-0.03501047229957476;
p.buf[3225 as i32]=0.09615730165717477;
p.buf[3226 as i32]=0.05031801809912758;
p.buf[3227 as i32]=-0.0629935103331055;
p.buf[3228 as i32]=0.03704298743321612;
p.buf[3229 as i32]=0.0112776383503114;
p.buf[3230 as i32]=-0.046432376687518886;
p.buf[3231 as i32]=-0.009613452637703121;
p.buf[3232 as i32]=0.038846139752923343;
p.buf[3233 as i32]=-0.056540116794538325;
p.buf[3234 as i32]=0.006073923596519245;
p.buf[3235 as i32]=-0.060182002456983734;
p.buf[3236 as i32]=0.08268218530336276;
p.buf[3237 as i32]=0.025123811289368494;
p.buf[3238 as i32]=0.012126373745717503;
p.buf[3239 as i32]=-0.051774638336030736;
p.buf[3240 as i32]=0.07151899695413094;
p.buf[3241 as i32]=0.06634755133925672;
p.buf[3242 as i32]=0.04169251927386179;
p.buf[3243 as i32]=-0.020954081711271905;
p.buf[3244 as i32]=-0.0918178436129109;
p.buf[3245 as i32]=-0.07920228515353962;
p.buf[3246 as i32]=-0.03989763233637237;
p.buf[3247 as i32]=-0.09166318108809376;
p.buf[3248 as i32]=-0.06283399130697231;
p.buf[3249 as i32]=-0.014945631123833849;
p.buf[3250 as i32]=0.04910137391692382;
p.buf[3251 as i32]=-0.044852879852180276;
p.buf[3252 as i32]=0.09879449793133693;
p.buf[3253 as i32]=-0.04678149854407672;
p.buf[3254 as i32]=0.06807460200747914;
p.buf[3255 as i32]=0.056968531479474345;
p.buf[3256 as i32]=-0.04952120616592549;
p.buf[3257 as i32]=-0.042997235845627174;
p.buf[3258 as i32]=-0.07780769257216344;
p.buf[3259 as i32]=-0.04975908282138167;
p.buf[3260 as i32]=-0.050292728865529664;
p.buf[3261 as i32]=0.008935690667839464;
p.buf[3262 as i32]=0.11636801905566987;
p.buf[3263 as i32]=-0.024499895966773988;
p.buf[3264 as i32]=0.016399767836293946;
p.buf[3265 as i32]=-0.045354725451294826;
p.buf[3266 as i32]=0.08473831792093663;
p.buf[3267 as i32]=-0.017762205371363027;
p.buf[3268 as i32]=0.057297223113624764;
p.buf[3269 as i32]=-0.005017646210779994;
p.buf[3270 as i32]=-0.08171619641237758;
p.buf[3271 as i32]=-0.05753513228461654;
p.buf[3272 as i32]=-0.017467809759463555;
p.buf[3273 as i32]=-0.054735747864299106;
p.buf[3274 as i32]=0.03815072229480736;
p.buf[3275 as i32]=0.008157986971040499;
p.buf[3276 as i32]=0.09453754056555834;
p.buf[3277 as i32]=0.010553688499676668;
p.buf[3278 as i32]=0.06259571042866763;
p.buf[3279 as i32]=-0.05244029843633891;
p.buf[3280 as i32]=-0.03312636927895572;
p.buf[3281 as i32]=0.051717338621007;
p.buf[3282 as i32]=-0.05108454825771058;
p.buf[3283 as i32]=0.049470532740202196;
p.buf[3284 as i32]=-0.111286436119471;
p.buf[3285 as i32]=-0.06588389981646663;
p.buf[3286 as i32]=-0.09319744789070084;
p.buf[3287 as i32]=0.08783817430146115;
p.buf[3288 as i32]=0.06566906998361642;
p.buf[3289 as i32]=0.06768181194002199;
p.buf[3290 as i32]=0.048089021216950856;
p.buf[3291 as i32]=-0.005637171833291958;
p.buf[3292 as i32]=-0.04200803433686562;
p.buf[3293 as i32]=0.014068030052470065;
p.buf[3294 as i32]=0.05422145345789351;
p.buf[3295 as i32]=-0.061194178063639054;
p.buf[3296 as i32]=0.009605185753305885;
p.buf[3297 as i32]=-0.06154370392842416;
p.buf[3298 as i32]=0.05940587623071436;
p.buf[3299 as i32]=-0.04790183701585712;
p.buf[3300 as i32]=0.09427262405973696;
p.buf[3301 as i32]=0.05792391515723756;
p.buf[3302 as i32]=-0.007855866655454364;
p.buf[3303 as i32]=0.027498472367044394;
p.buf[3304 as i32]=-0.0027894226749423778;
p.buf[3305 as i32]=0.08595909706484811;
p.buf[3306 as i32]=0.06861857436525666;
p.buf[3307 as i32]=-0.11948184152656878;
p.buf[3308 as i32]=-0.10134080045857437;
p.buf[3309 as i32]=-0.044423557038911814;
p.buf[3310 as i32]=0.06996414894292967;
p.buf[3311 as i32]=0.04439378496623412;
p.buf[3312 as i32]=0.07238893436333255;
p.buf[3313 as i32]=-0.023165886455421177;
p.buf[3314 as i32]=-0.053249819386948144;
p.buf[3315 as i32]=0.04418613043919279;
p.buf[3316 as i32]=-0.07906590568756423;
p.buf[3317 as i32]=0.08949206859215972;
p.buf[3318 as i32]=-0.06965775023032099;
p.buf[3319 as i32]=0.0596764915781345;
p.buf[3320 as i32]=-0.08163882128118137;
p.buf[3321 as i32]=-0.009548634251870214;
p.buf[3322 as i32]=-0.0631085907360382;
p.buf[3323 as i32]=0.05504070125365966;
p.buf[3324 as i32]=0.06897269282071801;
p.buf[3325 as i32]=-0.07277388141295957;
p.buf[3326 as i32]=0.004615801631204089;
p.buf[3327 as i32]=0.05329794516868927;
p.buf[3328 as i32]=0.0005206908006778793;
p.buf[3329 as i32]=0.022235335509067377;
p.buf[3330 as i32]=-0.02558140383515471;
p.buf[3331 as i32]=-0.06451129801338731;
p.buf[3332 as i32]=0.06027302047958725;
p.buf[3333 as i32]=-0.03158567684020738;
p.buf[3334 as i32]=0.01674715557825916;
p.buf[3335 as i32]=-0.037234038270653316;
p.buf[3336 as i32]=0.03450183898317513;
p.buf[3337 as i32]=-0.002852987820922797;
p.buf[3338 as i32]=0.057154492235278666;
p.buf[3339 as i32]=-0.08153886519614424;
p.buf[3340 as i32]=0.01805585284721934;
p.buf[3341 as i32]=0.05381647298013266;
p.buf[3342 as i32]=-0.02701843435613499;
p.buf[3343 as i32]=-0.01930335121345478;
p.buf[3344 as i32]=0.05001887944188431;
p.buf[3345 as i32]=0.04843856052204227;
p.buf[3346 as i32]=0.0762157484025926;
p.buf[3347 as i32]=-0.030715155854057565;
p.buf[3348 as i32]=0.09666050295007222;
p.buf[3349 as i32]=-0.04755884640291724;
p.buf[3350 as i32]=-0.11074269997313377;
p.buf[3351 as i32]=0.07694606631056529;
p.buf[3352 as i32]=-0.02552780042239903;
p.buf[3353 as i32]=-0.08052572579826547;
p.buf[3354 as i32]=0.03316774834907807;
p.buf[3355 as i32]=-0.012154409452227146;
p.buf[3356 as i32]=-0.07751210140741326;
p.buf[3357 as i32]=0.05279527271798133;
p.buf[3358 as i32]=-0.10389716510032761;
p.buf[3359 as i32]=-0.08452455622844436;
p.buf[3360 as i32]=0.08683381517551146;
p.buf[3361 as i32]=-0.007004914021248565;
p.buf[3362 as i32]=-0.030433662466628777;
p.buf[3363 as i32]=-0.022344174282567207;
p.buf[3364 as i32]=0.09408876420529369;
p.buf[3365 as i32]=0.11155100173602173;
p.buf[3366 as i32]=-0.030643656235695312;
p.buf[3367 as i32]=0.022294438493446755;
p.buf[3368 as i32]=0.08503229790783057;
p.buf[3369 as i32]=-0.09053920840904224;
p.buf[3370 as i32]=0.07509711239056784;
p.buf[3371 as i32]=-0.09640800913557103;
p.buf[3372 as i32]=-0.0387102537986911;
p.buf[3373 as i32]=-0.09660850231733338;
p.buf[3374 as i32]=0.06818653441991075;
p.buf[3375 as i32]=-0.01277334738480198;
p.buf[3376 as i32]=-0.05296820961827341;
p.buf[3377 as i32]=0.02746911837607218;
p.buf[3378 as i32]=-0.07367061169925213;
p.buf[3379 as i32]=-0.00795510436825073;
p.buf[3380 as i32]=-0.09623808477827397;
p.buf[3381 as i32]=-0.06064460066467133;
p.buf[3382 as i32]=0.10130837107875941;
p.buf[3383 as i32]=0.05077805375191638;
p.buf[3384 as i32]=-0.08445067001475713;
p.buf[3385 as i32]=-0.058993718021111585;
p.buf[3386 as i32]=-0.0009603376049227156;
p.buf[3387 as i32]=-0.036158945696620516;
p.buf[3388 as i32]=-0.04210690503892159;
p.buf[3389 as i32]=0.00323740490638008;
p.buf[3390 as i32]=-0.0948411226059615;
p.buf[3391 as i32]=-0.08152239560655831;
p.buf[3392 as i32]=-0.04488430866045384;
p.buf[3393 as i32]=-0.08835069920756909;
p.buf[3394 as i32]=0.03142069181071039;
p.buf[3395 as i32]=0.015184273958731346;
p.buf[3396 as i32]=0.008064795518568438;
p.buf[3397 as i32]=-0.007963665422328715;
p.buf[3398 as i32]=-0.003409849537416675;
p.buf[3399 as i32]=0.017581727193665065;
p.buf[3400 as i32]=0.04137555508449346;
p.buf[3401 as i32]=0.059942166722444346;
p.buf[3402 as i32]=-0.031004873644578806;
p.buf[3403 as i32]=-0.040863952643906354;
p.buf[3404 as i32]=-0.01636734463138253;
p.buf[3405 as i32]=-0.06596856678309487;
p.buf[3406 as i32]=-0.07569219251011342;
p.buf[3407 as i32]=0.0863339847229576;
p.buf[3408 as i32]=0.0984818600586392;
p.buf[3409 as i32]=-0.020521723162548026;
p.buf[3410 as i32]=-0.04844357240232349;
p.buf[3411 as i32]=-0.011059611293409134;
p.buf[3412 as i32]=-0.07142153677887025;
p.buf[3413 as i32]=-0.0636169315842778;
p.buf[3414 as i32]=0.06075753003238547;
p.buf[3415 as i32]=0.051993945060704136;
p.buf[3416 as i32]=0.037460633631250434;
p.buf[3417 as i32]=-0.014439684360592621;
p.buf[3418 as i32]=0.038889908124957615;
p.buf[3419 as i32]=0.05036604316294506;
p.buf[3420 as i32]=0.002004712369384015;
p.buf[3421 as i32]=0.012906149186275232;
p.buf[3422 as i32]=0.051431120212508674;
p.buf[3423 as i32]=-0.006739415523212851;
p.buf[3424 as i32]=-0.04197551521924994;
p.buf[3425 as i32]=0.022355697433699664;
p.buf[3426 as i32]=-0.008075176162780074;
p.buf[3427 as i32]=0.02086295026624269;
p.buf[3428 as i32]=-0.029721884524481563;
p.buf[3429 as i32]=-0.09492976669639941;
p.buf[3430 as i32]=0.08658999399112725;
p.buf[3431 as i32]=0.030013788089315284;
p.buf[3432 as i32]=0.04927412208667017;
p.buf[3433 as i32]=0.010528723529717014;
p.buf[3434 as i32]=-0.08383732420480655;
p.buf[3435 as i32]=0.029171266809660364;
p.buf[3436 as i32]=0.07091835505860641;
p.buf[3437 as i32]=-0.01676505090692608;
p.buf[3438 as i32]=-0.09630723163356075;
p.buf[3439 as i32]=-0.0552443361012593;
p.buf[3440 as i32]=-0.10272233883248372;
p.buf[3441 as i32]=-0.1014933935433361;
p.buf[3442 as i32]=0.01535091019621424;
p.buf[3443 as i32]=-0.08277044347023932;
p.buf[3444 as i32]=0.0692595074779749;
p.buf[3445 as i32]=-0.05058847576159003;
p.buf[3446 as i32]=0.04662259112724075;
p.buf[3447 as i32]=0.05686941292689773;
p.buf[3448 as i32]=-0.07582078992289899;
p.buf[3449 as i32]=-0.07389455137249522;
p.buf[3450 as i32]=-0.0030733576267491704;
p.buf[3451 as i32]=0.0441968851678894;
p.buf[3452 as i32]=0.09125887870638706;
p.buf[3453 as i32]=0.03938647159242016;
p.buf[3454 as i32]=-0.08486658407388235;
p.buf[3455 as i32]=-0.020161351575085713;
p.buf[3456 as i32]=0.03726918785857294;
p.buf[3457 as i32]=0.014666078818759169;
p.buf[3458 as i32]=0.03262028956015617;
p.buf[3459 as i32]=0.009245151271885615;
p.buf[3460 as i32]=-0.08027126845065272;
p.buf[3461 as i32]=-0.08687988098979778;
p.buf[3462 as i32]=-0.0792531474523137;
p.buf[3463 as i32]=0.06919242821698576;
p.buf[3464 as i32]=-0.01722741147056665;
p.buf[3465 as i32]=-0.09456432408522969;
p.buf[3466 as i32]=-0.0398832837906684;
p.buf[3467 as i32]=0.07614248993768852;
p.buf[3468 as i32]=-0.09077479007483254;
p.buf[3469 as i32]=0.07701425679080581;
p.buf[3470 as i32]=-0.11714590231790878;
p.buf[3471 as i32]=0.0650970798017089;
p.buf[3472 as i32]=0.06829727442041235;
p.buf[3473 as i32]=-0.1128507006222679;
p.buf[3474 as i32]=0.06809331773352317;
p.buf[3475 as i32]=-0.01180183087335109;
p.buf[3476 as i32]=-0.07876354679183896;
p.buf[3477 as i32]=-0.021701053715856133;
p.buf[3478 as i32]=0.020579641847755965;
p.buf[3479 as i32]=0.01842633952342228;
p.buf[3480 as i32]=0.016260319815922446;
p.buf[3481 as i32]=-0.015717440423865914;
p.buf[3482 as i32]=-0.061855999032725005;
p.buf[3483 as i32]=-0.07946231551558627;
p.buf[3484 as i32]=-0.059857900681547685;
p.buf[3485 as i32]=0.07054260517763922;
p.buf[3486 as i32]=0.03305463390278073;
p.buf[3487 as i32]=-0.03429135513907918;
p.buf[3488 as i32]=-0.06738120749755161;
p.buf[3489 as i32]=0.07878029364651684;
p.buf[3490 as i32]=0.05921285109786012;
p.buf[3491 as i32]=0.09802044857055091;
p.buf[3492 as i32]=-0.11938959910072071;
p.buf[3493 as i32]=0.04979111550383891;
p.buf[3494 as i32]=-0.07434989104365887;
p.buf[3495 as i32]=-0.014006301626625282;
p.buf[3496 as i32]=-0.03690248209824412;
p.buf[3497 as i32]=-0.09494890335554741;
p.buf[3498 as i32]=-0.007851728629363664;
p.buf[3499 as i32]=-0.0032953322617308156;
p.buf[3500 as i32]=0.02337777548763696;
p.buf[3501 as i32]=0.057385397293114905;
p.buf[3502 as i32]=0.04732400408577312;
p.buf[3503 as i32]=-0.03138581957420147;
p.buf[3504 as i32]=-0.022951798847294553;
p.buf[3505 as i32]=-0.07414793963099507;
p.buf[3506 as i32]=0.018932560967758943;
p.buf[3507 as i32]=0.045305922003908275;
p.buf[3508 as i32]=0.029746145735540224;
p.buf[3509 as i32]=-0.030756048183892958;
p.buf[3510 as i32]=-0.011533009741278785;
p.buf[3511 as i32]=0.08931198896825991;
p.buf[3512 as i32]=-0.05443016850738776;
p.buf[3513 as i32]=-0.011670583323707474;
p.buf[3514 as i32]=0.08890235029988394;
p.buf[3515 as i32]=-0.0823901475404596;
p.buf[3516 as i32]=-0.023702308817650532;
p.buf[3517 as i32]=0.007289539058543589;
p.buf[3518 as i32]=0.07424304714021857;
p.buf[3519 as i32]=-0.05322387944546586;
p.buf[3520 as i32]=0.03599254514869187;
p.buf[3521 as i32]=-0.03557573019891954;
p.buf[3522 as i32]=-0.06702605064889854;
p.buf[3523 as i32]=0.03539394628604429;
p.buf[3524 as i32]=0.07234749287457055;
p.buf[3525 as i32]=-0.07348708995264876;
p.buf[3526 as i32]=0.0011409742285038863;
p.buf[3527 as i32]=7.559034714925753e-05;
p.buf[3528 as i32]=0.0474788675010925;
p.buf[3529 as i32]=0.08463666628209011;
p.buf[3530 as i32]=-0.00958420826932793;
p.buf[3531 as i32]=-0.11255809126176607;
p.buf[3532 as i32]=-0.007292930103188494;
p.buf[3533 as i32]=0.004353380540331711;
p.buf[3534 as i32]=-0.04744636293132557;
p.buf[3535 as i32]=0.015349233689145233;
p.buf[3536 as i32]=-0.06483604967647148;
p.buf[3537 as i32]=-0.07394324464398738;
p.buf[3538 as i32]=0.0010499552623907465;
p.buf[3539 as i32]=-0.05814655828014622;
p.buf[3540 as i32]=-0.049360927927295094;
p.buf[3541 as i32]=0.011955408224375496;
p.buf[3542 as i32]=-0.04278310956091761;
p.buf[3543 as i32]=0.09530313862333943;
p.buf[3544 as i32]=0.011210395589059865;
p.buf[3545 as i32]=-0.06195731080642112;
p.buf[3546 as i32]=-0.032917231613747586;
p.buf[3547 as i32]=-0.03682475252703087;
p.buf[3548 as i32]=-0.08279695462697281;
p.buf[3549 as i32]=-0.045712571276646546;
p.buf[3550 as i32]=-0.03640846193736237;
p.buf[3551 as i32]=0.020731611401592534;
p.buf[3552 as i32]=0.07022030525885256;
p.buf[3553 as i32]=0.022501834896202187;
p.buf[3554 as i32]=-0.07310830603144527;
p.buf[3555 as i32]=-0.08185699346762171;
p.buf[3556 as i32]=0.028364237621738828;
p.buf[3557 as i32]=0.020743268228232806;
p.buf[3558 as i32]=0.09111000210269239;
p.buf[3559 as i32]=-0.0276168589934377;
p.buf[3560 as i32]=-0.08680011187338028;
p.buf[3561 as i32]=0.07787042333289818;
p.buf[3562 as i32]=-0.05803249827306358;
p.buf[3563 as i32]=-0.034595140228940405;
p.buf[3564 as i32]=-0.030521646730208175;
p.buf[3565 as i32]=0.06614835732359903;
p.buf[3566 as i32]=-0.05030162782889227;
p.buf[3567 as i32]=0.0830344791451534;
p.buf[3568 as i32]=0.013306956844578662;
p.buf[3569 as i32]=-0.06075779950940966;
p.buf[3570 as i32]=0.016752344125619392;
p.buf[3571 as i32]=0.08479805910166577;
p.buf[3572 as i32]=-0.10650770694250508;
p.buf[3573 as i32]=-0.031090045153221703;
p.buf[3574 as i32]=0.15672068685624974;
p.buf[3575 as i32]=0.10932238089676682;
p.buf[3576 as i32]=-0.08933369159980196;
p.buf[3577 as i32]=-0.03852164443875962;
p.buf[3578 as i32]=0.1173695781471179;
p.buf[3579 as i32]=-0.06231903943408999;
p.buf[3580 as i32]=-0.12874415118954452;
p.buf[3581 as i32]=-0.019792255364226775;
p.buf[3582 as i32]=0.03590060907575783;
p.buf[3583 as i32]=0.002895718583803209;
p.buf[3584 as i32]=1.0077988679146943;
p.buf[3585 as i32]=1.063887737029858;
p.buf[3586 as i32]=1.0000162771370278;
p.buf[3587 as i32]=1.0619937392927403;
p.buf[3588 as i32]=1.055521982402999;
p.buf[3589 as i32]=1.0062387535208566;
p.buf[3590 as i32]=1.0310322329060064;
p.buf[3591 as i32]=1.0194406758950552;
p.buf[3592 as i32]=1.0484299292665455;
p.buf[3593 as i32]=1.042003994518921;
p.buf[3594 as i32]=1.1172355618803376;
p.buf[3595 as i32]=1.0295533712134943;
p.buf[3596 as i32]=1.0501914453101449;
p.buf[3597 as i32]=0.9961668252630657;
p.buf[3598 as i32]=1.0468598145859098;
p.buf[3599 as i32]=1.013078279590801;
p.buf[3600 as i32]=0.001164328213003585;
p.buf[3601 as i32]=-0.029542826130448677;
p.buf[3602 as i32]=-0.005068145342065141;
p.buf[3603 as i32]=0.03433069942136618;
p.buf[3604 as i32]=-0.03433752613610011;
p.buf[3605 as i32]=-0.010245725794877113;
p.buf[3606 as i32]=0.042311417625672004;
p.buf[3607 as i32]=0.029639642650948123;
p.buf[3608 as i32]=-0.05128391035440515;
p.buf[3609 as i32]=-0.030219050592324225;
p.buf[3610 as i32]=0.05049008468290112;
p.buf[3611 as i32]=-0.03051268371452438;
p.buf[3612 as i32]=-0.056175072145336284;
p.buf[3613 as i32]=-0.00710854099422786;
p.buf[3614 as i32]=0.029796042015953435;
p.buf[3615 as i32]=-0.024832881847078492;
p.buf[3616 as i32]=-0.04964980984676735;
p.buf[3617 as i32]=-0.022870660587997815;
p.buf[3618 as i32]=-0.002677629557465019;
p.buf[3619 as i32]=-0.036517908400424015;
p.buf[3620 as i32]=0.13804785614589726;
p.buf[3621 as i32]=0.08216900640494436;
p.buf[3622 as i32]=-0.07599861955456229;
p.buf[3623 as i32]=-0.0711215257471436;
p.buf[3624 as i32]=0.09770202453665919;
p.buf[3625 as i32]=0.016985929935448375;
p.buf[3626 as i32]=-0.03313934964160562;
p.buf[3627 as i32]=0.039109709440246616;
p.buf[3628 as i32]=0.04398715049940094;
p.buf[3629 as i32]=0.07699380805984417;
p.buf[3630 as i32]=0.0646276070697471;
p.buf[3631 as i32]=0.07594760199373478;
p.buf[3632 as i32]=0.037476400127544024;
p.buf[3633 as i32]=0.11816129743922517;
p.buf[3634 as i32]=0.0771912096806465;
p.buf[3635 as i32]=0.0327561893401731;
p.buf[3636 as i32]=0.08009579893228776;
p.buf[3637 as i32]=-0.05177406348843599;
p.buf[3638 as i32]=-0.0009651104863605104;
p.buf[3639 as i32]=-0.10714977280041318;
p.buf[3640 as i32]=0.09211744638461052;
p.buf[3641 as i32]=-0.024602173130239553;
p.buf[3642 as i32]=-0.09533320834592983;
p.buf[3643 as i32]=-0.07234294040478213;
p.buf[3644 as i32]=0.1308790990034257;
p.buf[3645 as i32]=-0.014110320797335237;
p.buf[3646 as i32]=0.014298885457807997;
p.buf[3647 as i32]=-0.0392420643640893;
p.buf[3648 as i32]=-0.06443261754454907;
p.buf[3649 as i32]=0.043265804986594804;
p.buf[3650 as i32]=-0.023156828330859393;
p.buf[3651 as i32]=0.022971874484969842;
p.buf[3652 as i32]=-0.019435166210291843;
p.buf[3653 as i32]=-0.049356031606869785;
p.buf[3654 as i32]=-0.13610446316861405;
p.buf[3655 as i32]=-0.003330190341462342;
p.buf[3656 as i32]=0.04273802279084424;
p.buf[3657 as i32]=-0.011758258371922728;
p.buf[3658 as i32]=-0.0880087271397174;
p.buf[3659 as i32]=0.06470523301082354;
p.buf[3660 as i32]=0.023186149286057535;
p.buf[3661 as i32]=0.034858095706642354;
p.buf[3662 as i32]=-0.07077657192173789;
p.buf[3663 as i32]=0.009633893092272364;
p.buf[3664 as i32]=-0.0011718523004208207;
p.buf[3665 as i32]=0.05385085376881572;
p.buf[3666 as i32]=-0.03323934059951941;
p.buf[3667 as i32]=0.052995780675133455;
p.buf[3668 as i32]=-0.032690661568409975;
p.buf[3669 as i32]=0.03455492195789637;
p.buf[3670 as i32]=-0.027373603730636208;
p.buf[3671 as i32]=0.0361884155390544;
p.buf[3672 as i32]=0.02305622469894094;
p.buf[3673 as i32]=0.0037814686776100614;
p.buf[3674 as i32]=0.1513266434586668;
p.buf[3675 as i32]=0.03678066663534819;
p.buf[3676 as i32]=-0.11500185783336236;
p.buf[3677 as i32]=-0.12903957493960708;
p.buf[3678 as i32]=0.14369609519329837;
p.buf[3679 as i32]=-0.05608564579416229;
p.buf[3680 as i32]=-0.061374995155503806;
p.buf[3681 as i32]=0.01648954143005525;
p.buf[3682 as i32]=0.08046991083935741;
p.buf[3683 as i32]=-0.09208856602205437;
p.buf[3684 as i32]=0.0060296315013405755;
p.buf[3685 as i32]=-0.0928962899615664;
p.buf[3686 as i32]=-0.11601273082728013;
p.buf[3687 as i32]=0.019195053460046324;
p.buf[3688 as i32]=-0.020077850765009335;
p.buf[3689 as i32]=-0.04404795908838769;
p.buf[3690 as i32]=-0.039430606657326686;
p.buf[3691 as i32]=0.011659929787225813;
p.buf[3692 as i32]=0.01743576736562717;
p.buf[3693 as i32]=-0.003751241432024233;
p.buf[3694 as i32]=0.05164826099870991;
p.buf[3695 as i32]=0.007480380126671387;
p.buf[3696 as i32]=0.09020993031318712;
p.buf[3697 as i32]=-0.0666847906173084;
p.buf[3698 as i32]=0.01810858954352328;
p.buf[3699 as i32]=-0.04400306286879475;
p.buf[3700 as i32]=-0.1912227761935589;
p.buf[3701 as i32]=0.0075284490689246485;
p.buf[3702 as i32]=0.07031458612456074;
p.buf[3703 as i32]=0.05844906912855626;
p.buf[3704 as i32]=-0.025074398950265142;
p.buf[3705 as i32]=-0.009558927867818525;
p.buf[3706 as i32]=0.07451045007899985;
p.buf[3707 as i32]=0.010687724459703448;
p.buf[3708 as i32]=0.016973479901884223;
p.buf[3709 as i32]=0.01710401783774712;
p.buf[3710 as i32]=0.08496979469682991;
p.buf[3711 as i32]=-0.022585247543942533;
p.buf[3712 as i32]=-0.058896715328805936;
p.buf[3713 as i32]=-0.25135340294100955;
p.buf[3714 as i32]=-0.030748884942737986;
p.buf[3715 as i32]=0.0473010227627088;
p.buf[3716 as i32]=0.23061410562317056;
p.buf[3717 as i32]=-0.055401548025954234;
p.buf[3718 as i32]=0.1295276179117753;
p.buf[3719 as i32]=-0.11859930575468397;
p.buf[3720 as i32]=-0.0031666929248281295;
p.buf[3721 as i32]=-0.17418936075120417;
p.buf[3722 as i32]=-0.07861538299979945;
p.buf[3723 as i32]=-0.01436322353540988;
p.buf[3724 as i32]=0.01117229869887291;
p.buf[3725 as i32]=0.059172156355757226;
p.buf[3726 as i32]=-0.07704949017835959;
p.buf[3727 as i32]=-0.051870129899112785;
p.buf[3728 as i32]=0.025272609966896398;
p.buf[3729 as i32]=0.01937067189789013;
p.buf[3730 as i32]=0.0819461877334882;
p.buf[3731 as i32]=0.177593328640238;
p.buf[3732 as i32]=-0.048646615766980886;
p.buf[3733 as i32]=-0.048141710110455635;
p.buf[3734 as i32]=0.13073263206496172;
p.buf[3735 as i32]=0.0396866479883949;
p.buf[3736 as i32]=0.021718403225954613;
p.buf[3737 as i32]=-0.10162739236376767;
p.buf[3738 as i32]=-0.0021613913127081002;
p.buf[3739 as i32]=-0.1404350394535423;
p.buf[3740 as i32]=0.01552828566734157;
p.buf[3741 as i32]=-0.036575997894020926;
p.buf[3742 as i32]=0.033922459990331166;
p.buf[3743 as i32]=0.03257625881396144;
p.buf[3744 as i32]=0.015682050491497658;
p.buf[3745 as i32]=0.017495272908109125;
p.buf[3746 as i32]=-0.006905989819097522;
p.buf[3747 as i32]=-0.014370367122919055;
p.buf[3748 as i32]=-0.031918215503199475;
p.buf[3749 as i32]=0.014433770241650622;
p.buf[3750 as i32]=0.010315529369644017;
p.buf[3751 as i32]=0.11378723733298758;
p.buf[3752 as i32]=-0.11862916198033076;
p.buf[3753 as i32]=-0.05603400811256533;
p.buf[3754 as i32]=0.009002555515951622;
p.buf[3755 as i32]=-0.08566162674025227;
p.buf[3756 as i32]=-0.09245797439895848;
p.buf[3757 as i32]=-0.01280112526338886;
p.buf[3758 as i32]=0.145984113078202;
p.buf[3759 as i32]=-0.02633375327550946;
p.buf[3760 as i32]=0.141273434447524;
p.buf[3761 as i32]=0.06406570787267733;
p.buf[3762 as i32]=-0.027546453876923047;
p.buf[3763 as i32]=0.019954056507792195;
p.buf[3764 as i32]=-0.10810102757835519;
p.buf[3765 as i32]=-0.10389855175612403;
p.buf[3766 as i32]=0.2221000622859788;
p.buf[3767 as i32]=0.05511595292368516;
p.buf[3768 as i32]=-0.12010007520703164;
p.buf[3769 as i32]=-0.14018384322411495;
p.buf[3770 as i32]=0.02822669106899631;
p.buf[3771 as i32]=0.1137364760827531;
p.buf[3772 as i32]=-0.27990130673754987;
p.buf[3773 as i32]=-0.009723980228366375;
p.buf[3774 as i32]=0.20357396846622663;
p.buf[3775 as i32]=-0.11062520267351611;
p.buf[3776 as i32]=-0.06713600702870248;
p.buf[3777 as i32]=0.07584668311932952;
p.buf[3778 as i32]=0.024471895771498924;
p.buf[3779 as i32]=0.00031560993012922853;
p.buf[3780 as i32]=0.11473762747809749;
p.buf[3781 as i32]=-0.08233696368950164;
p.buf[3782 as i32]=-0.04561703698887294;
p.buf[3783 as i32]=-0.05840857161434187;
p.buf[3784 as i32]=0.028658147076389664;
p.buf[3785 as i32]=0.01562009397526751;
p.buf[3786 as i32]=-0.08422242675583248;
p.buf[3787 as i32]=0.09685571637696366;
p.buf[3788 as i32]=-0.011770583631163525;
p.buf[3789 as i32]=0.09072940840921077;
p.buf[3790 as i32]=0.06168958627587776;
p.buf[3791 as i32]=0.05305227168964922;
p.buf[3792 as i32]=-0.021364428614682258;
p.buf[3793 as i32]=-0.16369728240400494;
p.buf[3794 as i32]=0.011062018307378844;
p.buf[3795 as i32]=0.1513355285908335;
p.buf[3796 as i32]=0.12999500847078146;
p.buf[3797 as i32]=0.09570225317213506;
p.buf[3798 as i32]=-0.047803976077911425;
p.buf[3799 as i32]=0.038771640957417176;
p.buf[3800 as i32]=-0.0260790697990767;
p.buf[3801 as i32]=-0.030425000788413713;
p.buf[3802 as i32]=0.1664143848047858;
p.buf[3803 as i32]=-0.06752579496747978;
p.buf[3804 as i32]=-0.036664001342098455;
p.buf[3805 as i32]=0.05585001404326004;
p.buf[3806 as i32]=-0.08465513075448468;
p.buf[3807 as i32]=0.14256896717659534;
p.buf[3808 as i32]=-0.1538248396208047;
p.buf[3809 as i32]=-0.4447364688685608;
p.buf[3810 as i32]=-0.15916720527639872;
p.buf[3811 as i32]=0.4634088777475167;
p.buf[3812 as i32]=-0.13448585028694035;
p.buf[3813 as i32]=-0.130739087170701;
p.buf[3814 as i32]=0.12178435896739662;
p.buf[3815 as i32]=0.3346849580464853;
p.buf[3816 as i32]=-0.3866763468822145;
p.buf[3817 as i32]=-0.29182634609903185;
p.buf[3818 as i32]=0.6638596578957155;
p.buf[3819 as i32]=-0.2273356606765133;
p.buf[3820 as i32]=-0.21737244293258934;
p.buf[3821 as i32]=0.1874263874973518;
p.buf[3822 as i32]=0.33915390737683293;
p.buf[3823 as i32]=-0.18294297961601672;
p.buf[3824 as i32]=-0.13860284687878308;
p.buf[3825 as i32]=0.04678865437394558;
p.buf[3826 as i32]=0.09474298669167815;
p.buf[3827 as i32]=0.05567586592597206;
p.buf[3828 as i32]=-0.18531793353229434;
p.buf[3829 as i32]=-0.002675551729442808;
p.buf[3830 as i32]=0.13279880326279758;
p.buf[3831 as i32]=0.15270331740791443;
p.buf[3832 as i32]=-0.19583270460403016;
p.buf[3833 as i32]=0.10549607041987136;
p.buf[3834 as i32]=-0.03343685485055403;
p.buf[3835 as i32]=-0.15960562249722343;
p.buf[3836 as i32]=-0.08620073188144557;
p.buf[3837 as i32]=-0.07489074743261864;
p.buf[3838 as i32]=0.0669068627865687;
p.buf[3839 as i32]=-0.014360829842693289;
p.buf[3840 as i32]=0.05538665278328966;
p.buf[3841 as i32]=0.07631656818228089;
p.buf[3842 as i32]=0.034101305668304084;
p.buf[3843 as i32]=-0.0361904246765479;
p.buf[3844 as i32]=-0.016245346982767302;
p.buf[3845 as i32]=-0.09037461550219127;
p.buf[3846 as i32]=-0.09272693792079229;
p.buf[3847 as i32]=0.029477692352322244;
p.buf[3848 as i32]=-0.032331088770180504;
p.buf[3849 as i32]=0.09560056292695819;
p.buf[3850 as i32]=-0.07240885081340623;
p.buf[3851 as i32]=0.007417600278987011;
p.buf[3852 as i32]=0.0872248231015874;
p.buf[3853 as i32]=-0.05267092711593978;
p.buf[3854 as i32]=0.08942190653949875;
p.buf[3855 as i32]=0.026569204267390956;
p.buf[3856 as i32]=0.07204313160632063;
p.buf[3857 as i32]=-0.04601820342477163;
p.buf[3858 as i32]=0.06593777088864042;
p.buf[3859 as i32]=0.02961886219431013;
p.buf[3860 as i32]=-0.04568100043267569;
p.buf[3861 as i32]=-0.02997887098796398;
p.buf[3862 as i32]=-0.02640269145695204;
p.buf[3863 as i32]=0.05132002275165868;
p.buf[3864 as i32]=0.11743685064692042;
p.buf[3865 as i32]=-0.046867284877146906;
p.buf[3866 as i32]=0.013590672052151143;
p.buf[3867 as i32]=0.019069819036112243;
p.buf[3868 as i32]=0.05515387095700426;
p.buf[3869 as i32]=0.02575805190900247;
p.buf[3870 as i32]=-0.10133037518140273;
p.buf[3871 as i32]=-0.06986930313078439;
p.buf[3872 as i32]=-0.029882295324375686;
p.buf[3873 as i32]=0.00918697406131376;
p.buf[3874 as i32]=0.0820717884798297;
p.buf[3875 as i32]=-0.05853744721639843;
p.buf[3876 as i32]=-0.06333073505166874;
p.buf[3877 as i32]=-0.04945426958715997;
p.buf[3878 as i32]=0.0555030859309787;
p.buf[3879 as i32]=-0.0718409588235475;
p.buf[3880 as i32]=-0.049710000748631786;
p.buf[3881 as i32]=-0.05469401158751924;
p.buf[3882 as i32]=-0.024405047464318513;
p.buf[3883 as i32]=0.014080266654464746;
p.buf[3884 as i32]=0.11417988105239903;
p.buf[3885 as i32]=-0.08202274429225972;
p.buf[3886 as i32]=-0.08947341466360811;
p.buf[3887 as i32]=-0.07159140865373284;
p.buf[3888 as i32]=0.04864802978285056;
p.buf[3889 as i32]=-0.05965523914351911;
p.buf[3890 as i32]=-0.09821661041833261;
p.buf[3891 as i32]=-0.04939666124201359;
p.buf[3892 as i32]=-0.05098485081523349;
p.buf[3893 as i32]=-0.08859778187367251;
p.buf[3894 as i32]=-0.06774694421407196;
p.buf[3895 as i32]=-0.10182007402647257;
p.buf[3896 as i32]=0.059816211941281415;
p.buf[3897 as i32]=0.07480931521498184;
p.buf[3898 as i32]=-0.07373649910411406;
p.buf[3899 as i32]=0.01000805820848603;
p.buf[3900 as i32]=0.014412651756715326;
p.buf[3901 as i32]=-0.08378686306728031;
p.buf[3902 as i32]=-0.02669733890830097;
p.buf[3903 as i32]=0.0340696641696211;
p.buf[3904 as i32]=0.07882147352841296;
p.buf[3905 as i32]=0.029228173562230963;
p.buf[3906 as i32]=-0.0844227139651874;
p.buf[3907 as i32]=-0.11315593200709748;
p.buf[3908 as i32]=0.10779386635807445;
p.buf[3909 as i32]=0.03761471341732247;
p.buf[3910 as i32]=-0.06288477316994802;
p.buf[3911 as i32]=0.03906564401078869;
p.buf[3912 as i32]=0.10077768434682645;
p.buf[3913 as i32]=-0.013981933937372754;
p.buf[3914 as i32]=-0.06654465626421581;
p.buf[3915 as i32]=0.09262748440958853;
p.buf[3916 as i32]=0.077285826529406;
p.buf[3917 as i32]=0.04039725752193342;
p.buf[3918 as i32]=-0.0883082495705164;
p.buf[3919 as i32]=0.09311403851824214;
p.buf[3920 as i32]=-0.0680021019891956;
p.buf[3921 as i32]=-0.0017996609180798854;
p.buf[3922 as i32]=-0.021642048366498568;
p.buf[3923 as i32]=-0.09456457094039647;
p.buf[3924 as i32]=-0.06662865387810127;
p.buf[3925 as i32]=-0.0012350950984872495;
p.buf[3926 as i32]=-0.05752179999399851;
p.buf[3927 as i32]=0.03171892804965722;
p.buf[3928 as i32]=0.0007909552052215109;
p.buf[3929 as i32]=0.07450077491780119;
p.buf[3930 as i32]=-0.08601257132762441;
p.buf[3931 as i32]=-0.023941142472569323;
p.buf[3932 as i32]=0.11984208640712414;
p.buf[3933 as i32]=0.03983969230410778;
p.buf[3934 as i32]=-0.035873932280947006;
p.buf[3935 as i32]=-0.09572529966770478;
p.buf[3936 as i32]=-0.03956053963743219;
p.buf[3937 as i32]=0.02487581634692476;
p.buf[3938 as i32]=0.037832539672557626;
p.buf[3939 as i32]=0.03393152758831736;
p.buf[3940 as i32]=-0.06856825491795542;
p.buf[3941 as i32]=-0.019047849934249086;
p.buf[3942 as i32]=-0.06482645085893717;
p.buf[3943 as i32]=0.008369308603041288;
p.buf[3944 as i32]=-0.015076353311027694;
p.buf[3945 as i32]=0.06529463767815308;
p.buf[3946 as i32]=0.03297140797907135;
p.buf[3947 as i32]=0.019036130618854154;
p.buf[3948 as i32]=0.0828647323407312;
p.buf[3949 as i32]=-0.01807225329695415;
p.buf[3950 as i32]=0.058735839246073146;
p.buf[3951 as i32]=-0.09232573561039574;
p.buf[3952 as i32]=0.027693337730408663;
p.buf[3953 as i32]=-0.013250448386719335;
p.buf[3954 as i32]=-0.06340673470957674;
p.buf[3955 as i32]=0.046236771999399746;
p.buf[3956 as i32]=-0.04641029280563702;
p.buf[3957 as i32]=-0.04034545256682512;
p.buf[3958 as i32]=-0.07013568467572329;
p.buf[3959 as i32]=-0.1076581720853333;
p.buf[3960 as i32]=0.06222329859844081;
p.buf[3961 as i32]=0.09884048675998096;
p.buf[3962 as i32]=-0.06948185113079659;
p.buf[3963 as i32]=-0.07591209569173353;
p.buf[3964 as i32]=-0.05236558331172808;
p.buf[3965 as i32]=-0.1066690233135363;
p.buf[3966 as i32]=0.07025835641331313;
p.buf[3967 as i32]=0.02006390626115884;
p.buf[3968 as i32]=-0.020725072744159332;
p.buf[3969 as i32]=-0.04626318215165171;
p.buf[3970 as i32]=-0.08522580704629472;
p.buf[3971 as i32]=-0.07828863901088393;
p.buf[3972 as i32]=0.08020631866833208;
p.buf[3973 as i32]=-0.04555391524773796;
p.buf[3974 as i32]=0.05758488249531576;
p.buf[3975 as i32]=-0.10541521033171355;
p.buf[3976 as i32]=0.04595389103619894;
p.buf[3977 as i32]=-0.0546065396565071;
p.buf[3978 as i32]=-0.0375851525091805;
p.buf[3979 as i32]=0.04103054357496173;
p.buf[3980 as i32]=-0.05690111466228619;
p.buf[3981 as i32]=-0.034167093765423984;
p.buf[3982 as i32]=-0.049703048949066575;
p.buf[3983 as i32]=0.08155636442419892;
p.buf[3984 as i32]=-0.09514748118531112;
p.buf[3985 as i32]=0.01485110863549089;
p.buf[3986 as i32]=0.009836694781334566;
p.buf[3987 as i32]=-0.009652162772780491;
p.buf[3988 as i32]=-0.044208234983625326;
p.buf[3989 as i32]=-0.024757295753756372;
p.buf[3990 as i32]=-0.007035509010453359;
p.buf[3991 as i32]=0.0214968776923749;
p.buf[3992 as i32]=0.05347716819495679;
p.buf[3993 as i32]=-0.063860643963545;
p.buf[3994 as i32]=-0.1020445022552486;
p.buf[3995 as i32]=0.029977473694414003;
p.buf[3996 as i32]=0.10137768297270014;
p.buf[3997 as i32]=-0.011457153877401984;
p.buf[3998 as i32]=-0.10921791382747918;
p.buf[3999 as i32]=0.049291881287763316;
p.buf[4000 as i32]=0.04931644492362632;
p.buf[4001 as i32]=0.03262557336081765;
p.buf[4002 as i32]=0.06722053438173699;
p.buf[4003 as i32]=-0.06941752920546648;
p.buf[4004 as i32]=-0.002052505129745969;
p.buf[4005 as i32]=-0.008276715842757755;
p.buf[4006 as i32]=-0.05486337782308056;
p.buf[4007 as i32]=0.0350510422307782;
p.buf[4008 as i32]=-0.04767502484382182;
p.buf[4009 as i32]=-0.0185846563583245;
p.buf[4010 as i32]=-0.006187219120415468;
p.buf[4011 as i32]=0.024318968158436913;
p.buf[4012 as i32]=0.09188843910723465;
p.buf[4013 as i32]=0.028043261951313223;
p.buf[4014 as i32]=-0.016802896152312948;
p.buf[4015 as i32]=-0.0744690595865241;
p.buf[4016 as i32]=0.04821751291191356;
p.buf[4017 as i32]=-0.01424819141982996;
p.buf[4018 as i32]=0.040151394831172575;
p.buf[4019 as i32]=-0.05583023212560124;
p.buf[4020 as i32]=-0.06770715738553473;
p.buf[4021 as i32]=0.10035567938731131;
p.buf[4022 as i32]=-0.09672422997993978;
p.buf[4023 as i32]=0.09376809668109239;
p.buf[4024 as i32]=0.07447813748734905;
p.buf[4025 as i32]=0.11345385084607143;
p.buf[4026 as i32]=0.039512597077241765;
p.buf[4027 as i32]=-0.030269499824230068;
p.buf[4028 as i32]=0.1183529757602498;
p.buf[4029 as i32]=0.017718045692060883;
p.buf[4030 as i32]=0.05450751275353152;
p.buf[4031 as i32]=-0.04510221412268057;
p.buf[4032 as i32]=0.07917580354915531;
p.buf[4033 as i32]=0.049530278852279765;
p.buf[4034 as i32]=-0.05444375584288449;
p.buf[4035 as i32]=0.03542253901375172;
p.buf[4036 as i32]=0.03709752056560989;
p.buf[4037 as i32]=0.0016782389404099663;
p.buf[4038 as i32]=-0.002356348851512274;
p.buf[4039 as i32]=-0.0112021399759118;
p.buf[4040 as i32]=-0.07746826205416855;
p.buf[4041 as i32]=-0.05118201219292448;
p.buf[4042 as i32]=-0.0989296309800078;
p.buf[4043 as i32]=-0.041691996005288286;
p.buf[4044 as i32]=0.0880591941039552;
p.buf[4045 as i32]=0.056694969121015855;
p.buf[4046 as i32]=-0.01269270625722135;
p.buf[4047 as i32]=-0.007282041259516317;
p.buf[4048 as i32]=-0.010071936889106674;
p.buf[4049 as i32]=0.0197410218460556;
p.buf[4050 as i32]=-0.07184376475707158;
p.buf[4051 as i32]=-0.026396733898328903;
p.buf[4052 as i32]=-0.0049906273877927745;
p.buf[4053 as i32]=-0.05331764202180293;
p.buf[4054 as i32]=-0.016932921368755082;
p.buf[4055 as i32]=-0.0698394433813208;
p.buf[4056 as i32]=0.09451021035881249;
p.buf[4057 as i32]=0.03997606276141054;
p.buf[4058 as i32]=0.03133538869922313;
p.buf[4059 as i32]=0.00535986418218621;
p.buf[4060 as i32]=0.10968510767322973;
p.buf[4061 as i32]=0.05116128740928538;
p.buf[4062 as i32]=0.004704683336471253;
p.buf[4063 as i32]=0.08474252034427789;
p.buf[4064 as i32]=-0.07516584729560415;
p.buf[4065 as i32]=-0.0037796788539340162;
p.buf[4066 as i32]=-0.029982250007352863;
p.buf[4067 as i32]=-0.0738953708210053;
p.buf[4068 as i32]=-0.013637725138647128;
p.buf[4069 as i32]=0.018283665514817426;
p.buf[4070 as i32]=-0.03622434491998048;
p.buf[4071 as i32]=-0.03240676609854945;
p.buf[4072 as i32]=0.11656540671768213;
p.buf[4073 as i32]=-0.021660104550457013;
p.buf[4074 as i32]=-0.016111273322551262;
p.buf[4075 as i32]=-0.07308719469179006;
p.buf[4076 as i32]=0.10990230896456432;
p.buf[4077 as i32]=0.01064275432889584;
p.buf[4078 as i32]=0.0383008259806527;
p.buf[4079 as i32]=0.07679840986623276;
p.buf[4080 as i32]=-0.07408182113043094;
p.buf[4081 as i32]=-0.0488636465983503;
p.buf[4082 as i32]=-0.010560937003329494;
p.buf[4083 as i32]=0.025574353289659152;
p.buf[4084 as i32]=0.033320878698816433;
p.buf[4085 as i32]=-0.017785940651636075;
p.buf[4086 as i32]=0.03365734515918339;
p.buf[4087 as i32]=-0.05473553001439797;
p.buf[4088 as i32]=0.10514313464958541;
p.buf[4089 as i32]=0.04771807575966895;
p.buf[4090 as i32]=-0.07405467604816048;
p.buf[4091 as i32]=-0.06406918653886512;
p.buf[4092 as i32]=0.1355103265988679;
p.buf[4093 as i32]=-0.030770290639506443;
p.buf[4094 as i32]=-0.02106106931427237;
p.buf[4095 as i32]=0.09570547020205587;
p.buf[4096 as i32]=0.006166790325481299;
p.buf[4097 as i32]=0.022457453236617554;
p.buf[4098 as i32]=0.038320229822847905;
p.buf[4099 as i32]=-0.11847019881765057;
p.buf[4100 as i32]=0.09012829152002158;
p.buf[4101 as i32]=-0.029565280496643916;
p.buf[4102 as i32]=-0.09445546219649543;
p.buf[4103 as i32]=-0.12097175360623569;
p.buf[4104 as i32]=0.06800645930522684;
p.buf[4105 as i32]=0.047952936432420934;
p.buf[4106 as i32]=-0.12472662180670024;
p.buf[4107 as i32]=-0.009400370802131847;
p.buf[4108 as i32]=0.0003332205765494132;
p.buf[4109 as i32]=-0.04900267086210582;
p.buf[4110 as i32]=0.0024009963335174145;
p.buf[4111 as i32]=0.03991308762236548;
p.buf[4112 as i32]=0.06874515629549446;
p.buf[4113 as i32]=0.0353436918959606;
p.buf[4114 as i32]=-0.08508475579007044;
p.buf[4115 as i32]=-0.05706494502370254;
p.buf[4116 as i32]=-0.03749008956676789;
p.buf[4117 as i32]=-0.02347216738130474;
p.buf[4118 as i32]=-0.06632145916902095;
p.buf[4119 as i32]=0.016070174417808905;
p.buf[4120 as i32]=0.06817535748421895;
p.buf[4121 as i32]=0.10087819127811413;
p.buf[4122 as i32]=0.040704458182106606;
p.buf[4123 as i32]=0.045405594513280294;
p.buf[4124 as i32]=0.012031298787471546;
p.buf[4125 as i32]=-0.022105446616256273;
p.buf[4126 as i32]=-0.07799593915512519;
p.buf[4127 as i32]=0.024322160137425847;
p.buf[4128 as i32]=-0.07713734246944653;
p.buf[4129 as i32]=0.09603097929808914;
p.buf[4130 as i32]=0.0007043687801156585;
p.buf[4131 as i32]=-0.09386648782786013;
p.buf[4132 as i32]=0.034925348876084256;
p.buf[4133 as i32]=0.08859172939293845;
p.buf[4134 as i32]=-0.024927229975783845;
p.buf[4135 as i32]=0.08268709520920758;
p.buf[4136 as i32]=0.04522744779327167;
p.buf[4137 as i32]=0.10924223141042944;
p.buf[4138 as i32]=-0.10027035931016927;
p.buf[4139 as i32]=-0.03631716330943991;
p.buf[4140 as i32]=0.053558053331974664;
p.buf[4141 as i32]=0.017473173806369296;
p.buf[4142 as i32]=-0.016509555552349692;
p.buf[4143 as i32]=-0.0408125266726647;
p.buf[4144 as i32]=0.02195593123547113;
p.buf[4145 as i32]=-0.009064463254083117;
p.buf[4146 as i32]=0.040954108760770574;
p.buf[4147 as i32]=0.03065477891065645;
p.buf[4148 as i32]=0.03946483630213369;
p.buf[4149 as i32]=-0.015430947088898434;
p.buf[4150 as i32]=-0.03916038957192328;
p.buf[4151 as i32]=-0.02065724585881112;
p.buf[4152 as i32]=0.1338153032325003;
p.buf[4153 as i32]=0.09809733086150241;
p.buf[4154 as i32]=-0.13321961270180324;
p.buf[4155 as i32]=0.07373204691902405;
p.buf[4156 as i32]=0.02380890495454754;
p.buf[4157 as i32]=0.016721379277548628;
p.buf[4158 as i32]=0.05093655163690564;
p.buf[4159 as i32]=0.04044252477108277;
p.buf[4160 as i32]=0.0016070836981580692;
p.buf[4161 as i32]=0.017182130231810016;
p.buf[4162 as i32]=-0.013440913207072308;
p.buf[4163 as i32]=0.09593107863704858;
p.buf[4164 as i32]=-0.16736829186090482;
p.buf[4165 as i32]=0.03298783680097928;
p.buf[4166 as i32]=0.14603957001700518;
p.buf[4167 as i32]=0.09531457834850668;
p.buf[4168 as i32]=-0.05520257388022079;
p.buf[4169 as i32]=0.150172392111937;
p.buf[4170 as i32]=0.09029759905534036;
p.buf[4171 as i32]=-0.059400019287895796;
p.buf[4172 as i32]=-0.07607692252832185;
p.buf[4173 as i32]=-0.11382465182655571;
p.buf[4174 as i32]=0.08818260591636638;
p.buf[4175 as i32]=-0.004834781420969192;
p.buf[4176 as i32]=-0.06975785188425046;
p.buf[4177 as i32]=0.06330731926202357;
p.buf[4178 as i32]=-0.07933582010865708;
p.buf[4179 as i32]=0.011368770985615005;
p.buf[4180 as i32]=0.09093802745999865;
p.buf[4181 as i32]=-0.03839943777084404;
p.buf[4182 as i32]=0.028744162727117807;
p.buf[4183 as i32]=0.004256280657881693;
p.buf[4184 as i32]=-0.0005263431236650672;
p.buf[4185 as i32]=0.022189480727601782;
p.buf[4186 as i32]=-0.05738046935342961;
p.buf[4187 as i32]=0.012939180558993253;
p.buf[4188 as i32]=0.14266242851726085;
p.buf[4189 as i32]=0.07620187929470153;
p.buf[4190 as i32]=-0.07597036987478759;
p.buf[4191 as i32]=0.05480230210382368;
p.buf[4192 as i32]=-0.07154840171886033;
p.buf[4193 as i32]=-0.025691056145816505;
p.buf[4194 as i32]=0.013780421453004415;
p.buf[4195 as i32]=-0.101578600362137;
p.buf[4196 as i32]=0.10725785459680495;
p.buf[4197 as i32]=0.05458361894742291;
p.buf[4198 as i32]=0.01313152040802975;
p.buf[4199 as i32]=-0.029593502344200783;
p.buf[4200 as i32]=0.1162543801094189;
p.buf[4201 as i32]=0.08877439291683122;
p.buf[4202 as i32]=-0.051550044495118574;
p.buf[4203 as i32]=-0.035413659884841776;
p.buf[4204 as i32]=-0.023152298626687395;
p.buf[4205 as i32]=-0.014163880783423033;
p.buf[4206 as i32]=-0.06391466567950474;
p.buf[4207 as i32]=0.0957692870142434;
p.buf[4208 as i32]=-0.046951271141263434;
p.buf[4209 as i32]=-0.04383531074974477;
p.buf[4210 as i32]=-0.05831414354983514;
p.buf[4211 as i32]=0.03945585414019893;
p.buf[4212 as i32]=-0.04979453633275173;
p.buf[4213 as i32]=0.035287555614228305;
p.buf[4214 as i32]=0.05659143153901076;
p.buf[4215 as i32]=0.03972049812217405;
p.buf[4216 as i32]=0.017655641606932764;
p.buf[4217 as i32]=0.11668418719498497;
p.buf[4218 as i32]=-0.05410862736536687;
p.buf[4219 as i32]=0.0451001023424129;
p.buf[4220 as i32]=0.35534022292766626;
p.buf[4221 as i32]=0.06784132401228321;
p.buf[4222 as i32]=-0.012944365137063969;
p.buf[4223 as i32]=-0.024986648171185816;
p.buf[4224 as i32]=-0.027287781484049027;
p.buf[4225 as i32]=-0.020449351509410612;
p.buf[4226 as i32]=-0.030484096285267565;
p.buf[4227 as i32]=-0.03230863209350107;
p.buf[4228 as i32]=-0.027725787768661986;
p.buf[4229 as i32]=-0.02029167738087656;
p.buf[4230 as i32]=-0.01877250990085015;
p.buf[4231 as i32]=-0.015849334397229225;
p.buf[4232 as i32]=-0.014005689348748207;
p.buf[4233 as i32]=-0.008722455297583557;
p.buf[4234 as i32]=-0.023541871831366995;
p.buf[4235 as i32]=-0.03247518890700344;
p.buf[4236 as i32]=-0.03726060303130803;
p.buf[4237 as i32]=-0.05869967373736264;
p.buf[4238 as i32]=-0.037031731037116294;
p.buf[4239 as i32]=-0.02163516047067677;
p.buf[4240 as i32]=-0.000512350139738438;
p.buf[4241 as i32]=-0.043002637941230215;
p.buf[4242 as i32]=0.07251187926953102;
p.buf[4243 as i32]=-0.05818019525831052;
p.buf[4244 as i32]=-0.02701706650192013;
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
