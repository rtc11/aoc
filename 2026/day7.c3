import std::io;
import std::collections::list;
import std::collections::map;
import std::time::clock;

alias Pos = int[<2>];
fn sz? Pos.to_format(&self, Formatter *f) @dynamic => f.printf("%s,%s", self.[0], self.[1]);

struct Location {
    String label;
    Pos pos;
}
struct Instruction {
    String label;
    String relative_to;
    String second;
}

HashMap{String, Location} locations;
List{Instruction} midpoints;
bool changed;

fn void main() => @pool() {
    Clock c = clock::now();
    String input = (String) file::load(tmem, "input.txt")!!;
    foreach(row: input.tsplit("\n", skip_empty:true)) parse(row);
    log::info("- Part1: %s - %s", resolve("SHOVEL"), c.mark());
    log::info("- Part2: %s - %s", resolve("X"), c.mark());
}

fn void parse(String row) {
    if (row.contains("is at")) {
        String[] parts = row.tsplit(" is at ");
        String[] pos = parts[1].tsplit(",");
        connect(parts[0], "0,0", { pos[0].to_int()!!, pos[1].to_int()!! });
    }
    else if (row.contains("is between")) {
        String[] parts = row.tsplit(" is between ");
        String[] labels = parts[1].tsplit(" and ");
        Instruction instruction = {
            .label = parts[0],
            .relative_to = labels[0],
            .second = labels[1],
        };
        find(parts[0]);
        find(labels[0]);
        find(labels[1]);
        midpoints.push(instruction);
    }
    else if (row.contains(" is ")) {
        String[] parts = row.tsplit(" is ");
        String[] relative = parts[1].tsplit(" from ");
        String[] offset = relative[0].tsplit(",");
        connect(parts[0], relative[1], { offset[0].to_int()!!, offset[1].to_int()!! });
    }
}

fn Location find(String label) {
    if (!locations.has_key(label)) locations[label] = { label, {0, 0} };
    Location location = locations[label]!!;
    if (location.label == label) return location;
    Location parent = find(location.label);
    location.label = parent.label;
    location.pos += parent.pos;
    locations[label] = location;
    return location;
}

fn Pos? difference(String first, String second) {
    Location a = find(first);
    Location b = find(second);
    if (a.label != b.label) return NOT_FOUND~;
    return a.pos - b.pos;
}

fn void connect(String first, String second, Pos offset) {
    Location a = find(first);
    Location b = find(second);
    if (a.label == b.label) return;
    locations[a.label] = { b.label, offset - a.pos + b.pos };
    changed = true;
}

fn void? connect_endpoint(String middle, String first, String second) @maydiscard {
    Pos offset = difference(middle, first)!;
    connect(second, first, offset * 2);
}

fn void? connect_midpoint(Instruction instruction) @maydiscard {
    Pos endpoints = difference(instruction.relative_to, instruction.second)!;
    Pos offset = endpoints / 2;
    connect(instruction.label, instruction.second, offset);
}

fn void follow(Instruction instruction) {
    connect_endpoint(instruction.label, instruction.relative_to, instruction.second);
    connect_endpoint(instruction.label, instruction.second, instruction.relative_to);
    connect_midpoint(instruction);
}

fn void? connect_midpoints(Instruction a, Instruction b) @maydiscard {
    Pos first = difference(a.relative_to, b.relative_to)!;
    Pos second = difference(a.second, b.second)!;
    Pos middle = (first + second) / 2;
    connect(a.label, b.label, middle);
}

fn void? connect_first_endpoints(Instruction a, Instruction b) @maydiscard {
    Pos middle = difference(a.label, b.label)!;
    Pos second = difference(a.second, b.second)!;
    connect(a.relative_to, b.relative_to, middle * 2 - second);
}

fn void? connect_second_endpoints(Instruction a, Instruction b) @maydiscard {
    Pos middle = difference(a.label, b.label)!;
    Pos first = difference(a.relative_to, b.relative_to)!;
    connect(a.second, b.second, middle * 2 - first);
}

fn void compare(Instruction a, Instruction b) {
    connect_first_endpoints(a, b);
    connect_second_endpoints(a, b);
    connect_midpoints(a, b);
}

fn Pos resolve(String label) {
    while (true) {
        changed = false;
        foreach (instruction : midpoints) {
            follow(instruction);
        }
        foreach (int i, a : midpoints) {
            for (int j = i + 1; j < midpoints.len(); j++) {
                Instruction b = midpoints[j];
                compare(a, b);
                String first = b.relative_to;
                b.relative_to = b.second;
                b.second = first;
                compare(a, b);
            }
        }
        if (!changed) break;
    }
    return difference(label, "0,0")!!;
}
