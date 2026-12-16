#lang typed/racket/base
;; Renders a LaTeX/TeX math expression to a PNG: writes it into a standalone
;; LaTeX document, runs `latex`, then `dvipng`. A failure raises exn:fail:user;
;; the main submodule prints its message and exits with status 1.
(require racket/system)

(provide template
         dvipng-args
         run
         render)

;; A standalone LaTeX document, with amsmath, whose body is the expression.
(: template (-> String String))
(define (template expression)
  (format
   "\\documentclass{standalone}\n\\usepackage{amsmath}\n\\begin{document}\n~a\n\\end{document}\n"
   expression))

(module+ test
  (require typed/rackunit)
  (check-equal?
   (template "x^2")
   "\\documentclass{standalone}\n\\usepackage{amsmath}\n\\begin{document}\nx^2\n\\end{document}\n"))

;; The dvipng arguments that rasterize formula.dvi at size DPI into output, with
;; the background and foreground colors that are given.
(: dvipng-args (-> Positive-Integer String (Option String) (Option String) (Listof String)))
(define (dvipng-args size output background foreground)
  (append (list "-D" (number->string size) "-T" "tight")
          (if background
              (list "-bg" background)
              '())
          (if foreground
              (list "-fg" foreground)
              '())
          (list "-o" output "formula.dvi")))

(module+ test
  (check-equal? (dvipng-args 800 "out.png" #f "Red")
                '("-D" "800" "-T" "tight" "-fg" "Red" "-o" "out.png" "formula.dvi")))

;; Runs program, searched on PATH, with arguments; raises exn:fail:user when it
;; is not found or exits non-zero.
(: run (-> String String * Void))
(define (run program . arguments)
  (: path (Option Path))
  (define path (find-executable-path program))
  (unless (and path (apply system* path arguments))
    (raise-user-error (string-append program " command failed"))))

;; Writes formula.tex in the current directory, runs latex on it, then dvipng
;; into output.
(: render (-> String Positive-Integer String (Option String) (Option String) Void))
(define (render expression size output background foreground)
  (call-with-output-file "formula.tex"
                         #:exists 'replace
                         (λ ([port : Output-Port]) (write-string (template expression) port)))
  (run "latex" "formula.tex")
  (apply run "dvipng" (dvipng-args size output background foreground)))

(module+ main
  (require racket/cmdline
           racket/file)

  ;; Each flag's value, #f until the command line sets it.
  (: expression-arg (Parameterof (Option String)))
  (define expression-arg (make-parameter #f))
  (: file-arg (Parameterof (Option String)))
  (define file-arg (make-parameter #f))
  (: size-arg (Parameterof (Option Positive-Integer)))
  (define size-arg (make-parameter #f))
  (: output-arg (Parameterof (Option String)))
  (define output-arg (make-parameter #f))
  (: background-arg (Parameterof (Option String)))
  (define background-arg (make-parameter #f))
  (: foreground-arg (Parameterof (Option String)))
  (define foreground-arg (make-parameter #f))

  (with-handlers ([exn:fail:user? (λ ([failure : exn:fail:user])
                                    (eprintf "~a\n" (exn-message failure))
                                    (exit 1))]
                  [exn:fail:filesystem? (λ ([failure : exn:fail:filesystem])
                                          (eprintf "~a\n" (exn-message failure))
                                          (exit 1))])
    ;; command-line gives each flag's value the type Any; `assert` checks it is
    ;; the String it always is.
    (command-line
     #:program "texExpToPng"
     #:once-each
     [("-e" "--exp") given "LaTeX expression to render" (expression-arg (assert given string?))]
     [("-f" "--file") path "File containing the LaTeX expression" (file-arg (assert path string?))]
     [("-s" "--size")
      dpi
      "DPI size for output"
      (: text String)
      (define text (assert dpi string?))
      (: number (U Complex False))
      (define number (string->number text))
      (size-arg (if (exact-positive-integer? number)
                    number
                    (raise-user-error (string-append "--size must be a positive integer, not "
                                                     text))))]
     [("-o" "--output") name "Output PNG filename" (output-arg (assert name string?))]
     [("-b" "--bg") color "dvipng background color" (background-arg (assert color string?))]
     [("-g" "--fg") color "dvipng foreground color" (foreground-arg (assert color string?))])
    ;; raco review reads render's parameters as bindings that the expression, size and
    ;; output below shadow; they do not, so those lines carry `noqa`.
    (: given-expression (Option String))
    (define given-expression (expression-arg))
    (: file (Option String))
    (define file (file-arg))
    (: expression String)
    (define expression ;; noqa
      (cond
        [given-expression given-expression]
        [file (file->string file)]
        [else (raise-user-error "one of --exp/-e or --file/-f is required")]))
    (: size (Option Positive-Integer))
    (define size (size-arg)) ;; noqa
    (: output (Option String))
    (define output (output-arg)) ;; noqa
    (cond
      [(and size output)
       (render expression size output (background-arg) (foreground-arg))
       (printf "PNG successfully created at ~a\n" output)]
      [else (raise-user-error "--size and --output are required")])))
