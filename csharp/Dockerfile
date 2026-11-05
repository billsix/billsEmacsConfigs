FROM registry.fedoraproject.org/fedora:45

ARG USE_EMACS=0

ENV DOTNET_CLI_TELEMETRY_OPTOUT=1
ENV DOTNET_NOLOGO=1
ENV PATH="/root/.dotnet/tools:${PATH}"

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
    dnf install -y dotnet-sdk-10.0 \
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

# LSP server: csharp-ls installed as a global dotnet tool (→ /root/.dotnet/tools).
# Pinned to 0.11.0 — the latest NuGet package is mis-packaged (missing
# DotnetToolSettings.xml) and fails to install.
RUN --mount=type=cache,target=/root/.nuget/packages \
    dotnet tool install --global csharp-ls --version 0.11.0

# Build stage: dotnet publish (pulls CommandLineParser from NuGet into the image)
# → framework-dependent app. A wrapper puts `texExpToPng` on PATH.
COPY texexptopng.csproj /root/texExpToPng/texexptopng.csproj
COPY Program.cs /root/texExpToPng/Program.cs
RUN --mount=type=cache,target=/root/.nuget/packages \
    cd /root/texExpToPng && \
    dotnet publish -c Release -o bin/publish && \
    printf '#!/usr/bin/env bash\nexec dotnet /root/texExpToPng/bin/publish/texExpToPng.dll "$@"\n' > /usr/local/bin/texExpToPng && \
    chmod +x /usr/local/bin/texExpToPng


ENTRYPOINT ["/entrypoint.sh"]
