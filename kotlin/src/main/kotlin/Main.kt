// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
// Kotlin port of the C texExpToPng CLI.
import com.github.ajalt.clikt.core.CliktCommand
import com.github.ajalt.clikt.parameters.options.option
import com.github.ajalt.clikt.parameters.options.required
import com.github.ajalt.clikt.parameters.types.int
import java.io.File
import kotlin.system.exitProcess

class TexExpToPng : CliktCommand(name = "texExpToPng") {
    private val exp by option("-e", "--exp", help = "LaTeX expression to render")
    private val file by option("-f", "--file", help = "File containing the LaTeX expression")
    private val size by option("-s", "--size", help = "DPI size for output").int().required()
    private val output by option("-o", "--output", help = "Output PNG filename").required()
    private val bg by option("-b", "--bg", help = "dvipng background color")
    private val fg by option("-g", "--fg", help = "dvipng foreground color")

    override fun run() {
        val expression = when {
            exp != null -> exp!!
            file != null -> File(file!!).readText()
            else -> {
                System.err.println("one of --exp/-e or --file/-f is required")
                exitProcess(1)
            }
        }

        File("formula.tex").writeText(
            "\\documentclass{standalone}\n" +
                "\\usepackage{amsmath}\n" +
                "\\begin{document}\n" +
                "$expression\n" +
                "\\end{document}\n"
        )

        exec(listOf("latex", "formula.tex"))

        val dvipng = mutableListOf("dvipng", "-D", size.toString(), "-T", "tight")
        bg?.let { dvipng += listOf("-bg", it) }
        fg?.let { dvipng += listOf("-fg", it) }
        dvipng += listOf("-o", output, "formula.dvi")
        exec(dvipng)

        println("PNG successfully created at $output")
    }

    // Run cmd; stderr is inherited so the tool's messages show. Exits with
    // status 1 on failure (mirrors the C original).
    private fun exec(cmd: List<String>) {
        if (ProcessBuilder(cmd).inheritIO().start().waitFor() != 0) {
            System.err.println("${cmd[0]} command failed")
            exitProcess(1)
        }
    }
}

fun main(args: Array<String>) = TexExpToPng().main(args)
