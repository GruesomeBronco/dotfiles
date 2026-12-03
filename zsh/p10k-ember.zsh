# Ember Graphite для p10k: перекрывает цвета из .p10k.zsh, сам он не тронут.
# Откат: закомментировать строку source p10k-ember.zsh в .zshrc
typeset -g POWERLEVEL9K_OS_ICON_FOREGROUND='#cc8041'
typeset -g POWERLEVEL9K_DIR_FOREGROUND='#d9a35f'
typeset -g POWERLEVEL9K_DIR_SHORTENED_FOREGROUND='#7d8590'
typeset -g POWERLEVEL9K_DIR_ANCHOR_FOREGROUND='#f2cf7e'
typeset -g POWERLEVEL9K_VCS_VISUAL_IDENTIFIER_COLOR='#d3869b'
typeset -g POWERLEVEL9K_VCS_CLEAN_FOREGROUND='#d3869b'
typeset -g POWERLEVEL9K_VCS_UNTRACKED_FOREGROUND='#d3869b'
typeset -g POWERLEVEL9K_VCS_MODIFIED_FOREGROUND='#e6b450'
typeset -g POWERLEVEL9K_STATUS_OK_FOREGROUND='#a3a86a'
typeset -g POWERLEVEL9K_STATUS_OK_PIPE_FOREGROUND='#a3a86a'
typeset -g POWERLEVEL9K_STATUS_ERROR_FOREGROUND='#d0603f'
typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL_FOREGROUND='#d0603f'
typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE_FOREGROUND='#d0603f'
typeset -g POWERLEVEL9K_TIME_FOREGROUND='#7d8590'
# Цвета текста git-сегмента зашиты в my_git_formatter (.p10k.zsh) — подменяем их тут.
if (( $+functions[my_git_formatter] )); then
  functions[my_git_formatter]=${${${${functions[my_git_formatter]//'%76F'/'%F{#d3869b}'}//'%178F'/'%F{#e6b450}'}//'%39F'/'%F{#e2a4b5}'}//'%196F'/'%F{#d0603f}'}
fi
(( ! $+functions[p10k] )) || p10k reload
