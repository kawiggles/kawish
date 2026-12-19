const std = @import("std");
const Io = std.Io;
const mem = std.mem;
const fs = std.fs;

const Error = @import("errors.zig");
const parser = @import("parser.zig");

pub const Shell = struct {
    const Self = @This();
    io: Io,
    stdin: *Io.Reader,
    stdout: *Io.Writer,
    stderr: *Io.Writer,
    // TODO: replace path with a hash map for variables, and insert path as the first member
    path: []const u8,
    bin_cache: std.StringHashMap([]const u8),
    allocator: mem.Allocator,

    pub fn init(
        stdin: *Io.Reader,
        stdout: *Io.Writer,
        stderr: *Io.Writer,
        path: []const u8,
        alloc: mem.Allocator,
        io: Io,
    ) Self {
        const cmd_cache: std.StringHashMap([]const u8) = .init(alloc);

        return .{ 
            .io = io,
            .stdin = stdin,
            .stdout = stdout,
            .stderr = stderr,
            .path = path,
            .cmd_cache = cmd_cache,
            .allocator = alloc,
        };
    }

    pub fn run(self: *Shell) !void {
        try self.printPrompt();

        while (try self.reader.takeDelimiter('\n')) |line| {
            const parsed = try ParsedLine.init(line, self.allocator);

            self.exec(&parsed) catch |err| {
                try Error.handleErr(err, self.stdout);
            };

            try self.printPrompt();
        }
    }

    fn printPrompt(self: *Shell) !void {
        var dir = try Io.Dir.cwd().openDir(self.io, ".", .{});
        defer dir.close(self.io);

        var buf: [fs.max_path_bytes]u8 = undefined;
        const len = try dir.realPathFile(self.io, ".", &buf);
        const name = fs.path.basename(buf[0..len]);

        try self.stdout.print("{s}> ", .{ name });
        try self.stdout.flush();
    }
};
