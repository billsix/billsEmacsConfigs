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

# Toolchain + LSP + formatter, downloaded at image build: Gradle 9.6.1 (runs on
# Fedora's stock JDK 25), the fwcd kotlin-language-server (→ /opt/server), ktlint.
RUN curl -L -o /tmp/gradle.zip https://services.gradle.org/distributions/gradle-9.6.1-bin.zip && \
    unzip -q /tmp/gradle.zip -d /opt && rm /tmp/gradle.zip && \
    curl -L -o /tmp/kls.zip https://github.com/fwcd/kotlin-language-server/releases/download/1.3.13/server.zip && \
    unzip -q /tmp/kls.zip -d /opt && rm /tmp/kls.zip && \
    curl -L -o /usr/local/bin/ktlint https://github.com/ktlint/ktlint/releases/download/1.8.0/ktlint && \
    chmod +x /usr/local/bin/ktlint

ENV PATH="/opt/gradle-9.6.1/bin:/opt/server/bin:${PATH}"

# Build stage: `gradle shadowJar` downloads the Kotlin plugin, the shadow plugin
# and clikt, and builds the fat jar (build/libs/texexptopng.jar) — all package
# downloads happen here, at image-build time. A wrapper puts `texExpToPng` on PATH.
COPY build.gradle.kts /root/texExpToPng/build.gradle.kts
COPY settings.gradle.kts /root/texExpToPng/settings.gradle.kts
COPY src /root/texExpToPng/src
RUN --mount=type=cache,target=/root/.gradle/caches \
    cd /root/texExpToPng && \
    gradle --no-daemon installDist && \
    printf '#!/usr/bin/env bash\nexec /root/texExpToPng/build/install/texexptopng/bin/texexptopng "$@"\n' > /usr/local/bin/texExpToPng && \
    chmod +x /usr/local/bin/texExpToPng


ENTRYPOINT ["/entrypoint.sh"]
