# shellcheck shell=bash

alias config='/usr/bin/git -C $HOME/dotfiles'

if command -v eza >/dev/null 2>&1; then
    alias ls='eza --group-directories-first'
    alias ll='eza -alh --group-directories-first'
    alias la='eza -ah --group-directories-first'
    alias lstree='eza -aT --group-directories-first'
else
    alias ll='ls -alh --group-directories-first'
    alias la='ls -Ah --group-directories-first'
fi

command -v bat >/dev/null 2>&1 && alias cat='bat'

alias grep='grep --color=auto'
alias egrep='grep -E --color=auto'
alias fgrep='grep -F --color=auto'

alias mkdir='mkdir -pv'
if command -v pacman >/dev/null 2>&1; then
    alias pac='sudo pacman'
    alias pacsyu='sudo pacman -Syu'
fi

if command -v yay >/dev/null 2>&1; then
    alias yaysua='yay -Sua'
    alias yaysyu='yay -Syu'
fi

command -v nvim >/dev/null 2>&1 && alias vim='nvim'
