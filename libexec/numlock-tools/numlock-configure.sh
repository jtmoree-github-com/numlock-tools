#!/bin/sh

set -eu

CONFIG_FILE="${NUMLOCK_TOOLS_CONFIG:-/etc/default/numlock-tools}"
SDDM_CONFIG_DIR="${NUMLOCK_TOOLS_SDDM_CONFIG_DIR:-/etc/sddm.conf.d}"
SDDM_CONFIG_FILE="$SDDM_CONFIG_DIR/10-numlock-tools.conf"

NUMLOCK_STATE_DEFAULT="on"

if [ -r "$CONFIG_FILE" ]; then
    # shellcheck disable=SC1090
    . "$CONFIG_FILE"
fi

state="$(printf '%s' "${NUMLOCK_STATE:-$NUMLOCK_STATE_DEFAULT}" | tr '[:upper:]' '[:lower:]')"

case "$state" in
    on)
        sddm_state="on"
        ;;
    off)
        sddm_state="off"
        ;;
    *)
        echo "numlock-tools: invalid NUMLOCK_STATE '$state' (expected 'on' or 'off')" >&2
        exit 1
        ;;
esac

mkdir -p "$SDDM_CONFIG_DIR"

tmp_file="$(mktemp "$SDDM_CONFIG_DIR/.10-numlock-tools.conf.XXXXXX")"
trap 'rm -f "$tmp_file"' EXIT HUP INT TERM

cat >"$tmp_file" <<EOF
[General]
Numlock=$sddm_state
EOF

chmod 0644 "$tmp_file"
mv -f "$tmp_file" "$SDDM_CONFIG_FILE"
trap - EXIT HUP INT TERM
