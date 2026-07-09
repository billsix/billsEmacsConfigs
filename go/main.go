// Command texExpToPng renders a LaTeX/TeX math expression to a PNG via
// `latex` + `dvipng`. Go port of the C texExpToPng CLI.
package main

import (
	"fmt"
	"os"
	"os/exec"
	"strconv"

	flag "github.com/spf13/pflag"
)

const template = `\documentclass{standalone}
\usepackage{amsmath}
\begin{document}
%s
\end{document}
`

// run executes name+args; on failure it prints the tool's output and aborts
// (mirrors the C original).
func run(name string, args ...string) {
	out, err := exec.Command(name, args...).CombinedOutput()
	if err != nil {
		fmt.Fprintf(os.Stderr, "%s command failed\n", name)
		if len(out) > 0 {
			os.Stderr.Write(out)
			fmt.Fprintln(os.Stderr)
		}
		os.Exit(1)
	}
}

func main() {
	expression := flag.StringP("exp", "e", "", "LaTeX expression to render")
	file := flag.StringP("file", "f", "", "File containing the LaTeX expression")
	size := flag.IntP("size", "s", 0, "DPI size for output")
	output := flag.StringP("output", "o", "", "Output PNG filename")
	bg := flag.StringP("bg", "b", "", `dvipng background color, e.g. "Transparent"`)
	fg := flag.StringP("fg", "g", "", `dvipng foreground color, e.g. "rgb 1.0 1.0 1.0"`)
	flag.Parse()

	if *expression == "" && *file == "" {
		fmt.Fprintln(os.Stderr, "one of --exp/-e or --file/-f is required")
		os.Exit(1)
	}
	if *size == 0 || *output == "" {
		fmt.Fprintln(os.Stderr, "--size and --output are required")
		os.Exit(1)
	}

	expr := *expression
	if *file != "" {
		data, err := os.ReadFile(*file)
		if err != nil {
			fmt.Fprintf(os.Stderr, "Error reading file '%s': %v\n", *file, err)
			os.Exit(1)
		}
		expr = string(data)
	}

	doc := fmt.Sprintf(template, expr)
	if err := os.WriteFile("formula.tex", []byte(doc), 0o644); err != nil {
		fmt.Fprintf(os.Stderr, "Failed to write formula.tex: %v\n", err)
		os.Exit(1)
	}

	run("latex", "formula.tex")

	dvipng := []string{"-D", strconv.Itoa(*size), "-T", "tight"}
	if *bg != "" {
		dvipng = append(dvipng, "-bg", *bg)
	}
	if *fg != "" {
		dvipng = append(dvipng, "-fg", *fg)
	}
	dvipng = append(dvipng, "-o", *output, "formula.dvi")
	run("dvipng", dvipng...)

	fmt.Printf("PNG successfully created at %s\n", *output)
}
