namespace sql_odbc_core;

import std;

inline fn driver_matches(api_ver: i64, supports_tx: bool, min_api: i64, need_tx: bool) -> bool {
    if api_ver < min_api { return false; }
    if need_tx && !supports_tx { return false; }
    return true;
}
