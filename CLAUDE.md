# billsEmacsConfigs

A collection of **Emacs + LSP example projects, one subfolder per language**. See
`README.md` for the user-facing overview. This file captures conventions for working in
the repo.

## What each language folder is

Each folder reimplements the **texExpToPng** CLI (LaTeX/TeX math expression → PNG via
`latex` + `dvipng`) idiomatically in that language, wrapped in Bill's Fedora-45 + Podman
container template with a vendored Emacs LSP config for that language. `c/` is the
reference template (derived from the top-level `texExpToPng` repo); other folders are
clones of `c/` adapted per language.

## Invariants

- **Standalone folders — no cross-folder dependencies.** Own Dockerfile, Makefile,
  `entrypoint/`, vendored `.emacs.d/` (own `elpa/`). Nothing references a sibling folder
  or a shared base. Each is independently `make image`-able.
- **One minimal image per folder:** TeX Live (`latex`+`dvipng`) + that language's
  toolchain + its LSP server + Emacs configured for **only** that language.
- **Naming:** folder = language (`c`, `cpp`, `python`, `rust`, `go`, `typescript`,
  `java`, `kotlin`, `csharp`, `swift`); `CONTAINER_NAME = texexptopng-<lang>`. (This is
  a deliberate divergence from the template's "CONTAINER_NAME matches dir" guidance — a
  bare `c` image name is too generic.)
- **Make targets** mirror the template: `help` (default), `image`, `shell`, `format`,
  `example`, `update-emacs-packages`, `image-export`/`image-import`; bash, go, java,
  kotlin and scala add `check` (the format gate without rewriting).
- **Coding standard:** each `<lang>/CLAUDE.md` names its guide in
  github.com/billsix/runClaudeInContainer `tasks/reference/`, and states the project's
  error strategy and gate.
- **`make example`** renders the same sample as the C original — `$$ E = 5 + m*c^2 $$` @
  800 DPI → `./output/` — proving the port works E2E.

## Conventions

- Follow Bill's container-per-project template (see
  `github.com/billsix/runClaudeInContainer:entrypoint/dotfiles/.claude/CLAUDE.md`): dnf
  cache idiom, build-arg feature flags default `1` in Makefile / `0` in Dockerfile,
  `:Z`/`:z` mounts, `USE_EMACS` gating the vendored `.emacs.d/` mount.
- Vendored `elpa/` is a config backup, regenerated via `make update-emacs-packages` (not
  hand-edited); `*.elc`/`*.eln` are stripped and the tree is `git add -f`'d. No
  `Dockerfile` installs or compiles Emacs packages (`USE_EMACS` installs only the
  binary); each `init.el` byte-compiles the mounted `elpa/` on Emacs's first start.
- **`./update-all-emacs-packages.sh`** (repo root) refreshes every language folder in
  one pass: `make image && make update-emacs-packages` in each dir that has a Makefile
  (skips `tasks/`), running all of them and exiting non-zero if any failed. Needs
  network. Review + commit the staged `elpa/` trees it leaves per folder.
- **Markdown** is wrapped at 88 columns by mdformat (root `.mdformat.toml`,
  `.mdformat-exclude`). There is no repo-level `make format`: run
  `bash tools/format-markdown.sh` from the root (`tools/install-mdformat.sh` installs
  the pinned mdformat), as imps does.
- Nested podman runs auto-apply `--cgroups=disabled` where the cgroup tree is read-only
  via each Makefile's `PODMAN_RUN_FLAGS` (keyed on `NESTED_PODMAN=1`; see
  `github.com/billsix/runClaudeInContainer:entrypoint/dotfiles/.claude/CLAUDE.md`).

## Tasks

- `tasks/emacs-lsp-example-projects.md` — the master plan (per-language toolchain
  cheat-sheet, phased checklist). Long task; per-language subtasks may be split out via
  `/findings-to-tasks` once the C template is finalized.
