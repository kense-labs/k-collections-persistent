namespace collections_persistent_core;
import std;

fn copy_ver(data: i64[256]&, src_ver: i64, dst_ver: i64, len: i64) {
    let sb = src_ver * 16;
    let db = dst_ver * 16;
    for i in len {
        data[db + i] = data[sb + i];
    }
}
