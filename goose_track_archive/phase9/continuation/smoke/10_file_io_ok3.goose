import os;
fn main() {
    let path = "smoke_io_tmp.txt";
    let ok = os::write_file(path, "abc123");
    var data: u8[>..] = [];
    let rok = os::read_file(path, data);
    print(ok, ",", rok, ",", data.len, ",", data);
}
