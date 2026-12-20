# 有限域契约验证

- 实现提交 `7e7d7b65e88b3ffabcf1c67aa25986b4c283c645`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为ODBC 驱动目录与能力筛选，校验驱动版本号与事务标志，按最低 API 版本与事务需求返回匹配驱动数。
- [独立判据及枚举](model.k) 生成 80 个观察值，期望为真的有 46 个，为假的有 34 个。
- 输入边界为最低版本 1..4、事务要求 0..1、注册驱动组合 0..7 共 64 组状态。
- 契约文件 SHA-256 为 `e46b2431b6e22b2fe0a43a01c7ec43d70e768a996c1f7fb3cf59617d3fb31d13`。

## 结果

```text
states: 159 generated, 80 distinct, 0 left on queue, depth 2
actions (times enabled): Done=79 Evaluate=79
VERDICT: PASS
states: 161 generated, 81 distinct, 0 left on queue, depth 2
actions (times enabled): Done=80 Evaluate=80
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if min_api < 1 || min_api > 4 {` 改为 `    if min_api < 1 || min_api >= 4 {` 后，第 52 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
