(package-initialize)
(byte-recompile-directory package-user-dir 0)

(load-file "~/.emacs.d/helm.el")
(load-file "~/.emacs.d/preferences.el")

;; theme
(load-theme 'modus-vivendi t)

(global-auto-revert-mode)
(setq auto-revert-avoid-polling t)

(require 'lsp-mode)

(setq lsp-auto-guess-root nil)

(defun my-lsp-root (&rest _)
  "~/")

(advice-add 'lsp--calculate-root :override #'my-lsp-root)

;; Python via pyright (lsp-pyright). pyright-langserver is installed globally
;; (npm) in the image; the venv (see pyrightconfig.json) provides `click` etc.
(use-package lsp-pyright
  :hook (python-mode . (lambda ()
                         (require 'lsp-pyright)
                         (lsp-deferred))))

(use-package lsp-ui :commands lsp-ui-mode)

(use-package company
  :hook (after-init . global-company-mode)
  :config
  (setq company-minimum-prefix-length 1
        company-idle-delay 0.0))
