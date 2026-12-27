#!/bin/sh

set -eu

CONFIG_FILE="${NUMLOCK_TOOLS_CONFIG:-/etc/default/numlock-tools}"
SDDM_CONFIG_DIR="${NUMLOCK_TOOLS_SDDM_CONFIG_DIR:-/etc/sddm.conf.d}"
SDDM_CONFIG_FILE="$SDDM_CONFIG_DIR/90-numlock-tools.conf"
KDE_CONFIG_DIR="${NUMLOCK_TOOLS_KDE_CONFIG_DIR:-/etc/xdg}"
KDE_CONFIG_FILE="$KDE_CONFIG_DIR/kcminputrc"
SDDM_HOME="${NUMLOCK_TOOLS_SDDM_HOME:-/var/lib/sddm}"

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
        sddm_state="on"
        kde_state="1"
        ;;
    off)
        sddm_state="off"
        kde_state="0"
        ;;
    *)
        echo "numlock-tools: invalid NUMLOCK_STATE '$state' (expected 'on' or 'off')" >&2
        exit 1
        ;;
esac

mkdir -p "$SDDM_CONFIG_DIR"

tmp_file="$(mktemp "$SDDM_CONFIG_DIR/.90-numlock-tools.conf.XXXXXX")"
trap 'rm -f "$tmp_file"' EXIT HUP INT TERM

cat >"$tmp_file" <<EOF
[General]
Numlock=$sddm_state
EOF

chmod 0644 "$tmp_file"
mv -f "$tmp_file" "$SDDM_CONFIG_FILE"
trap - EXIT HUP INT TERM

mkdir -p "$KDE_CONFIG_DIR"
tmp_file="$(mktemp "$KDE_CONFIG_DIR/.kcminputrc.XXXXXX")"
trap 'rm -f "$tmp_file"' EXIT HUP INT TERM

cat >"$tmp_file" <<EOF
[Keyboard]
NumLock=$kde_state
EOF

chmod 0644 "$tmp_file"
mv -f "$tmp_file" "$KDE_CONFIG_FILE"
trap - EXIT HUP INT TERM

if [ -d "$SDDM_HOME" ]; then
    sddm_config_dir="$SDDM_HOME/.config"
    mkdir -p "$sddm_config_dir"
    tmp_file="$(mktemp "$sddm_config_dir/.kcminputrc.XXXXXX")"
    trap 'rm -f "$tmp_file"' EXIT HUP INT TERM

    cat >"$tmp_file" <<EOF
[Keyboard]
NumLock=$kde_state
EOF

    chmod 0644 "$tmp_file"
    mv -f "$tmp_file" "$sddm_config_dir/kcminputrc"
    trap - EXIT HUP INT TERM

    if command -v chown >/dev/null 2>&1; then
        chown sddm:sddm "$sddm_config_dir/kcminputrc" 2>/dev/null || true
    fi
fi
