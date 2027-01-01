#!/bin/sh
# Generate the fixed index bindings once when the config is loaded.
set -eu
bind_tab() {
    printf 'bind -n M-%s %s\n' "$1" "$2"
}

{
    # Relative targets skip holes and wrap. -d follows the moved window.
    bind_tab P "if -F '#{>:#{session_windows},1}' { swap-window -d -t :- }"
    bind_tab N "if -F '#{>:#{session_windows},1}' { swap-window -d -t :+ }"
    for n in 1 2 3 4 5 6 7 8 9 10; do
        bind_tab "$((n % 10))" "if -F '#{W:#{?#{==:#I,$n},1,}}' { select-window -T -t :=$n } { new-window -t :$n -e VSND_FRESH_TAB=1 -c '#{@vsnd-start}' ; set -w @vsnd-fresh 1 }"
    done
} | tmux source-file -
