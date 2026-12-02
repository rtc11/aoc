import std::io;
import std::time::clock;

int p1, p2, offset;
String wp = "roygbv";

macro mod(a, b) => (a % b + b) % b;

fn int goto(char ch)
{
    int travel;
    if (wp[offset] == ch) return 6;
    while (wp[offset] != ch) {
        offset++;
        travel++;
        if (offset == 6) offset = 0;
    }
    return travel;
}

fn void main()
{
    Clock c = clock::now();
    defer log::info("part1 %d %s", p1, c.mark());
    defer log::info("part2 %d %s", p2, c.mark());
    String input = (String) file::load(tmem, "input.txt")!!;
    part1(&input);
    part2(&input);
}

fn void part1(String* input)
{
    foreach(ch: input) {
        if (!wp.contains_char(ch)) continue;
        p1 += goto(ch);
    }
}

fn void part2(String* input)
{
    sz[6] remaining = {
        input.count("r"),
        input.count("o"),
        input.count("y"),
        input.count("g"),
        input.count("b"),
        input.count("v"),
    };

    foreach(ch: input) {
        if (!wp.contains_char(ch)) continue;
        for (int dist = 6; dist >= 1; dist--) {
            int next = mod(offset + dist, 6);
            if (remaining[next] == 0) continue;
            remaining[next]--;
            p2 += goto(wp[next]);
            break;
        }
    }
}

