const std = @import("std");

const d = @import("d1/root.zig");

pub fn main(init: std.process.Init) !void {
    // Prints to stderr, unbuffered, ignoring potential errors.
    //std.debug.print("All your {s} are belong to us.\n", .{"codebase"});
    //try Io.File.stdout().writeStreamingAll(init.io, "hello, world!\n");

    try d.run(init.io, init.arena.allocator());
}
