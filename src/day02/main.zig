const std = @import("std");
const util = @import("util");

const example_raw = @embedFile("./example.txt");
const input_raw = @embedFile("./input.txt");
// drop final empty line
const example = example_raw[0 .. example_raw.len - 1];
const input = input_raw[0 .. input_raw.len - 1];

const Colour = enum(i64) {
    r = 0,
    o = 1,
    y = 2,
    g = 3,
    b = 4,
    v = 5,
};

fn part1(data: []const u8) !i64 {
    var pos: i64 = 0;
    for (data) |char| {
        const col = try colourFromChar(char);
        const move = distanceToNext(col, pos);
        pos += move;
    }
    return pos;
}

fn part2(allocator: std.mem.Allocator, data_in: []const u8) !i64 {
    var data = try allocator.alloc(u8, data_in.len);
    const dataHandle = data; // needed because swapRemove mutates the slice so the debug build memory check will whinge loudly unless we free this slice like this
    defer allocator.free(dataHandle);
    @memcpy(data, data_in[0..data_in.len]);
    var pos: i64 = 0;
    while (data.len > 0) {
        var best_move_idx: usize = 0;
        var best_move: i64 = -1;
        for (data, 0..) |char, i| {
            const col = try colourFromChar(char);
            const move = distanceToNext(col, pos);
            if (move > best_move) {
                best_move = move;
                best_move_idx = i;
            }
            if (move == 6) {
                break;
            }
        }
        pos += best_move;
        util.swapRemove(u8, best_move_idx, &data);
    }
    return pos;
}

fn colourFromChar(c: u8) !Colour {
    return switch (c) {
        'r' => .r,
        'o' => .o,
        'y' => .y,
        'g' => .g,
        'b' => .b,
        'v' => .v,
        else => error.InvalidInput,
    };
}

fn distanceToNext(col: Colour, pos: i64) i64 {
    return 6 - @mod(pos - @backingInt(col), 6);
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const use_example = try util.useExample(init);
    const data = if (use_example) example else input;

    try util.reportResults(
        init.io,
        try part1(data),
        try part2(allocator, data),
    );
}

test "part 1 example" {
    try std.testing.expectEqual(@as(i64, 16), try part1(example));
}

test "part 2 example" {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    const allocator = gpa.allocator();
    try std.testing.expectEqual(@as(i64, 25), try part2(allocator, example));
}
