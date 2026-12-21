namespace collections_persistent;
import std;
import .internal.collections_persistent_core;

struct PersistentStore {
    len:       i64 = 4,
    ver_count: i64 = 1,
    max_vers:  i64 = 16,
    // Up to 16 versions x 16 elements
    data: i64[256] = [0; 256],
}

inline fn persistent_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid version or index"; }
    return "version history full";
}

inline fn read_version(st: PersistentStore&, ver: i64, idx: i64, out: i64&) -> i64 {
    out = 0;
    if ver < 0 || ver >= st.ver_count || idx < 0 || idx >= st.len {
        return 1;
    }
    out = st.data[(ver * 16 + idx) & 255];
    return 0;
}

inline fn update_copy(st: PersistentStore&, base_ver: i64, idx: i64, val: i64, new_ver: i64&) -> i64 {
    new_ver = -1;
    if st.len < 1 || st.len > 16 || idx < 0 || idx >= st.len {
        return 1;
    }
    if base_ver < 0 || base_ver >= st.ver_count {
        return 1;
    }
    if st.ver_count >= st.max_vers || st.ver_count >= 16 {
        return 2;
    }
    let nv = st.ver_count;
    collections_persistent_core::copy_ver(st.data, base_ver, nv, st.len);
    st.data[(nv * 16 + idx) & 255] = val;
    st.ver_count += 1;
    new_ver = nv;
    return 0;
}
