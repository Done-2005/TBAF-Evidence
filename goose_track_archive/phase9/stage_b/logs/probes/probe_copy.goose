import std;
struct T { n:i64, data: f64[>..] }
fn sum(t: T) -> f64 { var s:f64=0.0; for i in 0..t.data.len { s+=t.data[i]; } return s; }
fn main() {
    var t = T { n:3, data:[1.0,2.0,3.0] };
    print(sum(copy(t)), ",", t.data.len);
}
