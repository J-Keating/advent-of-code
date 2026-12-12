//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const util = @import("../util/root.zig");
const ConnectionMap = std.AutoHashMap(i32, std.ArrayList(i32));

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
        //std.debug.print("{s}\n", .{line});
        var split = std.mem.tokenizeAny(u8, line, "-,");
        const first = try std.fmt.parseInt(i32, split.next().?, 10);
        while (split.next()) |token| {
            //std.debug.print("{s} -> {s}    {s} -> {s}\n", .{ first, token, token, first });
            const second = try std.fmt.parseInt(i32, token, 10);
            try addConnection(gpa, &map, first, second);
            try addConnection(gpa, &map, second, first);
        }
    }
    // Find corners
    var corners: [4]i32 = undefined;
    var corner_count: usize = 0;
    // {
    //     var it = map.iterator();
    //     while (it.next()) |entry| {
    //         std.debug.print("{} -> {}\n", .{ entry.key_ptr.*, entry.value_ptr.* });
    //     }
    // }
    var map_itr = map.iterator();
    while (map_itr.next()) |entry| {
        const connections = entry.value_ptr.*;
        if (connections.items.len == 2) {
            if (corner_count == corners.len) return error.InvalidCornerCount;
            corners[corner_count] = entry.key_ptr.*;
            corner_count += 1;
        }
    }
    if (corner_count != corners.len) return error.InvalidCornerCount;

    // Get distances to all corners
    var distances_to_corners = std.AutoHashMap(i32, [4]i32).init(gpa);
    defer distances_to_corners.deinit();

    var key_itr = map.keyIterator();
    while (key_itr.next()) |key| {
        try distances_to_corners.put(key.*, .{ -1, -1, -1, -1 });
    }
    for (corners, 0..) |corner_num, corner_index| {
        var visit_queue: std.Deque(i32) = .empty;
        defer visit_queue.deinit(gpa);

        distances_to_corners.getPtr(corner_num).?[corner_index] = 0;
        try visit_queue.pushBack(gpa, corner_num);

        while (visit_queue.popFront()) |current_num| {
            const current_distance = distances_to_corners.get(current_num).?[corner_index];
            const connections = map.get(current_num).?;
            for (connections.items) |neighbor_num| {
                const neighbor_distance = distances_to_corners.getPtr(neighbor_num).?;
                if (neighbor_distance[corner_index] == -1) {
                    neighbor_distance[corner_index] = current_distance + 1;
                    try visit_queue.pushBack(gpa, neighbor_num);
                }
            }
        }
    }
    // Print distances to corners for debugging
    // var it3 = map.keyIterator();
    // while (it3.next()) |key| {
    //     const distances = distances_to_corners.get(key.*).?;
    //     std.debug.print("{} -> {any}\n", .{ key.*, distances });
    // }
    // Find the node with the same distance to all corners
    key_itr = map.keyIterator();
    const center = while (key_itr.next()) |key| {
        const distances = distances_to_corners.get(key.*).?;
        if (distances[0] == distances[1] and distances[1] == distances[2] and distances[2] == distances[3]) {
            //std.debug.print("Node with same distance to all corners: {}\n", .{key.*});
            break key.*;
        }
    } else return error.NoCenterFound;
    // For each corner, print the distance to the all corners
    // for (corners) |corner_num| {
    //     const distances = distances_to_corners.get(corner_num).?;
    //     std.debug.print("Corner {} distances: {any}\n", .{ corner_num, distances });
    // }

    //std.debug.print("Corners: {any}\n", .{corners});
    std.debug.print("Part1: {}\n", .{center});
}

pub fn part2(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !void {
    const contents, const lines = try util.loadStringArrayFromFile(io, gpa, file_path);
    defer gpa.free(contents);
    defer gpa.free(lines);
    std.debug.print("Part2: {s}\n", .{lines[0]});
}

pub fn run(io: Io, gpa: std.mem.Allocator) !void {
    try part1(io, gpa, "src/d6/data.txt");
    try part2(io, gpa, "src/d6/data_test.txt");
}

// Part1: 7754
// Part2: 1526
