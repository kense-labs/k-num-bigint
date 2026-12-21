# 任意精度整数接口草案

建议导入名为 `num_bigint`。以下为讨论用伪签名，未承诺 K ABI。

```text
multiply_big(a, b, out) -> bool
add_big(a, b, out) -> bool
sub_big(a, b, out) -> bool
compare_big(a, b, out) -> bool
negate_big(a, out) -> bool
abs_big(a, out) -> bool
bigint_diagnostic(s) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 带精度的数值，首个夹具使用「为任意精度整数构造最小有效带精度的数值，调用 multiply_big。对照组覆盖零、最小正数和边界值」 |
| 成功 | 返回数值与精度信息，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。溢出或精度不足时显式报告 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
