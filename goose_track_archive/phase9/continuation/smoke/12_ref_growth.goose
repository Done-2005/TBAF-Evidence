struct Item { id:i32, weight:f32 }
fn main() {
    var items: Item[>..] = [];
    let first .= items.push(Item { 1, 0.5 });
    for i:i32 in 2..1001 { items.push(Item { i, 0.0 }); }
    first.weight = 99.5;
    print(items[0].weight, ",", items.len);
}
