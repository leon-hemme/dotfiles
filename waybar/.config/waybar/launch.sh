#!/bin/sh
dir="${XDG_CONFIG_HOME:-$HOME/.config}/waybar"
host="$(cat /etc/hostname 2>/dev/null | tr -d '[:space:]')"
type="${host%%-*}"
config="$dir/hosts/$type.jsonc"
[ -f "$config" ] || config="$dir/config.jsonc"
exec waybar -c "$config" -s "$dir/style.css" "$@"
