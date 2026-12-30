// hello.zig
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    // zig < 0.15
    // const outw = std.io.getStdOut().writer();
    // try outw.print("Hello, world!\n", .{});

    // zig >= 0.16
    try std.Io.File.stdout().writeStreamingAll(init.io, "Hello, world!\n");
}
