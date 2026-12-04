# Bind-mount build-only install scripts into their RUN instead of COPYing them

**Created:** 2026-11-26 (William Emerison Six <billsix@gmail.com>). **Done:**
2026-12-04, overnight batch, branch `overnight-2026-12-04`.

**Source:** github.com/billsix/runClaudeInContainer
`tasks/reference/build-time-bind-mounts-for-install-scripts.md` (the rule and its
measurements)

## What was done

A build-only script (or input file) that a `COPY` put in the image is now a
`RUN --mount=type=bind` on the `RUN` that uses it, so the image no longer keeps it and
the layer's cache keys on the file. Converted with
github.com/billsix/runClaudeInContainer `tools/convert_install_copy_to_bind_mount.py`
where its forms fit, by hand otherwise, then read line by line.

- **Converted (by hand):** `entrypoint/buildDebug.sh` in `c/` and `cpp/`, which only the
  image-build `RUN` calls (the docs recompile with `meson compile -C builddir`). Its
  name is not an install script's, so the conversion tool does not handle it.
- **Kept as `COPY`:** `src/texExpToPng` in `bash/`, `ksh/` and the other shell folders.
  That script is the program the image ships.

## Check

`make image` built in `c/` and `cpp/`, each compiling the program with the mounted
`buildDebug.sh`, and `make example` rendered the sample PNG in both. The other 18
folders' Dockerfiles are unchanged.
