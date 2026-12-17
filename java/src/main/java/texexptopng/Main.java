// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
package texexptopng;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Optional;
import java.util.concurrent.Callable;
import java.util.function.Function;
import java.util.stream.Stream;
import picocli.CommandLine;
import picocli.CommandLine.Option;

/** The {@code texExpToPng} command: renders a LaTeX expression to a PNG. */
@CommandLine.Command(name = "texExpToPng", description = "render LaTeX formulas to PNG")
public class Main implements Callable<Integer> {

  @Option(
      names = {"-e", "--exp"},
      description = "LaTeX expression to render")
  String expression;

  @Option(
      names = {"-f", "--file"},
      description = "File containing the LaTeX expression")
  Path file;

  @Option(
      names = {"-s", "--size"},
      required = true,
      description = "DPI size for output")
  int size;

  @Option(
      names = {"-o", "--output"},
      required = true,
      description = "Output PNG filename")
  String output;

  @Option(
      names = {"-b", "--bg"},
      description = "dvipng background color")
  String bg;

  @Option(
      names = {"-g", "--fg"},
      description = "dvipng foreground color")
  String fg;

  // Run command with the tool's output inherited, so its messages show; throw if it
  // exits non-zero.
  private static void run(List<String> command) throws IOException, InterruptedException {
    Process process = new ProcessBuilder(command).inheritIO().start();
    if (process.waitFor() != 0) {
      throw new IOException(command.getFirst() + " command failed");
    }
  }

  @Override
  public Integer call() throws IOException, InterruptedException {
    if (expression == null && file == null) {
      System.err.println("one of --exp/-e or --file/-f is required");
      return 1;
    }
    // The standalone LaTeX document around the expression.
    Files.writeString(
        Path.of("formula.tex"),
        """
        \\documentclass{standalone}
        \\usepackage{amsmath}
        \\begin{document}
        %s
        \\end{document}
        """
            .formatted(file != null ? Files.readString(file) : expression));

    run(List.of("latex", "formula.tex"));

    List<String> dvipng =
        Stream.of(
                Stream.of("dvipng", "-D", String.valueOf(size), "-T", "tight"),
                Optional.ofNullable(bg).stream().flatMap((String color) -> Stream.of("-bg", color)),
                Optional.ofNullable(fg).stream().flatMap((String color) -> Stream.of("-fg", color)),
                Stream.of("-o", output, "formula.dvi"))
            .flatMap(Function.identity())
            .toList();
    run(dvipng);

    System.out.println("PNG successfully created at " + output);
    return 0;
  }

  /**
   * Runs the command and exits with its status: 0 on success, 1 on a usage error or a failed tool,
   * whose message is printed once here.
   */
  public static void main(String[] args) {
    System.exit(
        new CommandLine(new Main())
            .setExecutionExceptionHandler(
                (Exception exception,
                    CommandLine commandLine,
                    CommandLine.ParseResult parseResult) -> {
                  commandLine.getErr().println(exception.getMessage());
                  return 1;
                })
            .execute(args));
  }
}
