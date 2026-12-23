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

fn print_bool(b:bool) { if b { print("true"); } else { print("false"); } }

fn main() {
    var pass:i64 = 0; var fail:i64 = 0;
    // 1. create/shape 1D
    var a = t_zeros(1,5,1,1);
    if a.rank==1 && a.shape0==5 && a.n==5 { pass=pass+1; } else { fail=fail+1; print("FAIL 1"); }
    // 2. 2D
    var b = t_zeros(2,2,3,1);
    if b.rank==2 && b.shape0==2 && b.shape1==3 && b.n==6 && b.stride0==3 && b.stride1==1 { pass=pass+1; } else { fail=fail+1; print("FAIL 2"); }
    // 3. 3D
    var c = t_zeros(3,2,3,4);
    if c.rank==3 && c.n==24 && c.stride0==12 && c.stride1==4 && c.stride2==1 { pass=pass+1; } else { fail=fail+1; print("FAIL 3"); }
    // 4. set/get 2D nonsquare
    var m = t_zeros(2,2,3,1);
    t_set(m,0,0,0,1.0); t_set(m,0,1,0,2.0); t_set(m,0,2,0,3.0);
    t_set(m,1,0,0,4.0); t_set(m,1,1,0,5.0); t_set(m,1,2,0,6.0);
    let v12,ok12 = t_get(m,1,2,0);
    let v01,ok01 = t_get(m,0,1,0);
    if ok12 && ok01 && v12==6.0 && v01==2.0 { pass=pass+1; } else { fail=fail+1; print("FAIL 4 ",v12,v01); }
    // 5. bounds
    let vbad,okbad = t_get(m,2,0,0);
    let vbad2,okbad2 = t_get(m,0,3,0);
    if !okbad && !okbad2 { pass=pass+1; } else { fail=fail+1; print("FAIL 5"); }
    // 6. copy independence
    var m2 = t_copy(m);
    t_set(m2,0,0,0,99.0);
    let orig,okorig = t_get(m,0,0,0);
    if orig==1.0 { pass=pass+1; } else { fail=fail+1; print("FAIL 6"); }
    // 7. reshape valid
    var flat, okr = t_reshape(m,1,6,1,1);
    let f5,okf5 = t_get(flat,5,0,0);
    if okr && f5==6.0 { pass=pass+1; } else { fail=fail+1; print("FAIL 7"); }
    // 8. reshape invalid
    var badr, okbr = t_reshape(m,1,5,1,1);
    if !okbr { pass=pass+1; } else { fail=fail+1; print("FAIL 8"); }
    // 9. transpose nonsquare
    var mt, okt = t_transpose2(m);
    // m 2x3: [[1,2,3],[4,5,6]] -> mt 3x2 [[1,4],[2,5],[3,6]]
    let t00,ok0=t_get(mt,0,0,0); let t01,ok1=t_get(mt,0,1,0);
    let t10,ok2=t_get(mt,1,0,0); let t11,ok3=t_get(mt,1,1,0);
    let t20,ok4=t_get(mt,2,0,0); let t21,ok5=t_get(mt,2,1,0);
    if okt && mt.shape0==3 && mt.shape1==2 && t00==1.0 && t01==4.0 && t10==2.0 && t11==5.0 && t20==3.0 && t21==6.0 { pass=pass+1; } else { fail=fail+1; print("FAIL 9"); }
    // 10. seeded deterministic
    var s1=t_seeded(2,2,3,1,42);
    var s2=t_seeded(2,2,3,1,42);
    var same:bool=true;
    for i in 0..s1.n { if s1.data[i as i32]!=s2.data[i as i32] { same=false; } }
    if same { pass=pass+1; } else { fail=fail+1; print("FAIL 10"); }
    // 11. 3D indexing
    var t3=t_zeros(3,2,3,4);
    t_set(t3,1,2,3,7.0);
    let v3,ok3g=t_get(t3,1,2,3);
    let v30,ok30=t_get(t3,1,2,2);
    if ok3g && v3==7.0 && ok30 && v30==0.0 { pass=pass+1; } else { fail=fail+1; print("FAIL 11"); }
    // 12. invalid shape
    if !t_check_shape(-1,1,1,1) && !t_check_shape(2,0,1,1) { pass=pass+1; } else { fail=fail+1; print("FAIL 12"); }

    print("PASS=", pass, " FAIL=", fail);
    if fail==0 { print("ALL_PASS"); }
}
