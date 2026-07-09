// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
// Swift port of the C texExpToPng CLI.
import ArgumentParser
import Foundation

@main
struct TexExpToPng: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "texExpToPng",
        abstract: "Render a LaTeX/TeX math expression to a PNG."
    )

    @Option(name: [.customShort("e"), .customLong("exp")], help: "LaTeX expression to render")
    var exp: String?

    @Option(name: [.customShort("f"), .customLong("file")], help: "File containing the LaTeX expression")
    var file: String?

    @Option(name: [.customShort("s"), .customLong("size")], help: "DPI size for output")
    var size: Int

    @Option(name: [.customShort("o"), .customLong("output")], help: "Output PNG filename")
    var output: String

    @Option(name: [.customShort("b"), .customLong("bg")], help: "dvipng background color")
    var bg: String?

    @Option(name: [.customShort("g"), .customLong("fg")], help: "dvipng foreground color")
    var fg: String?

    func run() throws {
        var expression = exp
        if expression == nil && file == nil {
            FileHandle.standardError.write(Data("one of --exp/-e or --file/-f is required\n".utf8))
            throw ExitCode(1)
        }
        if let file = file {
            expression = try String(contentsOfFile: file, encoding: .utf8)
        }

        let doc = """
            \\documentclass{standalone}
            \\usepackage{amsmath}
            \\begin{document}
            \(expression!)
            \\end{document}

            """
        try doc.write(toFile: "formula.tex", atomically: true, encoding: .utf8)

        exec(["latex", "formula.tex"])

        var dvipng = ["dvipng", "-D", String(size), "-T", "tight"]
        if let bg = bg { dvipng += ["-bg", bg] }
        if let fg = fg { dvipng += ["-fg", fg] }
        dvipng += ["-o", output, "formula.dvi"]
        exec(dvipng)

        print("PNG successfully created at \(output)")
    }

    // Run args via /usr/bin/env (so PATH resolves latex/dvipng); stderr inherited.
    // Aborts with status 1 on failure (mirrors the C original).
    func exec(_ args: [String]) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        p.arguments = args
        do {
            try p.run()
        } catch {
            FileHandle.standardError.write(Data("failed to run \(args[0]): \(error)\n".utf8))
            TexExpToPng.exit(withError: ExitCode(1))
        }
        p.waitUntilExit()
        if p.terminationStatus != 0 {
            FileHandle.standardError.write(Data("\(args[0]) command failed\n".utf8))
            TexExpToPng.exit(withError: ExitCode(1))
        }
    }
}
