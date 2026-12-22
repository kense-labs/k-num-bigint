# 有限域契约验证

- 实现提交 `4fab03ff52695632700a685a61952b84f067361a`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为任意位数带符号十进制整数，逐位乘法，内存随位数线性增长，时间与两操作数长度之积成正比。
- [独立判据及枚举](model.k) 生成 618 个观察值，期望为真的有 329 个，为假的有 289 个。
- 输入边界为−8 至 8 的乘积及附加非法字符，用机器整数核对。
- 契约文件 SHA-256 为 `ffea8a001ac142470eec318b99e9b8ac869b4834555d4ffea6a54c6bfdf258c6`。

## 结果

```text
states: 1235 generated, 618 distinct, 0 left on queue, depth 2
actions (times enabled): Done=617 Evaluate=617
VERDICT: PASS
states: 1237 generated, 619 distinct, 0 left on queue, depth 2
actions (times enabled): Done=618 Evaluate=618
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if negative != minus { out.push('-'); }` 改为 `if negative == minus { out.push('-'); }` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
