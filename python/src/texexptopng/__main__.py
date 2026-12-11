"""Render a LaTeX/TeX math expression to a PNG via ``latex`` + ``dvipng``.

Python port of the C ``texExpToPng`` CLI: wrap the expression in a ``standalone``
LaTeX document, compile it to a DVI with ``latex``, then rasterize with ``dvipng``.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

import click

_TEMPLATE = r"""\documentclass{standalone}
\usepackage{amsmath}
\begin{document}
%s
\end{document}
"""


def _run(cmd: list[str]) -> None:
    """Run ``cmd``; on non-zero exit, print its stderr and abort (as the C original)."""
    result = subprocess.run(cmd, check=False, capture_output=True, text=True)
    if result.returncode != 0:
        sys.stderr.write(f"{cmd[0]} command failed\n")
        if result.stderr:
            sys.stderr.write(result.stderr + "\n")
        raise SystemExit(1)


@click.command()
@click.option("--exp", "-e", "expression", help="LaTeX expression to render.")
@click.option(
    "--file",
    "-f",
    "source_file",
    type=click.Path(exists=True, dir_okay=False, path_type=Path),
    help="File containing the LaTeX expression.",
)
@click.option(
    "--size",
    "-s",
    type=int,
    required=True,
    help="DPI size for output.",
)
@click.option("--output", "-o", required=True, help="Output PNG filename.")
@click.option("--bg", "-b", help='dvipng background color, e.g. "Transparent".')
@click.option(
    "--fg",
    "-g",
    help='dvipng foreground color, e.g. "rgb 1.0 1.0 1.0".',
)
def main(
    expression: str | None,
    source_file: Path | None,
    size: int,
    output: str,
    bg: str | None,
    fg: str | None,
) -> None:
    """Render a LaTeX/TeX math expression to a PNG."""
    if not expression and not source_file:
        raise click.UsageError("one of --exp/-e or --file/-f is required")
    if source_file is not None:
        expression = source_file.read_text()

    Path("formula.tex").write_text(_TEMPLATE % expression)

    _run(["latex", "formula.tex"])

    dvipng = ["dvipng", "-D", str(size), "-T", "tight"]
    if bg:
        dvipng += ["-bg", bg]
    if fg:
        dvipng += ["-fg", fg]
    dvipng += ["-o", output, "formula.dvi"]
    _run(dvipng)

    click.echo(f"PNG successfully created at {output}")


if __name__ == "__main__":
    main()
