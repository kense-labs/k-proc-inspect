# k-proc-inspect

K0130 · 进程信息查询 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

查询由本实例创建的直接子进程状态，可限时等候或立即读取，返回 K 句柄编号、观察时长、退出标记和状态。显式释放时终止仍在执行的子进程并关闭句柄。仅适用单一所有者，不查询任意系统 PID、CPU 或常驻集。

## 使用与验证

在消费项目运行 `k add kense-labs/k-proc-inspect` 和 `k lock`，然后在源码中使用 `import proc_inspect;`。

[实现](proc_inspect.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

真实 K 子进程正常退出或退出码 7，枚举两次读取、释放和非法超时组合，检查重复读取一致、观察时长单调、关闭后拒绝、输出不变及句柄最终失效。端到端另测运行中快照、超时终止和独立上下文。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
