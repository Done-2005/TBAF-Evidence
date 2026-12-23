import std;
fn main() {
    let a: f64[4] = [1.5, -2.0, 3.25, 0.0];
    let b: f64[4] = [2.0, 0.5, -1.0, 4.0];
    var add: f64[4] = [0.0,0.0,0.0,0.0];
    var mul: f64[4] = [0.0,0.0,0.0,0.0];
    var dot: f64 = 0.0;
    for i in 0..4 { add[i]=a[i]+b[i]; mul[i]=a[i]*b[i]; dot += a[i]*b[i]; }
    print(add[0],",",add[1],",",add[2],",",add[3],"|",mul[0],",",mul[1],",",mul[2],",",mul[3],"|",dot);
}
