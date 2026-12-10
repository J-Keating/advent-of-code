//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const util = @import("../util/root.zig");
const ConnectionMap: type = std.AutoHashMap(i32, std.ArrayList(i32));

fn addConnection(gpa: std.mem.Allocator, map: *ConnectionMap, first: i32, second: i32) !void {
    const entry = try map.getOrPut(first);
    if (!entry.found_existing) {
        entry.value_ptr.* = .empty;
    }
    try entry.value_ptr.append(gpa, second);
}

pub fn part1(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
    const contents, const lines = try util.loadStringArrayFromFile(io, gpa, file_path);
    defer gpa.free(contents);
    defer gpa.free(lines);

    var map = ConnectionMap.init(gpa);
    defer {
        var values = map.valueIterator();
        while (values.next()) |list| {
            list.deinit(gpa);
        }
        map.deinit();
    }
    for (lines) |line| {
        std.debug.print("{s}\n", .{line});
        var split = std.mem.tokenizeAny(u8, line, "-,");
        const first = try std.fmt.parseInt(i32, split.next().?, 10);
        while (split.next()) |token| {
            //std.debug.print("{s} -> {s}    {s} -> {s}\n", .{ first, token, token, first });
            const second = try std.fmt.parseInt(i32, token, 10);
            try addConnection(gpa, &map, first, second);
            try addConnection(gpa, &map, second, first);
        }
    }
    var it = map.iterator();
    while (it.next()) |entry| {
        std.debug.print("{} -> {}\n", .{ entry.key_ptr.*, entry.value_ptr.* });
    }
    std.debug.print("Part1: {s}\n", .{lines[0]});
}

pub fn part2(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
    const contents, const lines = try util.loadStringArrayFromFile(io, gpa, file_path);
    defer gpa.free(contents);
    defer gpa.free(lines);
    std.debug.print("Part2: {s}\n", .{lines[0]});
}

pub fn run(io: Io, gpa: std.mem.Allocator) !void {
    try part1(io, gpa, "src/d6/data_test.txt");
    try part2(io, gpa, "src/d6/data_test.txt");
}

// Part1: 7754
// Part2: 1526
