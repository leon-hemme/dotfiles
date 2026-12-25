# shellcheck shell=bash

[[ $- != *i* ]] && return

PS1='[\u@\h \W]\$ '
if [ -d "$HOME/bashrc" ]; then
    for script in "$HOME/bashrc/"*.sh; do
        if [ -f "$script" ] && [ -r "$script" ]; then
            source "$script"
        fi
    done
fi

if [ -d "$HOME/.nvm" ]; then
    export NVM_DIR="$HOME/.nvm"
    if [ -s "$NVM_DIR/nvm.sh" ]; then
        . "$NVM_DIR/nvm.sh"
    fi
    if [ -s "$NVM_DIR/bash_completion" ]; then
        . "$NVM_DIR/bash_completion"
    fi
fi

if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi

bind "set completion-ignore-case on"
if command -v tmux-sessionizer >/dev/null; then
    bind -x '"\C-f": tmux-sessionizer'
fi

### Environment ###
export TERMINAL=alacritty
export EDITOR=nvim
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"

if command -v starship >/dev/null; then
    eval "$(starship init bash)"
fi

if [ -f /usr/share/bash-preexec/bash-preexec.sh ] && command -v atuin >/dev/null; then
    source /usr/share/bash-preexec/bash-preexec.sh
    eval "$(atuin init bash)"
fi
