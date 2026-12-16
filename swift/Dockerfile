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
    dnf install -y binutils \
                   gcc \
                   gcc-c++ \
                   git \
                   glibc-static \
                   libstdc++-static \
                   libcurl-devel \
                   libedit-devel \
                   libuuid-devel \
                   libxml2-devel \
                   libbsd-devel \
                   ncurses-devel \
                   python3 \
                   sqlite-devel \
                   texlive \
                   texlive-anyfontsize \
                   texlive-dvipng \
                   texlive-dvisvgm \
                   texlive-standalone \
                   tmux \
                   unzip \
                   which && \
    printf '%s\n' 'exit() {' '    echo "Formatting on shell exit"' '    format.sh' '    builtin exit "$@"' '}' >> ~/.bashrc && \
    echo "PS1='\[\e[36m\]┌─(\t) \[\e[32m\]\u@\h:\w\n\[\e[36m\]└─λ \[\e[0m\]'" >> ~/.bashrc

# Swift toolchain (the fedora39 build runs on Fedora 45); includes sourcekit-lsp
# and swift-format. Downloaded + extracted at image build.
RUN mkdir -p /opt/swift && \
    curl -fL https://download.swift.org/swift-6.1.2-release/fedora39/swift-6.1.2-RELEASE/swift-6.1.2-RELEASE-fedora39.tar.gz \
      | tar xz --no-same-owner --strip-components=1 -C /opt/swift

ENV PATH="/opt/swift/usr/bin:${PATH}"

# SwiftLint, pinned by version and checksum; see entrypoint/install-swiftlint.sh.
RUN --mount=type=bind,source=entrypoint/install-swiftlint.sh,target=/usr/local/bin/install-swiftlint.sh \
    /usr/local/bin/install-swiftlint.sh

COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/shell.sh /usr/local/bin
COPY entrypoint/entrypoint.sh /

# Build stage: swift build (pulls swift-argument-parser via SPM into the image)
# → release binary, installed to /usr/local/bin. All downloads happen here.
COPY Package.swift Package.resolved /root/texExpToPng/
COPY Sources /root/texExpToPng/Sources
RUN --mount=type=cache,target=/root/.cache/org.swift.swiftpm \
    cd /root/texExpToPng && \
    swift build -c release && \
    install -Dm755 .build/release/texExpToPng /usr/local/bin/texExpToPng


ENTRYPOINT ["/entrypoint.sh"]
