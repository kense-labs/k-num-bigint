import std;
import num_bigint from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 578 { let a = i % 17 - 8; let b = i / 17 % 17 - 8; var x = str(a); let y = str(b); if i >= 289 { x.push(' '); }
        var out = str("="); let ok = num_bigint::multiply_big(x, y, out); let want = str("=", a * b);
        law(i, i < 289, ok, if ok { out[..] == want[..] } else { out[..] == "=" }); }
}
