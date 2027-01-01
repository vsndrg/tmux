#!/bin/sh
# Render the patched server inside an isolated test client, never a user's pane.
set -eu
# Minimal Linux images often start in the ASCII C locale.
case "${LC_ALL:-${LC_CTYPE:-${LANG:-C}}}" in
    C|POSIX) if [ "$(uname -s)" = Linux ]; then export LC_ALL=C.UTF-8; fi ;;
esac
cd "$(dirname "$0")/.."
bin=${TMUX_TEST_BIN:-"$PWD/local/bin/tmux"}
inner() { "$bin" -L "vsnd-layout-$$" "$@"; }
outer() { "$bin" -L "vsnd-screen-$$" "$@"; }
inner -f /dev/null new-session -d -x 72 -y 16 'exec sleep 60'
trap 'inner kill-server 2>/dev/null || true; outer kill-server 2>/dev/null || true' EXIT
inner source-file "$PWD/palette.tmux" \; source-file "$PWD/vsnd.tmux"
outer -f /dev/null new-session -d -x 72 -y 16 "unset TMUX; exec '$bin' -L vsnd-layout-$$ attach"
check() {
    tries=0
    while [ "$tries" -lt 30 ]; do
        if outer capture-pane -p | sed '1,2d' | grep -Fq "$1"; then
            echo "OK $1"
            return
        fi
        tries=$((tries+1))
        sleep .05
    done
    outer capture-pane -p
    exit 1
}
inner split-window -h 'exec sleep 60'
inner split-window -v 'exec sleep 60'
inner select-pane -U
check '╰──'
inner select-pane -D
check '╭──'
inner select-pane -L
check '│──'
inner split-window -v 'exec sleep 60'
check '──╮'
inner select-pane -U
check '──╯'
inner setw @vsnd-rounded off
check '┼'
inner new-window 'exec sleep 60'
inner split-window -v 'exec sleep 60'
inner split-window -h 'exec sleep 60'
inner select-pane -U
# The horizontal divider must continue across the full 72-column window.
check "$(printf '%072d' 0 | sed 's/0/─/g')"
inner setw @vsnd-rounded off
check '┬'
