//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const util = @import("../util/root.zig");

const pattern = "roygbv";

fn currentWaypoint(index: usize) u8 {
    return pattern[index % pattern.len];
}

fn moveToNextWaypoint(curr_index: usize, waypoint: u8) usize {
    var next_index = curr_index + 1;
    while (currentWaypoint(next_index) != waypoint) {
        next_index += 1;
    }
    return next_index;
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

pub fn part2(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
    const input = try util.loadStringFromFile(io, gpa, file_path);
    defer gpa.free(input);
    var index: usize = 0;

    // Group waypoints in reverse cyclic order starting at red: r, v, b, g, y, o.
    for ("rvbgyo") |waypoint| {
        for (input) |c| {
            if (waypoint == c) {
                index = moveToNextWaypoint(index, c);
            }
        }
    }
    std.debug.print("Part2: {}\n", .{index});
}

pub fn run(io: Io, gpa: std.mem.Allocator) !void {
    try part1(io, gpa, "src/d2/data.txt");
    try part2(io, gpa, "src/d2/data.txt");
}
// Part1: 3546
// Part2: 5761
