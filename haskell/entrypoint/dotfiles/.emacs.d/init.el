(package-initialize)
(byte-recompile-directory package-user-dir 0)

(load-file "~/.emacs.d/helm.el")
(load-file "~/.emacs.d/preferences.el")

;; theme
(load-theme 'modus-vivendi t)

(global-auto-revert-mode)
(setq auto-revert-avoid-polling t)

(require 'lsp-mode)

;; Haskell via haskell-language-server (on PATH at image build). lsp-haskell
;; drives the haskell-language-server-wrapper; the *.cabal dir is the project root.
(use-package haskell-mode
  :hook (haskell-mode . lsp-deferred))
(require 'lsp-haskell)

(use-package lsp-ui :commands lsp-ui-mode)

(use-package company
  :hook (after-init . global-company-mode)
  :config
  (setq company-minimum-prefix-length 1
        company-idle-delay 0.0))
