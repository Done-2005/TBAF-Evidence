extern fn fabs(x: f64) -> f64 = "fabs";
extern fn sqrt(x: f64) -> f64 = "sqrt";
fn main() {
    print(fabs(-3.5), ",", sqrt(81.0));
}
