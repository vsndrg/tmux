# Stable indices. Only an explicit swap changes an existing tab's number.
set -g base-index 1
set -g renumber-windows off
if-shell 'test -d "$HOME/Home"' {
    set -g @vsnd-start "$HOME/Home"
} {
    set -g @vsnd-start "$HOME"
}

set -s focus-events on
bind c { new-window -e VSND_FRESH_TAB=1 -c '#{@vsnd-start}' ; set -w @vsnd-fresh 1 }
bind 0 select-window -t :=10
unbind %
bind - split-window -v -c '#{@vsnd-start}'
unbind '"'
bind = split-window -h -c '#{@vsnd-start}'

bind -n M-p previous-window
bind -n M-n next-window
run-shell '"${VSND_HOME:-$HOME/.tmux}/tab-keys.sh"'

# One Carbon listener per Mac server. Re-evaluate the active client only on
# focus changes. No shell command runs on individual tmux key bindings.
if-shell 'test -x "${VSND_HOME:-$HOME/.tmux}/local/bin/vsnd-tab-keys"' {
    set-hook -g client-attached[91] { run-shell -b 'notifyutil -p com.vsndrg.tmux.focus.#{pid}' }
    set-hook -g client-detached[91] { run-shell -b 'notifyutil -p com.vsndrg.tmux.focus.#{pid}' }
    set-hook -g client-focus-in[91] { run-shell -b 'notifyutil -p com.vsndrg.tmux.focus.#{pid}' }
    set-hook -g client-focus-out[91] { run-shell -b 'notifyutil -p com.vsndrg.tmux.focus.#{pid}' }
    run-shell -b 'exec "${VSND_HOME:-$HOME/.tmux}/local/bin/vsnd-tab-keys" #{q:socket_path} #{pid}'
}
