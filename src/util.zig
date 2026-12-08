const std = @import("std");

pub fn lines(input: []const u8) LineIterator {
    return .{ .buf = input };
}

pub const LineIterator = struct {
    buf: []const u8,

    pub fn next(self: *LineIterator) ?[]const u8 {
        if (self.buf.len == 0) return null;
        const end = std.mem.indexOfScalar(u8, self.buf, '\n') orelse self.buf.len;
        var line = self.buf[0..end];
        self.buf = if (end < self.buf.len) self.buf[end + 1 ..] else self.buf[end..];
        if (line.len > 0 and line[line.len - 1] == '\r') line = line[0 .. line.len - 1];
        return line;
    }
};

pub fn parseInt(comptime T: type, s: []const u8) !T {
    return std.fmt.parseInt(T, std.mem.trim(u8, s, " \t\r\n"), 10);
}

pub fn useExample(init: std.process.Init) !bool {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    var use_example = false;
    for (args[1..]) |arg| {
        if (std.mem.eql(u8, arg, "example")) use_example = true;
    }
    return use_example;
}

pub fn reportResults(io: std.Io, res1: i64, res2: i64) !void {
    var buf: [256]u8 = undefined;
    var stdout: std.Io.File.Writer = .init(.stdout(), io, &buf);
    defer stdout.interface.flush() catch {};
    const w = &stdout.interface;

    try w.print(
        "part 1: {d}\n",
        .{res1},
    );
    try w.print(
        "part 2: {d}\n",
        .{res2},
    );
}

pub fn swapRemove(comptime T: type, i: usize, s: *[]T) void {
    if (i >= s.len) {
        return;
    }
    s.*[i] = s.*[s.len - 1];
    s.*.len -= 1;
}

test "swap remove does nothing if index out of bounds" {
    var arr = [_]u8{ 1, 2, 3 };
    var s: []u8 = &arr;
    swapRemove(u8, 10, &s);
    try std.testing.expectEqualSlices(u8, &.{ 1, 2, 3 }, s);
}

test "swap remove swaps removed index with last, then truncates slice" {
    var arr = [_]u8{ 1, 2, 3, 4, 5 };
    var s: []u8 = &arr;
    swapRemove(u8, 1, &s);
    try std.testing.expectEqual(arr.len - 1, s.len);
    try std.testing.expectEqualSlices(u8, &.{ 1, 5, 3, 4 }, s);
}

test "lines handles LF, CRLF and trailing newline" {
    var it = lines("a\r\nb\nc\n");
    try std.testing.expectEqualStrings("a", it.next().?);
    try std.testing.expectEqualStrings("b", it.next().?);
    try std.testing.expectEqualStrings("c", it.next().?);
    try std.testing.expect(it.next() == null);
}

test "lines yields blank lines" {
    var it = lines("a\n\nb");
    try std.testing.expectEqualStrings("a", it.next().?);
    try std.testing.expectEqualStrings("", it.next().?);
    try std.testing.expectEqualStrings("b", it.next().?);
    try std.testing.expect(it.next() == null);
}

test "parseInt trims whitespace" {
    try std.testing.expectEqual(@as(i64, -42), try parseInt(i64, "  -42 \r\n"));
}
