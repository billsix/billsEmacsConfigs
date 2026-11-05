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
    dnf install -y rust \
                   cargo \
                   rust-analyzer \
                   rustfmt \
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


# Build stage: compile the release binary at image-build time. cargo downloads
# `clap` (and its deps) from crates.io here — all package downloads happen during
# the image build, not at run time — into the image's ~/.cargo so rust-analyzer
# works offline in the shell. Manifest is COPY'd before src for layer caching.
COPY Cargo.toml /root/texExpToPng/Cargo.toml
COPY src /root/texExpToPng/src
RUN --mount=type=cache,target=/root/.cargo/registry \
    cd /root/texExpToPng && \
    cargo build --release && \
    install -Dm755 target/release/texExpToPng /usr/local/bin/texExpToPng


ENTRYPOINT ["/entrypoint.sh"]
