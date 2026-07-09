# billsEmacsConfigs: one Emacs-LSP example project per language

**Status:** proposed — needs go-ahead
**Created:** 2026-07-09

## Goal

Turn the (currently empty) `billsEmacsConfigs` repo into a collection of small,
self-contained **Emacs + LSP example projects**, one subfolder per language.
Each is a ready-to-go containerized dev environment — Dockerfile, Makefile,
`entrypoint/`, vendored `.emacs.d/` — so that when Bill needs to work in a
language, he already has a working Emacs LSP setup for it, exactly the way
`texExpToPng` provides one for C.

Each subfolder should:

- follow Bill's Fedora-44 + Podman container template (see the conformance
  reference in `~/.claude/CLAUDE.md`),
- install the language toolchain **and** its LSP server in the image,
- ship a vendored `.emacs.d/` wired to that language's LSP client,
- contain a trivial "hello world" source file so LSP has something real to
  attach to (hover, completion, goto-def all demonstrable),
- expose the familiar make targets (`help`, `image`, `shell`, `format`,
  `example`/run, `update-emacs-packages`, `image-export`/`image-import`).

## Reference model

`texExpToPng` (C) is the working template to clone from. Relevant pieces:

- **Dockerfile** — `FROM fedora:44`, dnf-cache idiom, `ARG USE_EMACS=0`; when
  `USE_EMACS=1` installs `emacs` and runs
  `emacs --batch --load .../install-melpa-packages.el` to bake packages in.
- **Makefile** — `USE_EMACS=1` default; `ELPA_MOUNT` bind-mounts the vendored
  `entrypoint/dotfiles/.emacs.d/` into `/root/.emacs.d/` (`:U,z`);
  `update-emacs-packages` regenerates the vendored `elpa/` from the package list.
- **`.emacs.d/`** — `init.el` + `preferences.el` + `helm.el` +
  `install-melpa-packages.el` + a vendored `elpa/` tree (committed as Bill's
  config backup, regenerated via the make target, not hand-edited).
- **LSP-per-language pattern** — Bill's *canonical* dotfiles
  (`/foo/opt/dotfiles/.emacs.d/`) already model this cleanly: a per-language file
  (`c++-mode.el`, `python-mode.el`) loaded from `init.el`, each doing the
  `(add-hook '<lang>-mode-hook 'lsp)` wiring. **Prefer that per-language-file
  structure** over texExpToPng's monolithic `init.el` — it's the pattern this
  whole repo is meant to showcase.

> Note: before cloning the C example, settle the texExpToPng config cleanup
> (`texExpToPng/tasks/reconcile-emacs-c-lsp-config.md`) so the C/C++ examples
> inherit a clean, single-LSP-client config rather than the diverged copy.

## Languages (this batch)

C · C++ · Java · Kotlin · Rust · Go · TypeScript · C#/.NET · Swift

### Per-language toolchain / LSP cheat-sheet

Details to verify per project as it's built; captured here so the plan is concrete.

| Language | LSP server | Install in image (Fedora 44) | Emacs mode / package | Build / project model | Formatter |
|----------|-----------|------------------------------|----------------------|-----------------------|-----------|
| **C** | clangd | `dnf: clang clang-tools-extra` | `c-mode` + lsp-mode | meson/ninja → `compile_commands.json` | clang-format |
| **C++** | clangd | `dnf: clang clang-tools-extra` | `c++-mode` + lsp-mode | meson/cmake → `compile_commands.json` | clang-format |
| **Java** | Eclipse JDT LS (jdtls) | JDK (`dnf: java-latest-openjdk-devel`) + `lsp-java` downloads jdtls | `java-mode` + `lsp-java` | Maven or Gradle | google-java-format |
| **Kotlin** | kotlin-language-server (fwcd) | JDK + fetch/build KLS release | `kotlin-mode` + lsp-mode | Gradle | ktlint / ktfmt |
| **Rust** | rust-analyzer | rustup (`rust-analyzer` component) or `dnf: rust-analyzer` | `rust-mode`/`rustic` + lsp-mode | cargo (auto project model) | rustfmt |
| **Go** | gopls | `dnf: golang` + `go install golang.org/x/tools/gopls@latest` | `go-mode` + lsp-mode | go modules | gofmt / goimports |
| **TypeScript** | typescript-language-server (or vtsls) | `dnf: nodejs npm` + `npm i -g typescript typescript-language-server` | `typescript-mode` / `tsx` + lsp-mode | npm + `tsconfig.json` | prettier |
| **C# / .NET** | Roslyn / OmniSharp (`csharp-ls` alt) | .NET SDK (`dnf: dotnet-sdk-8.0` or MS repo) | `csharp-mode` + `lsp-csharp` | `dotnet` / MSBuild | `dotnet format` / csharpier |
| **Swift** | sourcekit-lsp | Swift toolchain for Fedora (tarball; no official dnf) | `swift-mode` + lsp-mode | Swift Package Manager (`swift build`) | swift-format |

