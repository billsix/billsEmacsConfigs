FROM registry.fedoraproject.org/fedora:44

ARG USE_EMACS=0

COPY entrypoint/dotfiles/.emacs.d/install-melpa-packages.el /root/.emacs.d/install-melpa-packages.el
COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/shell.sh /usr/local/bin
COPY entrypoint/entrypoint.sh /


RUN  --mount=type=cache,target=/var/cache/libdnf5 \
     --mount=type=cache,target=/var/lib/dnf \
     sed -i -e "s@tsflags=nodocs@#tsflags=nodocs@g" /etc/dnf/dnf.conf && \
     echo "keepcache=True" >> /etc/dnf/dnf.conf && \
     dnf upgrade -y && \
     if [ "$USE_EMACS" = "1" ]; then \
       dnf install -y \
                   emacs && \
       emacs --batch --load /root/.emacs.d/install-melpa-packages.el && \
       echo "alias ls='ls --color=auto'" >> ~/.bashrc ;\
     fi ; \
    dnf install -y ocaml \
                   ocaml-dune \
                   ocaml-cmdliner \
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

# Build stage: dune builds a bytecode executable with Fedora's ocaml + cmdliner
# (no third-party downloads for the app). Installed on PATH.
COPY dune-project /root/texExpToPng/dune-project
COPY src /root/texExpToPng/src
RUN cd /root/texExpToPng && \
    dune build && \
    install -Dm755 _build/default/src/main.bc.exe /usr/local/bin/texExpToPng

# LSP server: ocaml-lsp-server (ocamllsp) via opam against the system compiler.
# Best-effort — the app above already works without it.
RUN --mount=type=cache,target=/root/.opam/download-cache \
    opam init --disable-sandboxing --bare -y && \
    opam switch create default ocaml-system -y && \
    eval "$(opam env)" && \
    opam install -y ocaml-lsp-server \
    || echo "ocaml-lsp-server (opam) install failed — LSP best-effort"
ENV PATH="/root/.opam/default/bin:${PATH}"


ENTRYPOINT ["/entrypoint.sh"]
