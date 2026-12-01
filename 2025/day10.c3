import std::io;
import std::time::clock;
import std::collections::list;
import std::collections::map;
import std::collections::pair;
import std::collections::bitset;
import std::sort;
import std::math;

macro mod(num, m) => (num % m + m) % m;
fn int char.to_int(&self) => *self - '0';

alias Input = Pair{List{int}, List{int}};

struct Machine { 
    int lights;
    List{usz} buttons; 
    List{int} joltages; 
}

fn void main() => @pool() {
    Clock c = clock::now();
    String input = (String) file::load(tmem, "test.txt")!!;
    String[] lines = input.tsplit("\n", skip_empty:true);
    Input in = parse(lines);
    io::printfn("part1 %d %s", part1(&in)!!, c.mark());
    io::printfn("part2 %d %s", part2(&in)!!, c.mark());
}

fn Input parse(String[] lines)
{
    List{int} lights;
    List{int} joltages;
    foreach(line : lines) {
        Machine m = parse_machine(line)!!;
        lights.push(configure_lights(&m));
        joltages.push(configure_joltages(&m));
    }
    return {lights, joltages};
}

fn usz? part1(Input* input)
{
    usz p1;
    foreach (light: input.first) {
        p1 += light;
    }
    return + p1;
}

fn usz? part2(Input* input)
{
    usz p2;
    foreach (joltage: input.second) {
        p2 += joltage;
    }
    return + p2;
}

fn Machine? parse_machine(String line)
{
    Machine m;
    String[] parts = line.tsplit(" ");
    foreach(part : parts) {
        switch {
            case part[0] == '[':
                foreach(i, light : part[1..^2]) {
                    if (light != '#') continue;
                    m.lights |= (1 << i);
                }
            case part[0] == '(':
                int button_mask;
                foreach(i, button : part[1..^2].tsplit(",")) {
                    button_mask |= (1 << button.to_int()!);
                }
                m.buttons.push(button_mask);
            case part[0] == '{':
                foreach(jolt : part[1..^2].tsplit(",")) {
                    m.joltages.push(jolt.to_int()!);
                }
        }
    }
    io::printfn("parsed %s: lights:%s, buttons:%s jolts:%s", line, m.lights, m.buttons, m.joltages);
    return m;
}

int res;
Machine* m;

fn int configure_lights(Machine* machine)
{
    m = machine;
    int limit = 1 << m.buttons.len(); // 2^N
    int set;
    while(true) {
        set++;
        int n = (1 << set) -1;
        while (n < limit) {
            res = 0;
            iter_set_bits(n, fn void(int i){
                res ^= (int)m.buttons[i];
            });
            if (m.lights == res) return set;
            n = next_same_bits(n);
        }
        if (set > m.buttons.len()) return -1;
    }
}

alias IterSetBitsFn = fn void(int);

fn void iter_set_bits(int n, IterSetBitsFn callback)
{
    int current_mask = n;
    int i;
    while (current_mask > 0) {
        if (current_mask & 1) callback(i);
        current_mask >>= 1;
        i++;
    }
}

fn int next_same_bits(int n)
{
    int smallest_bit, ripple, new_n;
    smallest_bit = n & -n;
    ripple = n + smallest_bit;
    new_n = ripple ^ n;
    new_n = (new_n >> 2) / smallest_bit;
    return ripple | new_n;
}
