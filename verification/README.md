# 有限域契约验证

- 实现提交 `7ac36bf2e0808abde5dace3e5167b66eacc40482`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为查询由本实例创建的直接子进程状态，可限时等候或立即读取，返回 K 句柄编号、观察时长、退出标记和状态。显式释放时终止仍在执行的子进程并关闭句柄。仅适用单一所有者，不查询任意系统 PID、CPU 或常驻集。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 18 个，为假的有 14 个。
- 输入边界为真实 K 子进程正常退出或退出码 7，枚举两次读取、释放和非法超时组合，检查重复读取一致、观察时长单调、关闭后拒绝、输出不变及句柄最终失效。端到端另测运行中快照、超时终止和独立上下文。
- 契约文件 SHA-256 为 `fd44e83fa1b82a0103891d67f996b9c983c4aec5bc4d304c880347a04c7a0c87`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `out.status = status` 改为 `out.status = 0` 后，第 16 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
