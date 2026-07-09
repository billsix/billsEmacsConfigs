// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
// Scala port of the C texExpToPng CLI (built with scala-cli).
//> using scala "3.5.2"
//> using dep "com.github.scopt::scopt:4.1.0"

import scopt.OParser
import scala.sys.process.*

case class Config(
    exp: Option[String] = None,
    file: Option[String] = None,
    size: Int = 0,
    output: String = "",
    bg: Option[String] = None,
    fg: Option[String] = None
)

def template(e: String): String =
  s"""\\documentclass{standalone}
     |\\usepackage{amsmath}
     |\\begin{document}
     |$e
     |\\end{document}
     |""".stripMargin

// Run cmd; on non-zero exit print "<cmd> command failed" and abort.
def run(cmd: Seq[String]): Unit =
  if cmd.! != 0 then
    System.err.println(s"${cmd.head} command failed")
    sys.exit(1)

@main def main(args: String*): Unit =
  val builder = OParser.builder[Config]
  val parser =
    import builder.*
    OParser.sequence(
      programName("texExpToPng"),
      opt[String]('e', "exp").action((x, c) => c.copy(exp = Some(x))),
      opt[String]('f', "file").action((x, c) => c.copy(file = Some(x))),
      opt[Int]('s', "size").required().action((x, c) => c.copy(size = x)),
      opt[String]('o', "output").required().action((x, c) => c.copy(output = x)),
      opt[String]('b', "bg").action((x, c) => c.copy(bg = Some(x))),
      opt[String]('g', "fg").action((x, c) => c.copy(fg = Some(x)))
    )

  OParser.parse(parser, args, Config()) match
    case Some(cfg) =>
      val expression = (cfg.exp, cfg.file) match
        case (Some(e), _)    => e
        case (None, Some(f)) => scala.io.Source.fromFile(f).mkString
        case (None, None) =>
          System.err.println("one of --exp/-e or --file/-f is required")
          sys.exit(1)

      java.nio.file.Files.writeString(
        java.nio.file.Paths.get("formula.tex"),
        template(expression)
      )

      run(Seq("latex", "formula.tex"))

      val dvipng = Seq("dvipng", "-D", cfg.size.toString, "-T", "tight") ++
        cfg.bg.toSeq.flatMap(b => Seq("-bg", b)) ++
        cfg.fg.toSeq.flatMap(f => Seq("-fg", f)) ++
        Seq("-o", cfg.output, "formula.dvi")
      run(dvipng)

      println(s"PNG successfully created at ${cfg.output}")
    case None => sys.exit(1)
