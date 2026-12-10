import std::io;
import std::collections::list;
import std::time::clock;

alias Pos = int[<2>];
alias Map = List{Tile};
enum Kind {
    PATH,
    CRYSTAL,
    ROBOT,
    SHELTER,
}
struct Tile {
    Pos pos;
    Kind kind;
    List{Route} routes;
}
struct Route {
    Tile* tile;
    int steps;
}
enum Dir : int (Pos offset) {
    N {{-1, 0}},
    E {{0, 1}},
    S {{1, 0}},
    W {{0, -1}}
}

fn Pos Pos.move(self, Dir dir) => self + dir.offset;

fn Tile* Map.tile_at(&self, Pos pos) {
    foreach (&tile : *self) {
        if (tile.pos[0] == pos[0] && tile.pos[1] == pos[1]) return tile;
    }
    return null;
}

fn Map load_map(String[] rows) {
    Map map;
    foreach (int x, row : rows) {
        foreach (int y, ch : row) {
            switch (ch) {
                case '.': map.push({.pos = {x,y}, .kind = PATH});
                case '#': map.push({.pos = {x,y}, .kind = CRYSTAL});
                case '@': map.push({.pos = {x,y}, .kind = ROBOT});
                case 'S': map.push({.pos = {x,y}, .kind = SHELTER});
                default: io::printfn("unmapped tile: %s", ch);
            }
        }
    }
    return map;
}

fn sz smallest_sum(Tile*[] robots, List{Tile*}* used) {
    if (robots.len == 0) return 0;
    sz best = int::max;
    foreach (route : robots[0].routes) {
        if (route.steps == int::max || used.contains(route.tile)) continue;
        used.push(route.tile);
        sz remaining = smallest_sum(robots[1..], used);
        used.pop()!!;
        if (remaining == int::max) continue;
        sz total = route.steps + remaining;
        if (total < best) best = total;
    }
    return best;
}

fn void Map.bfs(&self, Tile* robot, Tile*[] shelters) {
    robot.routes.clear();
    foreach (shelter : shelters) robot.routes.push({shelter, int::max});

    List{Route} queue;
    List{Tile*} visited;
    queue.push({robot, 0});
    visited.push(robot);
    while (queue.len()) {
        Route current = queue.pop_first()!!;
        if (current.tile.kind == SHELTER) {
            foreach (&route : robot.routes) {
                if (route.tile == current.tile) route.steps = current.steps;
            }
        }
        foreach (dir : Dir::values) {
            Tile* next = self.tile_at(current.tile.pos.move(dir));
            if (!next || next.kind == CRYSTAL || visited.contains(next)) continue;
            visited.push(next);
            queue.push({next, current.steps + 1});
        }
    }
}

fn sz part1() {
    String input = (String) file::load(tmem, "input.txt")!!;
    String[] boards = input.tsplit("\n\n", skip_empty:true);
    List{Map} maps;
    foreach(board: boards) {
        maps.push(load_map(board.tsplit("\n", skip_empty:true)));
    }
    sz total = 1;
    foreach(map: maps) {
        List{Tile*} robots, shelters;
        foreach (&tile : map) {
            if (tile.kind == ROBOT) robots.push(tile);
            if (tile.kind == SHELTER) shelters.push(tile);
        }
        foreach (robot : robots) map.bfs(robot, shelters.array_view());
        List{Tile*} used;
        sz steps = smallest_sum(robots.array_view(), &used);
        if (steps == int::max) return int::max;
        io::printfn("Minimum steps: %s", steps);
        total *= steps;
    }
    return total;
}

fn int part2() {
    String input = (String) file::load(tmem, "test.txt")!!;
    String[] boards = input.tsplit("\n\n", skip_empty:true);
    return 0;
}

fn void main() => @pool() {
    Clock c = clock::now();
    log::info("- Part1: %s - %s", part1(), c.mark());
    log::info("- Part2: %s - %s", part2(), c.mark());
}

