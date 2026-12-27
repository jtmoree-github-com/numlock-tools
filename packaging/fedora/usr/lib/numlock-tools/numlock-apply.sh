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
    on)
        setleds_flag="+num"
        ;;
    off)
        setleds_flag="-num"
        ;;
    *)
        echo "numlock-tools: invalid NUMLOCK_STATE '$state' (expected 'on' or 'off')" >&2
        exit 1
        ;;
esac

if ! command -v setleds >/dev/null 2>&1; then
    exit 0
fi

for tty in /dev/tty[1-6]; do
    [ -c "$tty" ] || continue
    [ -r "$tty" ] || continue
    setleds -D "$setleds_flag" <"$tty" >/dev/null 2>&1 || true
done
