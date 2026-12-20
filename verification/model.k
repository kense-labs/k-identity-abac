import std;
import identity_abac from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let hours = [7, 8, 17, 18];
    for same_t in 2 {
        for sc in 3 {
            for rc in 3 {
                for hi in 4 {
                    let st = if same_t == 1 { "t1" } else { "t2" };
                    let r = identity_abac::evaluate_rule(st, "t1", sc, rc, hours[hi], true);
                    let exp = same_t == 1 && sc >= rc && hours[hi] >= 8 && hours[hi] < 18;
                    let post = if exp { r.rc == 0 && r.allowed } else { r.rc != 0 && !r.allowed };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
