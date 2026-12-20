import std;
import event_throttle from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for has_l in 0..2 {
        for now in 8..17 {
            var t = event_throttle::Throttler { interval: 4, has_last: has_l == 1, last_emit: 10, allowed: has_l, dropped: 0 };
            let mono = now >= 0 && (has_l == 0 || now >= 10);
            let cool = has_l == 1 && now - 10 < 4;
            let exp = mono && !cool;
            let r = event_throttle::throttle(t, now);
            let post = if exp { r.rc == 0 && t.allowed == has_l + 1 && t.last_emit == now } else { r.rc > 0 && t.allowed == has_l };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
