#!/usr/bin/env nu
# Renders a LaTeX/TeX math expression to a PNG: writes it into a standalone
# LaTeX document, runs `latex`, then `dvipng`. A failing external command is
# captured with `complete` and raised with `error make`, its stderr in the
# message; an uncaught error ends the script with exit status 1.

# The dvipng arguments that rasterize formula.dvi at `size` DPI into `output`,
# with the colors that are given.
@example "a foreground color only" { texexptopng-dvipng-args 800 out.png --foreground Red } --result [-D "800" -T tight -fg Red -o out.png formula.dvi]
export def texexptopng-dvipng-args [
    size: int                       # DPI of the PNG
    output: string                  # the PNG's file name
    --background (-b): string       # dvipng background color
    --foreground (-f): string       # dvipng foreground color
]: nothing -> list<string> {
    ["-D" ($size | into string) "-T" "tight"]
    | append (if $background == null { [] } else { ["-bg" $background] })
    | append (if $foreground == null { [] } else { ["-fg" $foreground] })
    | append ["-o" $output "formula.dvi"]
}

# Runs an external program with its arguments; raises an error carrying its
# stderr when it exits non-zero.
def texexptopng-run [program: string, arguments: list<string>]: nothing -> nothing {
    let result: record<stdout: string, stderr: string, exit_code: int> = (
        run-external $program ...$arguments | complete
    )
    if $result.exit_code != 0 {
        error make { msg: $"($program) command failed\n($result.stderr)" }
    }
}

# Render a LaTeX/TeX math expression to a PNG. The flag names are the ones
# every texExpToPng port shares.
def main [
    --exp (-e): string              # LaTeX expression to render
    --file (-f): string             # file containing the LaTeX expression
    --size (-s): int                # DPI size for output
    --output (-o): string           # output PNG filename
    --bg (-b): string               # dvipng background color
    --fg (-g): string               # dvipng foreground color
]: nothing -> nothing {
    if $exp == null and $file == null {
        error make { msg: "one of --exp/-e or --file/-f is required" }
    } else if $size == null or $output == null {
        error make { msg: "--size and --output are required" }
    } else {
        # the expression, from --exp or else from the file --file names
        (if $exp != null { $exp } else { open --raw $file | decode utf-8 })
        | $"\\documentclass{standalone}\n\\usepackage{amsmath}\n\\begin{document}\n($in)\n\\end{document}\n"
        | save --force formula.tex
        texexptopng-run latex [formula.tex]
        texexptopng-run dvipng (texexptopng-dvipng-args $size $output --background $bg --foreground $fg)
        print $"PNG successfully created at ($output)"
    }
}
