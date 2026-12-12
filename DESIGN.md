# 任意精度整数设计

## 责任范围

在精确数值场景中处理带精度的数值，仅负责任意精度整数，向调用方交付数值与精度信息。同领域的其他功能保持独立，见[职责分工](https://github.com/kense-labs/kense/tree/main/ecosystem/tracks/num.md)。

## 技术路径

- 建议采用标准模块扩展。先核对 math 已提供的能力，记录可以直接复用的接口和缺口。
- 依赖评审建议为「[k-error-context](https://github.com/kense-labs/k-error-context)」。这些引用只用于设计评审，不代表运行时依赖。
- 调用 `multiply_big` 时的约束为「溢出或精度不足时显式报告」。资源的归属、失败后的状态和释放时机须写入实现说明。

## 首版完成条件

提交最小调用示例，独立运行[验收用例](ACCEPTANCE.md)，记录 K 编译器版本、平台和失败输出。完成后在主仓库更新成熟度。
