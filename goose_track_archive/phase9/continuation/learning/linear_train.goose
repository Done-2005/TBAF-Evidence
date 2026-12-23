import math;

fn main() {
    // Linear regression: y = 2*x1 - 3*x2 + 0.5
    let x: f64[8][2] = [
        [1.0,0.0,1.0,2.0,1.0,2.0,-1.0,0.0],
        [0.0,1.0,1.0,1.0,2.0,2.0,1.0,-2.0]
    ];
    let y: f64[8] = [2.5, -2.5, -0.5, 1.5, -3.5, -1.5, -4.5, 6.5];

    var w1: f64 = 0.1;
    var w2: f64 = -0.2;
    var b: f64 = 0.0;
    let lr: f64 = 0.1;

    var loss0: f64 = 0.0;
    for i in 0..8 {
        let p = w1*x[0][i] + w2*x[1][i] + b;
        let d = p - y[i];
        loss0 += 0.5 * d * d;
    }
    loss0 = loss0 / 8.0;
    print("init_loss=", loss0);

    var gw1:f64=0.0; var gw2:f64=0.0; var gb:f64=0.0;
    for i in 0..8 {
        let p = w1*x[0][i] + w2*x[1][i] + b;
        let d = p - y[i];
        gw1 += d * x[0][i];
        gw2 += d * x[1][i];
        gb += d;
    }
    gw1 = gw1 / 8.0; gw2 = gw2 / 8.0; gb = gb / 8.0;
    print("init_grads=", gw1, ",", gw2, ",", gb);

    for step in 0..200 {
        var g1:f64=0.0; var g2:f64=0.0; var gB:f64=0.0;
        for i in 0..8 {
            let p = w1*x[0][i] + w2*x[1][i] + b;
            let d = p - y[i];
            g1 += d * x[0][i];
            g2 += d * x[1][i];
            gB += d;
        }
        g1 = g1 / 8.0; g2 = g2 / 8.0; gB = gB / 8.0;
        w1 = w1 - lr*g1;
        w2 = w2 - lr*g2;
        b = b - lr*gB;
        if step == 0 || step == 1 || step == 9 || step == 49 || step == 99 || step == 199 {
            var l:f64=0.0;
            for i in 0..8 {
                let p = w1*x[0][i] + w2*x[1][i] + b;
                let d = p - y[i];
                l += 0.5*d*d;
            }
            l = l / 8.0;
            print("step=", step+1, " loss=", l);
        }
    }
    var lossf:f64=0.0;
    for i in 0..8 {
        let p = w1*x[0][i] + w2*x[1][i] + b;
        let d = p - y[i];
        lossf += 0.5*d*d;
    }
    lossf = lossf / 8.0;
    print("final_loss=", lossf);
    print("final_params=", w1, ",", w2, ",", b);
}
