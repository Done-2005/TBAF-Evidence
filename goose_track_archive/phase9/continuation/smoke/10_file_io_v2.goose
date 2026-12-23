import std::io
fn main() {
    let path = "smoke_io_tmp.txt";
    let ok = io::write_file(path, "abc123");
    let data, rok = io::read_file(path);
    print(ok, ",", rok, ",", data.len, ",", data);
}
