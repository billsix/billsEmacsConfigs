# Add the `lexical-binding` cookie to this repository's Emacs config

**Created:** 2026-12-04 (William Emerison Six <billsix@gmail.com>, as part of the fleet
sweep github.com/billsix/runClaudeInContainer
`tasks/archive/2026/12/04/emacs-lexical-binding-cookies-fleet.md`).

**Done:** 2026-12-04, on branch `emacs-lexical-binding-cookies`.

Emacs 31.1 (Fedora 45) warns at load about any Emacs Lisp file whose line 1 has no
`lexical-binding` cookie. Every first-party `.emacs.d/*.el` here lacked it, so
`;; -*- lexical-binding: t; -*-` was prepended to 80 files, as
github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/emacs-lisp-coding-standard.md` ("Rule 1") requires:

- `bash/entrypoint/dotfiles/.emacs.d/helm.el`
- `bash/entrypoint/dotfiles/.emacs.d/init.el`
- `bash/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `bash/entrypoint/dotfiles/.emacs.d/preferences.el`
- `c/entrypoint/dotfiles/.emacs.d/helm.el`
- `c/entrypoint/dotfiles/.emacs.d/init.el`
- `c/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `c/entrypoint/dotfiles/.emacs.d/preferences.el`
- `cpp/entrypoint/dotfiles/.emacs.d/helm.el`
- `cpp/entrypoint/dotfiles/.emacs.d/init.el`
- `cpp/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `cpp/entrypoint/dotfiles/.emacs.d/preferences.el`
- `csharp/entrypoint/dotfiles/.emacs.d/helm.el`
- `csharp/entrypoint/dotfiles/.emacs.d/init.el`
- `csharp/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `csharp/entrypoint/dotfiles/.emacs.d/preferences.el`
- `go/entrypoint/dotfiles/.emacs.d/helm.el`
- `go/entrypoint/dotfiles/.emacs.d/init.el`
- `go/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `go/entrypoint/dotfiles/.emacs.d/preferences.el`
- `haskell/entrypoint/dotfiles/.emacs.d/helm.el`
- `haskell/entrypoint/dotfiles/.emacs.d/init.el`
- `haskell/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `haskell/entrypoint/dotfiles/.emacs.d/preferences.el`
- `java/entrypoint/dotfiles/.emacs.d/helm.el`
- `java/entrypoint/dotfiles/.emacs.d/init.el`
- `java/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `java/entrypoint/dotfiles/.emacs.d/preferences.el`
- `kotlin/entrypoint/dotfiles/.emacs.d/helm.el`
- `kotlin/entrypoint/dotfiles/.emacs.d/init.el`
- `kotlin/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `kotlin/entrypoint/dotfiles/.emacs.d/preferences.el`
- `ksh/entrypoint/dotfiles/.emacs.d/helm.el`
- `ksh/entrypoint/dotfiles/.emacs.d/init.el`
- `ksh/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `ksh/entrypoint/dotfiles/.emacs.d/preferences.el`
- `nushell/entrypoint/dotfiles/.emacs.d/helm.el`
- `nushell/entrypoint/dotfiles/.emacs.d/init.el`
- `nushell/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `nushell/entrypoint/dotfiles/.emacs.d/preferences.el`
- `ocaml/entrypoint/dotfiles/.emacs.d/helm.el`
- `ocaml/entrypoint/dotfiles/.emacs.d/init.el`
- `ocaml/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `ocaml/entrypoint/dotfiles/.emacs.d/preferences.el`
- `python/entrypoint/dotfiles/.emacs.d/helm.el`
- `python/entrypoint/dotfiles/.emacs.d/init.el`
- `python/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `python/entrypoint/dotfiles/.emacs.d/preferences.el`
- `racket/entrypoint/dotfiles/.emacs.d/helm.el`
- `racket/entrypoint/dotfiles/.emacs.d/init.el`
- `racket/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `racket/entrypoint/dotfiles/.emacs.d/preferences.el`
- `ruby/entrypoint/dotfiles/.emacs.d/helm.el`
- `ruby/entrypoint/dotfiles/.emacs.d/init.el`
- `ruby/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `ruby/entrypoint/dotfiles/.emacs.d/preferences.el`
- `rust/entrypoint/dotfiles/.emacs.d/helm.el`
- `rust/entrypoint/dotfiles/.emacs.d/init.el`
- `rust/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `rust/entrypoint/dotfiles/.emacs.d/preferences.el`
- `scala/entrypoint/dotfiles/.emacs.d/helm.el`
- `scala/entrypoint/dotfiles/.emacs.d/init.el`
- `scala/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `scala/entrypoint/dotfiles/.emacs.d/preferences.el`
- `swift/entrypoint/dotfiles/.emacs.d/helm.el`
- `swift/entrypoint/dotfiles/.emacs.d/init.el`
- `swift/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `swift/entrypoint/dotfiles/.emacs.d/preferences.el`
- `typescript/entrypoint/dotfiles/.emacs.d/helm.el`
- `typescript/entrypoint/dotfiles/.emacs.d/init.el`
- `typescript/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `typescript/entrypoint/dotfiles/.emacs.d/preferences.el`
- `zig/entrypoint/dotfiles/.emacs.d/helm.el`
- `zig/entrypoint/dotfiles/.emacs.d/init.el`
- `zig/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `zig/entrypoint/dotfiles/.emacs.d/preferences.el`
- `zsh/entrypoint/dotfiles/.emacs.d/helm.el`
- `zsh/entrypoint/dotfiles/.emacs.d/init.el`
- `zsh/entrypoint/dotfiles/.emacs.d/install-melpa-packages.el`
- `zsh/entrypoint/dotfiles/.emacs.d/preferences.el`

## Checks

- **Behavior unchanged:** the fleet task's hazard scan found no `let` of another
  package's variable, no lookup of a local by name, and no hook `lambda` that captures a
  local in any of these files.
- **Check:** `bash tools/check_lexical_binding_cookie.sh <this repo>` (in
  github.com/billsix/runClaudeInContainer) reported "checked 80 files" with no MISSING
  line. `helm.el` and `preferences.el` still match the other fleet copies they matched
  before (md5 compared across the fleet).
- **Seen in Emacs** after this repository's next `make image` when the image bakes
  `.emacs.d` with `COPY`, at once where `.emacs.d` is mounted.
