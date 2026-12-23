fn main() {
    var m: i64[3][2] = [[1,2,3],[4,5,6]];
    m[1][2] = 60;
    var s:i64 = 0;
    for r in 0..2 { for c in 0..3 { s += m[r][c]; } }
    print(s, ",", m[1][2]);
}
