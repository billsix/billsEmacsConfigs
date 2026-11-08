(package-initialize)
(byte-recompile-directory package-user-dir 0)

(load-file "~/.emacs.d/helm.el")
(load-file "~/.emacs.d/preferences.el")

;; theme
(load-theme 'modus-vivendi t)

(global-auto-revert-mode)
(setq auto-revert-avoid-polling t)

;; Swift via sourcekit-lsp (from the Swift toolchain, on PATH), driven by the
;; built-in eglot client. lsp uses the Package.swift directory as project root.
(require 'eglot)
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs '(swift-mode . ("sourcekit-lsp"))))
(add-hook 'swift-mode-hook #'eglot-ensure)

(use-package company
  :hook (after-init . global-company-mode)
  :config
  (setq company-minimum-prefix-length 1
        company-idle-delay 0.0))
