import std;
struct Tensor { rank:i64, s0:i64, s1:i64, s2:i64, data: f64[>..] }
fn zeros(r:i64,a:i64,b:i64,c:i64)->Tensor {
    var n:i64=1;
    if r>=1 { n*=a; } if r>=2 { n*=b; } if r>=3 { n*=c; }
    var t=Tensor{rank:r,s0:a,s1:b,s2:c,data:[]};
    for i in 0..n { t.data.push(0.0); }
    return t;
}
fn idx(t:Tensor&, i0:i64,i1:i64,i2:i64)->i64 {
    if t.rank==1 { return i0; }
    if t.rank==2 { return i0*t.s1 + i1; }
    return i0*t.s1*t.s2 + i1*t.s2 + i2;
}
fn main(){
    var t=zeros(2,2,3,1);
    let k=idx(t,1,2,0);
    t.data[k as i32] = 5.0;
    print(t.data.len, ",", k, ",", t.data[k as i32]);
}
