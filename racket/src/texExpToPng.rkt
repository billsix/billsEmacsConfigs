#lang racket/base
;; Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
;; Racket port of the C texExpToPng CLI.
(require racket/cmdline
         racket/system
         racket/file)

(define exp-arg (make-parameter #f))
(define file-arg (make-parameter #f))
(define size-arg (make-parameter #f))
(define output-arg (make-parameter #f))
(define bg-arg (make-parameter #f))
(define fg-arg (make-parameter #f))

(command-line
 #:program "texExpToPng"
 #:once-each
 [("-e" "--exp") e "LaTeX expression to render" (exp-arg e)]
 [("-f" "--file") f "File containing the LaTeX expression" (file-arg f)]
 [("-s" "--size") s "DPI size for output" (size-arg (string->number s))]
 [("-o" "--output") o "Output PNG filename" (output-arg o)]
 [("-b" "--bg") b "dvipng background color" (bg-arg b)]
 [("-g" "--fg") g "dvipng foreground color" (fg-arg g)])

(define (die msg)
  (eprintf "~a\n" msg)
  (exit 1))

;; Run prog+args (searching PATH); on non-zero exit die with "<prog> command failed".
(define (run prog . args)
  (define path (find-executable-path prog))
  (unless (and path (apply system* path args))
    (die (format "~a command failed" prog))))

(when (and (not (exp-arg)) (not (file-arg)))
  (die "one of --exp/-e or --file/-f is required"))
(when (or (not (size-arg)) (not (output-arg)))
  (die "--size and --output are required"))

(define expression
  (or (exp-arg) (file->string (file-arg))))

(call-with-output-file "formula.tex" #:exists 'replace
  (lambda (out)
    (fprintf out
             "\\documentclass{standalone}\n\\usepackage{amsmath}\n\\begin{document}\n~a\n\\end{document}\n"
             expression)))

(run "latex" "formula.tex")

(define dvipng-args
  (append (list "-D" (number->string (size-arg)) "-T" "tight")
          (if (bg-arg) (list "-bg" (bg-arg)) '())
          (if (fg-arg) (list "-fg" (fg-arg)) '())
          (list "-o" (output-arg) "formula.dvi")))
(apply run "dvipng" dvipng-args)

(printf "PNG successfully created at ~a\n" (output-arg))
