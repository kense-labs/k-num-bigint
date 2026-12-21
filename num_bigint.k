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

inline fn append_u64(val: u64, out: u8[>..]&) {
    if val == 0 { out.push('0'); return; }
    var v = val;
    var buf: u8[20] = [0; 20];
    var n: i64 = 0;
    while v > 0 && n < 20 {
        let q = v / 10;
        buf[n] = ((v - q * 10) + 48) as! u8;
        v = q;
        n += 1;
    }
    var k = n - 1;
    while k >= 0 { out.push(buf[k]); k -= 1; }
}

inline fn parse_limbs(s: const u8[:], start: i64, out: i64[>..]&) {
    var end = s.len;
    while end > start {
        let lo = if end - 9 > start { end - 9 } else { start };
        var v: i64 = 0;
        if lo >= 0 && lo <= end && end <= s.len {
            for c in s[lo..end] { v = v * 10 + ((c as! i64) - 48); }
        }
        out.push(v);
        end = lo;
    }
}

inline fn skip_leading_zeros(s: const u8[:], start: i64) -> i64 {
    var i = start;
    while i < s.len && s[i] == '0' { i += 1; }
    return i;
}

inline fn cmp_mag_slices(a: const u8[:], sa: i64, b: const u8[:], sb: i64) -> i64 {
    let za = skip_leading_zeros(a, sa);
    let zb = skip_leading_zeros(b, sb);
    let la = a.len - za;
    let lb = b.len - zb;
    if la != lb { return if la < lb { -1 } else { 1 }; }
    var i: i64 = 0;
    while i < la {
        let ca = a[za + i];
        let cb = b[zb + i];
        if ca != cb { return if ca < cb { -1 } else { 1 }; }
        i += 1;
    }
    return 0;
}

inline fn compare_big(a: const u8[:], b: const u8[:], out: i64&) -> bool {
    if bigint_diagnostic(a).len > 0 || bigint_diagnostic(b).len > 0 { return false; }
    let na = a.len > 0 && a[0] == '-';
    let nb = b.len > 0 && b[0] == '-';
    let sa = if na || (a.len > 0 && a[0] == '+') { 1 } else { 0 };
    let sb = if nb || (b.len > 0 && b[0] == '+') { 1 } else { 0 };
    let a_zero = skip_leading_zeros(a, sa) == a.len;
    let b_zero = skip_leading_zeros(b, sb) == b.len;
    if a_zero && b_zero { out = 0; return true; }
    if a_zero { out = if nb { 1 } else { -1 }; return true; }
    if b_zero { out = if na { -1 } else { 1 }; return true; }
    if na != nb { out = if na { -1 } else { 1 }; return true; }
    let c = cmp_mag_slices(a, sa, b, sb);
    out = if na { -c } else { c };
    return true;
}

inline fn emit_limbs(limbs: const i64[:], neg: bool, out: u8[>..]&) {
    var count = limbs.len;
    while count > 1 && limbs[count - 1] == 0 { count -= 1; }
    if count == 0 || (count == 1 && limbs[0] == 0) {
        out.push('0');
        return;
    }
    if neg { out.push('-'); }
    append_u64(limbs[count - 1] as! u64, out);
    var idx = count - 2;
    while idx >= 0 {
        var v = limbs[idx];
        var chunk: u8[9] = [48; 9];
        for k in 9 {
            let q = v / 10;
            chunk[8 - k] = ((v - q * 10) + 48) as! u8;
            v = q;
        }
        out.append(chunk[..]);
        idx -= 1;
    }
}

