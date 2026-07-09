#!/usr/bin/env node
/** Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
 *  TypeScript port of the C texExpToPng CLI. */
import { spawnSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
import { Command } from "commander";

const TEMPLATE = `\\documentclass{standalone}
\\usepackage{amsmath}
\\begin{document}
%EXPR%
\\end{document}
`;

/** Run cmd+args; on failure print the tool's stderr and abort (as the C original). */
function run(cmd: string, args: string[]): void {
  const result = spawnSync(cmd, args, { encoding: "utf8" });
  if (result.status !== 0) {
    process.stderr.write(`${cmd} command failed\n`);
    if (result.stderr) process.stderr.write(result.stderr + "\n");
    process.exit(1);
  }
}

const program = new Command();
program
  .option("-e, --exp <expr>", "LaTeX expression to render")
  .option("-f, --file <path>", "file containing the LaTeX expression")
  .requiredOption("-s, --size <dpi>", "DPI size for output")
  .requiredOption("-o, --output <path>", "output PNG filename")
  .option("-b, --bg <color>", 'dvipng background color, e.g. "Transparent"')
  .option("-g, --fg <color>", 'dvipng foreground color, e.g. "rgb 1.0 1.0 1.0"')
  .parse();

const opts = program.opts();

let expression: string | undefined = opts.exp;
if (!expression && !opts.file) {
  process.stderr.write("one of --exp/-e or --file/-f is required\n");
  process.exit(1);
}
if (opts.file) {
  expression = readFileSync(opts.file, "utf8");
}

writeFileSync("formula.tex", TEMPLATE.replace("%EXPR%", expression!));

run("latex", ["formula.tex"]);

const dvipng = ["-D", String(opts.size), "-T", "tight"];
if (opts.bg) dvipng.push("-bg", opts.bg);
if (opts.fg) dvipng.push("-fg", opts.fg);
dvipng.push("-o", opts.output, "formula.dvi");
run("dvipng", dvipng);

process.stdout.write(`PNG successfully created at ${opts.output}\n`);
