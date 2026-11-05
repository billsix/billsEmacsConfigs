FROM registry.fedoraproject.org/fedora:45

ARG USE_EMACS=0

COPY entrypoint/dotfiles/.emacs.d/install-melpa-packages.el /root/.emacs.d/install-melpa-packages.el
COPY .clang-format /root
COPY entrypoint/buildDebug.sh /usr/local/bin
COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/lint.sh /usr/local/bin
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
    dnf install -y clang \
                   clang-tools-extra \
                   gcc \
                   gcc-c++ \
                   gdb \
                   git \
                   lldb \
                   meson \
                   ninja \
                   texlive \
                   texlive-anyfontsize \
                   texlive-dvipng \
                   texlive-dvisvgm \
                   texlive-standalone \
                   tmux \
                   which && \
    printf '%s\n' 'exit() {' '    echo "Formatting on shell exit"' '    format.sh' '    lint.sh' '    builtin exit "$@"' '}' >> ~/.bashrc && \
    echo "PS1='\[\e[36m\]┌─(\t) \[\e[32m\]\u@\h:\w\n\[\e[36m\]└─λ \[\e[0m\]'" >> ~/.bashrc

# Build stage: compile + install the CLI at image-build time (meson via
# buildDebug.sh) so the image ships a ready-to-run binary plus builddir +
# compile_commands.json for clangd.
COPY meson.build /root/texExpToPng/meson.build
COPY src /root/texExpToPng/src
RUN /usr/local/bin/buildDebug.sh


ENTRYPOINT ["/entrypoint.sh"]
