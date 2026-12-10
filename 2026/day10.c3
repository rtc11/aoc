import std::io;
import std::collections::list;
import std::collections::map;
import std::collections::deque;
import std::collections::priorityqueue;
import std::time::clock;

alias Pos = int[<2>];
alias Map = List{Tile};
alias Robots = List{sz};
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
    sz[4] neighbors;
    int shelter_steps;
}
struct Route {
    Tile* tile;
    int steps;
}
struct State {
    Robots robots;
    int steps;
    int estimate;
}
enum Dir : int (Pos offset) {
    N {{-1, 0}},
    E {{0, 1}},
    S {{1, 0}},
    W {{0, -1}}
}

fn bool State.less(&self, State other) {
    return self.estimate < other.estimate ||
        (self.estimate == other.estimate && self.steps > other.steps);
}
fn Pos Pos.move(self, Dir dir) => self + dir.offset;

fn sz part1() {
    String input = (String) file::load(tmem, "input.txt")!!;
    String[] boards = input.tsplit("\n\n", skip_empty:true);
    List{Map} maps;
    foreach(board: boards) {
        maps.push(load_map(board.tsplit("\n", skip_empty:true)));
    }
    sz total = 1;
    foreach(map: maps) {
        List{Tile*} robots;
        foreach (sz i, &tile : map) {
            if (tile.kind != ROBOT) continue;
            robots.push(tile);
            Robots single;
            single.push(i);
            map.bfs(single);
        }
        List{Tile*} used;
        sz steps = smallest_sum(robots.array_view(), &used);
        if (steps == int::max) return int::max;
        io::printfn("Minimum steps: %s", steps);
        total *= steps;
    }
    return total;
}

fn sz part2() {
    String input = (String) file::load(tmem, "input.txt")!!;
    String[] boards = input.tsplit("\n\n", skip_empty:true);
    sz total = 1;
    foreach (board : boards) {
        Map map = load_map(board.tsplit("\n", skip_empty:true));
        Robots robots;
        foreach (sz i, tile : map) {
            if (tile.kind == ROBOT) robots.push(i);
        }
        int steps = map.bfs(robots);
        if (steps == int::max) return int::max;
        io::printfn("Synchronized steps: %s", steps);
        total *= steps;
    }
    return total;
}

fn int Map.bfs(&self, Robots robots) {
    if (robots.len() == 0) return 0;
    bool single = robots.len() == 1;
    Tile* robot = &self.[robots[0]];
    if (single) robot.routes.clear();
    sz shelters;
    foreach (&tile : *self) {
        if (tile.kind != SHELTER) continue;
        shelters++;
        if (single) robot.routes.push({tile, int::max});
    }
    if (robots.len() > shelters) return int::max;

    int best = int::max;
    PriorityQueue{State} queue;
    queue.tinit();
    HashMap{String, int} visited;
    queue.push({robots, 0, single ? 0 : self.estimate(robots)});
    visited.set(string::tformat("%s", robots.array_view()), 0);
    while (!queue.is_empty()) {
        State current = queue.pop()!!;
        String current_key = string::tformat("%s", current.robots.array_view());
        if (current.steps != visited.get(current_key)!!) continue;
        if (single) {
            Tile* tile = &self.[current.robots[0]];
            if (tile.kind == SHELTER) {
                foreach (&route : robot.routes) {
                    if (route.tile == tile) route.steps = current.steps;
                }
                if (best == int::max) best = current.steps;
            }
        } else if (self.all_sheltered(current.robots)) {
            return current.steps;
        }
        foreach (dir : Dir::values) {
            Robots next = self.move_robots(current.robots, dir);
            String key = string::tformat("%s", next.array_view());
            int steps = current.steps + 1;
            int previous = visited.get(key) ?? int::max;
            if (steps >= previous) continue;
            int estimate = single ? 0 : self.estimate(next);
            if (estimate == int::max) continue;
            visited.set(key, steps);
            queue.push({next, steps, steps + estimate});
        }
    }
    return best;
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
    map.prepare();
    return map;
}

fn void Map.prepare(&self) {
    Deque{sz} queue;
    queue.tinit();
    foreach (sz i, &tile : *self) {
        tile.shelter_steps = int::max;
        foreach (dir : Dir::values) {
            sz next = self.index_at(tile.pos.move(dir));
            if (next < 0 || self.[next].kind == CRYSTAL) next = i;
            tile.neighbors[(int)dir] = next;
        }
        if (tile.kind == SHELTER) {
            tile.shelter_steps = 0;
            queue.push(i);
        }
    }
    while (!queue.is_empty()) {
        sz current = queue.pop_first()!!;
        foreach (next : self.[current].neighbors) {
            if (self.[next].shelter_steps != int::max) continue;
            self.[next].shelter_steps = self.[current].shelter_steps + 1;
            queue.push(next);
        }
    }
}

fn int Map.estimate(&self, Robots robots) {
    int remaining;
    foreach (robot : robots) {
        if (self.[robot].shelter_steps > remaining) remaining = self.[robot].shelter_steps;
    }
    return remaining;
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

fn sz Map.index_at(&self, Pos pos) {
    foreach (sz i, tile : *self) {
        if (tile.pos[0] == pos[0] && tile.pos[1] == pos[1]) return i;
    }
    return -1;
}

fn Robots Map.move_robots(&self, Robots robots, Dir dir) {
    Robots next;
    foreach (robot : robots) {
        next.push(self.[robot].neighbors[(int)dir]);
    }
    bool blocked = true;
    while (blocked) {
        blocked = false;
        foreach (sz i, robot : robots) {
            if (next[i] == robot) continue;
            foreach (sz j, other : robots) {
                if (next[i] != other || next[j] != other) continue;
                next[i] = robot;
                blocked = true;
                break;
            }
        }
    }
    for (sz i = 1; i < next.len(); i++) {
        for (sz j = i; j > 0 && next[j] < next[j - 1]; j--) {
            sz tmp = next[j];
            next[j] = next[j - 1];
            next[j - 1] = tmp;
        }
    }
    return next;
}

fn bool Map.all_sheltered(&self, Robots robots) {
    foreach (robot : robots) {
        if (self.[robot].kind != SHELTER) return false;
    }
    return true;
}

fn void main() => @pool() {
    Clock c = clock::now();
    log::info("- Part1: %s - %s", part1(), c.mark());
    log::info("- Part2: %s - %s", part2(), c.mark());
}

