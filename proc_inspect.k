namespace proc_inspect;
import std;
import os;

struct Child { handle: i64 = 0, start_ns: i64 = 0, closed: bool = false }
struct Snapshot { ticket: i64 = 0, elapsed_ns: i64 = 0, exited: bool = false, status: i32 = -1, stopped: bool = false }

inline fn inspect_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid request"; }
    if rc == 2 { return "no live handle"; }
    return "process error";
}

inline fn cmd_valid(cmd: const u8[:]) -> bool {
    if cmd.len < 3 || cmd[0] == 0 || cmd[cmd.len - 1] != 0 || cmd[cmd.len - 2] != 0 { return false; }
    for j in 1..cmd.len - 1 { if cmd[j] == 0 && cmd[j - 1] == 0 { return false; } }
    return true;
}

inline fn is_live(c: Child&) -> bool {
    return !c.closed && c.handle > 0;
}

inline fn is_closed(c: Child&) -> bool {
    return c.closed;
}

inline fn elapsed_ms(s: Snapshot&) -> i64 {
    return s.elapsed_ns / 1000000;
}

inline fn succeeded(s: Snapshot&) -> bool {
    return s.exited && !s.stopped && s.status == 0;
}

inline fn start(c: Child&, cmd: const u8[:]) -> i64 {
    if c.closed || c.handle != 0 || !cmd_valid(cmd) { return 1; }
    let begin = clock_ns(); let id = proc_spawn_ex(cmd, "", "", true, "", false, false);
    if id <= 0 { return 3; } c.start_ns = begin; c.handle = id; return 0;
}

// Record elapsed observation time. The process status remains readable until explicit release.
inline fn read_status(c: Child&, wait_ms: i64, out: Snapshot&) -> i64 {
    if wait_ms < 0 { return 1; } if c.closed || c.handle <= 0 { return 2; }
    let begin = clock_ns(); loop {
        let flags = proc_poll(c.handle, 0); if flags < 0 { return 3; }
        let done = (flags & 4) != 0; let now = clock_ns();
        if done || (now - begin) / 1000000 >= wait_ms {
            var status: i32 = -1; if done { status = proc_wait(c.handle); if status < 0 { return 3; } }
            out.ticket = c.handle; out.elapsed_ns = now - c.start_ns; out.exited = done; out.status = status; out.stopped = false; return 0;
        }
        sleep_ms(1);
    }
}

inline fn release(c: Child&, wait_ms: i64, out: Snapshot&) -> i64 {
    var snap = Snapshot { .. }; let rc = read_status(c, wait_ms, snap); if rc != 0 { return rc; }
    if !snap.exited {
        snap.stopped = proc_kill(c.handle, 9); snap.status = proc_wait(c.handle); snap.exited = true; snap.elapsed_ns = clock_ns() - c.start_ns;
    }
    proc_close(c.handle); c.handle = 0; c.closed = true;
    if snap.status < 0 { return 3; }
    out.ticket = snap.ticket; out.elapsed_ns = snap.elapsed_ns; out.exited = snap.exited; out.status = snap.status; out.stopped = snap.stopped; return 0;
}
