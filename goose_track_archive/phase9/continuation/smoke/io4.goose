import std;
import os;
fn main(){let ok=write_file("t2.txt","hi"); var b:u8[>..]=[]; let r=read_file("t2.txt",b); print(ok,",",r,",",b);}
