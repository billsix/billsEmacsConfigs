# frozen_string_literal: true

require "minitest/autorun"
require_relative "../src/tex_exp_to_png"

# The pure parts of TexExpToPng: the LaTeX document and the argument lists.
class TestTexExpToPng < Minitest::Test
  def test_template_wraps_the_expression_in_a_standalone_document
    assert_equal(
      "\\documentclass{standalone}\n\\usepackage{amsmath}\n\\begin{document}\nx^2\n\\end{document}\n",
      TexExpToPng.template("x^2"),
    )
  end

  def test_dvipng_args_adds_a_color_flag_only_for_a_color_given
    assert_equal(
      ["-D", "800", "-T", "tight", "-fg", "Red", "-o", "out.png", "formula.dvi"],
      TexExpToPng.dvipng_args(size: 800, output: "out.png", background: nil, foreground: "Red"),
    )
  end

  def test_parse_rejects_a_command_line_without_an_expression
    assert_raises(TexExpToPng::Error) { TexExpToPng.parse(["--size", "800", "--output", "out.png"]) }
  end
end
