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
