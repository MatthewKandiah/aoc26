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
