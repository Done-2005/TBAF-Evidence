import std;
struct Tensor { data: f64[>..], shape: i64[>..] }
fn make(n:i64) -> Tensor {
    var t = Tensor { data: [], shape: [] };
    for i in 0..n { t.data.push(i as f64); }
    t.shape.push(n);
    return t;
}
fn main() {
    let t = make(4);
    print(t.data.len, ",", t.shape[0], ",", t.data[2]);
}
