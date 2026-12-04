import std::io;
import std::time::clock;

int p1, p2, offset;
String wp = "roygbv";

macro mod(a, b) => (a % b + b) % b;

fn void main()
{
    String input = (String) file::load(tmem, "input.txt")!!;
    Clock c = clock::now();
    part1(&input);
    NanoDuration t1 = c.mark();
    part2(&input);
    NanoDuration t2 = c.mark();
    log::info("part1 %d %s", p1, t1);
    log::info("part2 %d %s", p2, t2);
}

fn void part1(String* input)
{
    String[] rows = input.tsplit("\n", skip_empty:true);
    foreach(row : rows) {
        String inst = smallest_repeat(row);
        // io::printfn("%-10s => %-10s => %d", row, inst, inst.len);
        p1 += inst.len;
    }
}

fn void part2(String* input)
{
    String row = input.treplace("\n", "").treplace("\r", "");
    String inst = smallest_repeat(row);
    // io::printfn("%-10s => %-10s => %d", row, inst, inst.len);
    p2 += inst.len;
}

fn String smallest_repeat(String str)
{
    for (usz size = 1; size <= str.len; size++) {
        if (matches_period(str, size)) {
            return str[0:size];
        }
    }
    return str;
}

fn bool matches_period(String s, usz size)
{
    for (usz offset = 0; offset < size; offset++) {
        char known = '?';
        for (usz i = offset; i < s.len; i += size) {
            if (s[i] == '?') continue;
            if (known != '?' && s[i] != known) return false;
            known = s[i];
        }
    }
    return true;
}
