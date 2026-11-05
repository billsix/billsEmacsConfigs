FROM registry.fedoraproject.org/fedora:45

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
    dnf install -y nodejs \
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

# LSP server: typescript-language-server (+ typescript) installed globally.
RUN --mount=type=cache,target=/root/.npm \
    npm config set prefix /usr/local && \
    npm install -g typescript typescript-language-server

# Build stage: install deps (commander, typescript, prettier) + tsc-compile — all
# package downloads happen here, at image-build time. A small wrapper puts
# `texExpToPng` on PATH (runs the built dist), avoiding bin/shebang fragility.
COPY package.json /root/texExpToPng/package.json
COPY tsconfig.json /root/texExpToPng/tsconfig.json
COPY src /root/texExpToPng/src
RUN --mount=type=cache,target=/root/.npm \
    cd /root/texExpToPng && \
    npm install && \
    npm run build && \
    printf '#!/usr/bin/env bash\nexec node /root/texExpToPng/dist/main.js "$@"\n' > /usr/local/bin/texExpToPng && \
    chmod +x /usr/local/bin/texExpToPng


ENTRYPOINT ["/entrypoint.sh"]
