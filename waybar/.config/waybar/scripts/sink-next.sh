#!/bin/sh
sinks=$(pactl list short sinks | cut -f2)
current=$(pactl get-default-sink)
next=$(printf '%s\n' "$sinks" | grep -A1 -Fx "$current" | sed -n 2p)
[ -n "$next" ] || next=$(printf '%s\n' "$sinks" | head -n1)
[ -n "$next" ] && [ "$next" != "$current" ] || exit 0
pactl set-default-sink "$next"
pactl list short sink-inputs | cut -f1 | while read -r id; do
    pactl move-sink-input "$id" "$next"
done
