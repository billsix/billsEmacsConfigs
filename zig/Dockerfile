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
    dnf install -y zig \
                   xz \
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

# LSP server: zls 0.16.0 (matches Fedora's zig 0.16.0). Downloaded at image build.
RUN mkdir -p /opt/zls && \
    curl -L https://github.com/zigtools/zls/releases/download/0.16.0/zls-x86_64-linux.tar.xz \
      | tar xJ --no-same-owner -C /opt/zls && \
    ln -sf /opt/zls/zls /usr/local/bin/zls

# Build stage: compile the binary at image build (Zig's std lib only, no
# third-party deps). Installed to /usr/local/bin.
COPY src /root/texExpToPng/src
RUN cd /root/texExpToPng && \
    zig build-exe src/main.zig -O ReleaseSafe -femit-bin=/usr/local/bin/texExpToPng


ENTRYPOINT ["/entrypoint.sh"]
