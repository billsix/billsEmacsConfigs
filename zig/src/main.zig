//! Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
//!
//! Error strategy: helpers return errors (an explicit `ParseError` set for argument
//! parsing, inferred sets elsewhere); only `main` reports a failure and exits. Memory
//! comes from the process arena, freed when the program exits.
const std = @import("std");

/// The command-line flags, one member per flag whatever its spelling.
const Flag = enum { exp, file, size, output, bg, fg };

/// Each spelling of each flag.
const flag_spellings: std.StaticStringMap(Flag) = .initComptime(.{
    .{ "-e", .exp },
    .{ "--exp", .exp },
    .{ "-f", .file },
    .{ "--file", .file },
    .{ "-s", .size },
    .{ "--size", .size },
    .{ "-o", .output },
    .{ "--output", .output },
    .{ "-b", .bg },
    .{ "--bg", .bg },
    .{ "-g", .fg },
    .{ "--fg", .fg },
});

/// The parsed command line. `exp` or `file` is set; `size` and `output` are required.
const Options = struct {
    exp: ?[]const u8 = null,
    file: ?[]const u8 = null,
    size: u32,
    output: []const u8,
    bg: ?[]const u8 = null,
    fg: ?[]const u8 = null,
};

const ParseError = error{
    UnknownFlag,
    MissingValue,
    InvalidSize,
    MissingExpression,
    MissingSizeOrOutput,
};

/// Parses the arguments after the program name. On `UnknownFlag`, `MissingValue` or
/// `InvalidSize`, `offending` holds the argument at fault.
fn parseArgs(arguments: []const [:0]const u8, offending: *[]const u8) ParseError!Options {
    var exp: ?[]const u8 = null;
    var file: ?[]const u8 = null;
    var size: ?u32 = null;
    var output: ?[]const u8 = null;
    var bg: ?[]const u8 = null;
    var fg: ?[]const u8 = null;

    var index: usize = 0;
    while (index < arguments.len) : (index += 2) {
        const argument: []const u8 = arguments[index];
        offending.* = argument;
        const flag: Flag = flag_spellings.get(argument) orelse return error.UnknownFlag;
        if (index + 1 >= arguments.len) return error.MissingValue;
        const value: []const u8 = arguments[index + 1];
        switch (flag) {
            .exp => exp = value,
            .file => file = value,
            .size => {
                offending.* = value;
                size = std.fmt.parseInt(u32, value, 10) catch return error.InvalidSize;
            },
            .output => output = value,
            .bg => bg = value,
            .fg => fg = value,
        }
    }

    if (exp == null and file == null) return error.MissingExpression;
    return .{
        .exp = exp,
        .file = file,
        .size = size orelse return error.MissingSizeOrOutput,
        .output = output orelse return error.MissingSizeOrOutput,
        .bg = bg,
        .fg = fg,
    };
}

test parseArgs {
    var offending: []const u8 = "";
    const options: Options = try parseArgs(
        &.{ "-e", "x^2", "--size", "800", "-o", "out.png", "-b", "Transparent" },
        &offending,
    );
    try std.testing.expectEqualStrings("x^2", options.exp.?);
    try std.testing.expectEqual(@as(u32, 800), options.size);
    try std.testing.expectEqualStrings("out.png", options.output);
    try std.testing.expectEqualStrings("Transparent", options.bg.?);
    try std.testing.expect(options.fg == null);
}

test "parseArgs rejects bad command lines" {
    var offending: []const u8 = "";
    try std.testing.expectError(error.UnknownFlag, parseArgs(&.{ "--nope", "1" }, &offending));
    try std.testing.expectEqualStrings("--nope", offending);
    try std.testing.expectError(error.MissingValue, parseArgs(&.{"-e"}, &offending));
    try std.testing.expectError(error.InvalidSize, parseArgs(&.{ "-s", "big" }, &offending));
    try std.testing.expectEqualStrings("big", offending);
    try std.testing.expectError(error.MissingExpression, parseArgs(&.{ "-s", "800" }, &offending));
    try std.testing.expectError(error.MissingSizeOrOutput, parseArgs(&.{ "-e", "x" }, &offending));
}

