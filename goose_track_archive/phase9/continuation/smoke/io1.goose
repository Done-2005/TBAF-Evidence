import os
fn main(){var b:u8[>..]=[]; let ok=os::read_file("nope.txt",b); print(ok,b.len);}
