//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const util = @import("../util/root.zig");
const Grid: type = @import("../util/grid.zig").Grid;

pub fn part1(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
    var board = try Grid.loadFromFile(io, gpa, file_path);
    defer board.deinit();

    board.print();
    for (0..board.getHeight()) |r| {
        for (board.getRow(r), 0..board.getRow(r).len) |val, c| {
            std.debug.print("Value at ({}, {}): {c}\n", .{ r, c, val });
        }
    }
    // std.debug.print("Part1: {s}\n", .{board.getRow(0)});
    // std.debug.print("Part1: {s}\n", .{board.getRow(1)});
    // std.debug.print("Part1: {c}\n", .{board.get(1, 1)});
    // board.getMut(1, 1).* = 'X';
    // std.debug.print("Part1: {s}\n", .{board.getRow(1)});
}

// pub fn part2(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
//     const board = try Grid.loadFromFile(io, gpa, file_path);
//     defer board.deinit();
//     std.debug.print("Part2: {s}\n", .{board.getRow(0)});
// }

pub fn run(io: Io, gpa: std.mem.Allocator) !void {
    try part1(io, gpa, "src/d3/data_test1.txt");
    //try part2(io, gpa, "src/d3/data.txt");
}

// Part1: 3546
// Part2: 5761
