;; -*- lexical-binding: t; -*-
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(setq package-selected-packages
      '(nushell-mode
        company
        yasnippet
        projectile
        hydra
        flycheck
        which-key
        helm-xref

        material-theme
        dracula-theme

        org-modern
        better-defaults
        magit
        markdown-mode
        ))

(when (cl-find-if-not #'package-installed-p package-selected-packages)
  (package-refresh-contents)
  (mapc #'package-install package-selected-packages))
