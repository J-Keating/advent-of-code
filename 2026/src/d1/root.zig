//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

/// Reads a path relative to the working directory. Caller owns the returned slice.
pub fn loadIntegersFromFile(io: Io, gpa: std.mem.Allocator, file_path: []const u8) ![]i32 {
    const contents = try Io.Dir.cwd().readFileAlloc(io, file_path, gpa, .unlimited);
    defer gpa.free(contents);

    var integers: std.ArrayList(i32) = .empty;
    defer integers.deinit(gpa);
    var lines = std.mem.splitScalar(u8, contents, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r");
        if (line.len == 0) break;
        const value = try std.fmt.parseInt(i32, line, 10);
        try integers.append(gpa, value);
    }
    return integers.toOwnedSlice(gpa);
}

test "load integers with LF, CRLF, and an unterminated final line" {
    const gpa = std.testing.allocator;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const path = try std.fs.path.join(gpa, &.{ ".zig-cache", "tmp", &tmp.sub_path, "integers.txt" });
    defer gpa.free(path);

    for ([_][]const u8{ "1\n-2\n3\n", "1\r\n-2\r\n3" }) |contents| {
        try tmp.dir.writeFile(std.testing.io, .{ .sub_path = "integers.txt", .data = contents });
        const integers = try loadIntegersFromFile(std.testing.io, gpa, path);
        defer gpa.free(integers);
        try std.testing.expectEqualSlices(i32, &.{ 1, -2, 3 }, integers);
    }

    try tmp.dir.writeFile(std.testing.io, .{ .sub_path = "integers.txt", .data = "" });
    const empty = try loadIntegersFromFile(std.testing.io, gpa, path);
    defer gpa.free(empty);
    try std.testing.expectEqual(@as(usize, 0), empty.len);

    try tmp.dir.writeFile(std.testing.io, .{ .sub_path = "integers.txt", .data = "1\ninvalid\n" });
    try std.testing.expectError(error.InvalidCharacter, loadIntegersFromFile(std.testing.io, gpa, path));
}

pub fn solve(io: Io, gpa: std.mem.Allocator, file_path: []const u8, max: bool) !void {
    const integers = try loadIntegersFromFile(io, gpa, file_path);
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
