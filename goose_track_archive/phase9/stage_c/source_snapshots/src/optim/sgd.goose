struct SGD {
    lr: f64,
    momentum: f64,
    weight_decay: f64
}

fn sgd_init(lr:f64, momentum:f64, weight_decay:f64) -> SGD {
    return SGD { lr: lr, momentum: momentum, weight_decay: weight_decay };
}

fn sgd_step(opt: SGD&, param: Tensor&, grad: Tensor&, vel: Tensor&) -> bool {
    if !t_same_shape(param,grad) || !t_same_shape(param,vel) { return false; }
    for i in 0..param.n {
        var g = grad.data[i as i32];
        if opt.weight_decay != 0.0 { g = g + opt.weight_decay * param.data[i as i32]; }
        var v = opt.momentum * vel.data[i as i32] + g;
        vel.data[i as i32] = v;
        param.data[i as i32] = param.data[i as i32] - opt.lr * v;
    }
    return true;
}

fn sgd_zero(vel: Tensor&) { for i in 0..vel.n { vel.data[i as i32] = 0.0; } }

fn clip_grad_norm(g: Tensor&, max_norm:f64) -> f64, bool {
    var ss:f64 = 0.0;
    for i in 0..g.n { ss = ss + g.data[i as i32] * g.data[i as i32]; }
    let n = sqrt(ss);
    if max_norm <= 0.0 { return n, false; }
    if n > max_norm {
        let scale = max_norm / (n + 1e-12);
        for i in 0..g.n { g.data[i as i32] = g.data[i as i32] * scale; }
    }
    return n, true;
}
