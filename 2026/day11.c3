import std::io;
import std::time::clock;

enum ExprKind { INTEGER, VARIABLE, BINARY }

struct Expr
{
    ExprKind kind;
    long value;
    String name;
    String op;
    Expr* left;
    Expr* right;
}

struct Statement
{
    String target;
    Expr* value;
    Expr* condition;
}

struct Parser
{
    String[] tokens;
    usz pos;
}

fn String Parser.peek(&self) {
    return self.pos < self.tokens.len ? self.tokens[self.pos] : "";
}

fn String Parser.take(&self) {
    return self.tokens[self.pos++];
}

fn void Parser.expect(&self, String token) {
    String actual = self.take();
}

fn int operator_precedence(String op) {
    switch (op) {
        case "<": case ">": return 10;
        case "+": case "-": return 20;
        default: return -1;
    }
}

fn Expr* Parser.parse_expr(&self, int min_precedence = 0) {
    String token = self.take();
    Expr* left = mem::tnew(Expr);
    if (token == "acc") {
        *left = { .kind = VARIABLE, .name = token };
    } else {
        *left = { .kind = INTEGER, .value = string::to_integer{long}(token)!! };
    }

    while (true) {
        String op = self.peek();
        int precedence = operator_precedence(op);
        if (precedence < min_precedence) break;
        self.take();
        Expr* right = self.parse_expr(precedence + 1);
        Expr* expression = mem::tnew(Expr);
        *expression = { .kind = BINARY, .op = op, .left = left, .right = right };
        left = expression;
    }
    return left;
}

fn Statement Parser.parse_statement(&self) {
    String target = self.take();
    self.expect("=");
    Expr* value = self.parse_expr();
    Expr* condition = null;
    if (self.peek() == "if") {
        self.take();
        condition = self.parse_expr();
    }
    return { target, value, condition };
}

fn long Expr.eval(&self, long acc) {
    switch (self.kind) {
        case INTEGER: return self.value;
        case VARIABLE: return acc;
        case BINARY:
            long left = self.left.eval(acc);
            long right = self.right.eval(acc);
            switch (self.op) {
                case "+": return left + right;
                case "-": return left - right;
                case "<": return left < right ? 1 : 0;
                case ">": return left > right ? 1 : 0;
                default: unreachable("Unknown operator");
            }
    }
}

fn Statement[] parse_program(String input) {
    String[] rows = input.tsplit("\n", skip_empty: true);
    Statement[] program = mem::talloc_array(Statement, rows.len);
    foreach (i, row : rows) {
        Parser parser = { .tokens = row.trim().tsplit(" ", skip_empty: true) };
        program[i] = parser.parse_statement();
    }
    return program;
}

fn long program_find_id(Statement[] program, long acc) {
    foreach (statement : program) {
        if (statement.condition == null || statement.condition.eval(acc) != 0) {
            acc = statement.value.eval(acc);
        }
    }
    return acc;
}

fn long program_id_bounds(Statement[] program) {
    long sum;
    foreach (statement : program) {
        Expr* expression = statement.value;
        Expr* constant = expression.left.kind == INTEGER ? expression.left : expression.right;
        long value = constant.value;
        sum += value < 0 ? -value : value;
    }
    return sum;
}

fn long part1() {
    String input = (String) file::load(tmem, "input.txt")!!;
    Statement[] program = parse_program(input);
    return program_find_id(program, 2026);
}

fn sz part2() {
    // input.txt has 197368351470403 bounds, need a different strat
    String input = (String) file::load(tmem, "test.txt")!!;
    Statement[] program = parse_program(input);
    long bounds = program_id_bounds(program);
    io::printfn("bounds: %d", bounds);
    sz count;
    for(long i = -bounds; i<bounds; i++) {
        long id = program_find_id(program, i);
        if (id == 2026) count++;
    }
    return count;
}

fn void main() => @pool() {
    Clock c = clock::now();
    log::info("- Part1: %s - %s", part1(), c.mark());
    log::info("- Part2: %s - %s", part2(), c.mark());
}

