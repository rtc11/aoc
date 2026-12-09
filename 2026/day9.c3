import std::io;
import std::time::clock;

const String INPUT_FILE = "input.txt";
const int SIZE = INPUT_FILE == "input.txt" ? 140: 6;
const String SHAPES = "|-F7LJ#";

alias Pos = int[<2>];

enum Dir : int (Pos offset) {
    N {{0, -1}},
    E {{1, 0}},
    S {{0, 1}},
    W {{-1, 0}}
}

struct Tile {
    bool[7] possible;
}

Tile[SIZE][SIZE] tiles;
char[SIZE][SIZE] map;

fn Dir Dir.opposite(self) {
    switch (self) {
        case N: return S;
        case E: return W;
        case S: return N;
        case W: return E;
    }
}

fn bool char.connects(self, Dir dir) {
    switch (dir) {
        case N: return self == '|' || self == 'L' || self == 'J';
        case E: return self == '-' || self == 'F' || self == 'L';
        case S: return self == '|' || self == 'F' || self == '7';
        case W: return self == '-' || self == '7' || self == 'J';
    }
}

fn long char.print_time(self) {
    switch (self) {
        case '|': return 2;
        case '-': return 3;
        case 'F': return 5;
        case '7': return 7;
        case 'L': return 11;
        case 'J': return 13;
        default: return 0;
    }
}

fn bool Pos.in_bounds(self) {
    return self[0] >= 0 && self[0] < SIZE && self[1] >= 0 && self[1] < SIZE;
}

fn bool Tile.supports(self, Dir direction, bool connection) {
    foreach (int i, shape : SHAPES) {
        if (self.possible[i] && shape.connects(direction) == connection) return true;
    }
    return false;
}

fn char Tile.resolved(self) {
    char result = '.';
    foreach (int i, shape : SHAPES) {
        if (!self.possible[i]) continue;
        if (result != '.') return '.';
        result = shape;
    }
    return result;
}

fn bool fits(Pos pos, char shape) {
    foreach (dir : Dir::values) {
        bool connection = shape.connects(dir);
        Pos neighbor = pos + dir.offset;
        if (!neighbor.in_bounds()) {
            if (connection) return false;
            continue;
        }
        Dir opposite = dir.opposite();
        if (!tiles[neighbor[1]][neighbor[0]].supports(opposite, connection)) return false;
    }
    return true;
}

fn void load_map(String[] rows) {
    foreach (int y, row : rows) {
        foreach (int x, ch : row) {
            map[y][x] = ch;
            foreach (int i, shape : SHAPES) {
                tiles[y][x].possible[i] = ch == shape || (ch == '.' && shape != '#');
            }
        }
    }
}

fn void deduce() {
    while (true) {
        bool changed;
        foreach (int y, row : map) {
            foreach (int x, ch : row) {
                foreach (int i, shape : SHAPES) {
                    if (!tiles[y][x].possible[i] || fits({x, y}, shape)) continue;
                    tiles[y][x].possible[i] = false;
                    changed = true;
                }
                map[y][x] = tiles[y][x].resolved();
            }
        }
        if (!changed) break;
    }
}
fn long solve(String[] rows) {
    load_map(rows);
    deduce();
    long total;
    foreach (long y, row : map) {
        foreach (long x, ch : row) {
            total += ch.print_time() * (1 + y + 1000 * x);
        }
    }
    return total;
}

fn long part1() {
    String input = (String) file::load(tmem, INPUT_FILE)!!;
    String[] rows = input.tsplit("\n", skip_empty:true);
    return solve(rows);
}

fn int part2() {
    String input = (String) file::load(tmem, INPUT_FILE)!!;
    String[] rows = input.tsplit("\n", skip_empty:true);
    return 0;
}

fn void main() => @pool() {
    Clock c = clock::now();
    log::info("- Part1: %s - %s", part1(), c.mark());
    log::info("- Part2: %s - %s", part2(), c.mark());
}

