# k-proc-inspect

K0130 · 进程信息查询 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

查询由本实例创建的直接子进程状态，可限时等候或立即读取，返回 K 句柄编号、观察时长、退出标记和状态。显式释放时终止仍在执行的子进程并关闭句柄。仅适用单一所有者，不查询任意系统 PID、CPU 或常驻集。

## 架构与安装

公开接口与实现位于 [`proc_inspect.k`](proc_inspect.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import proc_inspect;`：

```sh
k add kense-labs/k-proc-inspect --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](proc_inspect.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：真实 K 子进程正常退出或退出码 7，枚举两次读取、释放和非法超时组合，检查重复读取一致、观察时长单调、关闭后拒绝、输出不变及句柄最终失效。端到端另测运行中快照、超时终止和独立上下文。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
