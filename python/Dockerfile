FROM registry.fedoraproject.org/fedora:44

ARG USE_EMACS=0

COPY entrypoint/dotfiles/.emacs.d/install-melpa-packages.el /root/.emacs.d/install-melpa-packages.el
COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/shell.sh /usr/local/bin
COPY entrypoint/entrypoint.sh /


RUN  --mount=type=cache,target=/var/cache/libdnf5 \
     --mount=type=cache,target=/var/lib/dnf \
     --mount=type=cache,target=/root/.npm \
     sed -i -e "s@tsflags=nodocs@#tsflags=nodocs@g" /etc/dnf/dnf.conf && \
     echo "keepcache=True" >> /etc/dnf/dnf.conf && \
     dnf upgrade -y && \
     if [ "$USE_EMACS" = "1" ]; then \
       dnf install -y \
                   emacs && \
       emacs --batch --load /root/.emacs.d/install-melpa-packages.el && \
       echo "alias ls='ls --color=auto'" >> ~/.bashrc ;\
     fi ; \
    dnf install -y python3 \
                   python3-pip \
                   python3-devel \
                   nodejs \
                   npm \
                   git \
                   texlive \
                   texlive-anyfontsize \
                   texlive-dvipng \
                   texlive-dvisvgm \
                   texlive-standalone \
                   tmux \
                   which && \
    npm install -g pyright && \
    printf '%s\n' 'exit() {' '    echo "Formatting on shell exit"' '    format.sh' '    builtin exit "$@"' '}' >> ~/.bashrc && \
    echo "PS1='\[\e[36m\]┌─(\t) \[\e[32m\]\u@\h:\w\n\[\e[36m\]└─λ \[\e[0m\]'" >> ~/.bashrc


# Build stage: create the venv and install the package + its deps (pulls click)
# and ruff — all package downloads happen here, at image-build time, not at run
# time. bashrc activates the venv for interactive shells. Manifest is COPY'd
# before src so a source-only change doesn't invalidate the dependency layer.
COPY pyproject.toml /root/texExpToPng/pyproject.toml
COPY pyrightconfig.json /root/texExpToPng/pyrightconfig.json
COPY src /root/texExpToPng/src
RUN --mount=type=cache,target=/root/.cache/pip \
    python3 -m venv /venv && \
    /venv/bin/pip install --upgrade pip && \
    /venv/bin/pip install ruff -e /root/texExpToPng && \
    echo "source /venv/bin/activate" >> ~/.bashrc


ENTRYPOINT ["/entrypoint.sh"]
