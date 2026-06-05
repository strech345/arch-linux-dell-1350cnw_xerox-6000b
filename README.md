# Dell 1350cnw printer installation (Arch/CachyOS)

This repository contains a small installer script to set up a Dell 1350cnw (Xerox Phaser 6000B compatible) printer on Arch-based distributions (CachyOS/Arch Linux).

## Overview

The script `install-dell-1350cnw.sh` extracts a 32-bit Xerox Phaser driver packaged as a `.deb`, installs the necessary CUPS filters and PPD file, and registers the printer with CUPS.

## Prerequisites

- A compatible driver `.deb` file. This repository includes `xerox-phaser-6000-6010_1.0-1_i386.deb` because the driver could no longer be found on Xerox's download page. You can also pass a different `.deb` path as the first argument.
- Root / `sudo` privileges to install files, enable/restart CUPS, and add the printer.
- Internet access to install 32-bit compatibility libraries via `pacman` (or have them available locally).

## Defaults

- Driver file: `xerox-phaser-6000-6010_1.0-1_i386.deb` (or pass a different path as the first argument).
- Printer IP: `192.168.188.31` (pass a different IP as the second argument).
- Printer name created: `Dell1350cnw`.

## Usage

Run by using one of this commands:

```bash
# use Bash (matches the script shebang)
bash install-dell-1350cnw.sh <path-to-deb-file> [printer-ip]

# OR, if the script is strictly POSIX-compatible, you can use sh
sh install-dell-1350cnw.sh <path-to-deb-file> [printer-ip]

# OR run as an executable (requires making the script executable first):
chmod +x install-dell-1350cnw.sh
./install-dell-1350cnw.sh <path-to-deb-file> [printer-ip]
```

Examples:

```bash
# use defaults (script and included .deb in repo root)
bash install-dell-1350cnw.sh

# provide a deb and an explicit printer IP
bash install-dell-1350cnw.sh ~/Downloads/xerox-phaser-6000-6010_1.0-1_i386.deb 192.168.1.45
```

## What the script does (high level)

1. Installs needed 32-bit libraries and `cups` using `pacman`:
   - `lib32-glibc lib32-ncurses lib32-gcc-libs lib32-libcups cups`
2. Enables and starts the `cups` service.
3. Extracts the contents of the provided `.deb` into a temporary work directory.
4. Copies the Xerox CUPS filter binaries to `/usr/lib/cups/filter/` and makes them executable.
5. Installs the PPD file to `/usr/share/ppd/Xerox/` and uncompresses it.
6. Copies the DLUT data to `/usr/share/cups/Xerox/dlut/`.
7. Restarts CUPS and registers a new printer using `lpadmin` with URI `socket://<printer-ip>:9100` and the installed PPD.
8. Sets the newly added printer as the default and removes the temporary work directory.

## Installed/modified paths

- `/usr/lib/cups/filter/xrhkaz*` (Xerox CUPS filters)
- `/usr/share/ppd/Xerox/Xerox_Phaser_6000B.ppd`
- `/usr/share/cups/Xerox/dlut/*`

## Post-install/test

After the script completes you can print a test page:

```bash
lp -d Dell1350cnw /usr/share/cups/data/testprint
```

If you need to remove the installed files, undo the steps above manually (remove the filter from `/usr/lib/cups/filter/`, the PPD from `/usr/share/ppd/Xerox/`, and the dlut directory), and remove the printer via `lpadmin -x Dell1350cnw`.

## Notes and troubleshooting

- The driver contains 32-bit binaries; the script installs 32-bit runtime libraries required on a 64-bit system.
- The repository includes the original driver `.deb` (`xerox-phaser-6000-6010_1.0-1_i386.deb`) because it could not be found on Xerox's website at the time of packaging. The script will use that file by default if present in the repository root, or you can provide an alternative path as the first argument.
- If `lpadmin` fails, check `sudo journalctl -u cups` and `systemctl status cups` for CUPS logs.

## Files

- `install-dell-1350cnw.sh` — installer script (source of truth for exact steps).

---
Generated from the installer script to document usage and behavior.
