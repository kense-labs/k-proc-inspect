# 进程信息查询接口

导入名为 `proc_inspect`。

## 公开类型与函数

- `struct Child { handle: i64 = 0, start_ns: i64 = 0, closed: bool = false }`
- `struct Snapshot { ticket: i64 = 0, elapsed_ns: i64 = 0, exited: bool = false, status: i32 = -1, stopped: bool = false }`
- `inspect_diagnostic(rc: i64) -> const u8[:]` — 将返回码映射为错误诊断描述。
- `cmd_valid(cmd: const u8[:]) -> bool` — 校验双 NUL 结尾的命令参数缓冲区。
- `is_live(c: Child&) -> bool` — 判断进程句柄是否处于活跃未关闭状态。
- `is_closed(c: Child&) -> bool` — 判断进程句柄是否已释放关闭。
- `elapsed_ms(s: Snapshot&) -> i64` — 将快照耗时从纳秒转换为毫秒。
- `succeeded(s: Snapshot&) -> bool` — 判断快照是否表示正常退出（已退出、未被强杀且退出码为 0）。
- `start(c: Child&, cmd: const u8[:]) -> i64` — 启动子进程并记录起始单调时钟时间。
- `read_status(c: Child&, wait_ms: i64, out: Snapshot&) -> i64` — 在指定等待时间内采样进程状态快照，不释放句柄。
- `release(c: Child&, wait_ms: i64, out: Snapshot&) -> i64` — 采样并回收进程句柄，未退出时强制终止。

| 契约 | 含义 |
| --- | --- |
| 输入 | 进程描述与事件，首个夹具使用「为进程信息查询构造最小有效进程描述与事件，调用 read_status。对照组覆盖正常退出和超时子进程」 |
| 成功 | 返回进程状态快照，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。禁止重复回收或泄漏描述符 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
