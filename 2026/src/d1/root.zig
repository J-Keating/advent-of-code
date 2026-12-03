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
        const prev = counts.get(value) orelse 0;
        try counts.put(value, prev + 1);
    }

    // Create tupples of counts then integers
    const Entry = struct { count: usize, value: i32 };
    var tuples: std.ArrayList(Entry) = .empty;
    defer tuples.deinit(gpa);
    var it = counts.iterator();
    while (it.next()) |entry| {
        //std.debug.print("Count: {}, Value: {}\n", .{ entry.value_ptr.*, entry.key_ptr.* });
        try tuples.append(gpa, .{ .count = entry.value_ptr.*, .value = entry.key_ptr.* });
    }

    // Sort by descending count, then descending integer value.
    std.mem.sort(Entry, tuples.items, max, struct {
        fn lessThan(descending: bool, a: Entry, b: Entry) bool {
            //std.debug.assert(a.count != b.count); // Ensure counts are not equal before comparing
            if (descending) {
                return a.count > b.count;
            } else {
                return a.count < b.count;
            }
        }
    }.lessThan);

    // Print the top 3 sorted tuples
    std.debug.assert(tuples.items.len >= 3);
    var result: i32 = 1;
    for (tuples.items[0..3]) |tuple| {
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
