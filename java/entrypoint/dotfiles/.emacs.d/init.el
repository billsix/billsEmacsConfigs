(package-initialize)
(byte-recompile-directory package-user-dir 0)

(load-file "~/.emacs.d/helm.el")
(load-file "~/.emacs.d/preferences.el")

;; theme
(load-theme 'modus-vivendi t)

(global-auto-revert-mode)
(setq auto-revert-avoid-polling t)

(require 'lsp-mode)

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
