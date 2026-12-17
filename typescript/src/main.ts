#!/usr/bin/env node
/**
 * Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
 *
 * Error strategy: a helper throws `ToolFailedError`; `main` reports it and sets the
 * exit status to 1.
 */
import { spawnSync, type SpawnSyncReturns } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
import { Command } from "commander";

/** The parsed command line; commander leaves an absent option `undefined`. */
interface Options {
  exp?: string;
  file?: string;
  size: string;
  output: string;
  bg?: string;
  fg?: string;
}

/** A tool the program shells out to exited with a non-zero status. */
class ToolFailedError extends Error {}

const TEMPLATE: string = `\\documentclass{standalone}
\\usepackage{amsmath}
\\begin{document}
%EXPR%
\\end{document}
`;

/**
 * Runs `command` with `args` and waits for it.
 *
 * @param command The program to run, found on PATH.
 * @param args Its arguments, passed without shell quoting.
 * @throws ToolFailedError when it exits with a non-zero status; the message carries
 *   the tool's stderr.
 */
function run(command: string, args: string[]): void {
  const result: SpawnSyncReturns<string> = spawnSync(command, args, {
    encoding: "utf8",
  });
  if (result.status !== 0) {
    throw new ToolFailedError(`${command} command failed\n${result.stderr}`);
  }
}

/** Parses the command line, renders the PNG, and sets the exit status. */
function main(): void {
  const options: Options = new Command()
    .option("-e, --exp <expr>", "LaTeX expression to render")
    .option("-f, --file <path>", "file containing the LaTeX expression")
    .requiredOption("-s, --size <dpi>", "DPI size for output")
    .requiredOption("-o, --output <path>", "output PNG filename")
    .option("-b, --bg <color>", 'dvipng background color, e.g. "Transparent"')
    .option(
      "-g, --fg <color>",
      'dvipng foreground color, e.g. "rgb 1.0 1.0 1.0"',
    )
    .parse()
    .opts<Options>();

  // The expression: the contents of --file when given, else the --exp text.
  const expression: string | undefined =
    options.file === undefined
      ? options.exp
      : readFileSync(options.file, "utf8");
  if (expression === undefined) {
    process.stderr.write("one of --exp/-e or --file/-f is required\n");
    process.exitCode = 1;
    return;
  }
  writeFileSync("formula.tex", TEMPLATE.replace("%EXPR%", expression));

  try {
    run("latex", ["formula.tex"]);
    run("dvipng", [
      "-D",
      options.size,
      "-T",
      "tight",
      ...(options.bg === undefined ? [] : ["-bg", options.bg]),
      ...(options.fg === undefined ? [] : ["-fg", options.fg]),
      "-o",
      options.output,
      "formula.dvi",
    ]);
  } catch (error: unknown) {
    if (!(error instanceof ToolFailedError)) {
      throw error;
    }
    process.stderr.write(`${error.message}\n`);
    process.exitCode = 1;
    return;
  }

  process.stdout.write(`PNG successfully created at ${options.output}\n`);
}

main();
