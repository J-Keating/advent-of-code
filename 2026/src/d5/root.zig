//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const util = @import("../util/root.zig");
const HashSet = std.AutoHashMapUnmanaged(i32, usize);

const ButtonsTest = enum {
    nine,
    times_nine,
    div_two,
    replace_1_with_9,
    octal,
    backspace,
};

fn press_particular_button_test(curr: i32, button: ButtonsTest) !i32 {
    return switch (button) {
        .nine => curr * 10 + 9,
        .times_nine => curr * 9,
        .div_two => @divTrunc(curr, 2),
        .replace_1_with_9 => {
            var buf: [11]u8 = undefined;
            const text = try std.fmt.bufPrint(&buf, "{}", .{curr});
            util.replaceChar(text, '1', '9');
            return std.fmt.parseInt(i32, text, 10);
        },
        .octal => {
            var buf: [11]u8 = undefined;
            const text = try std.fmt.bufPrint(&buf, "{o}", .{curr});
            return std.fmt.parseInt(i32, text, 10);
        },
        .backspace => @divTrunc(curr, 10),
    };
}

const Buttons = enum {
    times_nine,
    backspace,
    replace_1_with_9,
    nine,
    replace_0_with_6,
    mult_8,
    two,
    div_three,
    octal,
};

fn press_particular_button(curr: i32, button: Buttons) !i32 {
    return switch (button) {
        .times_nine => curr * 9,
        .backspace => @divTrunc(curr, 10),
        .replace_1_with_9 => {
            var buf: [11]u8 = undefined;
            const text = try std.fmt.bufPrint(&buf, "{}", .{curr});
            util.replaceChar(text, '1', '9');
            return std.fmt.parseInt(i32, text, 10);
        },
        .nine => curr * 10 + 9,
        .replace_0_with_6 => {
            var buf: [11]u8 = undefined;
            const text = try std.fmt.bufPrint(&buf, "{}", .{curr});
            util.replaceChar(text, '0', '6');
            return std.fmt.parseInt(i32, text, 10);
        },
        .mult_8 => curr * 8,
        .two => curr * 10 + 2,
        .div_three => @divTrunc(curr, 3),
        .octal => {
            var buf: [11]u8 = undefined;
            const text = try std.fmt.bufPrint(&buf, "{o}", .{curr});
            return std.fmt.parseInt(i32, text, 10);
        },
    };
}

fn press_some_button_max_3(gpa: std.mem.Allocator, numbers_seen: *HashSet, curr: i32, press_count: usize) !void {
    inline for (std.meta.tags(Buttons)) |button| {
        const next = try press_particular_button(curr, button);
        const entry = try numbers_seen.getOrPut(gpa, next);
        const already_seen_sooner = entry.found_existing and entry.value_ptr.* <= press_count;
        if (!already_seen_sooner) {
            entry.value_ptr.* = press_count;
            if (press_count < 2) {
                try press_some_button_max_3(gpa, numbers_seen, next, press_count + 1);
            }
        }
    }
}

pub fn part1(gpa: std.mem.Allocator) !void {
    var numbers_seen: HashSet = .empty;
    defer numbers_seen.deinit(gpa);

    try numbers_seen.put(gpa, 0, 0);
    try press_some_button_max_3(gpa, &numbers_seen, 0, 0);

    var sorted_keys: std.ArrayList(i32) = .empty; //resize(gpa, numbers_seen.count);
    defer sorted_keys.deinit(gpa);

    var it = numbers_seen.keyIterator();
    while (it.next()) |key| {
        try sorted_keys.append(gpa, key.*);
    }
    std.mem.sort(i32, sorted_keys.items, {}, std.sort.asc(i32));

    var result: i32 = 0;
    for (sorted_keys.items) |key| {
        //std.debug.print("{}\n", .{key});
        result += key;
    }
    std.debug.print("Part1: {}\n", .{result});
}

fn press_some_button_forever(gpa: std.mem.Allocator, numbers_seen: *HashSet, curr: i32, press_count: usize) !void {
    inline for (std.meta.tags(Buttons)) |button| {
        const next = try press_particular_button(curr, button);
        if (next < 10000) {
            const entry = try numbers_seen.getOrPut(gpa, next);
            const already_seen_sooner = entry.found_existing and entry.value_ptr.* <= press_count;
            if (!already_seen_sooner) {
                entry.value_ptr.* = press_count;
                try press_some_button_forever(gpa, numbers_seen, next, press_count + 1);
            }
        }
    }
}

pub fn part2(gpa: std.mem.Allocator) !void {
    var numbers_seen: HashSet = .empty;
    defer numbers_seen.deinit(gpa);

    try numbers_seen.put(gpa, 0, 0);
    try press_some_button_forever(gpa, &numbers_seen, 0, 0);

    var result: i32 = 0;
    var it = numbers_seen.keyIterator();
    while (it.next()) |key| {
        result += key.*;
    }

    std.debug.print("Part2: {}\n", .{result});
}

pub fn run(io: Io, gpa: std.mem.Allocator) !void {
    _ = io;
    try part1(gpa);
    try part2(gpa);
}

// Part1: 24948
// Part2: 37933554
