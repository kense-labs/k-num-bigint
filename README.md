# k-num-bigint

K 语言的任意精度整数库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

任意位数带符号十进制整数，逐位乘法，内存随位数线性增长，时间与两操作数长度之积成正比。

## 使用

```k
import num_bigint from "kense-labs/k-num-bigint@main";
```

[实际接口](num_bigint.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为−8 至 8 的乘积及附加非法字符，用机器整数核对。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
