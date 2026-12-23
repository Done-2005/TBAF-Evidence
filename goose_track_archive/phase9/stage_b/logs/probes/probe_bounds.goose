import std;
fn get(a: f64[>..], i:i64) -> f64, bool {
    if i < 0 || i >= a.len { return 0.0, false; }
    return a[i as i32], true;
}
fn main() {
    var a: f64[>..] = [1.0,2.0];
    let v, ok = get(a, 1);
    let v2, ok2 = get(a, 5);
    print(v, ",", ok, ",", v2, ",", ok2);
}
