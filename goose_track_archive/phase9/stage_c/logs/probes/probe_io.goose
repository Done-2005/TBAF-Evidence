import std;
fn main(){
  let f,ok = os_open("test.txt", os_WRITE);
  if ok { os_write(f, "hello"); os_close(f); }
  let f2,ok2 = os_open("test.txt", os_READ);
  if ok2 { let s,ok3 = os_read(f2); print(s); os_close(f2); }
}
