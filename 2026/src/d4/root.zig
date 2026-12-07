//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const util = @import("../util/root.zig");

fn allUnknownOrSame(line: []const u8, index: usize, step_size: usize) bool {
    var testchar: ?u8 = null;
    var i = index;
    return while (i < line.len) : (i += step_size) {
        const c = line[i];
        if (c != '?') {
            if (testchar == null) {
                testchar = c;
            } else if (c != testchar.?) {
                break false;
            }
        }
    } else true;
}

fn testLength(line: []const u8, length: usize) bool {
    return for (0..length + 1) |i| {
        if (!allUnknownOrSame(line, i, length)) break false;
    } else true;
}

pub fn part1(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
    const contents, const lines = try util.loadStringArrayFromFile(io, gpa, file_path);
    defer gpa.free(contents);
    defer gpa.free(lines);

    var result: usize = 0;
    for (lines) |line| {
        //std.debug.print("line: {s}\n", .{line});
        for (1..line.len + 1) |length| {
            if (testLength(line, length)) {
                //std.debug.print("length: {d}\n", .{length});
                result += length;
                break;
            }
        }
    }
    std.debug.print("Part1: {}\n", .{result});
}

pub fn part2(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
    const contents = try util.loadStringFromFile(io, gpa, file_path);
    defer gpa.free(contents);

    const line = try util.removeAllChars(gpa, contents, "\r\n");
    defer gpa.free(line);
    //std.debug.print("line: {s}\n", .{line});
    const result = for (1..line.len + 1) |length| {
        if (testLength(line, length)) {
            //std.debug.print("length: {d}\n", .{length});
            break length;
        }
    } else 0;
    std.debug.print("Part2: {}\n", .{result});
}

pub fn run(io: Io, gpa: std.mem.Allocator) !void {
    try part1(io, gpa, "src/d4/data.txt");
    try part2(io, gpa, "src/d4/data.txt");
}

// Part1: 7754
// Part2: 1526
