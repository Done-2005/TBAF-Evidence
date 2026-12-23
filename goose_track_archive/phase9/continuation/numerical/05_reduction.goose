import std;
fn main() {
    let a: f64[5] = [1.0,-2.0,3.5,0.0,-0.5];
    var s:f64 = 0.0;
    for i in 0..5 { s += a[i]; }
    print(s);
}
