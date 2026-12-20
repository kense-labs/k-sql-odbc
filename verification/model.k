import std;
import sql_odbc from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for min_api in 1..6 {
        for tx_i in 0..2 {
            let need_tx = tx_i == 1;
            for mask in 0..8 {
                var reg = sql_odbc::DriverRegistry { .. };
                if (mask & 1) != 0 { sql_odbc::register_driver(reg, 1, 2, false); }
                if (mask & 2) != 0 { sql_odbc::register_driver(reg, 2, 3, true); }
                if (mask & 4) != 0 { sql_odbc::register_driver(reg, 3, 4, true); }
                var m:     i64 = 0;
                var first: i64 = -1;
                if min_api >= 1 && min_api <= 4 {
                    if (mask & 1) != 0 && 2 >= min_api && !need_tx { if m == 0 { first = 1; } m += 1; }
                    if (mask & 2) != 0 && 3 >= min_api { if m == 0 { first = 2; } m += 1; }
                    if (mask & 4) != 0 && 4 >= min_api { if m == 0 { first = 3; } m += 1; }
                }
                let exp = min_api >= 1 && min_api <= 4 && m > 0;
                let res = sql_odbc::list_drivers(reg, min_api, need_tx);
                let post = if exp { res.matched == m && res.first_id == first && res.rc == 0 } else { res.rc > 0 && res.matched == 0 };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
