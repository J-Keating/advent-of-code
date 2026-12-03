const std = @import("std");

const d1 = @import("d1/root.zig");
const d2 = @import("d2/root.zig");

pub fn main(init: std.process.Init) !void {
    // Prints to stderr, unbuffered, ignoring potential errors.
    //std.debug.print("All your {s} are belong to us.\n", .{"codebase"});
    //try Io.File.stdout().writeStreamingAll(init.io, "hello, world!\n");

    //try d1.run(init.io, init.arena.allocator());
    try d2.run(init.io, init.arena.allocator());
}
