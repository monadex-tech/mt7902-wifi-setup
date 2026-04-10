#!/bin/bash
# MT7902 Firmware Monitor
# Checks for official MT7902 firmware availability from linux-firmware

set -e

echo "========================================="
echo "MT7902 Firmware Monitor"
echo "========================================="
echo ""

# Check local firmware
echo "[1/4] Checking local firmware..."
if [[ -f /lib/firmware/mediatek/mt7902/WIFI_MT7902_patch_mcu_1_1_hdr.bin ]]; then
    echo "✓ MT7902 firmware patch file found:"
    file /lib/firmware/mediatek/mt7902/WIFI_MT7902_patch_mcu_1_1_hdr.bin
else
    echo "✗ MT7902 firmware patch file NOT found"
fi

if [[ -f /lib/firmware/mediatek/mt7902/WIFI_RAM_CODE_MT7902_1.bin ]]; then
    echo "✓ MT7902 firmware RAM code found:"
    file /lib/firmware/mediatek/mt7902/WIFI_RAM_CODE_MT7902_1.bin
else
    echo "✗ MT7902 firmware RAM code NOT found"
fi

echo ""

# Check if files are symlinks (fallback) or real files
echo "[2/4] Checking firmware type..."
if [[ -L /lib/firmware/mediatek/mt7902/WIFI_MT7902_patch_mcu_1_1_hdr.bin ]]; then
    TARGET=$(readlink /lib/firmware/mediatek/mt7902/WIFI_MT7902_patch_mcu_1_1_hdr.bin)
    echo "⚠ Patch file is a symlink to: $TARGET"
    echo "  This is a FALLBACK. Official MT7902 firmware may perform better."
elif [[ -f /lib/firmware/mediatek/mt7902/WIFI_MT7902_patch_mcu_1_1_hdr.bin ]]; then
    echo "✓ Patch file is a REAL file (official firmware)"
fi

echo ""

# Check driver status
echo "[3/4] Checking driver status..."
if lsmod | grep -q mt7921e; then
    echo "✓ mt7921e driver loaded"
    if dmesg | tail -50 | grep -q "mt7921e.*79020000"; then
        echo "✓ MT7902 device detected"
        if dmesg | tail -50 | grep -q "Failed to get patch semaphore"; then
            echo "⚠ Firmware initialization failed - need official MT7902 firmware"
        elif dmesg | tail -50 | grep -q "hardware init failed"; then
            echo "⚠ Hardware initialization failed - need official MT7902 firmware"
        elif ip link show | grep -q "^[0-9]*:.*wl"; then
            echo "✓ Wireless interface active!"
        else
            echo "⚠ Driver loaded but wireless interface not active"
        fi
    else
        echo "✗ MT7902 device not detected"
    fi
else
    echo "✗ mt7921e driver not loaded"
fi

echo ""

# Check for updates
echo "[4/4] Checking for firmware updates..."
echo "Commands to run:"
echo ""
echo "1. Update firmware package:"
echo "   sudo apt-get update && sudo apt-get install firmware-misc-nonfree"
echo ""
echo "2. Check linux-firmware repository:"
echo "   git clone https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git"
echo "   ls linux-firmware/mediatek/mt7902/ 2>/dev/null && echo 'Found!' || echo 'Not available yet'"
echo ""
echo "3. Monitor kernel patches:"
echo "   Search: https://lore.kernel.org/linux-wireless/?q=mt7902"
echo ""
echo "4. Reboot after updating firmware:"
echo "   sudo reboot"
echo ""

echo "========================================="
echo "Monitoring complete"
echo "========================================="
echo ""
echo "Next steps:"
echo "- Check https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/tree/mediatek/mt7902"
echo "- Once official firmware is available, copy to /lib/firmware/mediatek/mt7902/"
echo "- Reboot and run check-status.sh"
echo ""
