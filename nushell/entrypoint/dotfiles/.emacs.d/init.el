(package-initialize)
(byte-recompile-directory package-user-dir 0)

(load-file "~/.emacs.d/helm.el")
(load-file "~/.emacs.d/preferences.el")

;; theme
(load-theme 'modus-vivendi t)

(global-auto-revert-mode)
(setq auto-revert-avoid-polling t)

;; Nushell via its built-in language server (`nu --lsp`), driven by the built-in
;; eglot client. nu is on PATH at image build.
(require 'eglot)
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((nushell-mode nushell-ts-mode) . ("nu" "--lsp"))))
(add-hook 'nushell-mode-hook #'eglot-ensure)

(use-package company
  :hook (after-init . global-company-mode)
  :config
  (setq company-minimum-prefix-length 1
        company-idle-delay 0.0))
