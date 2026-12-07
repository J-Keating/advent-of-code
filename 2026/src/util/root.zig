//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

/// Reads a path relative to the working directory and returns the file contents as a string and an array of lines.
/// Caller owns both the returned buffer and the returned slices.
pub fn loadStringArrayFromFile(io: Io, gpa: std.mem.Allocator, file_path: []const u8) !struct { []const u8, [][]const u8 } {
    const contents = try Io.Dir.cwd().readFileAlloc(io, file_path, gpa, .unlimited);

    var lines_list: std.ArrayList([]const u8) = .empty;
    defer lines_list.deinit(gpa);
    var lines = std.mem.splitScalar(u8, contents, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r");
        if (line.len == 0) break;
        try lines_list.append(gpa, line);
    }
    return .{ contents, try lines_list.toOwnedSlice(gpa) };
}

/// Reads a path relative to the working directory. Caller owns the returned slice.
pub fn loadIntegerArrayFromFile(io: Io, gpa: std.mem.Allocator, file_path: []const u8) ![]i32 {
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
        const integers = try loadIntegerArrayFromFile(std.testing.io, gpa, path);
        defer gpa.free(integers);
        try std.testing.expectEqualSlices(i32, &.{ 1, -2, 3 }, integers);
    }

    try tmp.dir.writeFile(std.testing.io, .{ .sub_path = "integers.txt", .data = "" });
    const empty = try loadIntegerArrayFromFile(std.testing.io, gpa, path);
    defer gpa.free(empty);
    try std.testing.expectEqual(@as(usize, 0), empty.len);

    try tmp.dir.writeFile(std.testing.io, .{ .sub_path = "integers.txt", .data = "1\ninvalid\n" });
    try std.testing.expectError(error.InvalidCharacter, loadIntegerArrayFromFile(std.testing.io, gpa, path));
}

/// Reads a path relative to the working directory. Caller owns the returned slice.
pub fn loadStringFromFile(io: Io, gpa: std.mem.Allocator, file_path: []const u8) ![]u8 {
    const contents = try Io.Dir.cwd().readFileAlloc(io, file_path, gpa, .unlimited);
    std.debug.assert(contents.len > 0);
    return contents;
}

test "load string from file" {
    const gpa = std.testing.allocator;
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const path = try std.fs.path.join(gpa, &.{ ".zig-cache", "tmp", &tmp.sub_path, "string.txt" });
    defer gpa.free(path);

    const contents = "Hello, World!";
    try tmp.dir.writeFile(std.testing.io, .{ .sub_path = "string.txt", .data = contents });
    const loaded = try loadStringFromFile(std.testing.io, gpa, path);
    defer gpa.free(loaded);
    std.debug.print("{s}\n", .{loaded});
    try std.testing.expectEqualSlices(u8, contents, loaded);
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

pub fn replaceChar(text: []u8, to_replace: u8, replacement: u8) ![]u8 {
    for (&text) |*char| {
        if (char.* == to_replace) {
            char.* = replacement;
        }
    }
    return text;
}
