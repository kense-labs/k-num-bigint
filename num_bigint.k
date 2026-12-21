namespace num_bigint;

import std;

inline fn bigint_diagnostic(s: const u8[:]) -> const u8[:] {
    let start = if s.len > 0 && (s[0] == '-' || s[0] == '+') { 1 } else { 0 };
    if s.len == start { return "missing digit"; }
    if start >= 0 && start <= s.len {
        for c in s[start..] { if c < '0' || c > '9' { return "invalid digit"; } }
    }
    return "";
}
inline fn parse_limbs(s: const u8[:], start: i64, out: i64[>..]&) {
    var end = s.len;
    while end > start {
        let lo = if end - 9 > start { end - 9 } else { start };
        var v = 0;
        if lo >= 0 && lo <= end && end <= s.len {
            let chunk = s[lo..end];
            for c in chunk { v = v * 10 + ((c as i64) - 48); }
        }
        out.push(v);
        end = lo;
    }
}
inline fn multiply_big(a: const u8[:], b: const u8[:], out: u8[>..]&) -> bool {
    if bigint_diagnostic(a).len > 0 || bigint_diagnostic(b).len > 0 { return false; }
    let negative = a.len > 0 && a[0] == '-'; let minus = b.len > 0 && b[0] == '-';
    let sa = if negative || (a.len > 0 && a[0] == '+') { 1 } else { 0 };
    let sb = if minus || (b.len > 0 && b[0] == '+') { 1 } else { 0 };
    var la: i64[>..] = []; parse_limbs(a, sa, la);
    var lb: i64[>..] = []; parse_limbs(b, sb, lb);
    let na = la.len; let nb = lb.len;
    var digits: i64[>..] = []; digits.resize(na + nb, 0);
    let base: i64 = 1000000000;
    for i in na {
        var carry: i64 = 0; let x = la[i];
        for j in nb {
            let k = i + j;
            if k >= 0 && k < digits.len {
                let v = x * lb[j] + digits[k] + carry;
                carry = v / base;
                digits[k] = v - carry * base;
            }
        }
        let end_k = i + nb;
        if end_k >= 0 && end_k < digits.len { digits[end_k] = carry; }
    }
    var count = na + nb;
    while count > 1 && count <= digits.len && digits[count - 1] == 0 { count -= 1; }
    if negative != minus && (count > 1 || digits[0] != 0) { out.push('-'); }
    let top_idx = count - 1;
    var top = if top_idx >= 0 && top_idx < digits.len { digits[top_idx] } else { 0 };
    var buf: u8[10] = [0; 10]; var bn = 0;
    if top == 0 { out.push('0'); } else {
        while top > 0 && bn < 10 { let q = top / 10; buf[bn] = ((top - q * 10) + 48) as u8; top = q; bn += 1; }
        for k in bn { let idx = bn - 1 - k; if idx >= 0 && idx < 10 { out.push(buf[idx]); } }
    }
    var idx = count - 2;
    while idx >= 0 && idx < digits.len {
        var v = digits[idx];
        var chunk: u8[9] = [48; 9];
        for k in 9 { let q = v / 10; chunk[8 - k] = ((v - q * 10) + 48) as u8; v = q; }
        out.append(chunk[..]);
        idx -= 1;
    }
    return true;
}
