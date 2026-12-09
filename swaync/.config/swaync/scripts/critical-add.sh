#!/bin/sh
f="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/swaync-critical-ids"
[ -n "$SWAYNC_ID" ] && echo "$SWAYNC_ID" >>"$f"
exit 0
