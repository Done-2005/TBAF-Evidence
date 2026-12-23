import std;
import math;
fn main() {
    let logits: f64[3] = [2.0,0.5,-1.0];
    let target = 0;
    var m:f64 = logits[0];
    for i in 1..3 { if logits[i] > m { m = logits[i]; } }
    var sum_exp:f64 = 0.0;
    for i in 0..3 { sum_exp += math::exp(logits[i]-m); }
    let lse = m + math::log(sum_exp);
    let ce = lse - logits[target];
    print(ce);
}
