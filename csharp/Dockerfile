FROM registry.fedoraproject.org/fedora:45

ARG USE_EMACS=0

ENV DOTNET_CLI_TELEMETRY_OPTOUT=1
ENV DOTNET_NOLOGO=1
ENV PATH="/root/.dotnet/tools:${PATH}"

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
# csharp-ls 0.11.0 targets .NET 8 and the image has only the .NET 10 runtime; let a
# .NET app run on a newer major runtime when its own is absent.
ENV DOTNET_ROLL_FORWARD=Major

COPY entrypoint/format.sh /usr/local/bin
COPY entrypoint/shell.sh /usr/local/bin
COPY entrypoint/entrypoint.sh /

# Build stage: dotnet publish (pulls CommandLineParser from NuGet into the image, so
# `make format` builds offline) -> framework-dependent app. A wrapper puts
# `texExpToPng` on PATH. Code-style findings are left to `make format`, which fixes
# them; failing the image on them here would stop `make format` from running.
COPY texexptopng.csproj global.json .editorconfig Program.cs /root/texExpToPng/
RUN cd /root/texExpToPng && \
    dotnet publish -c Release -o bin/publish -p:EnforceCodeStyleInBuild=false && \
    printf '#!/usr/bin/env bash\nexec dotnet /root/texExpToPng/bin/publish/texExpToPng.dll "$@"\n' > /usr/local/bin/texExpToPng && \
    chmod +x /usr/local/bin/texExpToPng


ENTRYPOINT ["/entrypoint.sh"]
