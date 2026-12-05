const std = @import("std");
const Io = std.Io;

pub const GridPoint: type = struct {
    row: i32,
    col: i32,

    pub fn add(self: GridPoint, other: GridPoint) GridPoint {
        return .{ .row = self.row + other.row, .col = self.col + other.col };
    }
};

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

    pub fn getWidth(self: *const Grid) usize {
        if (self.getHeight() == 0) return 0;
        return self.rows.items[0].len;
    }

    pub fn getRow(self: *Grid, r: usize) []u8 {
        return self.rows.items[r];
    }

    pub fn inBoundsPoint(self: *const Grid, p: GridPoint) bool {
        return p.row >= 0 and p.col >= 0 and self.inBounds(@intCast(p.row), @intCast(p.col));
    }

    pub fn inBounds(self: *const Grid, r: usize, c: usize) bool {
        return r >= 0 and c >= 0 and r < self.getHeight() and c < self.getWidth();
    }

    pub fn getPoint(self: *const Grid, p: GridPoint) u8 {
        return self.get(@intCast(p.row), @intCast(p.col));
    }

    pub fn get(self: *const Grid, r: usize, c: usize) u8 {
        return self.rows.items[r][c];
    }

    pub fn getPointMut(self: *Grid, p: GridPoint) *u8 {
        return self.getMut(@intCast(p.row), @intCast(p.col));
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