/// Returns the `dvipng` command line that renders `formula.dvi` to `options.output`.
/// The caller owns the returned slice; `size_text` is the DPI as text.
fn dvipngArguments(
    allocator: std.mem.Allocator,
    options: Options,
    size_text: []const u8,
) std.mem.Allocator.Error![]const []const u8 {
    var arguments: std.ArrayList([]const u8) = .empty;
    errdefer arguments.deinit(allocator);
    try arguments.appendSlice(allocator, &.{ "dvipng", "-D", size_text, "-T", "tight" });
    if (options.bg) |color| try arguments.appendSlice(allocator, &.{ "-bg", color });
    if (options.fg) |color| try arguments.appendSlice(allocator, &.{ "-fg", color });
    try arguments.appendSlice(allocator, &.{ "-o", options.output, "formula.dvi" });
    return try arguments.toOwnedSlice(allocator);
}

test dvipngArguments {
    const options: Options = .{ .exp = "x", .size = 800, .output = "out.png", .fg = "Black" };
    const arguments: []const []const u8 = try dvipngArguments(std.testing.allocator, options, "800");
    defer std.testing.allocator.free(arguments);
    const expected: []const []const u8 = &.{
        "dvipng", "-D", "800", "-T", "tight", "-fg", "Black", "-o", "out.png", "formula.dvi",
    };
    try std.testing.expectEqual(expected.len, arguments.len);
    for (expected, arguments) |want, got| try std.testing.expectEqualStrings(want, got);
}

/// Runs `argv` and waits for it; stderr is inherited. On a non-zero exit, prints
/// "<command> command failed" and returns `error.CommandFailed`.
fn run(io: std.Io, argv: []const []const u8) !void {
    var child: std.process.Child = try std.process.spawn(io, .{ .argv = argv });
    const succeeded: bool = switch (try child.wait(io)) {
        .exited => |code| code == 0,
        .signal, .stopped, .unknown => false,
    };
    if (!succeeded) {
        std.debug.print("{s} command failed\n", .{argv[0]});
        return error.CommandFailed;
    }
}

/// Writes `formula.tex` for the expression, runs `latex` then `dvipng`, and reports
/// the PNG's path on stdout.
fn render(arena: std.mem.Allocator, io: std.Io, options: Options) !void {
    const cwd: std.Io.Dir = std.Io.Dir.cwd();
    // The expression: the --exp text, or the contents of the --file path (`parseArgs`
    // guarantees one of the two is set, so `file.?` cannot fail).
    const expression: []const u8 = options.exp orelse
        try cwd.readFileAlloc(io, options.file.?, arena, .unlimited);
    // The standalone LaTeX document around the expression.
    try cwd.writeFile(io, .{
        .sub_path = "formula.tex",
        .data = try std.fmt.allocPrint(
            arena,
            "\\documentclass{{standalone}}\n\\usepackage{{amsmath}}\n" ++
                "\\begin{{document}}\n{s}\n\\end{{document}}\n",
            .{expression},
        ),
    });

    try run(io, &.{ "latex", "formula.tex" });
    try run(io, try dvipngArguments(
        arena,
        options,
        try std.fmt.allocPrint(arena, "{d}", .{options.size}),
    ));

    try std.Io.File.stdout().writeStreamingAll(
        io,
        try std.fmt.allocPrint(arena, "PNG successfully created at {s}\n", .{options.output}),
    );
}

pub fn main(init: std.process.Init) void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const argv: []const [:0]const u8 = init.minimal.args.toSlice(arena) catch {
        std.debug.print("out of memory reading the arguments\n", .{});
        std.process.exit(1);
    };
    var offending: []const u8 = "";
    const options: Options = parseArgs(argv[1..], &offending) catch |err| {
        switch (err) {
            error.UnknownFlag => std.debug.print("unknown option: {s}\n", .{offending}),
            error.MissingValue => std.debug.print("{s} needs a value\n", .{offending}),
            error.InvalidSize => std.debug.print("invalid --size: {s}\n", .{offending}),
            error.MissingExpression => std.debug.print("one of --exp/-e or --file/-f is required\n", .{}),
            error.MissingSizeOrOutput => std.debug.print("--size and --output are required\n", .{}),
        }
        std.process.exit(1);
    };
    render(arena, init.io, options) catch |err| {
        // `run` has already said which command failed.
        if (err != error.CommandFailed) std.debug.print("error: {s}\n", .{@errorName(err)});
        std.process.exit(1);
    };
}
