namespace identity_abac_core;
import std;

inline fn in_hours(hour: i64, start_h: i64, end_h: i64) -> bool {
    if hour < 0 || hour > 23 { return false; }
    return hour >= start_h && hour < end_h;
}
