#!/bin/sh
f="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/swaync-critical-ids"
[ -n "$SWAYNC_ID" ] || exit 0
# the bar scripts rewrite the file, so changes take turns
exec 9>>"$f.lock"
flock 9
echo "$SWAYNC_ID" >>"$f"
