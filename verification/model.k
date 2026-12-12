import std;
import proc_inspect from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import os;
fn main() {
    let commands = ["k\x00run\x00tests/child.k\x00\x00", "k\x00run\x00tests/child.k\x00--\x00fail\x00\x00"]; var k = 0;
    for mode in 2 { for mask in 16 {
        var c = proc_inspect::Child { .. }; assert(proc_inspect::start(c, commands[mode]) == 0);
        let id = c.handle; var live = true; var ok = true; var expected = false; var actual = false; var elapsed = 0;
        for j in 2 {
            let op = (mask >> (j * 2)) & 3; let timeout = if op == 3 { -1 } else { 5000 }; var x = proc_inspect::Snapshot { .. };
            expected = live && op != 3; let rc = if op == 1 { proc_inspect::release(c, timeout, x) } else { proc_inspect::read_status(c, timeout, x) };
            actual = rc == 0; if actual != expected { ok = false; }
            if expected { if !x.exited || x.status != mode * 7 || x.ticket != id || x.stopped || x.elapsed_ns < elapsed { ok = false; } elapsed = x.elapsed_ns; if op == 1 { live = false; } }
            else if x.ticket != 0 || x.exited || x.status != -1 { ok = false; }
            if c.closed == live { ok = false; }
        }
        if live { var snap = proc_inspect::Snapshot { .. }; if proc_inspect::release(c, 5000, snap) != 0 { ok = false; } }
        law(k, expected, actual, ok && proc_poll(id, 0) == -1); k += 1;
    } }
}
