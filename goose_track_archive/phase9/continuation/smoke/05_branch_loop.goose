fn main() {
    var s:i64 = 0;
    for i in 1..6 { if i % 2 == 0 { s += i; } else { s -= i; } }
    print(s);
}
