//! Builds `texExpToPng` and runs the `test` blocks in `src/main.zig`.
const std = @import("std");

pub fn build(b: *std.Build) void {
    const root_module: *std.Build.Module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = b.standardTargetOptions(.{}),
        .optimize = b.standardOptimizeOption(.{}),
    });
    b.installArtifact(b.addExecutable(.{ .name = "texExpToPng", .root_module = root_module }));

    const test_step: *std.Build.Step = b.step("test", "Run the unit tests");
    test_step.dependOn(&b.addRunArtifact(b.addTest(.{ .root_module = root_module })).step);
}
