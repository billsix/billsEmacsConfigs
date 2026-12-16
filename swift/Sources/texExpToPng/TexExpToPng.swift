// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
//
// Error strategy: `execute` throws `ToolFailure`; `run()` reports it and turns it into
// exit status 1.
import ArgumentParser
import Foundation

/// A tool the program shells out to could not start, or exited with a non-zero status.
struct ToolFailure: Error {
  /// The line reported on stderr.
  let message: String
}

@main
struct TexExpToPng: ParsableCommand {
  static let configuration: CommandConfiguration = CommandConfiguration(
    commandName: "texExpToPng",
    abstract: "Render a LaTeX/TeX math expression to a PNG."
  )

  @Option(
    name: [.customShort("e"), .customLong("exp")],
    help: "LaTeX expression to render"
  )
  var exp: String?

  @Option(
    name: [.customShort("f"), .customLong("file")],
    help: "File containing the LaTeX expression"
  )
  var file: String?

  @Option(
    name: [.customShort("s"), .customLong("size")],
    help: "DPI size for output"
  )
  var size: Int

  @Option(
    name: [.customShort("o"), .customLong("output")],
    help: "Output PNG filename"
  )
  var output: String

  @Option(
    name: [.customShort("b"), .customLong("bg")],
    help: "dvipng background color"
  )
  var background: String?

  @Option(
    name: [.customShort("g"), .customLong("fg")],
    help: "dvipng foreground color"
  )
  var foreground: String?

  func run() throws {
    // The expression: the contents of --file when given, else the --exp text.
    let expression: String
    if let file: String = file {
      expression = try String(contentsOfFile: file, encoding: .utf8)
    } else if let exp: String = exp {
      expression = exp
    } else {
      FileHandle.standardError.write(Data("one of --exp/-e or --file/-f is required\n".utf8))
      throw ExitCode(1)
    }

    let document: String = """
      \\documentclass{standalone}
      \\usepackage{amsmath}
      \\begin{document}
      \(expression)
      \\end{document}

      """
    try document.write(toFile: "formula.tex", atomically: true, encoding: .utf8)

    // Runs `arguments` through /usr/bin/env (so PATH resolves latex and dvipng) and
    // waits for it; stderr is inherited.
    func execute(_ arguments: [String]) throws(ToolFailure) {
      let process: Process = Process()
      process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
      process.arguments = arguments
      do {
        try process.run()
      } catch {
        throw ToolFailure(message: "failed to run \(arguments[0]): \(error)")
      }
      process.waitUntilExit()
      if process.terminationStatus != 0 {
        throw ToolFailure(message: "\(arguments[0]) command failed")
      }
    }

    do {
      try execute(["latex", "formula.tex"])
      try execute(
        ["dvipng", "-D", String(size), "-T", "tight"]
          + (background.map { ["-bg", $0] } ?? [])
          + (foreground.map { ["-fg", $0] } ?? [])
          + ["-o", output, "formula.dvi"]
      )
    } catch {
      // `execute` throws only `ToolFailure`, so the do block's `error` has that type.
      FileHandle.standardError.write(Data("\(error.message)\n".utf8))
      throw ExitCode(1)
    }

    print("PNG successfully created at \(output)")
  }
}
