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
    dnf install -y golang \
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

# LSP server: install gopls at image-build time (downloaded + built here).
RUN --mount=type=cache,target=/root/.cache/go-build \
    --mount=type=cache,target=/root/go/pkg/mod \
    GOBIN=/usr/local/bin go install golang.org/x/tools/gopls@latest

# Lint tools `make format` runs, pinned (Fedora 45 packages none of them).
RUN --mount=type=bind,source=entrypoint/install-go-tools.sh,target=/usr/local/bin/install-go-tools.sh \
    --mount=type=cache,target=/root/.cache/go-build \
    --mount=type=cache,target=/root/go/pkg/mod \
    install-go-tools.sh

# Build stage: download the module's dependencies (pflag) into the image's module
# cache, a committed layer, so gopls, go vet and go test work offline; then build
# the binary. The manifests are copied before the source for layer caching.
COPY go.mod go.sum /root/texExpToPng/
RUN cd /root/texExpToPng && \
    go mod download
COPY main.go main_test.go /root/texExpToPng/
RUN --mount=type=cache,target=/root/.cache/go-build \
    cd /root/texExpToPng && \
    go build -o /usr/local/bin/texExpToPng .


# The often-edited scripts go last, so a change to one rebuilds only these layers.
COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/shell.sh /usr/local/bin
COPY entrypoint/entrypoint.sh /

ENTRYPOINT ["/entrypoint.sh"]
