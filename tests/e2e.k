import std;
import collections_persistent from "..";

fn main() {
    var st = collections_persistent::PersistentStore { len: 4, ver_count: 1, max_vers: 8, .. };
    var v1: i64 = -1;
    var v2: i64 = -1;
    var x:  i64 = 0;
    // 01: branch v1 and v2 from v0 without mutating v0
    assert(collections_persistent::update_copy(st, 0, 1, 100, v1) == 0 && v1 == 1);
    assert(collections_persistent::update_copy(st, 0, 1, 200, v2) == 0 && v2 == 2);
    assert(collections_persistent::read_version(st, 0, 1, x) == 0 && x == 0);
    assert(collections_persistent::read_version(st, v1, 1, x) == 0 && x == 100);
    assert(collections_persistent::read_version(st, v2, 1, x) == 0 && x == 200);

    // 02: nonexistent base version rejected
    var v3: i64 = -1;
    let rc_bad = collections_persistent::update_copy(st, 3, 0, 5, v3);
    assert(rc_bad == 1 && collections_persistent::persistent_diagnostic(rc_bad) == "invalid version or index");

    // 03: chained update preserves intermediate v1
    assert(collections_persistent::update_copy(st, v1, 2, 333, v3) == 0 && v3 == 3);
    assert(collections_persistent::read_version(st, v1, 2, x) == 0 && x == 0);
    assert(collections_persistent::read_version(st, v3, 1, x) == 0 && x == 100);

    // 04: out-of-bounds read/update & version history full diagnostics
    assert(collections_persistent::read_version(st, 99, 0, x) == 1);
    var v_err: i64 = -1;
    assert(collections_persistent::update_copy(st, 0, 99, 1, v_err) == 1);
    var tiny = collections_persistent::PersistentStore { len: 2, ver_count: 1, max_vers: 1, .. };
    let rc_full = collections_persistent::update_copy(tiny, 0, 0, 7, v_err);
    assert(rc_full == 2 && collections_persistent::persistent_diagnostic(rc_full) == "version history full");
    assert(collections_persistent::persistent_diagnostic(0) == "ok");
    print("E2E OK");
}
