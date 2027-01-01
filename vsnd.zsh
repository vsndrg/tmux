# Loaded inside the Powerlevel10k configuration, before p10k reload.
typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(os_icon dir vcs newline prompt_char)
typeset -g POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(status command_execution_time background_jobs direnv virtualenv anaconda pyenv kubecontext terraform aws azure gcloud context nix_shell)
unset -m 'POWERLEVEL9K_*_BACKGROUND'
typeset -g POWERLEVEL9K_BACKGROUND=
typeset -g POWERLEVEL9K_{LEFT,RIGHT}_{LEFT,RIGHT}_WHITESPACE=
typeset -g POWERLEVEL9K_{LEFT,RIGHT}_SUBSEGMENT_SEPARATOR='  '
typeset -g POWERLEVEL9K_OS_ICON_LEFT_SUBSEGMENT_SEPARATOR=' '
typeset -g POWERLEVEL9K_{LEFT,RIGHT}_SEGMENT_SEPARATOR=
typeset -g POWERLEVEL9K_LEFT_PROMPT_LAST_SEGMENT_END_SYMBOL=
typeset -g POWERLEVEL9K_RIGHT_PROMPT_FIRST_SEGMENT_START_SYMBOL=
typeset -g POWERLEVEL9K_MULTILINE_{FIRST,NEWLINE,LAST}_PROMPT_{PREFIX,SUFFIX}=
typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR=' '
typeset -g POWERLEVEL9K_OS_ICON_FOREGROUND='#c1c1c6'
typeset -g POWERLEVEL9K_DIR_FOREGROUND='#adadb3'
typeset -g POWERLEVEL9K_DIR_SHORTENED_FOREGROUND='#96969d'
typeset -g POWERLEVEL9K_DIR_ANCHOR_FOREGROUND='#fafafa'
typeset -g POWERLEVEL9K_DIR_VISUAL_IDENTIFIER_EXPANSION=
typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIINS_CONTENT_EXPANSION='$'
typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND='#fafafa'
typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND='#ff716c'
typeset -g POWERLEVEL9K_VCS_VISUAL_IDENTIFIER_EXPANSION=
typeset -g POWERLEVEL9K_VCS_{CLEAN,MODIFIED,UNTRACKED,LOADING,CONFLICTED}_FOREGROUND='#adadb3'
typeset -g POWERLEVEL9K_STATUS_OK=false
typeset -g POWERLEVEL9K_STATUS_{ERROR,ERROR_SIGNAL,ERROR_PIPE,OK_PIPE}_FOREGROUND='#ff716c'
typeset -g POWERLEVEL9K_STATUS_{ERROR,ERROR_SIGNAL,ERROR_PIPE,OK_PIPE}_VISUAL_IDENTIFIER_EXPANSION='×'
typeset -g POWERLEVEL9K_{COMMAND_EXECUTION_TIME,BACKGROUND_JOBS,DIRENV,VIRTUALENV,ANACONDA,PYENV,NIX_SHELL}_FOREGROUND='#c1c1c6'
typeset -g POWERLEVEL9K_{KUBECONTEXT_DEFAULT,TERRAFORM,AWS_DEFAULT,AZURE,GCLOUD,CONTEXT,CONTEXT_REMOTE,CONTEXT_REMOTE_SUDO}_FOREGROUND='#64b5ff'
typeset -g POWERLEVEL9K_CONTEXT_ROOT_FOREGROUND='#ffb454'

# Only shells opened by our new-tab keys are disposable. Let the shell
# decide at its first prompt, so tmux never kills a process or pending input.
if [[ ${VSND_FRESH_TAB-} == 1 && -n ${TMUX_PANE-} && -o interactive ]]; then
  unset VSND_FRESH_TAB
  autoload -Uz add-zle-hook-widget

  _vsnd_keep_tab() {
    print -n -- $'\e[?1004l'
    if [[ $KEYMAP == vsnd-fresh ]]; then zle -K main; fi
    add-zle-hook-widget -d line-init _vsnd_watch_tab
    add-zle-hook-widget -d line-pre-redraw _vsnd_tab_input
    add-zle-hook-widget -d line-finish _vsnd_keep_tab
    typeset -g _vsnd_tab_used=1
    command tmux set-option -wu -t "$TMUX_PANE" @vsnd-fresh 2>/dev/null
  }
  _vsnd_tab_input() {
    if [[ -n $BUFFER ]]; then _vsnd_keep_tab; fi
  }
  _vsnd_check_tab() {
    [[ -z ${_vsnd_tab_used-} && -z $BUFFER && -z $PREBUFFER ]] || return 0
    (( ! PENDING && ! KEYS_QUEUED_COUNT )) || return 0
    local state
    state=$(command tmux display-message -p -t "$TMUX_PANE" \
      '#{window_active}:#{window_panes}:#{automatic-rename}:#{window_linked}:#{pane_pid}') || return 0
    if [[ $state == "0:1:1:0:$$" ]]; then
      builtin exit
    fi
    if [[ $state != "1:1:1:0:$$" ]]; then _vsnd_keep_tab; fi
    return 0
  }
  _vsnd_watch_tab() {
    bindkey -N vsnd-fresh main
    bindkey -M vsnd-fresh $'\e[O' _vsnd_check_tab
    bindkey -M vsnd-fresh $'\e[I' _vsnd_check_tab
    zle -K vsnd-fresh
    print -n -- $'\e[?1004h'
    _vsnd_check_tab
  }
  zle -N _vsnd_check_tab
  add-zle-hook-widget line-init _vsnd_watch_tab
  add-zle-hook-widget line-pre-redraw _vsnd_tab_input
  add-zle-hook-widget line-finish _vsnd_keep_tab
fi
