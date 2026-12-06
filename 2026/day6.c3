import std::io;
import std::collections::deque;
import std::collections::list;
import std::collections::map;
import std::collections::set;
import std::time::clock;

alias Pos = int[<2>];

struct Anchor {
    int id;
    Pos position;
}

struct Orientation {
    Pos x_axis;
    Pos y_axis;
    Pos offset;
}

int p1;
Pos p2;
HashMap{int, List{int}} lights;
Anchor[] anchors = {{1, {47, 30}}, {2, {29, 59}}, {3, {56, 35}}};

fn void main() {
    Clock c = clock::now();
    part1();
    NanoDuration t1 = c.mark();
    part2();
    NanoDuration t2 = c.mark();
    log::info("part1 %d %s", p1, t1);
    log::info("part2 %d,%d %s", p2[0], p2[1], t2);
}

fn void part1() {
    String input = (String) file::load(tmem, "input.txt")!!;
    String[] rows = input.tsplit("\n", skip_empty:true);

    foreach(row: rows) {
        String[] parts = row.tsplit("-");
        int id = parts[0].to_int()!!;
        foreach(light : parts[1].tsplit(",")) {
            int other = light.to_int()!!;
            (*lights.get_or_create_ref(id)).push(other);
            (*lights.get_or_create_ref(other)).push(id);
        }
    }
    int best = int::max;
    lights.@each(; int id, List{int} ls) {
        int dist = max_dist(id);
        if (dist < best) {
            best = dist;
            p1 = id;
        }
    };
}

fn int max_dist(int start) {
    Deque{int} queue;
    queue.tinit();
    HashSet{int} seen;
    seen.add(start);
    queue.push(start);
    int dist = -1;
    while(!queue.is_empty()) {
        dist++;
        int nodes_at_dist = (int)queue.len();
        for (int i; i < nodes_at_dist; i++) {
            int cur = queue.pop_first()!!;
            List{int} neighbours = lights.get(cur)!!;
            foreach(next: neighbours) {
                if (seen.add(next)) {
                    queue.push(next);
                }
            }
        }
    }
    return dist;
}

fn void part2() {
    HashMap{int, Pos} positions = calculate_positions();
    positions.align_to_anchors();
    p2 = positions.get(2026)!!;
}

fn HashMap{int, Pos} calculate_positions() {
    List{int} corners;
    lights.@each(; int id, List{int} neighbours) {
        if (neighbours.len() == 2) corners.push(id);
    };
    int origin_corner = corners[0];
    HashMap{int, int} origin_distances = distances_from(origin_corner);

    int opposite_corner = find_opposite_corner(corners, origin_corner, origin_distances);
    int horizontal_corner = choose_horizontal_corner(corners, origin_corner, opposite_corner);
    HashMap{int, int} horizontal_distances = distances_from(horizontal_corner);
    int horizontal_steps = origin_distances.get(horizontal_corner)!!;


    HashMap{int, Pos} positions;
    lights.@each(; int id, List{int} neighbours) {
        int origin_dist = origin_distances.get(id)!!;
        int horizontal_dist = horizontal_distances.get(id)!!;
        positions.set(id, position_from_corner_distances(origin_dist, horizontal_dist, horizontal_steps));
    };
    return positions;
}

fn int find_opposite_corner(List{int} corners, int origin_corner, HashMap{int, int} origin_distances) {
    int opposite = origin_corner;
    int farthest = -1;
    foreach (corner : corners) {
        int dist = origin_distances.get(corner)!!;
        if (dist > farthest) {
            farthest = dist;
            opposite = corner;
        }
    }
    return opposite;
}

fn int choose_horizontal_corner(List{int} corners, int origin_corner, int opposite_corner) {
    foreach (corner : corners) {
        if (corner != origin_corner && corner != opposite_corner) return corner;
    }
    unreachable("No horizontal corner found");
}

fn Pos position_from_corner_distances(int origin_dist, int horizontal_dist, int horizontal_steps) {
    int x = (origin_dist - horizontal_dist + horizontal_steps) / 2;
    int y = origin_dist - x;
    return {x, y};
}

fn void HashMap{int, Pos}.align_to_anchors(&self) {
    Pos origin = self.get(anchors[0].id)!!;
    Pos to_second = self.get(anchors[1].id)!! - origin;
    Pos to_third = self.get(anchors[2].id)!! - origin;
    Pos anchor_to_second = anchors[1].position - anchors[0].position;
    Pos anchor_to_third = anchors[2].position - anchors[0].position;
    int determinant = to_second[0] * to_third[1] - to_second[1] * to_third[0];
    Pos x_axis = (anchor_to_second * to_third[1] - anchor_to_third * to_second[1]) / determinant;
    Pos y_axis = (anchor_to_third * to_second[0] - anchor_to_second * to_third[0]) / determinant;
    Pos offset = anchors[0].position - x_axis * origin[0] - y_axis * origin[1];
    Orientation orient = {x_axis, y_axis, offset};
    lights.@each(; int id, List{int} neighbours) {
        Pos pos = self.get(id)!!;
        self.set(id, orient.transform(pos));
    };
}

fn Pos Orientation.transform(self, Pos pos) {
    return self.x_axis * pos[0] + self.y_axis * pos[1] + self.offset;
}

fn HashMap{int, int} distances_from(int start) {
    HashMap{int, int} result;
    Deque{int} queue;
    queue.tinit();
    result.set(start, 0);
    queue.push(start);

    int dist = -1;
    while (!queue.is_empty()) {
        dist++;
        int nodes_at_dist = (int)queue.len();
        for (int i; i < nodes_at_dist; i++) {
            int current = queue.pop_first()!!;
            List{int} neighbours = lights.get(current)!!;
            foreach (next : neighbours) {
                if (result.has_key(next)) continue;
                result.set(next, dist + 1);
                queue.push(next);
            }
        }
    }
    return result;
}
