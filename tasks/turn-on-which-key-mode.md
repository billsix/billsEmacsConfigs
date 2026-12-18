# Turn on which-key in every language's Emacs config

**Created and done:** 2026-12-18, by the agent, at the request of William Emerison Six
<billsix@gmail.com>.

## What was done

Every config listed `which-key` in `install-melpa-packages.el`, and Emacs 31 ships it,
but none turned it on. Each of the 20 language folders'
`entrypoint/dotfiles/.emacs.d/preferences.el` gained, after the company block:

```elisp
;; After a prefix key (C-x, C-c @, ...), pause to see the keys that can follow.
(which-key-mode)
```

Typing a prefix such as `C-c @` and pausing now lists the keys that can follow. The line
went in `preferences.el`, not `init.el`, because `preferences.el` is byte-identical
across the folders (and most of the maintainer's projects); `c/`'s copy was edited and
copied over the other 19. No folder vendors MELPA's which-key under `elpa/`, so the
built-in one loads.

The need came up while writing the Emacs cheat sheet in github.com/billsix/billsNotes
(`tasks/reference/emacs-cheat-sheet.md`): the maintainer could not recall the hideshow
key `C-c @ C-c`, which which-key would have shown.

## Verification

- `md5sum */entrypoint/dotfiles/.emacs.d/preferences.el`: one hash in all 20 folders,
  `7072c93408c8345e60fe9dd62ed48693` (previously `a75ff820992b35dabb2f06c76b315e52`).
- `tools/check_lexical_binding_cookie.sh` from github.com/billsix/runClaudeInContainer:
  80 files, all pass.
- `c/`: `make image` (exit 0), then
  `make shell-exec CMD="emacs --batch -l /root/.emacs.d/init.el ..."` printed
  `which-key-mode=t`. The other 19 images were not rebuilt; their `preferences.el` is
  the same file.

## Follow-up

The same change in every other project's vendored config is the task
`turn-on-which-key-mode-in-every-project` in github.com/billsix/runClaudeInContainer.
