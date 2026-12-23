import std;
struct T { data: f64[>..] }
fn make(n:i64)->T { var t=T{data:[]}; for i in 0..n { t.data.push(i as f64);} return t; }
fn add_inplace(a:T&, b:T) {
    for i in 0..a.data.len { a.data[i] = a.data[i] + b.data[i as i32]; }
}
fn main(){
    var a=make(3); let b=make(3);
    add_inplace(a, copy(b));
    print(a.data[0],",",a.data[1],",",a.data[2]);
}
