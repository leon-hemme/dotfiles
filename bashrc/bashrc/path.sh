# shellcheck shell=bash

path_add() {
    [ -d "$1" ] || return 0
    case ":$PATH:" in *":$1:"*) return 0 ;; esac
    if [ "$2" = after ]; then
        PATH="$PATH:$1"
    else
        PATH="$1:$PATH"
    fi
}

path_add "$HOME/.bin"
path_add "$HOME/.local/bin"
path_add "$HOME/.local/scripts"
path_add "$HOME/go/bin"
path_add "$HOME/Applications"
path_add "$HOME/.cache/lm-studio/bin" after

unset -f path_add
