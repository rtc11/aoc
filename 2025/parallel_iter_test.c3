import parallel;

import std::io;
import std::collections::list;

fn void main() => @pool()
{
    List{int} items;
    items.tinit_with_array({1, 2, 3, 4});
    List{int} res = parallel::spawn_parallel_iter{int, int}(items, &triple);
    io::printfn("res: %s", res);
}

fn List{int} triple(ParIter{int, int} iter)
{
    List{int} res;
    while(true) {
        if (try n = iter.next()) {
            res.push(n * 3);
        } else {
            break;
        }
    }
    return res;
}
