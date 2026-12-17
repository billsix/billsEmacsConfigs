// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
import com.github.ajalt.clikt.core.CliktCommand
import com.github.ajalt.clikt.core.CliktError
import com.github.ajalt.clikt.core.UsageError
import com.github.ajalt.clikt.parameters.options.option
import com.github.ajalt.clikt.parameters.options.required
import com.github.ajalt.clikt.parameters.types.int
import java.io.File

/** The `texExpToPng` command: renders a LaTeX expression to a PNG. */
class TexExpToPng : CliktCommand(name = "texExpToPng") {
    private val exp: String? by option("-e", "--exp", help = "LaTeX expression to render")
    private val file: String? by option(
        "-f",
        "--file",
        help = "File containing the LaTeX expression",
    )
    private val size: Int by option("-s", "--size", help = "DPI size for output").int().required()
    private val output: String by option("-o", "--output", help = "Output PNG filename").required()
    private val bg: String? by option("-b", "--bg", help = "dvipng background color")
    private val fg: String? by option("-g", "--fg", help = "dvipng foreground color")

    override fun run() {
        // The expression, from --exp or else read from --file.
        val expression: String =
            exp ?: file?.let { path: String -> File(path).readText() }
                ?: throw UsageError("one of --exp/-e or --file/-f is required")

        File("formula.tex").writeText(
            """
            |\documentclass{standalone}
            |\usepackage{amsmath}
            |\begin{document}
            |$expression
            |\end{document}
            |
            """.trimMargin(),
        )

        exec(listOf("latex", "formula.tex"))
        exec(
            listOf("dvipng", "-D", size.toString(), "-T", "tight") +
                listOfNotNull(bg).flatMap { color: String -> listOf("-bg", color) } +
                listOfNotNull(fg).flatMap { color: String -> listOf("-fg", color) } +
                listOf("-o", output, "formula.dvi"),
        )

        println("PNG successfully created at $output")
    }

    // Run cmd with the tool's output inherited, so its messages show; throw a
    // CliktError, which clikt prints before exiting 1, if it exits non-zero.
    private fun exec(cmd: List<String>) {
        if (ProcessBuilder(cmd).inheritIO().start().waitFor() != 0) {
            throw CliktError("${cmd[0]} command failed")
        }
    }
}

fun main(args: Array<String>): Unit = TexExpToPng().main(args)
