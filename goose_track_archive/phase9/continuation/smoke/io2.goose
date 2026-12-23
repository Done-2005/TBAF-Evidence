import os;
fn main(){let ok=os::write_file("t.txt","hi"); var b:u8[>..]=[]; let r=os::read_file("t.txt",b); print(ok,r,b);}
