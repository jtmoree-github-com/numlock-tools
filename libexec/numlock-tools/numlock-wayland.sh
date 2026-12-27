#!/bin/sh

set -eu

CONFIG_FILE="${NUMLOCK_TOOLS_CONFIG:-/etc/default/numlock-tools}"
NUMLOCK_STATE_DEFAULT="on"

if [ -r "$CONFIG_FILE" ]; then
    # shellcheck disable=SC1090
    . "$CONFIG_FILE"
fi

case "${NUMLOCK_TOOLS_ENABLED:-no}" in
    yes|true|1|on)
        ;;
    no|false|0|off|"")
        exit 0
        ;;
    *)
        echo "numlock-tools: invalid NUMLOCK_TOOLS_ENABLED '${NUMLOCK_TOOLS_ENABLED:-}'" >&2
        exit 1
        ;;
esac

state="$(printf '%s' "${NUMLOCK_STATE:-$NUMLOCK_STATE_DEFAULT}" | tr '[:upper:]' '[:lower:]')"
case "$state" in
    on) key_state="+num" ;;
    off) key_state="-num" ;;
    *)
        echo "numlock-tools: invalid NUMLOCK_STATE '$state' (expected 'on' or 'off')" >&2
        exit 1
        ;;
esac

for tty in /dev/tty[1-6]; do
    [ -c "$tty" ] || continue
    [ -r "$tty" ] || continue
    setleds -D "$key_state" <"$tty" >/dev/null 2>&1 || true
done

sleep 2

if [ "$state" = "on" ] && [ -x /usr/bin/ydotool ]; then
    YDOTOOL_SOCKET=/run/ydotoold-numlock-tools.socket \
        /usr/bin/ydotool key 69:1 69:0 >/dev/null 2>&1 || true
fi
