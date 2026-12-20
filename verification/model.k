import std;
import collections_persistent from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for base in -1..4 {
        for idx in -1..5 {
            var st = collections_persistent::PersistentStore { len: 4, ver_count: 1, max_vers: 8, .. };
            var v1: i64 = -1;
            let _ = collections_persistent::update_copy(st, 0, 0, 7, v1); // now ver_count == 2
            let want = base >= 0 && base < 2 && idx >= 0 && idx < 4;
            var nv: i64 = -1;
            let rc = collections_persistent::update_copy(st, base, idx, 99, nv);
            var ok = true;
            var orig0: i64 = -1;
            let _ = collections_persistent::read_version(st, 0, 0, orig0);
            if orig0 != 0 { ok = false; }
            if want {
                var got: i64 = 0;
                if rc != 0 || nv != 2 || collections_persistent::read_version(st, nv, idx, got) != 0 || got != 99 { ok = false; }
            } else {
                if rc == 0 || nv != -1 || st.ver_count != 2 { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
}
