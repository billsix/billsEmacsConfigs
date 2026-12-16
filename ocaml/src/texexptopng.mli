(** Render a LaTeX/TeX math expression to a PNG with [latex] and [dvipng].

    Failures are exceptions; the executable's [main] catches them once and turns
    them into a message and an exit status. *)

exception Command_failed of string
(** Raised by {!run} and {!render} when an external program exits non-zero or is
    killed; carries the program's name. *)

val template : string -> string
(** [template expression] is a [standalone] LaTeX document, with [amsmath],
    whose body is [expression]. *)

val dvipng_args :
  size:int ->
  output:string ->
  background:string option ->
  foreground:string option ->
  string list
(** The [dvipng] arguments that rasterize [formula.dvi] at [size] DPI into
    [output], with the optional background and foreground colors. *)

val run : string -> string list -> unit
(** [run program arguments] runs [program], searched on [PATH], and waits for
    it.
    @raise Command_failed when it does not exit 0.
    @raise Unix.Unix_error when it cannot be started. *)

val render :
  expression:string ->
  size:int ->
  output:string ->
  background:string option ->
  foreground:string option ->
  unit
(** Writes [formula.tex] in the current directory, runs [latex] on it, then
    [dvipng] into [output].
    @raise Command_failed when [latex] or [dvipng] fails. *)
