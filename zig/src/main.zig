// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
// Zig port of the C texExpToPng CLI (Zig 0.16 IO model).
const std = @import("std");

fn eq(a: []const u8, b: []const u8) bool {
    return std.mem.eql(u8, a, b);
}

// Run argv; on non-zero exit print "<cmd> command failed" and abort.
fn run(io: std.Io, argv: []const []const u8) void {
    var child = std.process.spawn(io, .{ .argv = argv }) catch {
        std.debug.print("failed to run {s}\n", .{argv[0]});
        std.process.exit(1);
    };
    const term = child.wait(io) catch {
        std.debug.print("{s} command failed\n", .{argv[0]});
        std.process.exit(1);
    };
    const ok = switch (term) {
        .exited => |code| code == 0,
        else => false,
    };
    if (!ok) {
        std.debug.print("{s} command failed\n", .{argv[0]});
        std.process.exit(1);
    }
}

pub fn main(init: std.process.Init) !void {
    const alloc = init.gpa;
    const io = init.io;

    const argv = init.minimal.args.vector;
    var exp: ?[]const u8 = null;
    var file: ?[]const u8 = null;
    var size: ?u32 = null;
    var output: ?[]const u8 = null;
    var bg: ?[]const u8 = null;
    var fg: ?[]const u8 = null;

    var i: usize = 1;
    while (i < argv.len) : (i += 1) {
        const a = std.mem.span(argv[i]);
        if (eq(a, "-e") or eq(a, "--exp")) {
            i += 1;
            exp = std.mem.span(argv[i]);
        } else if (eq(a, "-f") or eq(a, "--file")) {
            i += 1;
            file = std.mem.span(argv[i]);
        } else if (eq(a, "-s") or eq(a, "--size")) {
            i += 1;
            size = try std.fmt.parseInt(u32, std.mem.span(argv[i]), 10);
        } else if (eq(a, "-o") or eq(a, "--output")) {
            i += 1;
            output = std.mem.span(argv[i]);
        } else if (eq(a, "-b") or eq(a, "--bg")) {
            i += 1;
            bg = std.mem.span(argv[i]);
        } else if (eq(a, "-g") or eq(a, "--fg")) {
            i += 1;
            fg = std.mem.span(argv[i]);
        }
    }

    if (exp == null and file == null) {
        std.debug.print("one of --exp/-e or --file/-f is required\n", .{});
        std.process.exit(1);
    }
    if (size == null or output == null) {
        std.debug.print("--size and --output are required\n", .{});
        std.process.exit(1);
    }

    const expression = if (exp) |e|
        e
    else
        try std.Io.Dir.cwd().readFileAlloc(io, file.?, alloc, .unlimited);

    const doc = try std.fmt.allocPrint(alloc, "{s}{s}{s}", .{
        "\\documentclass{standalone}\n\\usepackage{amsmath}\n\\begin{document}\n",
        expression,
        "\n\\end{document}\n",
    });
    try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = "formula.tex", .data = doc });

    run(io, &[_][]const u8{ "latex", "formula.tex" });

    const size_str = try std.fmt.allocPrint(alloc, "{d}", .{size.?});
    var buf: [16][]const u8 = undefined;
    var n: usize = 0;
    for ([_][]const u8{ "dvipng", "-D", size_str, "-T", "tight" }) |x| {
        buf[n] = x;
        n += 1;
    }
    if (bg) |b| {
        buf[n] = "-bg";
        n += 1;
        buf[n] = b;
        n += 1;
    }
    if (fg) |f| {
        buf[n] = "-fg";
        n += 1;
        buf[n] = f;
        n += 1;
    }
    for ([_][]const u8{ "-o", output.?, "formula.dvi" }) |x| {
        buf[n] = x;
        n += 1;
    }
    run(io, buf[0..n]);

    const msg = try std.fmt.allocPrint(alloc, "PNG successfully created at {s}\n", .{output.?});
    try std.Io.File.stdout().writeStreamingAll(io, msg);
}
