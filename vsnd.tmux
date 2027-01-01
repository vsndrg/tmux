# Load palette.tmux before this file.
set -g status-position top
set -g status 2
# Keep the tab divider neutral. Only internal borders indicate pane focus.
set -g @vsnd-empty ''
set -g 'status-format[1]' "#[fg=$VS_LINE]#{s/ /─/:#{p/#{window_width}/:@vsnd-empty}}"
# Pane selection and automatic renames already trigger status redraws.
set -g status-interval 0
set -g status-justify left
set -g status-style "bg=$VS_BASE,fg=$VS_LABEL,none"
set -g status-left-length 28
set -g status-left-style default
set -g status-left "#[fg=$VS_GROUP,bg=$VS_BASE]#[bg=$VS_GROUP,fg=$VS_LABEL] #[fg=$VS_TEXT]#{=18:session_name}#[fg=$VS_GROUP,bg=$VS_BASE] "
set -g status-right-length 54
set -g status-right-style default
set -g status-right "#{?#{==:#{pane_current_command},ssh},#[fg=$VS_GREEN]  󰣀 SSH,}"
set -ag status-right "#{?#{==:#{pane_mode},copy-mode},#[fg=$VS_ORANGE]  󰆏 Copy,}"
set -ag status-right "#{?client_prefix,#[fg=$VS_BLUE]  󰌋 Prefix,}"

# Match the foreground process independently of custom window names.
# Login scripts can briefly run stty or other programs before the first edit.
set -g @vsnd-shell '#{||:#{@vsnd-fresh},#{m/r:^(zsh|bash|fish|sh)$,#{pane_current_command}}}'
set -g @vsnd-directory '#{?#{@vsnd-fresh},#{?#{==:#{pane_start_path},#{HOME}},~,#{b:pane_start_path}},#{?#{==:#{pane_current_path},#{HOME}},~,#{b:pane_current_path}}}'
# A change of directory must also trigger a redraw with status-interval 0.
setw -g automatic-rename-format '#{?#{E:@vsnd-shell},#{E:@vsnd-directory},#{pane_current_command}}#{?pane_dead,[dead],}'
set -g @vsnd-icon '#{?#{E:@vsnd-shell},,#{?#{m/r:^(vi|vim|nvim)$,#{pane_current_command}},,#{?#{==:#{pane_current_command},ssh},󰣀,#{?#{m/r:^(git|lazygit)$,#{pane_current_command}},,#{?#{m:python*,#{pane_current_command}},,#{?#{m/r:^(node|npm|pnpm|bun)$,#{pane_current_command}},,#{?#{m:codex*,#{pane_current_command}},󰚩,#{?#{==:#{pane_current_command},agy},󰓠,#{?#{==:#{pane_current_command},docker},,󰆍}}}}}}}}}'
setw -g window-status-separator ''
setw -g window-status-style "none,bg=$VS_GROUP,fg=$VS_LABEL"
setw -g window-status-current-style "none,bg=$VS_FOCUS,fg=$VS_TEXT"
setw -g window-status-last-style default
setw -g window-status-activity-style "fg=$VS_BLUE"
setw -g window-status-bell-style "fg=$VS_RED"
# #W can lag behind a pane switch. Keep it for explicitly named windows.
# A pristine tab disappears from the strip on the same frame as the switch.
set -g @vsnd-hide '#{&&:#{@vsnd-fresh},#{&&:#{automatic-rename},#{&&:#{==:#{window_panes},1},#{==:#{window_linked},0}}}}'
set -g @vsnd-tab "#{?window_bell_flag,#[fg=$VS_RED]󰂚#[default],#{E:@vsnd-icon}} #{?automatic-rename,#{E:automatic-rename-format},#W}#{?window_zoomed_flag, 󰊓,}"
setw -g window-status-format "#{?#{E:@vsnd-hide},,#[fg=$VS_GROUP,bg=$VS_BASE]#[bg=$VS_GROUP,fg=$VS_MUTED]#I #[fg=$VS_LABEL]#{E:@vsnd-tab}#[fg=$VS_GROUP,bg=$VS_BASE] }"
setw -g window-status-current-format "#[fg=$VS_FOCUS,bg=$VS_BASE]#[bg=$VS_FOCUS,fg=$VS_PANE_TEXT,bold]#I #[fg=$VS_TEXT]#{E:@vsnd-tab}#[nobold,fg=$VS_FOCUS,bg=$VS_BASE] "

setw -g pane-border-indicators off
setw -g pane-border-lines single
# Used by patches/rounded-active-pane.patch, ignored by stock tmux.
setw -g @vsnd-rounded on
setw -g pane-border-status off
setw -g pane-border-style "fg=$VS_LINE"
setw -g pane-active-border-style "fg=$VS_EDGE"
setw -g window-style "bg=$VS_DIM,fg=$VS_DIM_TEXT"
setw -g window-active-style "bg=$VS_BASE,fg=$VS_PANE_TEXT"
set -g display-panes-colour "$VS_MUTED"
set -g display-panes-active-colour "$VS_TEXT"
setw -g clock-mode-colour "$VS_TEXT"
setw -g mode-style "bg=$VS_FOCUS,fg=$VS_TEXT"
set -g message-style "bg=$VS_GROUP,fg=$VS_TEXT"
set -g message-command-style "bg=$VS_GROUP,fg=$VS_BLUE"
set -g menu-style "bg=$VS_GROUP,fg=$VS_LABEL"
set -g menu-selected-style "bg=$VS_FOCUS,fg=$VS_TEXT,bold"
set -g menu-border-style "fg=$VS_FOCUS"
set -g menu-border-lines rounded
set -g popup-border-lines rounded
set -g popup-border-style "fg=$VS_EDGE"
