//! Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
//!
//! Rust port of the C `texExpToPng` CLI: wrap the expression in a `standalone`
//! LaTeX document, compile to a DVI with `latex`, then rasterize with `dvipng`.

use std::fs;
use std::process::{exit, Command};

use clap::Parser;

const TEMPLATE: &str = r"\documentclass{standalone}
\usepackage{amsmath}
\begin{document}
%EXPR%
\end{document}
";

/// Render a LaTeX/TeX math expression to a PNG.
#[derive(Parser)]
#[command(name = "texExpToPng", about = "render LaTeX formulas to PNG")]
struct Cli {
    /// LaTeX expression to render
    #[arg(short = 'e', long = "exp")]
    expression: Option<String>,

    /// File containing the LaTeX expression
    #[arg(short = 'f', long = "file")]
    file: Option<String>,

    /// DPI size for output
    #[arg(short = 's', long = "size")]
    size: u32,

    /// Output PNG filename
    #[arg(short = 'o', long = "output")]
    output: String,

    /// dvipng background color, e.g. "Transparent"
    #[arg(short = 'b', long = "bg")]
    bg: Option<String>,

    /// dvipng foreground color, e.g. "rgb 1.0 1.0 1.0"
    #[arg(short = 'g', long = "fg")]
    fg: Option<String>,
}

/// Run `cmd`; on failure, print its stderr and abort (mirrors the C original).
fn run(cmd: &mut Command) {
    let program = cmd.get_program().to_string_lossy().into_owned();
    let output = cmd.output().unwrap_or_else(|e| {
        eprintln!("failed to run {program}: {e}");
        exit(1);
    });
    if !output.status.success() {
        eprintln!("{program} command failed");
        let stderr = String::from_utf8_lossy(&output.stderr);
        if !stderr.trim().is_empty() {
            eprintln!("{stderr}");
        }
        exit(1);
    }
}

fn main() {
    let cli = Cli::parse();

    let expression = match (cli.expression, cli.file) {
        (Some(e), _) => e,
        (None, Some(f)) => fs::read_to_string(&f).unwrap_or_else(|e| {
            eprintln!("Error reading file '{f}': {e}");
            exit(1);
        }),
        (None, None) => {
            eprintln!("one of --exp/-e or --file/-f is required");
            exit(1);
        }
    };

    fs::write("formula.tex", TEMPLATE.replace("%EXPR%", &expression))
        .unwrap_or_else(|e| {
            eprintln!("Failed to write formula.tex: {e}");
            exit(1);
        });

    run(Command::new("latex").arg("formula.tex"));

    let mut dvipng = Command::new("dvipng");
    dvipng.args(["-D", &cli.size.to_string(), "-T", "tight"]);
    if let Some(bg) = &cli.bg {
        dvipng.args(["-bg", bg]);
    }
    if let Some(fg) = &cli.fg {
        dvipng.args(["-fg", fg]);
    }
    dvipng.args(["-o", &cli.output, "formula.dvi"]);
    run(&mut dvipng);

    println!("PNG successfully created at {}", cli.output);
}
