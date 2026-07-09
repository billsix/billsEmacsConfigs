#!/usr/bin/env nu
# Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
# Nushell port of the C texExpToPng CLI.

def main [
    --exp (-e): string = ""       # LaTeX expression to render
    --file (-f): string = ""      # file containing the LaTeX expression
    --size (-s): int = 0          # DPI size for output
    --output (-o): string = ""    # output PNG filename
    --bg (-b): string = ""        # dvipng background color
    --fg (-g): string = ""        # dvipng foreground color
] {
    mut expression = $exp
    if ($exp | is-empty) and ($file | is-empty) {
        print -e "one of --exp/-e or --file/-f is required"
        exit 1
    }
    if $size == 0 or ($output | is-empty) {
        print -e "--size and --output are required"
        exit 1
    }
    if not ($file | is-empty) {
        $expression = (open --raw $file | decode utf-8)
    }

    let doc = ("\\documentclass{standalone}\n"
        + "\\usepackage{amsmath}\n"
        + "\\begin{document}\n"
        + $expression
        + "\n\\end{document}\n")
    $doc | save -f formula.tex

    let latex = (do { ^latex formula.tex } | complete)
    if $latex.exit_code != 0 {
        print -e "latex command failed"
        print -e $latex.stderr
        exit 1
    }

    let args = (["-D" ($size | into string) "-T" "tight"]
        | append (if ($bg | is-empty) { [] } else { ["-bg" $bg] })
        | append (if ($fg | is-empty) { [] } else { ["-fg" $fg] })
        | append ["-o" $output "formula.dvi"])

    let dvipng = (do { ^dvipng ...$args } | complete)
    if $dvipng.exit_code != 0 {
        print -e "dvipng command failed"
        print -e $dvipng.stderr
        exit 1
    }

    print $"PNG successfully created at ($output)"
}
