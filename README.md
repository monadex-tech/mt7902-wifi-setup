# MT7902 WiFi Setup Kit

Portable installer for MediaTek MT7902 WiFi on Ubuntu/Debian systems.

## Quick Start

```bash
# Copy this folder to the target PC (USB stick, scp, etc.)
# Then:
sudo ./install.sh
```

That's it. WiFi should come up immediately. If not, reboot.

## What's Inside

```
mt7902-setup/
  install.sh          # One-shot installer (run this)
  uninstall.sh        # Removes everything
  update-driver.sh    # Rebuild after kernel upgrades
  DOCS.md             # Full documentation (problem, attempts, solution)
  driver/             # mt7902e driver source (hmtheboy154/mt7902)
    src/              # Kernel module source code
    firmware/         # Official MediaTek MT7902 firmware
    Makefile          # Build system
    dkms.conf         # DKMS config (optional)
```

## After Install

```bash
nmcli device wifi list                              # scan
nmcli device wifi connect "SSID" password "PASS"    # connect
```

## After Kernel Upgrade

```bash
sudo ./update-driver.sh
sudo reboot
```

## Tested On

- Ubuntu 24.04.3 LTS, kernel 6.14 - 6.17
- PCI device: 14c3:7902 (MediaTek MT7902)
- Driver supports kernel 6.6 - 6.19

## Troubleshooting

If WiFi doesn't come up after install, check:

```bash
sudo dmesg | grep mt7902    # look for errors
ls -la /lib/firmware/mediatek/*MT7902*  # firmware check
```

Common issue: if you see "Failed to start WM firmware", there may be stale
symlinks in /lib/firmware/mediatek/ pointing MT7902 -> MT7922 firmware.
The install script cleans these automatically, but if you installed other
MT7902 solutions before, double-check.

See DOCS.md for the full story.