Riskiest installs to scope early: **Swift** (no official Fedora package — toolchain
tarball, may be the fiddliest base image), **C#/.NET** (SDK via MS repo or dnf
module), **Kotlin** (KLS is not on MELPA-adjacent infra; needs a release fetch).

## Open questions / decisions to make first

1. **Shared vs per-project `.emacs.d/`.** Options:
   - (a) each subfolder vendors its own full `.emacs.d/` (max self-containment,
     matches texExpToPng, but N copies of the elpa tree = big repo);
   - (b) one shared top-level `.emacs.d/` with per-language `*-mode.el` files,
     each project mounting the shared dir + its own language file;
   - (c) shared base config + per-project overlay.
   **Recommendation:** (b)/(c) — it's the smaller footprint and directly reuses
   Bill's canonical per-language-file pattern. Decide before scaffolding #0.
2. **One image per language, or a shared base image + per-language layers?**
   A common `fedora:44 + emacs + vendored .emacs.d` base, with each language's
   Dockerfile `FROM` it, would cut rebuild time and duplication.
3. **Scope of "example" per project** — bare hello-world, or something that
   exercises multi-file goto-def / references (more convincing LSP demo)?
4. **`update-emacs-packages` / vendored elpa** — keep per project, or centralize
   so there's a single elpa tree to regenerate?
5. Repo-level `README.md` + top-level `Makefile` (e.g. `make -C <lang>`
   passthrough) — include from the start?

## Plan

### Phase 0 — repo scaffolding & decisions
- [ ] Resolve the open questions above (esp. #1 shared-vs-per-project and #2
      base image), since they shape every subfolder.
- [ ] Create repo skeleton: top-level `README.md`, `.gitignore` (ignore built
      images / `*.tar`, `elpa/*.elc`/`*.eln` per Bill's convention), and the
      chosen shared-config or base-image layout.
- [ ] Establish the "language template" (copy from a cleaned texExpToPng): the
      exact Dockerfile/Makefile/entrypoint shape every language subfolder derives
      from, so per-language work is fill-in-the-blanks.

### Phase 1 — one subfolder per language
Each item = a complete, `make image` + `make shell`-verified subfolder with
working LSP (hover/completion/goto-def confirmed in Emacs) and a formatter.
- [ ] **C** — port from cleaned texExpToPng.
- [ ] **C++** — clangd; small multi-file cmake/meson example for goto-def.
- [ ] **Rust** — rust-analyzer + cargo (likely the smoothest; good second).
- [ ] **Go** — gopls + modules.
- [ ] **TypeScript** — typescript-language-server + node.
- [ ] **Java** — jdtls via lsp-java + Maven/Gradle.
- [ ] **Kotlin** — kotlin-language-server + Gradle.
- [ ] **C# / .NET** — Roslyn/OmniSharp + dotnet SDK.
- [ ] **Swift** — sourcekit-lsp + Swift toolchain (scope the base image first).

### Phase 2 — polish
- [ ] Top-level README documenting each subfolder + how to launch it.
- [ ] Conformance pass against Bill's container template (`~/.claude/CLAUDE.md`):
      make targets, build-arg defaults, `:Z`/`:z` mounts, `image-export`/`import`.
- [ ] Confirm each image runs **nested** (`--cgroups=disabled`) per the sandbox
      rules, since that's how Bill will exercise them here.

## Notes

- Suggested build order (easy → hard): C → C++ → Rust → Go → TypeScript → Java
  → Kotlin → C# → Swift. Front-loads quick wins and defers the toolchain-fiddly
  ones (Swift, C#, Kotlin).
- This is a long task; consider splitting Phase 1 into per-language task docs
  (via `/findings-to-tasks` or `/new-task`) once Phase 0 nails the template.
