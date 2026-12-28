#!/bin/sh

set -eu

CONFIG_FILE="${NUMLOCK_TOOLS_CONFIG:-/etc/default/numlock-tools}"

if [ -r "$CONFIG_FILE" ]; then
    # shellcheck disable=SC1090
    . "$CONFIG_FILE"
fi

case "${NUMLOCK_TOOLS_ENABLED:-no}" in
    yes|true|1|on)
        exit 0
        ;;
    no|false|0|off|"")
        exit 1
        ;;
    *)
        echo "numlock-tools: invalid NUMLOCK_TOOLS_ENABLED '${NUMLOCK_TOOLS_ENABLED:-}'" >&2
        exit 1
        ;;
esac
