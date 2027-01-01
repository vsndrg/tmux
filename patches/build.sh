#!/bin/sh
# Build the private binary without installing over system tmux.
set -eu
cd "$(dirname "$0")/.."
root=$PWD
sysconf=/etc
mkdir -p local/bin backups/build
archive="$root/backups/build/tmux-3.5a.tar.gz"
if [ ! -f "$archive" ]; then
    curl -fsSL --retry 2 -o "$archive" https://github.com/tmux/tmux/releases/download/3.5a/tmux-3.5a.tar.gz
fi
if command -v sha256sum >/dev/null; then checksum=sha256sum; else checksum="shasum -a 256"; fi
echo "16216bd0877170dfcc64157085ba9013610b12b082548c7c9542cc0103198951  $archive" | $checksum -c -
build=$(mktemp -d "$root/backups/build/vsnd.XXXXXXXX")
tar xzf "$archive" -C "$build"
cd "$build/tmux-3.5a"
patch -p1 < "$root/patches/rounded-active-pane.patch"
if [ "$(uname -s)" = Darwin ]; then
    swiftc -O -framework AppKit -framework Carbon "$root/tab-keys.swift" -o vsnd-tab-keys
    ./vsnd-tab-keys --test
    mv vsnd-tab-keys "$root/local/bin/vsnd-tab-keys"
    prefix=$(brew --prefix)
    sysconf="$prefix/etc"
    export CPPFLAGS="-I$prefix/opt/libevent/include -I$prefix/opt/ncurses/include -I$prefix/opt/utf8proc/include"
    export LDFLAGS="-L$prefix/opt/libevent/lib -L$prefix/opt/ncurses/lib -L$prefix/opt/utf8proc/lib -lresolv"
    export LIBUTF8PROC_CFLAGS="-I$prefix/opt/utf8proc/include"
    export LIBUTF8PROC_LIBS="-L$prefix/opt/utf8proc/lib -lutf8proc"
fi
./configure --enable-sixel --enable-utf8proc --sysconfdir="$sysconf" --with-TERM=tmux-256color --prefix="$root/local"
make -j"${JOBS:-4}"
./tmux -V
mv tmux "$root/local/bin/tmux"
