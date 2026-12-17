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
    dnf install -y bash \
                   nodejs \
                   npm \
                   git \
                   texlive \
                   texlive-anyfontsize \
                   texlive-dvipng \
                   texlive-dvisvgm \
                   texlive-standalone \
                   tmux \
                   ShellCheck \
                   which && \
    printf '%s\n' 'exit() {' '    echo "Formatting on shell exit"' '    format.sh' '    builtin exit "$@"' '}' >> ~/.bashrc && \
    echo "PS1='\[\e[36m\]┌─(\t) \[\e[32m\]\u@\h:\w\n\[\e[36m\]└─λ \[\e[0m\]'" >> ~/.bashrc

# shfmt, the formatter `make format` runs, is not packaged in Fedora 45: install the
# pinned upstream release binary.
RUN --mount=type=bind,source=entrypoint/install-shfmt.sh,target=/usr/local/bin/install-shfmt.sh \
    install-shfmt.sh

# LSP server: bash-language-server installed globally at image build.
RUN --mount=type=cache,target=/root/.npm \
    npm config set prefix /usr/local && \
    npm install -g bash-language-server

# The CLI is a script with no dependencies to download: install it on PATH.
COPY src/texExpToPng /usr/local/bin/texExpToPng
RUN chmod +x /usr/local/bin/texExpToPng


# The often-edited scripts go last, so a change to one rebuilds only these layers.
COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/shell.sh /usr/local/bin
COPY entrypoint/entrypoint.sh /

ENTRYPOINT ["/entrypoint.sh"]
