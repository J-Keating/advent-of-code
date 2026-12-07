//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const util = @import("../util/root.zig");

fn allUnknownOrSame(line: []const u8, index: usize, step_size: usize) bool {
    var testchar: ?u8 = null;
    var i = index;
    while (i < line.len) : (i += step_size) {
        const c = line[i];
        if (c != '?') {
            if (testchar == null) {
                testchar = c;
            } else if (c != testchar.?) {
                return false;
            }
        }
    }
    return true;
}

fn testLength(line: []const u8, length: usize) bool {
    for (0..length + 1) |i| {
        if (!allUnknownOrSame(line, i, length)) return false;
    }
    return true;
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

pub fn removeAllChars(gpa: std.mem.Allocator, text: []const u8, to_remove: []const u8) ![]u8 {
    var result: std.ArrayList(u8) = .empty;
    defer result.deinit(gpa);

    for (text) |char| {
        var skip = false;
        for (to_remove) |r| {
            if (char == r) {
                skip = true;
                break;
            }
        }
        if (!skip) {
            try result.append(gpa, char);
        }
    }
    return result.toOwnedSlice(gpa);
}

pub fn part2(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
    const contents = try util.loadStringFromFile(io, gpa, file_path);
    defer gpa.free(contents);

    var result: usize = 0;
    const line = try removeAllChars(gpa, contents, "\r\n");
    defer gpa.free(line);
    //std.debug.print("line: {s}\n", .{line});
    for (1..line.len + 1) |length| {
        if (testLength(line, length)) {
            //std.debug.print("length: {d}\n", .{length});
            result = length;
            break;
        }
    }
    std.debug.print("Part2: {}\n", .{result});
}

pub fn run(io: Io, gpa: std.mem.Allocator) !void {
    try part1(io, gpa, "src/d4/data.txt");
    try part2(io, gpa, "src/d4/data.txt");
}

// Part1: 7754
// Part2: 1526
