#!/bin/sh
# Critical notification for an almost empty battery, run by the battery module's event.
run="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
f="$run/waybar-battery-id"

# every monitor's bar runs this at the same moment: the first one sends, the others stop
exec 9>>"$f.lock"
flock 9
[ -z "$(find "$f" -newermt '5 seconds ago' 2>/dev/null)" ] || exit 0

# replace the last one only while it's open: after a swaync restart its ID can be another app's
id="$(cat "$f" 2>/dev/null)"
if [ -z "$id" ] || ! grep -qxF -e "$id" "$run/swaync-critical-ids" 2>/dev/null; then
    id=0
fi

id="$(notify-send -p -r "$id" -u critical -a Battery -i battery-caution \
    "Battery almost empty" "Plug in the charger or save your work.")" && echo "$id" >"$f"
