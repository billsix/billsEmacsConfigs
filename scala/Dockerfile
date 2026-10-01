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
    dnf install -y java-25-openjdk-devel \
                   gzip \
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

# Toolchain + LSP (static builds): scala-cli, coursier, and Metals (via cs).
RUN --mount=type=cache,target=/root/.cache/coursier \
    curl -fL https://github.com/VirtusLab/scala-cli/releases/download/v1.15.0/scala-cli-x86_64-pc-linux-static.gz \
      | gzip -d > /usr/local/bin/scala-cli && chmod +x /usr/local/bin/scala-cli && \
    curl -fL https://github.com/coursier/coursier/releases/download/v2.1.24/cs-x86_64-pc-linux-static.gz \
      | gzip -d > /usr/local/bin/cs && chmod +x /usr/local/bin/cs && \
    (cs install --install-dir /usr/local/bin metals || echo "metals install best-effort")

# Build stage: scala-cli packages a fat jar (pulling Scala 3.5.2 + scopt from
# Maven Central into the image). A wrapper puts `texExpToPng` on PATH; it runs on
# Fedora's stock JVM.
COPY src /root/texExpToPng/src
RUN --mount=type=cache,target=/root/.cache/coursier \
    cd /root/texExpToPng && \
    scala-cli --power package src/texExpToPng.scala --assembly --jvm system --main-class main -o texExpToPng.jar --force && \
    printf '#!/usr/bin/env bash\nexec java -jar /root/texExpToPng/texExpToPng.jar "$@"\n' > /usr/local/bin/texExpToPng && \
    chmod +x /usr/local/bin/texExpToPng


ENTRYPOINT ["/entrypoint.sh"]
