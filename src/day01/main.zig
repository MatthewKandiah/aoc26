const std = @import("std");
const util = @import("util");

const example = @embedFile("example.txt");
const input = @embedFile("input.txt");

fn part1(allocator: std.mem.Allocator, data: []const u8) !i64 {
    var counts_map = std.AutoHashMap(i64, u64).init(allocator);
    defer counts_map.deinit();
    var it = util.lines(data);
    while (it.next()) |line| {
        if (line.len == 0) continue;
        const val = try util.parseInt(i64, line);
        const old = counts_map.get(val) orelse 0;
        try counts_map.put(val, old + 1);
    }
    var key_it = counts_map.keyIterator();
    var first: i64 = 0;
    var second: i64 = 0;
    var third: i64 = 0;
    while (key_it.next()) |key| {
        if (counts_map.get(key.*) orelse 0 > counts_map.get(first) orelse 0) {
            third = second;
            second = first;
            first = key.*;
        } else if (counts_map.get(key.*) orelse 0 > counts_map.get(second) orelse 0) {
            third = second;
            second = key.*;
        } else if (counts_map.get(key.*) orelse 0 > counts_map.get(third) orelse 0) {
            third = key.*;
        }
    }

    return first * second * third;
}

fn part2(allocator: std.mem.Allocator, data: []const u8) !i64 {
    var counts_map = std.AutoHashMap(i64, u64).init(allocator);
    defer counts_map.deinit();
    var it = util.lines(data);
    while (it.next()) |line| {
        if (line.len == 0) continue;
        const val = try util.parseInt(i64, line);
        const old = counts_map.get(val) orelse 0;
        try counts_map.put(val, old + 1);
    }
    var key_it = counts_map.keyIterator();
    const max = std.math.maxInt(i64);
    var first: i64 = max;
    var second: i64 = max;
    var third: i64 = max;
    while (key_it.next()) |key| {
        if (counts_map.get(key.*) orelse max < counts_map.get(first) orelse max) {
            third = second;
            second = first;
            first = key.*;
        } else if (counts_map.get(key.*) orelse max < counts_map.get(second) orelse max) {
            third = second;
            second = key.*;
        } else if (counts_map.get(key.*) orelse max < counts_map.get(third) orelse max) {
            third = key.*;
        }
    }

    return first * second * third;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);

    // TODO - extract use_example into util for reuse
    var use_example = false;
    for (args[1..]) |arg| {
        if (std.mem.eql(u8, arg, "example")) use_example = true;
    }
    const data = if (use_example) example else input;

    var buf: [256]u8 = undefined;
    var stdout: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    defer stdout.interface.flush() catch {};
    const w = &stdout.interface;

    try w.print("part 1: {d}\n", .{try part1(allocator, data)});
    try w.print("part 2: {d}\n", .{try part2(allocator, data)});
}

test "part 1 example" {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    const allocator = gpa.allocator();
    try std.testing.expectEqual(@as(i64, 186276), try part1(allocator, example));
}

test "part 2 example" {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    const allocator = gpa.allocator();
    try std.testing.expectEqual(@as(i64, 193050), try part2(allocator, example));
}
