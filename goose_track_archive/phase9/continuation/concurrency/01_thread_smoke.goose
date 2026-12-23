import std;
struct Job { n:i64 }
struct Res { n:i64, v:i64 }
thread_fn worker() {
    loop {
        let j = qget<Job>();
        guard j.n >= 0 else { break; }
        qput(Res { n: j.n, v: j.n * j.n });
    }
}
fn main() {
    let id = thread_spawn(worker);
    for i in 0..5 { qput(Job { n: i as i64 }); }
    var sum:i64 = 0;
    for _ in 0..5 { let r = qget<Res>(); sum += r.v; }
    qput(Job { n: -1 });
    thread_wait(id);
    print(sum);
}
