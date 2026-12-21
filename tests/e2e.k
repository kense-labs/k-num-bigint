import std;
import num_bigint from "..";

fn main() {
    var b: u8[>..] = [];
    assert(num_bigint::multiply_big("-99999999999999999999", "99999999999999999999", b));
    assert(b[..] == "-9999999999999999999800000000000000000001");
    var z: u8[>..] = [];
    assert(num_bigint::multiply_big("-0000", "+12", z) && z[..] == "0");
    assert(!num_bigint::multiply_big("-", "0", z) && z[..] == "0");

    var cmp: i64 = 0;
    assert(num_bigint::compare_big("-10", "5", cmp) && cmp == -1);
    assert(num_bigint::compare_big("000", "-0", cmp) && cmp == 0);
    assert(num_bigint::compare_big("100000000000000000000", "99999999999999999999", cmp) && cmp == 1);
    assert(!num_bigint::compare_big("12x", "3", cmp));

    var s: u8[>..] = [];
    assert(num_bigint::add_big("99999999999999999999", "1", s) && s[..] == "100000000000000000000");
    var d: u8[>..] = [];
    assert(num_bigint::sub_big("100000000000000000000", "1", d) && d[..] == "99999999999999999999");
    var n: u8[>..] = [];
    assert(num_bigint::negate_big("-0042", n) && n[..] == "42");
    var ab: u8[>..] = [];
    assert(num_bigint::abs_big("-0042", ab) && ab[..] == "42");
    print("E2E OK");
}
