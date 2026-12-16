FROM registry.fedoraproject.org/fedora:45

ARG USE_EMACS=0

RUN  --mount=type=cache,target=/var/cache/libdnf5 \
     --mount=type=cache,target=/var/lib/dnf \
     sed -i -e "s@tsflags=nodocs@#tsflags=nodocs@g" /etc/dnf/dnf.conf && \
     echo "keepcache=True" >> /etc/dnf/dnf.conf && \
     dnf upgrade -y && \
     if [ "$USE_EMACS" = "1" ]; then \
       dnf install -y \
                   emacs && \
       echo "alias ls='ls --color=auto'" >> ~/.bashrc ;\
     fi ; \
    dnf install -y ocaml \
                   ocaml-dune \
                   ocaml-cmdliner-devel \
                   ocaml-ppx-expect-devel \
                   opam \
                   gcc \
                   git \
                   texlive \
                   texlive-anyfontsize \
                   texlive-dvipng \
                   texlive-dvisvgm \
                   texlive-standalone \
                   tmux \
                   which && \
    printf '%s\n' 'exit() {' '    echo "Formatting on shell exit"' '    format.sh' '    builtin exit "$@"' '}' >> ~/.bashrc && \
    echo "PS1='\[\e[36m\]┌─(\t) \[\e[32m\]\u@\h:\w\n\[\e[36m\]└─λ \[\e[0m\]'" >> ~/.bashrc

# ocamlformat, pinned by .ocamlformat's `version =` line, from opam (Fedora
# packages none); see entrypoint/install-ocamlformat.sh. The gate needs it, so a
# failed install fails the build.
RUN --mount=type=bind,source=entrypoint/install-ocamlformat.sh,target=/usr/local/bin/install-ocamlformat.sh \
    --mount=type=bind,source=.ocamlformat,target=/tmp/ocamlformat/.ocamlformat \
    --mount=type=cache,target=/root/.opam/download-cache \
    install-ocamlformat.sh /tmp/ocamlformat/.ocamlformat

# LSP server: ocaml-lsp-server (ocamllsp) from opam, in the same switch, linked
# into /usr/local/bin. Best-effort: opam may have no release for this compiler
# yet, and the app and the gate work without it. Only the two binaries are
# linked, so the dune on PATH stays Fedora's, the one that builds the app.
RUN --mount=type=cache,target=/root/.opam/download-cache \
    { opam install -y --switch=default ocaml-lsp-server && \
      ln -sf /root/.opam/default/bin/ocamllsp /usr/local/bin/ocamllsp ; } \
    || echo "ocaml-lsp-server (opam) install failed -- LSP best-effort"

# Build stage: dune builds the native executable with Fedora's ocaml and
# cmdliner, runs the inline expect tests, and installs the executable on PATH.
COPY dune-project dune .ocamlformat /root/texExpToPng/
COPY src /root/texExpToPng/src
RUN cd /root/texExpToPng && \
    dune build && \
    dune runtest && \
    install -Dm755 _build/default/src/main.exe /usr/local/bin/texExpToPng

# The container's scripts last, so editing one rebuilds no other layer. The
# Makefile bind-mounts format.sh and shell.sh over these copies.
COPY entrypoint/format.sh entrypoint/shell.sh /usr/local/bin/
COPY entrypoint/entrypoint.sh /

ENTRYPOINT ["/entrypoint.sh"]
