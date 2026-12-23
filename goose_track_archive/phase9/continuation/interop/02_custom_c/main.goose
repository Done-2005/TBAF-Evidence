extern fn my_add(a: i64, b: i64) -> i64 = "my_add";
extern fn my_dot(a: f64[:], b: f64[:]) -> f64 = "my_dot";
fn main() {
    let x: f64[4] = [1.0,2.0,3.0,4.0];
    let y: f64[4] = [2.0,0.0,1.0,0.5];
    print(my_add(20,22), ",", my_dot(x, y));
}
