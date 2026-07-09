cd /root/texExpToPng && \
    CC=clang CXX=clang++ meson setup builddir --buildtype=debug -Dwarning_level=3 && \
    meson compile -C builddir && \
    meson install -C builddir && \
    ln -sf builddir/compile_commands.json compile_commands.json
