// Texexptopng renders a LaTeX/TeX math expression to a PNG with `latex` and
// `dvipng`.
//
// Usage:
//
//	texExpToPng (--exp EXPRESSION | --file PATH) --size DPI --output PNG [--bg COLOR] [--fg COLOR]
package main

import (
	"fmt"
	"os"
	"os/exec"
	"strconv"

	flag "github.com/spf13/pflag"
)

const template string = `\documentclass{standalone}
\usepackage{amsmath}
\begin{document}
%s
\end{document}
`

// run runs the program name with args. If it fails, the error carries the
// program's combined stdout and stderr.
func run(name string, args ...string) error {
	out, err := exec.Command(name, args...).CombinedOutput()
	if err != nil {
		return fmt.Errorf("%s command failed: %w\n%s", name, err, out)
	}
	return nil
}

// dvipngArgs returns the dvipng arguments that render formula.dvi at size DPI
// into output, with the background and foreground colors bg and fg when they
// are not empty.
func dvipngArgs(size int, bg string, fg string, output string) []string {
	var args []string = []string{"-D", strconv.Itoa(size), "-T", "tight"}
	if bg != "" {
		args = append(args, "-bg", bg)
	}
	if fg != "" {
		args = append(args, "-fg", fg)
	}
	return append(args, "-o", output, "formula.dvi")
}

func main() {
	var expression *string = flag.StringP("exp", "e", "", "LaTeX expression to render")
	var file *string = flag.StringP("file", "f", "", "File containing the LaTeX expression")
	var size *int = flag.IntP("size", "s", 0, "DPI size for output")
	var output *string = flag.StringP("output", "o", "", "Output PNG filename")
	var bg *string = flag.StringP(
		"bg",
		"b",
		"",
		`dvipng background color, e.g. "Transparent"`,
	)
	var fg *string = flag.StringP(
		"fg",
		"g",
		"",
		`dvipng foreground color, e.g. "rgb 1.0 1.0 1.0"`,
	)
	flag.Parse()

	if *expression == "" && *file == "" {
		fmt.Fprintln(os.Stderr, "one of --exp/-e or --file/-f is required")
		os.Exit(1)
	}
	if *size == 0 || *output == "" {
		fmt.Fprintln(os.Stderr, "--size and --output are required")
		os.Exit(1)
	}

	var latexSource string = *expression
	if *file != "" {
		data, err := os.ReadFile(*file)
		if err != nil {
			fmt.Fprintf(os.Stderr, "read %s: %v\n", *file, err)
			os.Exit(1)
		}
		latexSource = string(data)
	}

	// The standalone LaTeX document around the expression.
	if err := os.WriteFile(
		"formula.tex",
		[]byte(fmt.Sprintf(template, latexSource)),
		0o644,
	); err != nil {
		fmt.Fprintf(os.Stderr, "write formula.tex: %v\n", err)
		os.Exit(1)
	}

	if err := run("latex", "formula.tex"); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	if err := run("dvipng", dvipngArgs(*size, *bg, *fg, *output)...); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}

	fmt.Printf("PNG successfully created at %s\n", *output)
}
