fn main() {
    let path = "smoke_io_tmp.txt";
    let ok = write_file(path, "abc123");
    let data, rok = read_file(path);
    print(ok, ",", rok, ",", data.len, ",", data);
}
