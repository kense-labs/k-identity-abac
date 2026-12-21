namespace identity_abac;
import std;
import .internal.identity_abac_core;

struct AbacDecision {
    ok:      bool = false,
    rc:      i64  = 0,
    allowed: bool = false,
}

inline fn abac_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_attributes_or_hour"; }
    if rc == 2 { return "tenant_isolation_denied"; }
    if rc == 3 { return "insufficient_clearance_level"; }
    if rc == 4 { return "outside_allowed_time_window"; }
    return "unknown_abac_error";
}

inline fn evaluate_rule(
    subj_tenant:            const u8[:],
    res_tenant:             const u8[:],
    subj_clearance:         i64,
    res_class:              i64,
    hour_utc:               i64,
    require_business_hours: bool,
) -> AbacDecision {
    if subj_tenant.len == 0 || res_tenant.len == 0 || subj_clearance < 0 || res_class < 0 || hour_utc < 0 || hour_utc > 23 {
        return AbacDecision { ok: false, rc: 1, allowed: false };
    }
    if subj_tenant != res_tenant {
        return AbacDecision { ok: false, rc: 2, allowed: false };
    }
    if subj_clearance < res_class {
        return AbacDecision { ok: false, rc: 3, allowed: false };
    }
    if require_business_hours && !identity_abac_core::in_hours(hour_utc, 8, 18) {
        return AbacDecision { ok: false, rc: 4, allowed: false };
    }
    return AbacDecision { ok: true, rc: 0, allowed: true };
}
