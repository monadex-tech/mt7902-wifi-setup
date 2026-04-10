#!/bin/bash
# MT7902 WiFi Driver - Uninstallation Script

set -e

echo "========================================="
echo "MT7902 WiFi Driver Uninstaller"
echo "========================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Error: This script must be run as root"
    echo "Please run: sudo ./uninstall.sh"
    exit 1
fi

DRIVER_NAME="mt7921e-mt7902"
DRIVER_VERSION="1.0"

echo "[1/4] Removing DKMS module..."
if dkms status | grep -q "$DRIVER_NAME"; then
    dkms remove "$DRIVER_NAME/$DRIVER_VERSION" --all
    rm -rf "/usr/src/$DRIVER_NAME-$DRIVER_VERSION"
    echo "✓ DKMS module removed"
else
    echo "DKMS module not found (already removed?)"
fi

echo "[2/4] Removing modprobe configuration..."
rm -f /etc/modprobe.d/mt7902.conf
echo "✓ Modprobe configuration removed"

echo "[3/4] Removing firmware symlinks..."
rm -f /lib/firmware/mediatek/WIFI_MT7902_patch_mcu_1_1_hdr.bin
rm -f /lib/firmware/mediatek/WIFI_RAM_CODE_MT7902_1.bin
rm -rf /lib/firmware/mediatek/mt7902/
echo "✓ Firmware symlinks removed"

echo "[4/4] Updating module dependencies..."
depmod -a
echo "✓ Module dependencies updated"

echo ""
echo "========================================="
echo "Uninstallation Complete!"
echo "========================================="
echo ""
echo "The MT7902 driver has been removed from your system."
echo "Please reboot for changes to take full effect:"
echo "  sudo reboot"
echo ""
