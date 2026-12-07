import std::io;
import std::collections::map;
import std::time::clock;

alias Pos = int[<2>];

struct Location {
    String label;
    Pos pos;
}
enum Kind { FROM, BETWEEN }
struct Instruction {
    String label;
    Pos relative;
    String relative_to;
    String second;
    Kind kind;
    bool visiting;
}
Pos p1, p2;
HashMap{String, Instruction} instructions;
HashMap{String, Location} locations;

fn void main() {
    String input = (String) file::load(tmem, "input.txt")!!;
    foreach(row: input.tsplit("\n", skip_empty:true)) parse(row);
    Clock c = clock::now();
    part1();
    NanoDuration t1 = c.mark();
    part2();
    NanoDuration t2 = c.mark();
    log::info("part1 %d,%d %s", p1[0], p1[1], t1);
    log::info("part2 %d,%d %s", p2[0], p2[1], t2);
}

fn void part1() {
    p1 = resolve("SHOVEL");
}

fn void part2() {
    // p2 = resolve("X"); // not working
}

fn void parse(String row) {
    if (row.contains("is at")) {
        String[] parts = row.tsplit(" is at ");
        String[] pos = parts[1].tsplit(",");
        locations[parts[0]] = {
            .label = parts[0],
            .pos = { pos[0].to_int()!!, pos[1].to_int()!! }
        };
    }
    else if (row.contains("is between")) {
        String[] parts = row.tsplit(" is between ");
        String[] labels = parts[1].tsplit(" and ");
        instructions[parts[0]] = {
            .label = parts[0],
            .relative_to = labels[0],
            .second = labels[1],
            .kind = BETWEEN,
        };
    }
    else if (row.contains(" is ")) {
        String[] parts = row.tsplit(" is ");
        String[] relative = parts[1].tsplit(" from ");
        String[] offset = relative[0].tsplit(",");
        instructions[parts[0]] = {
            .label = parts[0],
            .relative = { offset[0].to_int()!!, offset[1].to_int()!! },
            .relative_to = relative[1],
            .kind = FROM,
        };
    }
}

fn Pos resolve(String label) {
    if (locations.has_key(label)) return locations[label]!!.pos;
    Instruction instruction = instructions[label]!!;
    instruction.visiting = true;
    instructions[label] = instruction;
    Pos pos = resolve(instruction.relative_to);
    switch (instruction.kind) {
        case FROM: pos += instruction.relative;
        case BETWEEN: pos = (pos + resolve(instruction.second)) / 2;
    }
    locations[label] = { label, pos };
    instruction.visiting = false;
    instructions[label] = instruction;
    return pos;
}
