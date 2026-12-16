(* The texExpToPng command line: parses the options, renders, and turns a
   failure into a message on stderr and exit status 1. *)

exception Usage_error of string

let main
    (expression : string option)
    (file : string option)
    (size : int)
    (output : string)
    (background : string option)
    (foreground : string option) : int =
  try
    let expression : string =
      match (expression, file) with
      | Some expression, _ -> expression
      | None, Some path -> In_channel.with_open_bin path In_channel.input_all
      | None, None ->
          raise (Usage_error "one of --exp/-e or --file/-f is required")
    in
    Texexptopng.render ~expression ~size ~output ~background ~foreground;
    Printf.printf "PNG successfully created at %s\n" output;
    0
  with
  | Usage_error message ->
      prerr_endline message;
      1
  | Texexptopng.Command_failed program ->
      Printf.eprintf "%s command failed\n" program;
      1
  | Sys_error message ->
      prerr_endline message;
      1
  | Unix.Unix_error (error, call, argument) ->
      Printf.eprintf "%s %s: %s\n" call argument (Unix.error_message error);
      1

let expression_term : string option Cmdliner.Term.t =
  Cmdliner.Arg.(
    value
    & opt (some string) None
    & info [ "e"; "exp" ] ~doc:"LaTeX expression to render")

let file_term : string option Cmdliner.Term.t =
  Cmdliner.Arg.(
    value
    & opt (some string) None
    & info [ "f"; "file" ] ~doc:"File containing the LaTeX expression")

let size_term : int Cmdliner.Term.t =
  Cmdliner.Arg.(
    required
    & opt (some int) None
    & info [ "s"; "size" ] ~doc:"DPI size for output")

let output_term : string Cmdliner.Term.t =
  Cmdliner.Arg.(
    required
    & opt (some string) None
    & info [ "o"; "output" ] ~doc:"Output PNG filename")

let background_term : string option Cmdliner.Term.t =
  Cmdliner.Arg.(
    value
    & opt (some string) None
    & info [ "b"; "bg" ] ~doc:"dvipng background color")

let foreground_term : string option Cmdliner.Term.t =
  Cmdliner.Arg.(
    value
    & opt (some string) None
    & info [ "g"; "fg" ] ~doc:"dvipng foreground color")

let () =
  exit
    (Cmdliner.Cmd.eval'
       (Cmdliner.Cmd.v
          (Cmdliner.Cmd.info "texExpToPng"
             ~doc:"Render a LaTeX/TeX math expression to a PNG.")
          Cmdliner.Term.(
            const main $ expression_term $ file_term $ size_term $ output_term
            $ background_term $ foreground_term)))
