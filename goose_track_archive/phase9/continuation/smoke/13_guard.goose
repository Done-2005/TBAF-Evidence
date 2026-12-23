fn maybe(x:i64) -> i64, bool {
    guard x >= 0 else { return 0, false; }
    return x*2, true;
}
fn main() {
    let a, ok1 = maybe(3);
    let b, ok2 = maybe(-1);
    print(a, ",", ok1, ",", b, ",", ok2);
}
