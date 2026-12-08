import std::io;
import std::time::clock;

fn void main() => @pool() {
    Clock c = clock::now();
    log::info("- Part1: %s - %s", part1(), c.mark());
    log::info("- Part2: %s - %s", part2(), c.mark());
}

fn String part1() {
    String input = (String) file::load(tmem, "input.txt")!!;
    String[] rows = input.tsplit("\n", skip_empty:true);
    String seed = rows[0].tsplit(": ")[1];
    int start = rows[1].tsplit(": ")[1].to_int()!!;
    int length = rows[2].tsplit(": ")[1].to_int()!!;
    int step = 1;
    DString s = dstring::temp(seed);
    while(s.len() < (long) start-1 + length) {
        String part = s.str_view()[step-1:step].tcopy();
        for(int i = step-1; i >= 0; i--) {
            s.append_char(part[i]);
        }
        step++;
    }
    return s.str_view()[start-1:length];
}

fn String part2() {
    String input = (String) file::load(tmem, "input.txt")!!;
    String[] rows = input.tsplit("\n", skip_empty:true);
    String seed = rows[0].tsplit(": ")[1];
    sz start = string::to_integer{sz}(rows[1].tsplit(": ")[1])!! + 100000000000000;
    sz length = string::to_integer{sz}(rows[2].tsplit(": ")[1])!!;
    DString pwd = dstring::temp("");
    for (sz i; i < length; i++) {
        pwd.append_char(seed.calculate_char_at(start - 1 + i));
    }
    return pwd.str_view();
}

fn sz len_after_step(sz seed_len, sz step) {
    return seed_len+ step * (step + 1) / 2;
}

// how far does this step reach (find upper bound for binary-search)
fn sz step_reaching(sz seed_len, sz pos) {
    sz last_step = 1;
    while (len_after_step(seed_len, last_step) <= pos) {
        last_step *= 2;
    }
    return last_step;
}

// what step produced position
// binary search (high, low, pivot = steps)
fn sz step_that_added(sz seed_len, sz pos) {
    sz high = step_reaching(seed_len, pos);
    sz low = 1;
    while (low < high) {
        sz pivot = low + (high - low) / 2;
        if (len_after_step(seed_len, pivot) <= pos) {
            low = pivot + 1;
        } else {
            high = pivot;
        }
    }
    return low;
}

// where was it copied from? backtrack one jump
fn sz copied_from(sz seed_len, sz pos) {
    sz step = step_that_added(seed_len, pos);
    sz copy_start = len_after_step(seed_len, step - 1);
    sz offset_in_copy = pos - copy_start;
    sz source_start = step - 1;
    sz source_end = source_start + step - 1;
    return source_end - offset_in_copy;
}

fn char String.calculate_char_at(self, sz pos) {
    while (pos >= self.len) {
        pos = copied_from(self.len, pos);
    }
    return self[pos];
}
