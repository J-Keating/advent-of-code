//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const util = @import("../util/root.zig");
const Grid: type = @import("../util/grid.zig").Grid;
const GridPoint: type = @import("../util/grid.zig").GridPoint;

pub fn part1(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
    var board = try Grid.loadFromFile(io, gpa, file_path);
    defer board.deinit();

    var square_count: usize = 0;
    for (0..board.getHeight() - 1) |start_row| {
        for (0..board.getWidth() - 1) |start_col| {
            const max_square_width = @min(board.getHeight() - start_row, board.getWidth() - start_col);
            for (1..max_square_width) |w| {
                if ((board.get(start_row, start_col) == '#') and
                    (board.get(start_row + w, start_col) == '#') and
                    (board.get(start_row, start_col + w) == '#') and
                    (board.get(start_row + w, start_col + w) == '#'))
                {
                    square_count += 1;
                    //std.debug.print("Found square at ({}, {}) with width {}\n", .{ start_row, start_col, w });
                }
            }
        }
    }
    std.debug.print("Total squares found: {}\n", .{square_count});
}

pub fn testCorners(board: Grid, start: GridPoint, right: GridPoint, down: GridPoint) bool {
    //const opposite: GridPoint = .{ right.row + down.row, right.col + down.col };
    const points: [4]GridPoint = .{ start, start.add(right), start.add(down), start.add(down).add(right) };
    //std.debug.print("Points: {any}\n", .{points});
    for (points) |p| {
        if (!board.inBoundsPoint(p)) return false;
    }
    for (points) |p| {
        if (board.getPoint(p) != '#') return false;
    }
    return true;
}

pub fn part2(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
    var board = try Grid.loadFromFile(io, gpa, file_path);
    defer board.deinit();
    board.print();
    var square_count: usize = 0;
    for (0..board.getHeight() - 1) |start_row| {
        for (0..board.getWidth() - 1) |start_col| {
            for (0..board.getHeight() - start_row) |y| {
                for (1..board.getWidth() - start_col) |x| {
                    if (x + y > 0) {
                        const start: GridPoint = .{ .row = @intCast(start_row), .col = @intCast(start_col) };
                        const right: GridPoint = .{ .row = @intCast(y), .col = @intCast(x) };
                        const down: GridPoint = .{ .row = right.col, .col = -right.row };
                        //std.debug.print("{}, {}, {}\n", .{ start, right, down });
                        if (testCorners(board, start, right, down)) {
                            //std.debug.print("Found square at ({}, {}) with right {} and down {}\n", .{ start, start.add(right), start.add(down), start.add(down).add(right) });
                            square_count += 1;
                        }
                    }
                }
            }
        }
    }
    std.debug.print("Total squares found: {}\n", .{square_count});
}

pub fn run(io: Io, gpa: std.mem.Allocator) !void {
    try part1(io, gpa, "src/d3/data.txt");
    try part2(io, gpa, "src/d3/data.txt");
    //try part2(io, gpa, "src/d3/data_test1.txt");
    //try part2(io, gpa, "src/d3/data_test4.txt");
    //try part2(io, gpa, "src/d3/data_test5.txt");
    //try part2(io, gpa, "src/d3/data_test6.txt");
}

// Part1: 3546
// Part2: 5761
