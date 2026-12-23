import std;
fn main() {
    let a: f64[3][2] = [[1.0,2.0,3.0],[4.0,5.0,6.0]];
    let x: f64[3] = [1.0,-1.0,2.0];
    var y: f64[2] = [0.0,0.0];
    for i in 0..2 { var s:f64=0.0; for j in 0..3 { s += a[i][j]*x[j]; } y[i]=s; }
    print(y[0],",",y[1]);
}
