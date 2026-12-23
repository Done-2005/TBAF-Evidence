fn main() {
    var a:i64[5] = [1,2,3,4,5];
    var s:i64 = 0;
    for i in 0..a.len { s += a[i]; }
    a[2] = 30;
    print(s, ",", a[2]);
}
