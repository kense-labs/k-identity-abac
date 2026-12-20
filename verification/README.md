# 有限域契约验证

- 实现提交 `288180e8275345c70fb72ae5290b571a31b65d43`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为基于属性的访问控制（ABAC）：多维校验密级清空（clearance >= classification）、租户隔离与业务时段约束。
- [独立判据及枚举](model.k) 生成 72 个观察值，期望为真的有 12 个，为假的有 60 个。
- 输入边界为主体密级 0..3、资源密级 0..3、同/跨租户及工作时段 0..23 组合。
- 契约文件 SHA-256 为 `9cb90b72f3775b01cd29cb9b983938052e390321c74494b4c15184e1f6393931`。

## 结果

```text
states: 143 generated, 72 distinct, 0 left on queue, depth 2
actions (times enabled): Done=71 Evaluate=71
VERDICT: PASS
states: 145 generated, 73 distinct, 0 left on queue, depth 2
actions (times enabled): Done=72 Evaluate=72
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `subj_clearance < res_class` 改为 `subj_clearance <= res_class` 后，第 37 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
