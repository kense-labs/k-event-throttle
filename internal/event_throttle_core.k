namespace event_throttle_core;

import std;

fn ts_monotonic(now: i64, has_last: bool, last: i64) -> bool {
    return now >= 0 && (!has_last || now >= last);
}
