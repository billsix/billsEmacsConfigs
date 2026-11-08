(package-initialize)
(byte-recompile-directory package-user-dir 0)

(load-file "~/.emacs.d/helm.el")
(load-file "~/.emacs.d/preferences.el")

;; theme
(load-theme 'modus-vivendi t)

(global-auto-revert-mode)
(setq auto-revert-avoid-polling t)

(require 'lsp-mode)

;; Ruby via ruby-lsp (installed as a gem at image build, on PATH). ruby-mode is
;; built in; lsp-mode's ruby-lsp client drives it.
(setq lsp-disabled-clients '(rubocop-ls semgrep-ls))
(add-hook 'ruby-mode-hook #'lsp-deferred)
(add-hook 'ruby-ts-mode-hook #'lsp-deferred)

(use-package lsp-ui :commands lsp-ui-mode)

(use-package company
  :hook (after-init . global-company-mode)
  :config
  (setq company-minimum-prefix-length 1
        company-idle-delay 0.0))
