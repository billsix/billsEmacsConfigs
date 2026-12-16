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
    dnf install -y zsh \
                   bats \
                   ShellCheck \
                   nodejs \
                   npm \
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

# shfmt (shell formatter) is no longer packaged in Fedora 45, so install the
# upstream release binary -- a single statically-linked Go binary (mvdan/sh).
# Pinned by version; bump SHFMT_VERSION to update. The format gate needs it.
ARG SHFMT_VERSION=v3.14.1
RUN curl -fsSL -o /usr/local/bin/shfmt \
      "https://github.com/mvdan/sh/releases/download/${SHFMT_VERSION}/shfmt_${SHFMT_VERSION}_linux_amd64" && \
    chmod +x /usr/local/bin/shfmt && \
    shfmt --version

# LSP server: bash-language-server installed globally at image build.
RUN --mount=type=cache,target=/root/.npm \
    npm config set prefix /usr/local && \
    npm install -g bash-language-server

# "Build" stage: the CLI is a script, so just install it on PATH. No compile,
# no third-party deps to download.
# entrypoint.sh renders in /root/texExpToPng, made here.
COPY src/texExpToPng /usr/local/bin/texExpToPng
RUN chmod +x /usr/local/bin/texExpToPng && \
    mkdir -p /root/texExpToPng

# The container's scripts last, so editing one rebuilds no other layer. The
# Makefile bind-mounts format.sh and shell.sh over these copies.
COPY entrypoint/format.sh entrypoint/shell.sh /usr/local/bin/
COPY entrypoint/entrypoint.sh /

ENTRYPOINT ["/entrypoint.sh"]
