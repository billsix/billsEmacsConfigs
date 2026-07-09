// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
// Java port of the C texExpToPng CLI.
package texexptopng;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.Callable;
import picocli.CommandLine;
import picocli.CommandLine.Option;

@CommandLine.Command(name = "texExpToPng", description = "render LaTeX formulas to PNG")
public class Main implements Callable<Integer> {

  @Option(names = {"-e", "--exp"}, description = "LaTeX expression to render")
  String expression;

  @Option(names = {"-f", "--file"}, description = "File containing the LaTeX expression")
  Path file;

  @Option(names = {"-s", "--size"}, required = true, description = "DPI size for output")
  int size;

  @Option(names = {"-o", "--output"}, required = true, description = "Output PNG filename")
  String output;

  @Option(names = {"-b", "--bg"}, description = "dvipng background color")
  String bg;

  @Option(names = {"-g", "--fg"}, description = "dvipng foreground color")
  String fg;

  private static final String TEMPLATE =
      "\\documentclass{standalone}\n"
          + "\\usepackage{amsmath}\n"
          + "\\begin{document}\n"
          + "%s\n"
          + "\\end{document}\n";

  // Run cmd; stderr is inherited so the tool's messages show. Exits with status 1
  // on failure (mirrors the C original).
  private static void run(List<String> cmd) throws Exception {
    Process p = new ProcessBuilder(cmd).inheritIO().start();
    if (p.waitFor() != 0) {
      System.err.println(cmd.get(0) + " command failed");
      System.exit(1);
    }
  }

  @Override
  public Integer call() throws Exception {
    if (expression == null && file == null) {
      System.err.println("one of --exp/-e or --file/-f is required");
      return 1;
    }
    String expr = expression;
    if (file != null) {
      expr = Files.readString(file);
    }
    Files.writeString(Path.of("formula.tex"), String.format(TEMPLATE, expr));

    run(List.of("latex", "formula.tex"));

    List<String> dvipng =
        new ArrayList<>(List.of("dvipng", "-D", String.valueOf(size), "-T", "tight"));
    if (bg != null) {
      dvipng.add("-bg");
      dvipng.add(bg);
    }
    if (fg != null) {
      dvipng.add("-fg");
      dvipng.add(fg);
    }
    dvipng.add("-o");
    dvipng.add(output);
    dvipng.add("formula.dvi");
    run(dvipng);

    System.out.println("PNG successfully created at " + output);
    return 0;
  }

  public static void main(String[] args) {
    System.exit(new CommandLine(new Main()).execute(args));
  }
}
