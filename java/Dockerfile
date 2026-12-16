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
                   maven-openjdk25 \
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

# LSP server, downloaded at image build so nothing is fetched at runtime: Eclipse
# JDT LS (jdtls) to /opt/jdtls.
RUN mkdir -p /opt/jdtls && \
    curl -fL https://download.eclipse.org/jdtls/snapshots/jdt-language-server-latest.tar.gz | tar xz --no-same-owner -C /opt/jdtls

# The formatter `make format` runs, pinned, to /opt/google-java-format.jar.
RUN --mount=type=bind,source=entrypoint/install-google-java-format.sh,target=/usr/local/bin/install-google-java-format.sh \
    install-google-java-format.sh

# Build stage: mvn package downloads picocli, Error Prone and the build plugins into
# ~/.m2, a committed layer so a later mvn in `make shell` works offline, compiles
# under -Xlint:all -Werror with Error Prone, and shades a runnable jar. A wrapper
# puts `texExpToPng` on PATH.
COPY pom.xml /root/texExpToPng/pom.xml
COPY .mvn /root/texExpToPng/.mvn
COPY src /root/texExpToPng/src
RUN cd /root/texExpToPng && \
    mvn -q -B package && \
    printf '#!/usr/bin/env bash\nexec java -jar /root/texExpToPng/target/texexptopng.jar "$@"\n' > /usr/local/bin/texExpToPng && \
    chmod +x /usr/local/bin/texExpToPng


# The often-edited scripts go last, so a change to one rebuilds only these layers.
COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/shell.sh /usr/local/bin
COPY entrypoint/entrypoint.sh /

ENTRYPOINT ["/entrypoint.sh"]
