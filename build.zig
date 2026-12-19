const std = @import("std");
const builtin = @import("builtin");

pub fn build(b: *std.Build) void {
    // target and optimize are options for target and optimization in later build commands
    // they're standard here cause we're learning, but it allows, all the standard build options
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const exe = b.addExecutable(.{
        .name = "kawish",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });

    b.installArtifact(exe);
}
