(package-initialize)
(byte-recompile-directory package-user-dir 0)

(load-file "~/.emacs.d/helm.el")
(load-file "~/.emacs.d/preferences.el")

;; theme
(load-theme 'modus-vivendi t)

(global-auto-revert-mode)
(setq auto-revert-avoid-polling t)

(require 'lsp-mode)

;; Scala via Metals (installed to /usr/local/bin at image build). lsp-metals
;; drives it; use the project directory as the root.
(setq lsp-metals-server-command "metals")

(use-package scala-mode
  :hook (scala-mode . lsp-deferred))
(require 'lsp-metals)

(use-package lsp-ui :commands lsp-ui-mode)

(use-package company
  :hook (after-init . global-company-mode)
  :config
  (setq company-minimum-prefix-length 1
        company-idle-delay 0.0))
