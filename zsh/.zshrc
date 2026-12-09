# Based on GruesomeBronco/dotfiles (main) zsh/.zshrc, adapted for this machine:
# powerlevel10k and zsh plugins come from the system packages, missing tools are skipped.

typeset -g POWERLEVEL9K_INSTANT_PROMPT=off

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""   # p10k is sourced from the system package below
plugins=(git)
source $ZSH/oh-my-zsh.sh

source /usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}

source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

command -v uv >/dev/null && eval "$(uv generate-shell-completion zsh)"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
export NODE_OPTIONS="--max-old-space-size=8192"

# ls: directories in pink (magenta = palette secondary) instead of default blue/grey
export LS_COLORS="di=01;35"

# VS Code as default editor (git commit, sudoedit, crontab -e ...): waits until the tab is closed
export EDITOR="code --wait"
export VISUAL="$EDITOR"
