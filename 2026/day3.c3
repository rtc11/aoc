import std::io;
import std::collections::list;
import std::time::clock;

int p1, p2;

alias Pos = int[<2>];
List{Pos} candidates;

fn void main()
{
    String input = (String) file::load(tmem, "input.txt")!!;
    String[] rows = input.tsplit("\n", skip_empty:true);
    Clock c = clock::now();
    solve(rows);
    NanoDuration t1 = c.mark();
    log::info("part1 %d %s", p1, t1);
    log::info("part2 %d", p2);
}

fn void solve(String[] input)
{
    for(int i; i < input.len; i++) {
        for(int j; j < input[0].len; j++) {
            if (input[i][j] == '#') {
                candidates.push({i, j});
            }
        }
    }

    for (sz i = 0; i < candidates.len(); i++) {
        for (sz j = 0; j < candidates.len(); j++) {
            if (i == j) continue;
            Pos a = candidates[i];
            Pos b = candidates[j];
            Pos side = b - a;
            Pos rotated = {-side[1], side[0]};
            if (has_candidate(a + rotated) && has_candidate(b + rotated)) {
                p2++;
                if (side[0] == 0 || side[1] == 0) p1++;
            }
        }
    }

    p1 /= 4;
    p2 /= 4;
}

fn bool has_candidate(Pos pos)
{
    foreach (candidate : candidates) {
        if (candidate[0] == pos[0] && candidate[1] == pos[1]) return true;
    }
    return false;
}

