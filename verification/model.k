import std;
import num_bigint from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    for i in 578 {
        let a = i % 17 - 8;
        let b = i / 17 % 17 - 8;
        var x = str(a);
        let y = str(b);
        if i >= 289 { x.push(' '); }
        var out = str("=");
        let ok = num_bigint::multiply_big(x, y, out);
        let want = str("=", a * b);
        law(i, i < 289, ok, if ok { out[..] == want[..] } else { out[..] == "=" });
    }
    for i in 40 {
        let a = i - 20;
        let b = 7 - (i % 15);
        let sx = str(a);
        let sy = str(b);
        var out_add: u8[>..] = [];
        var out_sub: u8[>..] = [];
        var out_neg: u8[>..] = [];
        var out_abs: u8[>..] = [];
        var cmp: i64 = 99;
        let ok = num_bigint::add_big(sx, sy, out_add)
            && num_bigint::sub_big(sx, sy, out_sub)
            && num_bigint::negate_big(sx, out_neg)
            && num_bigint::abs_big(sx, out_abs)
            && num_bigint::compare_big(sx, sy, cmp);
        let want_cmp = if a < b { -1 } else if a > b { 1 } else { 0 };
        let post = out_add[..] == str(a + b)[..]
            && out_sub[..] == str(a - b)[..]
            && out_neg[..] == str(-a)[..]
            && out_abs[..] == str(if a < 0 { -a } else { a })[..]
            && cmp == want_cmp;
        law(578 + i, true, ok, post);
    }
}
