import std;
struct T { data: f64[>..] }
fn fill(t: T&) { for i in 0..t.data.len { t.data[i] = t.data[i] * 2.0; } }
fn main() {
    var t = T { data: [1.0,2.0,3.0] };
    fill(t);
    print(t.data[0], ",", t.data[1], ",", t.data[2]);
}
