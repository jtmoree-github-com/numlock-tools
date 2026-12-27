# numlock-tools

Safely package an opt-in Num Lock state (`on` or `off`) for early boot and the
SDDM login screen across distros. Installing the package does not enable or
start the integration.

## What this repository now includes

- A shared runtime script that reads config and applies numlock state on Linux virtual consoles.
- Sends a real NumLock key event through `ydotool` after SDDM starts, which
  updates the actual Wayland/KWin NumLock state as well as the LED.
- A gated systemd oneshot service for the graphical login state.
- Ubuntu 26.10 initramfs-tools assets (hook + init-bottom script).
- Fedora 45 dracut module assets (`95numlock-tools`).
- Default config templates for both packaging layouts.

## Config

Use `/etc/default/numlock-tools`:

```sh
NUMLOCK_TOOLS_ENABLED=no
NUMLOCK_STATE=on
```

Allowed values are `on` and `off` (case-insensitive).

The package does nothing unless `NUMLOCK_TOOLS_ENABLED` is set to `yes`, `true`,
`on`, or `1`. Its services are not enabled or started during installation.

After reviewing the setting, enable it explicitly:

```sh
sudo sed -i 's/^NUMLOCK_TOOLS_ENABLED=.*/NUMLOCK_TOOLS_ENABLED=yes/' \
  /etc/default/numlock-tools
sudo systemctl enable --now ydotoold-numlock-tools.service numlock-tools.service
sudo update-initramfs -u
```

To disable it immediately:

```sh
sudo systemctl disable --now numlock-tools.service ydotoold-numlock-tools.service
sudo sed -i 's/^NUMLOCK_TOOLS_ENABLED=.*/NUMLOCK_TOOLS_ENABLED=no/' \
  /etc/default/numlock-tools
sudo update-initramfs -u
```

The package does not rebuild initramfs on install, upgrade, or removal. The
hook copies early-boot support into initramfs only while the opt-in is enabled.

## Packaging layout

- Debian/Ubuntu files are under `packaging/debian/`.
- Fedora/RPM files are under `packaging/fedora/`.

These files are intended to be consumed by your deb/rpm packaging process.

## Build the Debian/Ubuntu package

On Debian or Ubuntu:

```sh
./scripts/build-deb.sh
```

The resulting `.deb` is written in the parent directory.
