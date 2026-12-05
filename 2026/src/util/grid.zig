const std = @import("std");
const Io = std.Io;

pub const Grid = struct {
    allocator: std.mem.Allocator,
    contents: []u8,
    rows: std.ArrayList([]u8),

    pub fn loadFromFile(
        io: Io,
        allocator: std.mem.Allocator,
        path: []const u8,
    ) !Grid {
        const contents = try Io.Dir.cwd().readFileAlloc(io, path, allocator, .unlimited);
        errdefer allocator.free(contents);

        var rows: std.ArrayList([]u8) = .empty;
        errdefer rows.deinit(allocator);

        var lines = std.mem.splitScalar(u8, contents, '\n');
        while (lines.next()) |raw_line| {
            const line = std.mem.trimEnd(u8, raw_line, "\r");
            if (line.len == 0) break;
            const offset = @intFromPtr(line.ptr) - @intFromPtr(contents.ptr);
            try rows.append(allocator, contents[offset..][0..line.len]);
        }

        return .{ .allocator = allocator, .contents = contents, .rows = rows };
    }

    pub fn deinit(self: *Grid) void {
        self.rows.deinit(self.allocator);
        self.allocator.free(self.contents);
        self.* = undefined;
    }

    pub fn getHeight(self: *const Grid) usize {
        return self.rows.items.len;
    }

    pub fn getRow(self: *Grid, r: usize) []u8 {
        return self.rows.items[r];
    }

    pub fn get(self: *const Grid, r: usize, c: usize) u8 {
        return self.rows.items[r][c];
    }

    pub fn getMut(self: *Grid, r: usize, c: usize) *u8 {
        return &self.rows.items[r][c];
    }

    pub fn print(self: *const Grid) void {
        for (self.rows.items) |row| {
            std.debug.print("{s}\n", .{row});
        }
    }
};
