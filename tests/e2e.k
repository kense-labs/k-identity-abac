import std;
import identity_abac from "..";

fn main() {
    // 01: matching tenant, equal clearance, within business hours
    let r1 = identity_abac::evaluate_rule("t1", "t1", 2, 2, 10, true);
    assert(r1.ok && r1.allowed);

    // 02: diagnostics for cross-tenant, low clearance, after-hours
    let e1 = identity_abac::evaluate_rule("t1", "t2", 3, 1, 10, true);
    assert(!e1.ok && e1.rc == 2 && identity_abac::abac_diagnostic(e1.rc) == "tenant_isolation_denied");
    let e2 = identity_abac::evaluate_rule("t1", "t1", 1, 2, 10, true);
    assert(!e2.ok && e2.rc == 3 && identity_abac::abac_diagnostic(e2.rc) == "insufficient_clearance_level");
    let e3 = identity_abac::evaluate_rule("t1", "t1", 3, 1, 22, true);
    assert(!e3.ok && e3.rc == 4 && identity_abac::abac_diagnostic(e3.rc) == "outside_allowed_time_window");

    // 03: after-hours allowed when business-hours guard disabled
    let r2 = identity_abac::evaluate_rule("t1", "t1", 2, 1, 22, false);
    assert(r2.ok && r2.allowed);
    // diagnostic coverage
    assert(identity_abac::abac_diagnostic(0) == "ok");
    assert(identity_abac::abac_diagnostic(1) == "invalid_attributes_or_hour");
    assert(identity_abac::abac_diagnostic(2) == "tenant_isolation_denied");
    assert(identity_abac::abac_diagnostic(3) == "insufficient_clearance_level");
    assert(identity_abac::abac_diagnostic(4) == "outside_allowed_time_window");
    assert(identity_abac::abac_diagnostic(99) == "unknown_abac_error");
    assert(identity_abac::abac_diagnostic(-1) == "unknown_abac_error");
    // edge coverage
    let e0 = identity_abac::evaluate_rule("", "t1", 2, 1, 10, true);
    assert(!e0.ok && e0.rc == 1 && identity_abac::abac_diagnostic(e0.rc) == "invalid_attributes_or_hour");
    print("E2E OK");
}
