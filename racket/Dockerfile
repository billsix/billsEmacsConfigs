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
    dnf install -y racket \
                   openssl-devel \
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

# LSP server: racket-langserver (installed via raco pkg; run as
# `racket -l racket-langserver`). Downloaded from the package catalog at build.
RUN --mount=type=cache,target=/root/.cache/racket \
    raco pkg install --auto --scope installation racket-langserver

# The gate's formatter (fmt) and linter (review), pinned by commit; see
# entrypoint/install-racket-gate-tools.sh. A failed install fails the build.
RUN --mount=type=bind,source=entrypoint/install-racket-gate-tools.sh,target=/usr/local/bin/install-racket-gate-tools.sh \
    --mount=type=cache,target=/root/.cache/racket \
    install-racket-gate-tools.sh

# Build stage: runs the test submodules, then `raco exe` compiles the program
# (its main submodule is the entry point) to a launcher installed on PATH. No
# third-party deps beyond the Racket distribution.
COPY src /root/texExpToPng/src
RUN cd /root/texExpToPng && \
    raco test src/texExpToPng.rkt && \
    raco exe -o /usr/local/bin/texExpToPng src/texExpToPng.rkt

# The container's scripts last, so editing one rebuilds no other layer. The
# Makefile bind-mounts format.sh and shell.sh over these copies.
COPY entrypoint/format.sh entrypoint/shell.sh /usr/local/bin/
COPY entrypoint/entrypoint.sh /

ENTRYPOINT ["/entrypoint.sh"]
