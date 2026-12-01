import std::collections::map;
import std::collections::list;
import std::sort;
import std::io;
import std::time::clock;

int p1, p2;

struct Rank {
    int key;
    int value;
}

fn bool Rank.less(&self, Rank r) => self.value > r.value;

fn void main()
{
    Clock c = clock::now();
    defer log::info("part1 %d %s", p1, c.mark());
    defer log::info("part2 %d %s", p2, c.mark());

    String input = (String) file::load(tmem, "input.txt")!!;
    HashMap{int, int} ids;
    ids.tinit();
    foreach(line: input.tsplit("\n"))
    {
        if (!line) continue;
        int id = line.to_int()!!;
        (*ids.get_or_create_ref(id))++;
    }

    List{Rank} ranked;
    ranked.tinit();
    foreach(entry: ids.iter()) {
        ranked.push({entry.key, entry.value});
    }

    std::sort::quicksort(&ranked);

    long len = ids.len();
    p1 = ranked[0].key * ranked[1].key * ranked[2].key;
    p2 = ranked[len - 3].key * ranked[len - 2].key * ranked[len - 1].key;
}

