(* Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
   OCaml port of the C texExpToPng CLI. *)

let template expr =
  Printf.sprintf
    "\\documentclass{standalone}\n\\usepackage{amsmath}\n\\begin{document}\n%s\n\\end{document}\n"
    expr

(* Run prog+args; on non-zero exit print "<prog> command failed" and abort. *)
let run prog args =
  let argv = Array.of_list (prog :: args) in
  let pid = Unix.create_process prog argv Unix.stdin Unix.stdout Unix.stderr in
  match Unix.waitpid [] pid with
  | _, Unix.WEXITED 0 -> ()
  | _ ->
      Printf.eprintf "%s command failed\n" prog;
      exit 1

let read_file f =
  let ic = open_in_bin f in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let main exp file size output bg fg =
  let expression =
    match (exp, file) with
    | Some e, _ -> e
    | None, Some f -> read_file f
    | None, None ->
        prerr_endline "one of --exp/-e or --file/-f is required";
        exit 1
  in
  let oc = open_out "formula.tex" in
  output_string oc (template expression);
  close_out oc;
  run "latex" [ "formula.tex" ];
  let dvipng =
    [ "-D"; string_of_int size; "-T"; "tight" ]
    @ (match bg with Some b -> [ "-bg"; b ] | None -> [])
    @ (match fg with Some f -> [ "-fg"; f ] | None -> [])
    @ [ "-o"; output; "formula.dvi" ]
  in
  run "dvipng" dvipng;
  Printf.printf "PNG successfully created at %s\n" output

open Cmdliner

let exp = Arg.(value & opt (some string) None & info [ "e"; "exp" ] ~doc:"LaTeX expression to render")
let file = Arg.(value & opt (some string) None & info [ "f"; "file" ] ~doc:"File containing the LaTeX expression")
let size = Arg.(required & opt (some int) None & info [ "s"; "size" ] ~doc:"DPI size for output")
let output = Arg.(required & opt (some string) None & info [ "o"; "output" ] ~doc:"Output PNG filename")
let bg = Arg.(value & opt (some string) None & info [ "b"; "bg" ] ~doc:"dvipng background color")
let fg = Arg.(value & opt (some string) None & info [ "g"; "fg" ] ~doc:"dvipng foreground color")

let cmd =
  let term = Term.(const main $ exp $ file $ size $ output $ bg $ fg) in
  Cmd.v (Cmd.info "texExpToPng" ~doc:"Render a LaTeX/TeX math expression to a PNG.") term

let () = exit (Cmd.eval cmd)
