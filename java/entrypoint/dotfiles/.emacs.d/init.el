;; -*- lexical-binding: t; -*-
(package-initialize)
;; Byte-compile each vendored package that has no .elc yet, through package.el's own
;; compile (package-recompile), the same path package-install uses. The .elc land in
;; the bind-mounted elpa/ and persist, so later starts find them and compile nothing;
;; a package whose files cannot all compile (compat's compat-2x.el backports on a
;; newer Emacs) still gets its other .elc and is not retried on every start.
(dolist (entry package-alist)
  (let ((desc (cadr entry)))
    (unless (directory-files-recursively (package-desc-dir desc) "\\.elc\\'")
      (with-demoted-errors "Error while compiling: %S"
        (package-recompile desc)))))

(load-file "~/.emacs.d/helm.el")
(load-file "~/.emacs.d/preferences.el")

;; theme
(load-theme 'modus-vivendi t)

(global-auto-revert-mode)
(setq auto-revert-avoid-polling t)

(require 'lsp-mode)

;; Show parameter names (and other inlay hints) at call sites.
(setq lsp-inlay-hint-enable t)
;; rust-analyzer: lsp-mode sends parameterHints false unless this is set.
(setq lsp-rust-analyzer-display-parameter-hints t)

;; Java via Eclipse JDT LS (jdtls), pre-installed at image build to /opt/jdtls
;; (so lsp-java does not download it at runtime). lsp-java uses the pom.xml
;; directory as the project root.
(setq lsp-java-server-install-dir "/opt/jdtls/")

(use-package lsp-java
  :hook (java-mode . lsp-deferred))

(use-package lsp-ui :commands lsp-ui-mode)

(use-package company
  :hook (after-init . global-company-mode)
  :config
  (setq company-minimum-prefix-length 1
        company-idle-delay 0.0))
