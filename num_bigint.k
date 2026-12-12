namespace num_bigint;

import std;

fn bigint_diagnostic(s: const u8[:]) -> const u8[:] {
    let start = if s.len > 0 && (s[0] == '-' || s[0] == '+') { 1 } else { 0 };
    if s.len == start { return "missing digit"; }
    for c in s[start..] { if c < '0' || c > '9' { return "invalid digit"; } } return "";
}
fn multiply_big(a: const u8[:], b: const u8[:], out: u8[>..]&) -> bool {
    if bigint_diagnostic(a).len > 0 || bigint_diagnostic(b).len > 0 { return false; }
    let negative = a[0] == '-'; let minus = b[0] == '-';
    let n = a.len - (if negative || a[0] == '+' { 1 } else { 0 });
    let m = b.len - (if minus || b[0] == '+' { 1 } else { 0 });
    var digits: u8[>..] = []; for i in n + m { digits.push(0); }
    for i in n { var carry = 0; let x = (a[a.len - 1 - i] as i64) - 48;
        for j in m { let y = (b[b.len - 1 - j] as i64) - 48; let v = x * y + digits[i + j] + carry;
            digits[i + j] = (v % 10) as u8; carry = v / 10; }
        digits[i + m] = carry as u8; }
    var count = n + m; while count > 1 && digits[count - 1] == 0 { count -= 1; }
    if negative != minus && (count > 1 || digits[0] != 0) { out.push('-'); }
    for i in count { out.push(digits[count - 1 - i] + 48); }
    return true;
}
