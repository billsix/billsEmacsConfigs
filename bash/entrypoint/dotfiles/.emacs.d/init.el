(package-initialize)
(byte-recompile-directory package-user-dir 0)

(load-file "~/.emacs.d/helm.el")
(load-file "~/.emacs.d/preferences.el")

;; theme
(load-theme 'modus-vivendi t)

(global-auto-revert-mode)
(setq auto-revert-avoid-polling t)

(require 'lsp-mode)

;; Bash via bash-language-server (installed globally at image build, on PATH).
;; sh-mode is built in; lsp-mode's bash client drives bash-language-server.
(add-hook 'sh-mode-hook #'lsp-deferred)
(add-hook 'bash-ts-mode-hook #'lsp-deferred)

(use-package lsp-ui :commands lsp-ui-mode)

(use-package company
  :hook (after-init . global-company-mode)
  :config
  (setq company-minimum-prefix-length 1
        company-idle-delay 0.0))
