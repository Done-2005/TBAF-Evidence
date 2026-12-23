import std;
import math;
fn main() {
    let x: f64[4] = [1.0,2.0,-1.0,0.5];
    var m:f64 = x[0];
    for i in 1..4 { if x[i] > m { m = x[i]; } }
    var e: f64[4] = [0.0,0.0,0.0,0.0];
    var sum:f64 = 0.0;
    for i in 0..4 { e[i] = math::exp(x[i]-m); sum += e[i]; }
    for i in 0..4 { e[i] = e[i] / sum; }
    print(e[0],",",e[1],",",e[2],",",e[3]);
}
