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
    dnf install -y ghc \
                   cabal-install \
                   gmp-devel \
                   zlib-devel \
                   xz \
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

# LSP server: haskell-language-server (generic linux build). The wrapper picks
# the binary matching the project's GHC (Fedora ghc 9.10.3).
RUN mkdir -p /opt/hls && \
    curl -L https://github.com/haskell/haskell-language-server/releases/download/2.14.0.0/haskell-language-server-2.14.0.0-x86_64-linux-unknown.tar.xz \
      | tar xJ --no-same-owner --strip-components=1 -C /opt/hls

ENV PATH="/opt/hls:${PATH}"

# Build stage: cabal builds + installs the binary (pulling optparse-applicative +
# deps from Hackage into the image). All downloads happen here.
COPY texexptopng.cabal /root/texExpToPng/texexptopng.cabal
COPY src /root/texExpToPng/src
RUN --mount=type=cache,target=/root/.cabal \
    cd /root/texExpToPng && \
    cabal update && \
    cabal install exe:texExpToPng --installdir=/usr/local/bin --install-method=copy --overwrite-policy=always


ENTRYPOINT ["/entrypoint.sh"]
