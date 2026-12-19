const std = @import("std");
const shell = @import("shell.zig");
const Io = std.Io;

pub fn handleErr(err: anyerror, stdout: *Io.Writer) !void {
    switch (err) {
        error.EmptyCommand => return,
        else => {
            try stdout.print("Unknown error occured\n", .{});
            try stdout.flush();
        }
    }
}
