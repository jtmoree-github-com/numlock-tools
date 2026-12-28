# numlock-tools

Safely package an opt-in Num Lock state (`on` or `off`) for early boot and the
SDDM login screen across distros. Installing the package does not enable or
start the integration.

## What this repository now includes

- A shared runtime script that applies Num Lock on Linux virtual consoles.
- Persistent SDDM and KDE configuration derived from the same setting.
- No systemd service, virtual keyboard daemon, or graphical key simulation.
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
`NUMLOCK_STATE` applies uniformly to Linux virtual consoles, SDDM, and KDE.

The package does nothing unless `NUMLOCK_TOOLS_ENABLED` is set to `yes`, `true`,
`on`, or `1`. It installs no systemd service and starts no background process.

After reviewing the setting, enable it explicitly:

```sh
sudo sed -i 's/^NUMLOCK_TOOLS_ENABLED=.*/NUMLOCK_TOOLS_ENABLED=yes/' \
  /etc/default/numlock-tools
sudo dpkg-reconfigure numlock-tools
sudo update-initramfs -u
```

To disable it immediately:

```sh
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
