namespace sql_odbc;

import std;
import .internal.sql_odbc_core;

struct DriverRegistry {
    count:   i64      = 0,
    ids:     i64[16]  = [0; 16],
    api_ver: i64[16]  = [0; 16],
    tx_cap:  bool[16] = [false; 16],
}

struct DriverList {
    ok:       bool = false,
    rc:       i64  = 0,
    matched:  i64  = 0,
    first_id: i64  = -1,
}

inline fn odbc_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported odbc api version"; }
    if rc == 2 { return "no matching odbc driver"; }
    return "driver registry full";
}

inline fn register_driver(reg: DriverRegistry&, id: i64, api_ver: i64, tx_cap: bool) -> bool {
    if reg.count < 0 || reg.count >= 16 || id <= 0 || api_ver < 1 || api_ver > 4 { return false; }
    for i in 0..reg.count {
        if reg.ids[(i) & 15] == id { return false; }
    }
    let idx = reg.count;
    reg.ids[(idx) & 15] = id;
    reg.api_ver[(idx) & 15] = api_ver;
    reg.tx_cap[(idx) & 15] = tx_cap;
    reg.count = idx + 1;
    return true;
}

inline fn list_drivers(reg: DriverRegistry&, min_api: i64, need_tx: bool) -> DriverList {
    if min_api < 1 || min_api > 4 {
        return DriverList { ok: false, rc: 1, matched: 0, first_id: -1 };
    }
    var matched:  i64 = 0;
    var first_id: i64 = -1;
    for i in 0..reg.count {
        if sql_odbc_core::driver_matches(reg.api_ver[(i) & 15], reg.tx_cap[(i) & 15], min_api, need_tx) {
            if matched == 0 { first_id = reg.ids[(i) & 15]; }
            matched += 1;
        }
    }
    if matched == 0 {
        return DriverList { ok: false, rc: 2, matched: 0, first_id: -1 };
    }
    return DriverList { ok: true, rc: 0, matched: matched, first_id: first_id };
}
