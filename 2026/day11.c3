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

fn long run_program(String input, long acc) {
    foreach (row : input.tsplit("\n", skip_empty: true)) {
        Parser parser = { .tokens = row.trim().tsplit(" ", skip_empty: true) };
        Statement statement = parser.parse_statement();
        if (statement.condition == null || statement.condition.eval(acc) != 0) {
            acc = statement.value.eval(acc);
        }
    }
    return acc;
}

fn long part1() {
    String input = (String) file::load(tmem, "input.txt")!!;
    return run_program(input, 2026);
}



fn sz part2() {
    return 0;
}

fn void main() => @pool() {
    Clock c = clock::now();
    log::info("- Part1: %s - %s", part1(), c.mark());
    log::info("- Part2: %s - %s", part2(), c.mark());
}

