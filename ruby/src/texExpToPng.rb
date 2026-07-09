#!/usr/bin/env ruby
# frozen_string_literal: true

# Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
# Ruby port of the C texExpToPng CLI.
require "optparse"

# Run cmd; on non-zero exit print "<cmd> command failed" and abort.
def run(*cmd)
  return if system(*cmd)

  warn "#{cmd[0]} command failed"
  exit 1
end

options = {}
OptionParser.new do |o|
  o.on("-e", "--exp EXPR", "LaTeX expression to render") { |v| options[:exp] = v }
  o.on("-f", "--file FILE", "File containing the LaTeX expression") { |v| options[:file] = v }
  o.on("-s", "--size SIZE", Integer, "DPI size for output") { |v| options[:size] = v }
  o.on("-o", "--output FILE", "Output PNG filename") { |v| options[:output] = v }
  o.on("-b", "--bg COLOR", "dvipng background color") { |v| options[:bg] = v }
  o.on("-g", "--fg COLOR", "dvipng foreground color") { |v| options[:fg] = v }
end.parse!

if options[:exp].nil? && options[:file].nil?
  warn "one of --exp/-e or --file/-f is required"
  exit 1
end
if options[:size].nil? || options[:output].nil?
  warn "--size and --output are required"
  exit 1
end

expression = options[:exp] || File.read(options[:file])

File.write("formula.tex", <<~TEX)
  \\documentclass{standalone}
  \\usepackage{amsmath}
  \\begin{document}
  #{expression}
  \\end{document}
TEX

run("latex", "formula.tex")

dvipng = ["dvipng", "-D", options[:size].to_s, "-T", "tight"]
dvipng += ["-bg", options[:bg]] if options[:bg]
dvipng += ["-fg", options[:fg]] if options[:fg]
dvipng += ["-o", options[:output], "formula.dvi"]
run(*dvipng)

puts "PNG successfully created at #{options[:output]}"
