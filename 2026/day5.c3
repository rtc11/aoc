import std::io;
import std::collections::set;
import std::collections::deque;
import std::time::clock;

int p1, p2;

alias Button = fn String(String num);

Button[] test = { &nine, &mul_nine, &div_two, &one_to_nine, &oct, &backspace };
Button[] input = { &one_to_nine, &mul_six, &six, &mul_nine, &oct, &three, &backspace, &zero_to_nine, &div_two};

fn String three(String num) => num == "0" ? "3" : string::tformat("%s3", num);
fn String six(String num) => num == "0" ? "6" : string::tformat("%s6", num);
fn String nine(String num) => num == "0" ? "9" : string::tformat("%s9", num);
fn String mul_nine(String num) => num == "0" ? "0" : string::tformat("%d", num.to_int()!! * 9);
fn String mul_six(String num) => num == "0" ? "0" : string::tformat("%d", num.to_int()!! * 6);
fn String div_two(String num) => num == "0" ? "0" : string::tformat("%d", num.to_int()!! / 2);
fn String one_to_nine(String num) => num.treplace("1", "9");
fn String zero_to_nine(String num) => num.treplace("0", "9");
fn String oct(String num) => string::tformat("%o", num.to_ulong(10)!!);
fn String backspace(String num) => (num == "0" || num.len == 1) ? "0" : string::tformat("%s", num[..^2]);

fn void main()
{
    Clock c = clock::now();
    part1(input);
    NanoDuration t1 = c.mark();
    part2(input);
    NanoDuration t2 = c.mark();
    log::info("part1 %d %s", p1, t1);
    log::info("part2 %d %s", p2, t2);
}

fn void part1(Button[] buttons)
{
    HashSet{int} nums;
    nums.tinit();
    for(int i; i < buttons.len; i++) {
        String a = buttons[i]("0");
        for(int j; j<buttons.len; j++) {
            String b = buttons[j](a);
            for (int k; k<buttons.len; k++) {
                String c = buttons[k](b);
                nums.add(c.to_int()!!);
            }
        }
    }
    nums.@each(; int n) { p1 += n; };
}

fn void part2(Button[] buttons)
{
    Deque{int} queue;
    queue.tinit();
    HashSet{int} seen;
    seen.tinit();
    seen.add(0);
    queue.push(0);

    while (!queue.is_empty()) {
        int current = queue.pop_first()!!;
        String num = string::tformat("%d", current);
        foreach (button : buttons) {
            String result = button(num);
            if (result.len > 4) continue;
            int value = result.to_int()!!;
            if (seen.add(value)) {
                queue.push(value);
                p2 += value;
            }
        }
    }
}
