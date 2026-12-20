import std;
import sql_odbc from "..";

fn main() {
    var reg = sql_odbc::DriverRegistry { .. };
    assert(sql_odbc::register_driver(reg, 10, 2, false));
    assert(sql_odbc::register_driver(reg, 20, 4, true));
    assert(!sql_odbc::register_driver(reg, 20, 4, true));

    let res = sql_odbc::list_drivers(reg, 3, true);
    assert(res.ok && res.matched == 1 && res.first_id == 20);

    let bad = sql_odbc::list_drivers(reg, 9, false);
    assert(!bad.ok && bad.rc == 1);
    assert(sql_odbc::odbc_diagnostic(bad.rc) == "unsupported odbc api version");

    var reg2 = sql_odbc::DriverRegistry { .. };
    assert(sql_odbc::register_driver(reg2, 30, 3, true));
    let r2 = sql_odbc::list_drivers(reg2, 3, true);
    assert(r2.ok && r2.first_id == 30 && reg.count == 2);
    // diagnostic coverage
    assert(sql_odbc::odbc_diagnostic(0) == "ok");
    assert(sql_odbc::odbc_diagnostic(1) == "unsupported odbc api version");
    assert(sql_odbc::odbc_diagnostic(2) == "no matching odbc driver");
    assert(sql_odbc::odbc_diagnostic(99) == "driver registry full");
    assert(sql_odbc::odbc_diagnostic(-1) == "driver registry full");
    // edge coverage
    let miss = sql_odbc::list_drivers(reg, 4, true);
    assert(miss.ok);
    var empty_reg = sql_odbc::DriverRegistry { .. };
    let nomatch = sql_odbc::list_drivers(empty_reg, 3, true);
    assert(!nomatch.ok && nomatch.rc == 2 && nomatch.matched == 0);
    print("E2E OK");
}
