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
    print("E2E OK");
}
