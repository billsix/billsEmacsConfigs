;; -*- lexical-binding: t; -*-
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(setq package-selected-packages
      '(lsp-mode
        racket-mode
        company
        yasnippet
        projectile
        hydra
        flycheck
        which-key
        helm-lsp
        helm-xref

        material-theme
        dracula-theme

        lsp-ui
        org-modern
        better-defaults
        magit
        markdown-mode
        ))

(when (cl-find-if-not #'package-installed-p package-selected-packages)
  (package-refresh-contents)
  (mapc #'package-install package-selected-packages))
