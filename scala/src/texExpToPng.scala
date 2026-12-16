// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
import scopt.OParser
import scala.sys.process.*
import scala.util.Using

case class Config(
    exp: Option[String] = None,
    file: Option[String] = None,
    size: Int = 0,
    output: String = "",
    bg: Option[String] = None,
    fg: Option[String] = None,
)

/** Thrown when an external tool exits non-zero; `main` prints the message and exits 1. */
class ToolFailed(message: String) extends Exception(message)

// Run cmd with this process's stdin, so latex sees end of input after an error
// instead of waiting for it; throw ToolFailed if it exits non-zero.
def run(cmd: Seq[String]): Unit =
  if cmd.!< != 0 then throw ToolFailed(s"${cmd.head} command failed")

@main def main(args: String*): Unit =
  val builder: scopt.OParserBuilder[Config] = OParser.builder[Config]
  val parser: OParser[Unit, Config] =
    import builder.*
    OParser.sequence(
      programName("texExpToPng"),
      opt[String]('e', "exp").action((x, c) => c.copy(exp = Some(x))),
      opt[String]('f', "file").action((x, c) => c.copy(file = Some(x))),
      opt[Int]('s', "size").required().action((x, c) => c.copy(size = x)),
      opt[String]('o', "output").required().action((x, c) => c.copy(output = x)),
      opt[String]('b', "bg").action((x, c) => c.copy(bg = Some(x))),
      opt[String]('g', "fg").action((x, c) => c.copy(fg = Some(x))),
    )

  OParser.parse(parser, args, Config()) match
    case Some(cfg) =>
      val expression: String = (cfg.exp, cfg.file) match
        case (Some(e), _)    => e
        case (None, Some(f)) => Using.resource(scala.io.Source.fromFile(f))(_.mkString)
        case (None, None)    =>
          System.err.println("one of --exp/-e or --file/-f is required")
          sys.exit(1)

      java.nio.file.Files.writeString(
        java.nio.file.Paths.get("formula.tex"),
        s"""\\documentclass{standalone}
           |\\usepackage{amsmath}
           |\\begin{document}
           |$expression
           |\\end{document}
           |""".stripMargin,
      ): Unit

      try
        run(Seq("latex", "formula.tex"))
        run(
          Seq("dvipng", "-D", cfg.size.toString, "-T", "tight") ++
            cfg.bg.toSeq.flatMap(b => Seq("-bg", b)) ++
            cfg.fg.toSeq.flatMap(f => Seq("-fg", f)) ++
            Seq("-o", cfg.output, "formula.dvi")
        )
      catch
        case failure: ToolFailed =>
          System.err.println(failure.getMessage)
          sys.exit(1)

      println(s"PNG successfully created at ${cfg.output}")
    case None => sys.exit(1)
