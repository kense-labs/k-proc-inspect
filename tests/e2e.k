import std;
import proc_inspect from "..";
import os;
fn main() {
    var c = proc_inspect::Child { .. }; var x = proc_inspect::Snapshot { .. };
    assert(proc_inspect::cmd_valid("k\x00run\x00tests/child.k\x00\x00") && !proc_inspect::cmd_valid("bad"));
    assert(!proc_inspect::is_live(c) && !proc_inspect::is_closed(c));
    assert(proc_inspect::start(c, "k\x00run\x00tests/child.k\x00--\x00slow\x00\x00") == 0 && proc_inspect::is_live(c) && proc_inspect::read_status(c, 5, x) == 0 && !x.exited && x.status == -1 && !proc_inspect::succeeded(x));
    let elapsed = x.elapsed_ns; assert(proc_inspect::elapsed_ms(x) >= 0);
    assert(proc_inspect::release(c, 10, x) == 0 && proc_inspect::is_closed(c) && !proc_inspect::is_live(c) && x.exited && x.status == 137 && x.stopped && x.elapsed_ns >= elapsed);
    assert(proc_inspect::inspect_diagnostic(proc_inspect::read_status(c, 0, x)) == "no live handle" && x.status == 137 && proc_poll(x.ticket, 0) == -1);
    var other = proc_inspect::Child { .. }; var y = proc_inspect::Snapshot { .. }; assert(proc_inspect::start(other, "k\x00run\x00tests/child.k\x00--\x00fail\x00\x00") == 0);
    assert(proc_inspect::read_status(other, 5000, y) == 0 && y.exited && y.status == 7 && !y.stopped && !proc_inspect::succeeded(y));
    assert(proc_inspect::release(other, 0, y) == 0 && y.status == 7 && proc_inspect::release(other, 0, y) == 2 && x.status == 137);
    print("E2E OK");
}
