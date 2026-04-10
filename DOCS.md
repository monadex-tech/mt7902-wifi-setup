# MediaTek MT7902 WiFi Setup on Ubuntu 24.04 (Mini PC)

**Date:** 2026-04-10
**System:** Mini PC, Ubuntu 24.04.3 LTS, AMD platform
**Kernel:** 6.17.0-20-generic (upgraded from 6.14.0-27-generic)
**WiFi Chip:** MediaTek MT7902 (PCI ID `14c3:7902`)

---

## Table of Contents

1. [Hardware Overview](#hardware-overview)
2. [The Problem](#the-problem)
3. [What Didn't Work](#what-didnt-work)
4. [What Worked](#what-worked)
5. [Step-by-Step Installation (Clean)](#step-by-step-installation-clean)
6. [Connecting to WiFi](#connecting-to-wifi)
7. [File Inventory](#file-inventory)
8. [Maintenance & Kernel Upgrades](#maintenance--kernel-upgrades)
9. [Bluetooth (Optional)](#bluetooth-optional)
10. [Uninstall / Rollback](#uninstall--rollback)
11. [Known Limitations](#known-limitations)
12. [References](#references)

---

## Hardware Overview

```
$ lspci -nn -s 02:00.0
02:00.0 Network controller [0280]: MEDIATEK Corp. Device [14c3:7902]

$ lsusb | grep MediaTek
Bus 001 Device 006: ID 0e8d:7902 MediaTek Inc. Wireless_Device  (Bluetooth)
```

The MT7902 is a WiFi 6E (802.11ax) + Bluetooth combo chip by MediaTek. It exposes:
- **PCIe interface** (02:00.0) for WiFi
- **USB interface** (1-5) for Bluetooth

Other network hardware on this system:
- Ethernet: Realtek RTL8125 2.5GbE (`enp1s0`)
- VPN: Tailscale (`tailscale0`)

---

## The Problem

Out of the box on Ubuntu 24.04 with kernel 6.14, the MT7902 had **zero driver support**:
- No wireless interface appeared (`ip link` showed no wlan device)
- The PCI device ID `14c3:7902` was not in any kernel driver's alias table
- The existing MediaTek drivers (`mt7921e`, `mt7925e`) did not recognize the chip
- No MT7902-specific firmware existed in the `linux-firmware` package

The MT7902 is a newer chip that only received official mainline Linux patches in early 2026,
targeting Linux 7.1. As of April 2026, no Ubuntu HWE kernel includes native MT7902 support.

---

## What Didn't Work

### Attempt 1: mt7925e driver (kernel 6.14 + 6.17)

The MT7902 was suspected to be in the MT7925 family. The `mt7925e` module exists in both
kernels but only has PCI aliases for devices `7925` and `0717` -- not `7902`.

**Result:** Kernel oops (crash) at `mt76_mmio_rr` when forcing the driver to probe via
`driver_override`. The register layout is incompatible. The driver tried to read MMIO
registers and caused a page fault.

```
RIP: 0010:mt76_mmio_rr+0x13/0x80 [mt76]
CR2: ffffc1b50ef55024
---[ end trace 0000000000000000 ]---
```

**Verdict:** Completely incompatible. Do not attempt.

### Attempt 2: mt7921e driver + community stub (alphingj/mt7902-linux-wifi)

This approach patches `mt7921e` to recognize device `14c3:7902` by:
- Building a `mt7902_stub` DKMS module that registers the PCI ID
- Adding a modprobe alias `pci:v000014C3d00007902sv*sd*bc*sc*i* mt7921e`
- Creating firmware symlinks MT7902 -> MT7922

**Result:** The `new_id` sysfs write returned I/O error. The mt7921e probe function failed
silently -- the chip ID register returned unexpected values. No wireless interface created.
No crash, but no functionality either.

**Verdict:** The MT7902 is too different from MT7922 for the mt7921e driver to handle.

### Attempt 3: mt7902e driver (hmtheboy154/mt7902) WITH wrong firmware

The correct out-of-tree driver loaded and communicated with the hardware, but the first
attempt used MT7922 firmware symlinks that were left over from Attempt 2.

```
mt7902e 0000:02:00.0: HW/SW Version: 0x8a108a10, Build Time: 20250523103150a
mt7902e 0000:02:00.0: WM Firmware Version: ____000000, Build Time: 20250523103234
mt7902e 0000:02:00.0: Failed to start WM firmware
mt7902e 0000:02:00.0: hardware init failed
```

The WM firmware version was blank (`____000000`) and timed out after 10 retries.

**Root cause:** Conflicting firmware files -- uncompressed `.bin` symlinks (pointing to
MT7922 firmware) took precedence over the correct compressed `.bin.zst` MT7902 firmware
installed by `make install_fw`.

**Fix:** Remove the stale symlinks, leaving only the real MT7902 `.zst` firmware files.
After cleanup and module reload, the correct firmware loaded (Build Time: 20251212) and
WiFi came up immediately.

---

## What Worked

**Driver:** Out-of-tree `mt7902e` module from https://github.com/hmtheboy154/mt7902

This is a backport of the mainline `mt76` wireless driver with official MediaTek patches
for MT7902 support. It supports kernels 6.6 through 6.19.

**Firmware:** Official MediaTek MT7902 firmware shipped with the driver repo:
- `WIFI_MT7902_patch_mcu_1_1_hdr.bin` (patch MCU)
- `WIFI_RAM_CODE_MT7902_1.bin` (RAM code)

Installed compressed as `.bin.zst` at `/lib/firmware/mediatek/`.

**Kernel:** 6.17.0-20-generic (Ubuntu HWE). The kernel upgrade from 6.14 was done as part
of troubleshooting but the mt7902e out-of-tree driver works on 6.6+ so the upgrade was
not strictly required. However, 6.17 is recommended for better overall hardware support.

---

## Step-by-Step Installation (Clean)

If starting fresh on Ubuntu 24.04, follow these steps:

### Prerequisites

```bash
sudo apt update
sudo apt install -y build-essential dkms git linux-headers-$(uname -r)
```

Optional but recommended -- upgrade to the latest HWE kernel:

```bash
sudo apt install -y linux-generic-hwe-24.04 linux-firmware
sudo reboot
# After reboot, install headers for new kernel:
sudo apt install -y linux-headers-$(uname -r)
```

### 1. Clone the driver

```bash
cd /tmp
git clone https://github.com/hmtheboy154/mt7902
cd mt7902
```

### 2. Build

```bash
make -j$(nproc)
```

### 3. Install driver and firmware

```bash
sudo make install -j$(nproc)
sudo make install_fw
```

### 4. Clean up any conflicting firmware

**IMPORTANT:** If you previously attempted other MT7902 solutions that created firmware
symlinks, remove them. The kernel firmware loader prefers uncompressed `.bin` files over
`.bin.zst`, so stale symlinks pointing to MT7922 firmware will override the correct
MT7902 firmware.

```bash
# Remove any MT7902 -> MT7922 symlinks (if they exist)
sudo rm -f /lib/firmware/mediatek/WIFI_MT7902_patch_mcu_1_1_hdr.bin
sudo rm -f /lib/firmware/mediatek/WIFI_RAM_CODE_MT7902_1.bin
sudo rm -rf /lib/firmware/mediatek/mt7902/

# Verify only .zst files remain
ls -la /lib/firmware/mediatek/*MT7902*
# Should show only:
#   WIFI_MT7902_patch_mcu_1_1_hdr.bin.zst  (real file, ~119KB)
#   WIFI_RAM_CODE_MT7902_1.bin.zst          (real file, ~717KB)
```

### 5. Load the driver

```bash
sudo modprobe mt7902e
```

### 6. Verify

```bash
# Check interface exists
ip link show wlp2s0

# Check driver is loaded
lsmod | grep mt7902e

# Check NetworkManager sees it
nmcli device status

# Scan for networks
nmcli device wifi list
```

### 7. Configure auto-load at boot

```bash
# Ensure mt7902e loads automatically
echo "mt7902e" | sudo tee /etc/modules-load.d/mt7902e.conf

# Blacklist the old stub if it was installed
sudo tee /etc/modprobe.d/mt7902.conf << 'EOF'
# MT7902 WiFi - use mt7902e driver from hmtheboy154/mt7902
blacklist mt7902_stub
EOF

# Update initramfs
sudo update-initramfs -u
```

### 8. Reboot and verify

```bash
sudo reboot
# After reboot:
nmcli device wifi list
```

---

## Connecting to WiFi

### Via command line

```bash
# List available networks
nmcli device wifi list

# Connect to a WPA2 network
nmcli device wifi connect "SSID_NAME" password "your-password"

# Connect to an open network
nmcli device wifi connect "SSID_NAME"

# Check connection status
nmcli connection show --active
```

### Via GUI

Use the Ubuntu network manager in the system tray / Settings > Wi-Fi.

---

## File Inventory

Files created/modified by this setup:

| Path | Purpose |
|------|---------|
| `/lib/modules/$(uname -r)/kernel/drivers/net/wireless/mediatek/mt7902e/mt7902e.ko*` | Driver module |
| `/lib/firmware/mediatek/WIFI_MT7902_patch_mcu_1_1_hdr.bin.zst` | Patch MCU firmware |
| `/lib/firmware/mediatek/WIFI_RAM_CODE_MT7902_1.bin.zst` | RAM code firmware |
| `/etc/modules-load.d/mt7902e.conf` | Auto-load config |
| `/etc/modprobe.d/mt7902.conf` | Modprobe config (blacklists stub) |
| `/tmp/mt7902/` | Build directory (can be deleted after install) |

Leftover from failed attempts (safe to remove):

| Path | Purpose |
|------|---------|
| `/lib/modules/*/updates/dkms/mt7902_stub.ko*` | Old DKMS stub (blacklisted) |
| `/usr/src/mt7921e-mt7902-1.0/` | Old DKMS source |
| `/tmp/mt7902-linux-wifi/` | Old community driver repo |

---

## Maintenance & Kernel Upgrades

### When the kernel is updated

The `mt7902e` module is installed directly into the kernel's module directory, so it will
**NOT** automatically rebuild for new kernels. After a kernel upgrade:

```bash
cd /tmp/mt7902   # or wherever you cloned the repo
git pull          # get latest updates
make clean
make -j$(nproc)
sudo make install -j$(nproc)
sudo update-initramfs -u
sudo reboot
```

### Alternative: Use DKMS for automatic rebuilds

The repo includes a `dkms.conf`. To use DKMS instead of manual installs:

```bash
cd /tmp/mt7902
sudo dkms add .
sudo dkms build mt7902e/1.0
sudo dkms install mt7902e/1.0
```

DKMS will then automatically rebuild the module when new kernels are installed.

### When Ubuntu gets native MT7902 support

Official MT7902 support is expected in Linux 7.1 and will eventually land in Ubuntu's HWE
kernels. When that happens:

1. The built-in `mt7902e` or equivalent will handle the device natively
2. You can uninstall the out-of-tree driver (see Uninstall section)
3. Check with: `modinfo mt7902e` -- if the path is under `/lib/modules/.../kernel/`
   (not `.../mt7902e/`), it's the built-in version

---

## Bluetooth (Optional)

The MT7902 Bluetooth interface (`hci0`) shows "Unsupported hardware variant (00007902)"
with the stock `btusb` driver. To fix:

```bash
git clone https://github.com/hmtheboy154/mt7902 -b bluetooth_backport btusb_mt7902
cd btusb_mt7902/
make -j$(nproc)
sudo make install
sudo make install_fw

# Blacklist stock btusb
echo "blacklist btusb" | sudo tee /etc/modprobe.d/blacklist-btusb.conf
echo "blacklist btmtk" | sudo tee -a /etc/modprobe.d/blacklist-btusb.conf

# Load patched driver
sudo rmmod btusb btmtk 2>/dev/null
sudo modprobe btusb_mt7902
```

---

## Uninstall / Rollback

### Remove the mt7902e driver

```bash
cd /tmp/mt7902
sudo make uninstall
sudo make uninstall_fw
```

### Remove the old DKMS stub (from failed Attempt 2)

```bash
sudo dkms remove mt7921e-mt7902/1.0 --all
sudo rm -rf /usr/src/mt7921e-mt7902-1.0
```

### Remove boot configs

```bash
sudo rm -f /etc/modules-load.d/mt7902e.conf
sudo rm -f /etc/modprobe.d/mt7902.conf
sudo update-initramfs -u
```

### Revert to old kernel (if needed)

Hold Shift during boot to access GRUB, then select "Advanced options" and choose
kernel 6.14.0-27-generic.

---

## Known Limitations

As documented by the driver maintainer:

- **PCIe only** -- SDIO variants of MT7902 are not supported by this out-of-tree driver
- **Suspend/resume** may cause issues on some hardware (S3 sleep -> black screen on wake)
- **WPA3** may have issues with `iwd`; use `wpa_supplicant` (Ubuntu default) instead
- The driver is a **temporary solution** until Linux 7.1+ with native MT7902 support
  reaches Ubuntu's HWE kernel pipeline

---

## Diagnostic Commands

```bash
# Check WiFi interface
ip link show wlp2s0

# Check loaded modules
lsmod | grep mt7902

# Check driver binding
lspci -ks 02:00.0

# Check firmware loading
sudo dmesg | grep mt7902

# Check PCI device state
lspci -vvs 02:00.0 | grep -E 'Control:|Region|driver'

# Check NetworkManager
nmcli device status
nmcli device wifi list

# Check module info
modinfo mt7902e
```

---

## Timeline of Events

| Time | Action | Result |
|------|--------|--------|
| Initial state | Kernel 6.14, no WiFi driver | No wireless interface |
| Attempt 1 | Force mt7925e via driver_override | Kernel oops (MMIO crash) |
| Attempt 2 | mt7921e + community stub + MT7922 firmware symlinks | Probe returned -EIO |
| Upgrade | Installed kernel 6.17 + updated linux-firmware | Still no native 7902 support |
| Attempt 3a | mt7902e driver + stale MT7922 symlinks | "Failed to start WM firmware" |
| Attempt 3b | Cleaned firmware, reloaded mt7902e | **WiFi working!** |
| Final | Configured auto-load, updated initramfs | Persistent across reboots |

---

## References

- Driver repo: https://github.com/hmtheboy154/mt7902
- CNX Software guide: https://www.cnx-software.com/2026/03/20/enabling-mediatek-m7902-wifi-and-bluetooth-drivers-on-ubuntu-24-04-the-easy-way/
- CNX Software announcement: https://www.cnx-software.com/2026/02/20/mediatek-mt7902-wireless-chipset-finally-gets-linux-drivers/
- Phoronix coverage: https://www.phoronix.com/news/Mediatek-MT7902-Linux-Patches
- Upstream patches: Linux wireless mailing list (targeting Linux 7.1)
- Bluetooth branch: https://github.com/hmtheboy154/mt7902/tree/bluetooth_backport
