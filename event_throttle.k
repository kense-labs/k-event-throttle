namespace event_throttle;

import std;
import .internal.event_throttle_core;

struct Throttler {
    interval:  i64  = 4,
    has_last:  bool = false,
    last_emit: i64  = 0,
    allowed:   i64  = 0,
    dropped:   i64  = 0,
}

struct ThrottleDecision {
    ok:            bool = false,
    rc:            i64  = 0,
    allowed_count: i64  = 0,
}

inline fn throttle_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid throttle interval or regressed timestamp"; }
    return "event throttled within cooldown interval";
}

inline fn throttle(t: Throttler&, now: i64) -> ThrottleDecision {
    if t.interval <= 0 || !event_throttle_core::ts_monotonic(now, t.has_last, t.last_emit) {
        return ThrottleDecision { ok: false, rc: 1, allowed_count: t.allowed };
    }
    if t.has_last && now - t.last_emit < t.interval {
        t.dropped += 1;
        return ThrottleDecision { ok: false, rc: 2, allowed_count: t.allowed };
    }
    t.has_last = true;
    t.last_emit = now;
    t.allowed += 1;
    return ThrottleDecision { ok: true, rc: 0, allowed_count: t.allowed };
}
