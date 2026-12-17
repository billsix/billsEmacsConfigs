#!/usr/bin/env ruby
# frozen_string_literal: true

require "optparse"

# Renders a LaTeX/TeX math expression to a PNG: writes it into a standalone
# LaTeX document, runs `latex`, then `dvipng`. A failure raises
# TexExpToPng::Error; main prints its message and returns exit status 1.
module TexExpToPng
  # A failure reported to the user as a message on stderr.
  class Error < StandardError; end

  # A parsed, validated command line.
  Options = Data.define(:expression, :size, :output, :background, :foreground)

  # A standalone LaTeX document, with amsmath, whose body is the expression.
  def self.template(expression)
    <<~TEX
      \\documentclass{standalone}
      \\usepackage{amsmath}
      \\begin{document}
      #{expression}
      \\end{document}
    TEX
  end

  # The dvipng arguments that rasterize formula.dvi at size DPI into output,
  # with the background and foreground colors that are given.
  def self.dvipng_args(size:, output:, background:, foreground:)
    ["-D", size.to_s, "-T", "tight"] +
      (background ? ["-bg", background] : []) +
      (foreground ? ["-fg", foreground] : []) +
      ["-o", output, "formula.dvi"]
  end

  # Runs the command, an argument list that no shell sees; raises Error when it
  # exits non-zero or cannot start.
  def self.run(*command)
    raise Error, "#{command.first} command failed" unless system(*command)
  end

  # Parses the command-line arguments into Options; raises Error, or
  # OptionParser::ParseError, on a command line it cannot use.
  def self.parse(arguments) # rubocop:disable Metrics/AbcSize -- one typed local and one parser.on per option
    expression = nil #: String?
    file = nil #: String?
    size = nil #: Integer?
    output = nil #: String?
    background = nil #: String?
    foreground = nil #: String?
    OptionParser.new do |parser|
      parser.on("-e", "--exp EXPR", "LaTeX expression to render") { |value| expression = value }
      parser.on("-f", "--file FILE", "File containing the LaTeX expression") { |value| file = value }
      parser.on("-s", "--size SIZE", Integer, "DPI size for output") { |value| size = value }
      parser.on("-o", "--output FILE", "Output PNG filename") { |value| output = value }
      parser.on("-b", "--bg COLOR", "dvipng background color") { |value| background = value }
      parser.on("-g", "--fg COLOR", "dvipng foreground color") { |value| foreground = value }
    end.parse(arguments)
    raise Error, "--size and --output are required" if size.nil? || output.nil?

    Options.new(
      expression: expression || File.read(file || raise(Error, "one of --exp/-e or --file/-f is required")),
      size:,
      output:,
      background:,
      foreground:,
    )
  end

  # Writes formula.tex in the current directory, runs latex on it, then dvipng
  # into the output file.
  def self.render(options)
    File.write("formula.tex", template(options.expression))
    run("latex", "formula.tex")
    run(
      "dvipng",
      *dvipng_args(
        size: options.size,
        output: options.output,
        background: options.background,
        foreground: options.foreground,
      ),
    )
  end

  # The program: parses the arguments and renders; returns the exit status,
  # printing a failure's message to stderr.
  def self.main(arguments)
    options = parse(arguments) #: Options
    render(options)
    puts "PNG successfully created at #{options.output}"
    0
  rescue Error, OptionParser::ParseError, SystemCallError => e
    warn e.message
    1
  end
end

exit(TexExpToPng.main(ARGV)) if $PROGRAM_NAME == __FILE__
