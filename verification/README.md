# 有限域契约验证

- 实现提交 `80a655e3dd25c7f78525ebcb294d808abe7456a7`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为版本化持久化不可变数组，每次更新写入新版本快照，保证所有历史版本内容永久不可变且可随时回溯读取。
- [独立判据及枚举](model.k) 生成 30 个观察值，期望为真的有 8 个，为假的有 22 个。
- 输入边界为枚举基础版本号 -1..3、写入下标 -1..5 与版本容量上限，校验历史版本零污染与非法版本/下标拒绝。
- 契约文件 SHA-256 为 `296b17a7f4af9d055d00683bb4cb1bcf90e15635e753489abf21ff85574382bb`。

## 结果

```text
states: 59 generated, 30 distinct, 0 left on queue, depth 2
actions (times enabled): Done=29 Evaluate=29
VERDICT: PASS
states: 61 generated, 31 distinct, 0 left on queue, depth 2
actions (times enabled): Done=30 Evaluate=30
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if base_ver < 0 || base_ver >= st.ver_count` 改为 `if base_ver < 0 || base_ver > st.ver_count` 后，第 19 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
