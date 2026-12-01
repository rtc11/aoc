import std::io, std::time::clock, std::collections;

const int ASSUMED_SHAPE_AREA = 7;
const int SHAPE_TYPES = 6;

alias Pos = int[<2>];
alias Shape = List{Pos};
alias Shapes = HashMap{int, Shape};

struct Region {
    int width;
    int height;
    int[6] quantities;
}

struct Puzzle {
    List{Region} regions;
    Shapes shapes;
}

fn void main() => @pool() {
    Clock c = clock::now();
    io::printfn("part1 %d %s", part1("input.txt"), c.mark());
    io::printfn("part2 %d %s", part2("test.txt"), c.mark());
}

fn usz part1(String file_name) {
    Puzzle puzzle = parse(file_name);
    int fits;

    foreach (region: puzzle.regions) {
        int avail_area = region.width * region.height;
        int presents;
        for (int j; j < SHAPE_TYPES; j++) {
            presents += region.quantities[j];
        }
        int req_area = presents * ASSUMED_SHAPE_AREA; 
        if (req_area < avail_area) fits++;
    }
    return fits;
}

fn usz part2(String file_name) => 0;

fn Puzzle parse(String file_name) {
    String input = (String) file::load(tmem, file_name)!!;
    String[] rows = input.tsplit("\n", skip_empty:true);
    Shapes shapes;
    List{Region} regions;
    int id;
    for (int i; i < 23; i += 4) {
        shapes[id++] = parse_shape(rows[i..i+3]);
    }
    foreach(row: rows[24..]) {
        regions.push(parse_region(row));
    }
    return { regions, shapes };
}

fn Region parse_region(String row) {
    String[] parts = row.tsplit(":");
    String[] area = parts[0].tsplit("x");
    Region region = { 
        .width = area[0].to_int()!!,
        .height = area[1].to_int()!!,
    };
    String[] quantities = parts[1].tsplit(" ", skip_empty:true);
    foreach(i, q : quantities) {
        region.quantities[i] = q.to_int()!!;
    }
    return region;
}

fn Shape parse_shape(String[] rows) {
    Shape shape;
    foreach(int i, row: rows[1..]) {
        foreach(int j, col: row) {
            if (col == '#') shape.push({i, j});
        }
    }
    return shape;
}

