#!/bin/sh
player=$(~/.config/waybar/scripts/player-current.sh)
[ -n "$player" ] || exit 0

busctl --user call "org.mpris.MediaPlayer2.$player" /org/mpris/MediaPlayer2 \
    org.mpris.MediaPlayer2 Raise >/dev/null 2>&1
