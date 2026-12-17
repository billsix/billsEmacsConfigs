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
    dnf install -y ruby \
                   ruby-devel \
                   rubygems \
                   gcc \
                   make \
                   redhat-rpm-config \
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

# The gate's tools (RuboCop, Steep, minitest) at the versions Gemfile.lock
# pins; see entrypoint/install-ruby-gate-tools.sh. A failed install fails the
# build.
RUN --mount=type=bind,source=entrypoint/install-ruby-gate-tools.sh,target=/usr/local/bin/install-ruby-gate-tools.sh \
    --mount=type=bind,source=Gemfile,target=/tmp/ruby-gate/Gemfile \
    --mount=type=bind,source=Gemfile.lock,target=/tmp/ruby-gate/Gemfile.lock \
    install-ruby-gate-tools.sh /tmp/ruby-gate

# LSP server: ruby-lsp installed as a gem (executable -> /usr/local/bin).
RUN --mount=type=cache,target=/root/.gem \
    gem install --bindir /usr/local/bin ruby-lsp

# "Build" stage: the CLI is a Ruby script, so just install it on PATH. No
# compile, no third-party gems for the program itself.
# entrypoint.sh renders in /root/texExpToPng, made here.
COPY src/tex_exp_to_png.rb /usr/local/bin/texExpToPng
RUN chmod +x /usr/local/bin/texExpToPng && \
    mkdir -p /root/texExpToPng

# The container's scripts last, so editing one rebuilds no other layer. The
# Makefile bind-mounts format.sh and shell.sh over these copies.
COPY entrypoint/format.sh entrypoint/shell.sh /usr/local/bin/
COPY entrypoint/entrypoint.sh /

ENTRYPOINT ["/entrypoint.sh"]
