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
                   git \
                   unzip \
                   texlive \
                   texlive-anyfontsize \
                   texlive-dvipng \
                   texlive-dvisvgm \
                   texlive-standalone \
                   tmux \
                   which && \
    printf '%s\n' 'exit() {' '    echo "Formatting on shell exit"' '    format.sh' '    builtin exit "$@"' '}' >> ~/.bashrc && \
    echo "PS1='\[\e[36m\]┌─(\t) \[\e[32m\]\u@\h:\w\n\[\e[36m\]└─λ \[\e[0m\]'" >> ~/.bashrc

# Toolchain + LSP, downloaded at image build: Gradle 9.6.1 (runs on Fedora's stock
# JDK 25) and the fwcd kotlin-language-server (to /opt/server).
RUN curl -fL -o /tmp/gradle.zip https://services.gradle.org/distributions/gradle-9.6.1-bin.zip && \
    unzip -q /tmp/gradle.zip -d /opt && rm /tmp/gradle.zip && \
    curl -fL -o /tmp/kls.zip https://github.com/fwcd/kotlin-language-server/releases/download/1.3.13/server.zip && \
    unzip -q /tmp/kls.zip -d /opt && rm /tmp/kls.zip

# The tools `make format` runs, pinned: ktlint and detekt-cli.
RUN --mount=type=bind,source=entrypoint/install-gate-tools.sh,target=/usr/local/bin/install-gate-tools.sh \
    install-gate-tools.sh

ENV PATH="/opt/gradle-9.6.1/bin:/opt/server/bin:${PATH}"

# Build stage: `gradle installDist` downloads the Kotlin plugin and clikt and
# builds the application distribution, with compiler warnings as errors. All
# package downloads happen here, at image-build time. A wrapper puts `texExpToPng`
# on PATH.
COPY build.gradle.kts /root/texExpToPng/build.gradle.kts
COPY settings.gradle.kts /root/texExpToPng/settings.gradle.kts
COPY src /root/texExpToPng/src
RUN cd /root/texExpToPng && \
    gradle --no-daemon installDist && \
    printf '#!/usr/bin/env bash\nexec /root/texExpToPng/build/install/texexptopng/bin/texexptopng "$@"\n' > /usr/local/bin/texExpToPng && \
    chmod +x /usr/local/bin/texExpToPng


# The often-edited scripts go last, so a change to one rebuilds only these layers.
COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/shell.sh /usr/local/bin
COPY entrypoint/entrypoint.sh /

ENTRYPOINT ["/entrypoint.sh"]
