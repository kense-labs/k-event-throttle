import std;
import event_throttle from "..";

fn main() {
    var t = event_throttle::Throttler { interval: 4, .. };
    assert(event_throttle::throttle(t, 10).ok);
    let d = event_throttle::throttle(t, 13);
    assert(!d.ok && d.rc == 2 && t.dropped == 1);
    assert(event_throttle::throttle_diagnostic(d.rc) == "event throttled within cooldown interval");

    let ok2 = event_throttle::throttle(t, 14);
    assert(ok2.ok && ok2.allowed_count == 2);
    let e1 = event_throttle::throttle(t, 10);
    assert(!e1.ok && e1.rc == 1);
    print("E2E OK");
}
