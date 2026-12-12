# 有限域契约验证

- 实现提交 `9b6fe487b93a7563e32931771ffbc35a32da0ceb`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为任意位数带符号十进制整数，逐位乘法，内存随位数线性增长，时间与两操作数长度之积成正比。
- [独立判据及枚举](model.k) 生成 578 个观察值，期望为真的有 289 个，为假的有 289 个。
- 输入边界为−8 至 8 的乘积及附加非法字符，用机器整数核对。
- 契约文件 SHA-256 为 `0b0a70c55383d9dabe087cc019a6b9b2cf073d648c5863ac09dd939616845ca4`。

## 结果

```text
states: 1155 generated, 578 distinct, 0 left on queue, depth 2
actions (times enabled): Done=577 Evaluate=577
VERDICT: PASS
states: 1157 generated, 579 distinct, 0 left on queue, depth 2
actions (times enabled): Done=578 Evaluate=578
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if negative != minus && (count > 1 || digits[0] != 0) { out.push('-'); }` 改为 `    if negative == minus && (count > 1 || digits[0] != 0) { out.push('-'); }` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
