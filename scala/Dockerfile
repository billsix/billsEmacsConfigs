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

# Toolchain + LSP (static builds): scala-cli, coursier, and Metals (via cs). The
# coursier cache, ~/.cache/coursier, stays in the image layers so the Scala
# compiler, the dependencies and scalafmt are there offline.
RUN curl -fL https://github.com/VirtusLab/scala-cli/releases/download/v1.15.0/scala-cli-x86_64-pc-linux-static.gz \
      | gzip -d > /usr/local/bin/scala-cli && chmod +x /usr/local/bin/scala-cli && \
    curl -fL https://github.com/coursier/coursier/releases/download/v2.1.24/cs-x86_64-pc-linux-static.gz \
      | gzip -d > /usr/local/bin/cs && chmod +x /usr/local/bin/cs && \
    cs install --install-dir /usr/local/bin metals

# Build stage: scala-cli packages a fat jar under -Werror (pulling the Scala
# compiler and scopt from Maven Central into the image), then formats the baked
# copy of the source so the pinned scalafmt is downloaded at image build too. A
# wrapper puts `texExpToPng` on PATH; it runs on Fedora's stock JVM.
COPY .scalafmt.conf /root/texExpToPng/.scalafmt.conf
COPY src /root/texExpToPng/src
RUN cd /root/texExpToPng && \
    scala-cli --power package src --assembly --main-class main -o texExpToPng.jar --force && \
    scala-cli fmt . && \
    printf '#!/usr/bin/env bash\nexec java -jar /root/texExpToPng/texExpToPng.jar "$@"\n' > /usr/local/bin/texExpToPng && \
    chmod +x /usr/local/bin/texExpToPng


# The often-edited scripts go last, so a change to one rebuilds only these layers.
COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/shell.sh /usr/local/bin
COPY entrypoint/entrypoint.sh /

ENTRYPOINT ["/entrypoint.sh"]
