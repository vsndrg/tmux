#!/bin/sh
set -eu
cd "$(dirname "$0")"
case "${1:-}" in
    ""|--font) ;;
    *) echo "Usage: ./install.sh [--font]" >&2; exit 2 ;;
esac
for cmd in git curl tar patch make cc bison zsh bash awk; do
    command -v "$cmd" >/dev/null || { echo "Missing $cmd. See README.md." >&2; exit 1; }
done
mkdir -p local
mkdir -p -m 700 local/resurrect
fetch_plugin() {
    dest="local/${1##*/}"
    if [ -e "$dest" ]; then
        [ "$(git -C "$dest" rev-parse HEAD)" = "$2" ] || { echo "Unexpected version in $dest" >&2; exit 1; }
        return
    fi
    tmp=$(mktemp -d local/checkout.XXXXXXXX)
    git -C "$tmp" init -q
    git -C "$tmp" fetch -q --depth=1 "https://github.com/$1.git" "$2"
    git -C "$tmp" checkout -q --detach "$2"
    mv "$tmp" "$dest"
}
fetch_plugin romkatv/powerlevel10k 36f3045d69d1ba402db09d09eb12b42eebe0fa3b
fetch_plugin tmux-plugins/tmux-resurrect cff343cf9e81983d3da0c8562b01616f12e8d548
if [ "${1:-}" = --font ]; then
    [ "$(uname -s)" = Linux ] || { echo '--font requires Linux' >&2; exit 1; }
    archive=local/JetBrainsMono.tar.xz
    curl -fsSL --retry 2 -o "$archive" https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.tar.xz
    echo "04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf  $archive" | sha256sum -c -
    fonts="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/vsnd-tmux"
    mkdir -p "$fonts"
    tar -xJf "$archive" -C "$fonts" --wildcards 'JetBrainsMonoNerdFontMono-*.ttf'
    fc-cache "$fonts"
fi
./patches/build.sh
./patches/test.sh
echo 'Ready. Run ./vsnd outside tmux.'
