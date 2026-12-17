(* Render a LaTeX/TeX math expression to a PNG with latex and dvipng. *)

exception Command_failed of string

let template (expression : string) : string =
  Printf.sprintf
    "\\documentclass{standalone}\n\
     \\usepackage{amsmath}\n\
     \\begin{document}\n\
     %s\n\
     \\end{document}\n"
    expression

let%expect_test "template wraps the expression in a standalone document" =
  print_string (template "x^2");
  [%expect
    {|
    \documentclass{standalone}
    \usepackage{amsmath}
    \begin{document}
    x^2
    \end{document}
    |}]

let dvipng_args
    ~(size : int)
    ~(output : string)
    ~(background : string option)
    ~(foreground : string option) : string list =
  [ "-D"; string_of_int size; "-T"; "tight" ]
  @ Option.fold ~none:[] ~some:(fun color -> [ "-bg"; color ]) background
  @ Option.fold ~none:[] ~some:(fun color -> [ "-fg"; color ]) foreground
  @ [ "-o"; output; "formula.dvi" ]

let%expect_test "dvipng_args adds a color flag only for a color given" =
  print_endline
    (String.concat " "
       (dvipng_args ~size:800 ~output:"out.png" ~background:None
          ~foreground:(Some "Red")));
  [%expect {| -D 800 -T tight -fg Red -o out.png formula.dvi |}]

let run (program : string) (arguments : string list) : unit =
  match
    Unix.waitpid []
      (Unix.create_process program
         (Array.of_list (program :: arguments))
         Unix.stdin Unix.stdout Unix.stderr)
  with
  | _, Unix.WEXITED 0 -> ()
  | _, (Unix.WEXITED _ | Unix.WSIGNALED _ | Unix.WSTOPPED _) ->
      raise (Command_failed program)

let render
    ~(expression : string)
    ~(size : int)
    ~(output : string)
    ~(background : string option)
    ~(foreground : string option) : unit =
  Out_channel.with_open_text "formula.tex" (fun channel ->
      Out_channel.output_string channel (template expression));
  run "latex" [ "formula.tex" ];
  run "dvipng" (dvipng_args ~size ~output ~background ~foreground)
