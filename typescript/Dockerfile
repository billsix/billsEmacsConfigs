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

# LSP server: typescript-language-server (+ typescript), pinned, installed globally.
RUN --mount=type=cache,target=/root/.npm \
    npm config set prefix /usr/local && \
    npm install -g --ignore-scripts typescript@5.9.3 typescript-language-server@6.1.0

COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/shell.sh /usr/local/bin
COPY entrypoint/entrypoint.sh /

# Build stage: install the locked dependencies (no lifecycle scripts) + tsc-compile;
# all package downloads happen here, at image-build time. A small wrapper puts
# `texExpToPng` on PATH (runs the built dist), avoiding bin/shebang fragility.
COPY package.json package-lock.json tsconfig.json eslint.config.js /root/texExpToPng/
COPY src /root/texExpToPng/src
RUN --mount=type=cache,target=/root/.npm \
    cd /root/texExpToPng && \
    npm ci --ignore-scripts && \
    npm run build && \
    printf '#!/usr/bin/env bash\nexec node /root/texExpToPng/dist/main.js "$@"\n' > /usr/local/bin/texExpToPng && \
    chmod +x /usr/local/bin/texExpToPng


ENTRYPOINT ["/entrypoint.sh"]
