# numlock-tools

Enable a configured numlock state (`on` or `off`) during early boot across distros.

## What this repository now includes

- A shared runtime script that reads config and applies numlock state on Linux virtual consoles.
- Ubuntu 26.10 initramfs-tools assets (hook + init-bottom script).
- Fedora 45 dracut module assets (`95numlock-tools`).
- Default config templates for both packaging layouts.

## Config

Use `/etc/default/numlock-tools`:

```sh
NUMLOCK_STATE=on
```

Allowed values are `on` and `off` (case-insensitive).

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
