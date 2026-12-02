import std::io;
import std::time::clock;

int p1, p2, offset;
String wp = "roygbv";

macro mod(a, b) => (a % b + b) % b;

fn int get_target(char ch) {
    switch (ch) {
        case 'r': return 0;
        case 'o': return 1;
        case 'y': return 2;
        case 'g': return 3;
        case 'b': return 4;
        case 'v': return 5;
    }
    return -1;
}

fn int goto(char ch)
{
    int target = get_target(ch);
    if (target < 0) return 0;
    int dist = target - offset;
    if (dist <= 0) dist += 6;
    offset = target;
    return dist;
}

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
    foreach(ch: input) {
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
        for (int dist = 6; dist >= 1; dist--) {
            int next = mod(offset + dist, 6);
            if (remaining[next] == 0) continue;
            remaining[next]--;
            p2 += goto(wp[next]);
            break;
        }
    }
}

