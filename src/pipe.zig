const std = @import("std");
const posix = std.posix;

const Binary = @import("binary.zig").Binary;

const Pipe = struct {
    const Self = @This();
    write: *Binary,
    read: *Binary,
    
    pub fn init(write: *Binary, read: *Binary) !Self {
        return . {
            .write = write,
            .read = read,
        };
    }

    pub fn exec(self: *const Pipe) !void {
        const fds: [2]posix.fd_t = undefined; // 0 is read, 1 is write
        const raw = try posix.system.pipe(&fds);
        if (posix.errno(raw) != .SUCCESS) return error.PipeFailed;


    }
};