inline fn add_sub_impl(a: const u8[:], b: const u8[:], sub_b: bool, out: u8[>..]&) -> bool {
    if bigint_diagnostic(a).len > 0 || bigint_diagnostic(b).len > 0 { return false; }
    let na = a.len > 0 && a[0] == '-';
    var nb = b.len > 0 && b[0] == '-';
    let sa = if na || (a.len > 0 && a[0] == '+') { 1 } else { 0 };
    let sb = if nb || (b.len > 0 && b[0] == '+') { 1 } else { 0 };
    if sub_b { nb = !nb; }
    // Fast path for <= 18 digit inputs
    if a.len - sa <= 18 && b.len - sb <= 18 {
        var va: i64 = 0;
        for c in a[sa..] { va = va * 10 + ((c as! i64) - 48); }
        var vb: i64 = 0;
        for c in b[sb..] { vb = vb * 10 + ((c as! i64) - 48); }
        let signed_a = if na { -va } else { va };
        let signed_b = if nb { -vb } else { vb };
        let res = signed_a + signed_b;
        if res < 0 {
            out.push('-');
            append_u64((0 - (res as! u64)), out);
        } else {
            append_u64(res as! u64, out);
        }
        return true;
    }
    var la: i64[>..] = []; parse_limbs(a, sa, la);
    var lb: i64[>..] = []; parse_limbs(b, sb, lb);
    let base: i64 = 1000000000;
    var res: i64[>..] = [];
    if na == nb {
        let n = if la.len >= lb.len { la.len } else { lb.len };
        var carry: i64 = 0;
        for i in n {
            let xa = if i < la.len { la[i] } else { 0 };
            let xb = if i < lb.len { lb[i] } else { 0 };
            var s = xa + xb + carry;
            if s >= base { s -= base; carry = 1; } else { carry = 0; }
            res.push(s);
        }
        if carry > 0 { res.push(carry); }
        emit_limbs(res[..], na, out);
        return true;
    }
    let cmp = cmp_mag_slices(a, sa, b, sb);
    if cmp == 0 { out.push('0'); return true; }
    let neg_res = if cmp > 0 { na } else { nb };
    let n = if la.len >= lb.len { la.len } else { lb.len };
    var borrow: i64 = 0;
    for i in n {
        let xa = if i < la.len { la[i] } else { 0 };
        let xb = if i < lb.len { lb[i] } else { 0 };
        var d = if cmp > 0 { xa - xb - borrow } else { xb - xa - borrow };
        if d < 0 { d += base; borrow = 1; } else { borrow = 0; }
        res.push(d);
    }
    emit_limbs(res[..], neg_res, out);
    return true;
}

inline fn add_big(a: const u8[:], b: const u8[:], out: u8[>..]&) -> bool {
    return add_sub_impl(a, b, false, out);
}

inline fn sub_big(a: const u8[:], b: const u8[:], out: u8[>..]&) -> bool {
    return add_sub_impl(a, b, true, out);
}

inline fn negate_big(a: const u8[:], out: u8[>..]&) -> bool {
    if bigint_diagnostic(a).len > 0 { return false; }
    let neg = a.len > 0 && a[0] == '-';
    let start = if neg || (a.len > 0 && a[0] == '+') { 1 } else { 0 };
    let z = skip_leading_zeros(a, start);
    if z == a.len { out.push('0'); return true; }
    if !neg { out.push('-'); }
    out.append(a[z..]);
    return true;
}

inline fn abs_big(a: const u8[:], out: u8[>..]&) -> bool {
    if bigint_diagnostic(a).len > 0 { return false; }
    let neg = a.len > 0 && a[0] == '-';
    let start = if neg || (a.len > 0 && a[0] == '+') { 1 } else { 0 };
    let z = skip_leading_zeros(a, start);
    if z == a.len { out.push('0'); return true; }
    out.append(a[z..]);
    return true;
}

inline fn multiply_big(a: const u8[:], b: const u8[:], out: u8[>..]&) -> bool {
    if bigint_diagnostic(a).len > 0 || bigint_diagnostic(b).len > 0 { return false; }
    let negative = a.len > 0 && a[0] == '-';
    let minus = b.len > 0 && b[0] == '-';
    let sa = if negative || (a.len > 0 && a[0] == '+') { 1 } else { 0 };
    let sb = if minus || (b.len > 0 && b[0] == '+') { 1 } else { 0 };
    // Zero-allocation fast path when both operands fit in <= 9 digits (product < 10^18 < u64::MAX)
    if a.len - sa <= 9 && b.len - sb <= 9 {
        var va: u64 = 0;
        for c in a[sa..] { va = va * 10 + ((c as! u64) - 48); }
        var vb: u64 = 0;
        for c in b[sb..] { vb = vb * 10 + ((c as! u64) - 48); }
        let prod = va * vb;
        if prod == 0 { out.push('0'); return true; }
        if negative != minus { out.push('-'); }
        append_u64(prod, out);
        return true;
    }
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
    emit_limbs(digits[..], negative != minus, out);
    return true;
}
