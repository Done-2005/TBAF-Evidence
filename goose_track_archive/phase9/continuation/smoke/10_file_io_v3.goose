fn main() {
    let path = "smoke_io_tmp.txt";
    write_file(path, "abc123");
    let data = read_file(path);
    print(data.len, ",", data);
}
