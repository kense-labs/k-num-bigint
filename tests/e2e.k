import std;
import num_bigint from "..";

fn main() {
    var b: u8[>..] = []; assert(num_bigint::multiply_big("-99999999999999999999", "99999999999999999999", b));
    assert(b[..] == "-9999999999999999999800000000000000000001");
    var z: u8[>..] = []; assert(num_bigint::multiply_big("-0000", "+12", z) && z[..] == "0");
    assert(!num_bigint::multiply_big("-", "0", z) && z[..] == "0");
    print("E2E OK");
}
