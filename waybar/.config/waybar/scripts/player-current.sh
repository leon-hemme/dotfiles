#!/bin/sh
file=${XDG_RUNTIME_DIR:+$XDG_RUNTIME_DIR/waybar-player}
player=
[ -n "$file" ] && [ -r "$file" ] && read -r player <"$file"
case $player in
    '' | *[!A-Za-z0-9_.-]*) player=$(playerctl -l 2>/dev/null | head -n1) ;;
esac
printf '%s\n' "$player"
