const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const util = b.createModule(.{
        .root_source_file = b.path("src/util.zig"),
        .target = target,
        .optimize = optimize,
    });

    const test_step = b.step("test", "Run all tests");
    const util_tests = b.addTest(.{ .root_module = util });
    test_step.dependOn(&b.addRunArtifact(util_tests).step);

    b.dependOnDirectoryContents(b.path("src"));

    var src_dir = try std.Io.Dir.cwd().openDir(b.graph.io, "src", .{ .iterate = true });
    defer src_dir.close(b.graph.io);

    var days: std.ArrayList([]const u8) = .empty;
    var it = src_dir.iterate();
    while (try it.next(b.graph.io)) |entry| {
        if (entry.kind == .directory and std.mem.startsWith(u8, entry.name, "day")) {
            try days.append(b.allocator, entry.name);
        }
    }
    std.mem.sort([]const u8, days.items, {}, struct {
        fn lt(_: void, lhs: []const u8, rhs: []const u8) bool {
            return std.mem.order(u8, lhs, rhs) == .lt;
        }
    }.lt);

    for (days.items) |day| {
        const exe = b.addExecutable(.{
            .name = day,
            .root_module = b.createModule(.{
                .root_source_file = b.path(b.fmt("src/{s}/main.zig", .{day})),
                .target = target,
                .optimize = optimize,
                .imports = &.{.{ .name = "util", .module = util }},
            }),
        });
        b.installArtifact(exe);

        const run = b.addRunArtifact(exe);
        run.step.dependOn(b.getInstallStep());
        run.addPassthruArgs();
        const run_step = b.step(day, b.fmt("Run {s} (-- example for sample data)", .{day}));
        run_step.dependOn(&run.step);

        const day_tests = b.addTest(.{ .root_module = exe.root_module });
        test_step.dependOn(&b.addRunArtifact(day_tests).step);
    }
}
