//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const util = @import("../util/root.zig");

pub fn solve(io: Io, gpa: std.mem.Allocator, file_path: []const u8, max: bool) !void {
    const integers = try util.loadIntegerArrayFromFile(io, gpa, file_path);
    defer gpa.free(integers);

    // Create count of each integer
    var counts = std.AutoHashMap(i32, usize).init(gpa);
    defer counts.deinit();
    for (integers) |value| {
        const entry = try counts.getOrPut(value);
        if (!entry.found_existing) {
            entry.value_ptr.* = 0;
        }
        entry.value_ptr.* += 1;
    }

    // Create entries of counts and integers
    const Entry = struct { count: usize, value: i32 };
    var entries: std.ArrayList(Entry) = .empty;
    defer entries.deinit(gpa);
    var it = counts.iterator();
    while (it.next()) |entry| {
        //std.debug.print("Count: {}, Value: {}\n", .{ entry.value_ptr.*, entry.key_ptr.* });
        try entries.append(gpa, .{ .count = entry.value_ptr.*, .value = entry.key_ptr.* });
    }

    // Sort by count: descending for max, ascending otherwise. Ties are unspecified.
    std.mem.sort(Entry, entries.items, max, struct {
        fn lessThan(descending: bool, a: Entry, b: Entry) bool {
            if (descending) {
                return a.count > b.count;
            } else {
                return a.count < b.count;
            }
        }
    }.lessThan);

    // Print the top 3 sorted entries
    std.debug.assert(entries.items.len >= 3);
    var result: i32 = 1;
    for (entries.items[0..3]) |tuple| {
        // std.debug.print("Count: {}, Value: {}\n", .{ tuple.count, tuple.value });
        result *= tuple.value;
    }
    std.debug.print("{s}: {}\n", .{ if (max) "Part1" else "Part2", result });
}

pub fn run(io: Io, gpa: std.mem.Allocator) !void {
    try solve(io, gpa, "src/d1/data.txt", true);
    try solve(io, gpa, "src/d1/data.txt", false);
}

// Part1: 50516100
// Part2: 65444400
