const std = @import("std");

const d1 = @import("d1/root.zig");
const d2 = @import("d2/root.zig");
const d3 = @import("d3/root.zig");
const d4 = @import("d4/root.zig");
const d5 = @import("d5/root.zig");
const d6 = @import("d6/root.zig");

test {
    _ = d1;
    _ = d2;
    _ = d3;
    _ = d4;
    _ = d5;
    _ = d6;
}

pub fn main(init: std.process.Init) !void {
    var debug_allocator: std.heap.DebugAllocator(.{}) = .init;
    defer {
        if (debug_allocator.deinit() == .leak) {
            @panic("memory leaks detected");
        }
    }

    const gpa = debug_allocator.allocator();

    //try d1.run(init.io, gpa);
    //try d2.run(init.io, gpa);
    //try d3.run(init.io, gpa);
    //try d4.run(init.io, gpa);
    //try d5.run(init.io, gpa);
    try d6.run(init.io, gpa);
}
