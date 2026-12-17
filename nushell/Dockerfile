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
    dnf install -y git \
                   texlive \
                   texlive-anyfontsize \
                   texlive-dvipng \
                   texlive-dvisvgm \
                   texlive-standalone \
                   tmux \
                   which && \
    printf '%s\n' 'exit() {' '    echo "Formatting on shell exit"' '    format.sh' '    builtin exit "$@"' '}' >> ~/.bashrc && \
    echo "PS1='\[\e[36m\]┌─(\t) \[\e[32m\]\u@\h:\w\n\[\e[36m\]└─λ \[\e[0m\]'" >> ~/.bashrc

# Nushell (static musl build); its built-in LSP is `nu --lsp`. Downloaded at
# image build.
RUN mkdir -p /opt/nushell && \
    curl -L https://github.com/nushell/nushell/releases/download/0.114.0/nu-0.114.0-x86_64-unknown-linux-musl.tar.gz \
      | tar xz --no-same-owner --strip-components=1 -C /opt/nushell && \
    ln -sf /opt/nushell/nu /usr/local/bin/nu

# "Build" stage: the CLI is a Nushell script, so just install it on PATH. No
# compile, no third-party deps to download.
# entrypoint.sh renders in /root/texExpToPng, made here.
COPY src/texExpToPng.nu /usr/local/bin/texExpToPng
RUN chmod +x /usr/local/bin/texExpToPng && \
    mkdir -p /root/texExpToPng

# The container's scripts last, so editing one rebuilds no other layer. The
# Makefile bind-mounts format.sh and shell.sh over these copies.
COPY entrypoint/format.sh entrypoint/shell.sh /usr/local/bin/
COPY entrypoint/entrypoint.sh /

ENTRYPOINT ["/entrypoint.sh"]
