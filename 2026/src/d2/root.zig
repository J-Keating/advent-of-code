//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const util = @import("../util/root.zig");

const pattern = "roygbv";

fn currentWaypoint(index: usize) u8 {
    return pattern[index % pattern.len];
}

fn moveToNextWaypoint(currIndex: usize, waypoint: u8) usize {
    var nextIndex = currIndex + 1;
    while (currentWaypoint(nextIndex) != waypoint) {
        nextIndex += 1;
    }
    return nextIndex;
}

pub fn part1(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
    const input = try util.loadStringFromFile(io, gpa, file_path);
    defer gpa.free(input);
    var index: usize = 0;
    for (input) |c| {
        index = moveToNextWaypoint(index, c);
    }
    std.debug.print("Part1: {}\n", .{index});
}

pub fn run(io: Io, gpa: std.mem.Allocator) !void {
    try part1(io, gpa, "src/d2/data.txt");
}

// Part1: 50516100
// Part2: 65444400
