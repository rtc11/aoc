import std::io;
import std::time::clock;

fn void main() => @pool() {
    String input = (String) file::load(tmem, "input.txt")!!;
    Clock c = clock::now();
    log::info("- Part1: %s - %s", part1(&input), c.mark());
    log::info("- Part2: %s - %s", part2(&input), c.mark());
}

fn int part1(String* input) {
    int p1;
    String[] rows = input.tsplit("\n", skip_empty:true);
    foreach(row : rows) {
        String inst = smallest_repeat(row);
        p1 += inst.len;
    }
    return p1;
}

fn int part2(String* input) {
    int p2;
    String row = input.treplace("\n", "").treplace("\r", "");
    String inst = smallest_repeat(row);
    p2 += inst.len;
    return p2;
}

fn String smallest_repeat(String str) {
    for (usz size = 1; size <= str.len; size++) {
        if (matches_period(str, size)) {
            return str[0:size];
        }
    }
    return str;
}

fn bool matches_period(String s, usz size) {
    for (usz offset; offset < size; offset++) {
        char known = '?';
        for (usz i = offset; i < s.len; i += size) {
            if (s[i] == '?') continue;
            if (known != '?' && s[i] != known) return false;
            known = s[i];
        }
    }
    return true;
}
