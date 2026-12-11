//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const util = @import("../util/root.zig");
const ConnectionMap: type = std.AutoHashMap(i32, std.ArrayList(i32));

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
    var corners: std.ArrayList(i32) = .empty;
    defer corners.deinit(gpa);
    // {
    //     var it = map.iterator();
    //     while (it.next()) |entry| {
    //         std.debug.print("{} -> {}\n", .{ entry.key_ptr.*, entry.value_ptr.* });
    //     }
    // }
    var it = map.iterator();
    while (it.next()) |entry| {
        const connections = entry.value_ptr.*;
        if (connections.items.len == 2) {
            try corners.append(gpa, entry.key_ptr.*);
        }
    }
    std.debug.assert(corners.items.len == 4);

    // Get distances to all corners
    var distances_to_corners = std.AutoHashMap(i32, [4]i32).init(gpa);
    defer distances_to_corners.deinit();

    var it2 = map.keyIterator();
    while (it2.next()) |key| {
        try distances_to_corners.put(key.*, .{ -1, -1, -1, -1 });
    }
    for (corners.items, 0..corners.items.len) |corner_num, corner_index| {
        var visit_queue: std.Deque(i32) = .empty;
        defer visit_queue.deinit(gpa);

        distances_to_corners.getPtr(corner_num).?[corner_index] = 0;
        try visit_queue.pushBack(gpa, corner_num);

        while (visit_queue.popFront()) |current_num| {
            const current_entry = map.getEntry(current_num).?;
            const current_distance = distances_to_corners.get(current_num).?[corner_index];
            std.debug.assert(current_distance != -1);
            const connections = current_entry.value_ptr.*;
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
    var it4 = map.keyIterator();
    const center = while (it4.next()) |key| {
        const distances = distances_to_corners.get(key.*).?;
        if (distances[0] == distances[1] and distances[1] == distances[2] and distances[2] == distances[3]) {
            //std.debug.print("Node with same distance to all corners: {}\n", .{key.*});
            break key.*;
        }
    } else 0;
    // For each corner, print the distance to the all corners
    // for (corners.items) |corner_num| {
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
