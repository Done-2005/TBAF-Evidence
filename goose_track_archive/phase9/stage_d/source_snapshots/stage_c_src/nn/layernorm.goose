import math;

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
