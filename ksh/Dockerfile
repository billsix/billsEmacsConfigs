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
    dnf install -y ksh \
                   nodejs \
                   npm \
                   git \
                   ShellCheck \
                   texlive \
                   texlive-anyfontsize \
                   texlive-dvipng \
                   texlive-dvisvgm \
                   texlive-standalone \
                   tmux \
                   which && \
    printf '%s\n' 'exit() {' '    echo "Formatting on shell exit"' '    format.sh' '    builtin exit "$@"' '}' >> ~/.bashrc && \
    echo "PS1='\[\e[36m\]┌─(\t) \[\e[32m\]\u@\h:\w\n\[\e[36m\]└─λ \[\e[0m\]'" >> ~/.bashrc

# shfmt, pinned by version and checksum; see entrypoint/install-shfmt.sh.
RUN --mount=type=bind,source=entrypoint/install-shfmt.sh,target=/usr/local/bin/install-shfmt.sh \
    /usr/local/bin/install-shfmt.sh

# LSP server: bash-language-server, pinned, installed globally at image build.
RUN --mount=type=cache,target=/root/.npm \
    npm config set prefix /usr/local && \
    npm install -g --ignore-scripts bash-language-server@5.8.1

COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/shell.sh /usr/local/bin
COPY entrypoint/entrypoint.sh /

# "Build" stage: the CLI is a script, so just install it on PATH. No compile,
# no third-party deps to download.
COPY src/texExpToPng /usr/local/bin/texExpToPng
RUN chmod +x /usr/local/bin/texExpToPng

# The directory entrypoint.sh and shell.sh work in (latex writes its scratch files
# here); no source is baked into it.
WORKDIR /root/texExpToPng

ENTRYPOINT ["/entrypoint.sh"]
