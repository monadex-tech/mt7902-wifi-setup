#!/bin/bash
# MT7902 Firmware Setup Script
# Creates symlinks for MT7902 firmware using MT7922 firmware files

set -e

echo "========================================="
echo "MT7902 Firmware Setup"
echo "========================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Error: This script must be run as root (use sudo)"
    exit 1
fi

FIRMWARE_DIR="/lib/firmware/mediatek"
MT7902_DIR="$FIRMWARE_DIR/mt7902"

# Check if base firmware exists
if [ ! -f "$FIRMWARE_DIR/WIFI_MT7922_patch_mcu_1_1_hdr.bin" ]; then
    echo "Error: MT7922 firmware not found!"
    echo "Please install firmware-misc-nonfree package:"
    echo "  Debian/Ubuntu: sudo apt-get install firmware-misc-nonfree"
    echo "  Fedora: sudo dnf install linux-firmware"
    exit 1
fi

# Create MT7902 firmware directory
echo "[1/4] Creating MT7902 firmware directory..."
mkdir -p "$MT7902_DIR"

# Create symlinks in mt7902 subdirectory
echo "[2/4] Creating firmware symlinks in $MT7902_DIR..."
cd "$MT7902_DIR"
ln -sf ../WIFI_MT7922_patch_mcu_1_1_hdr.bin WIFI_MT7902_patch_mcu_1_1_hdr.bin
ln -sf ../WIFI_RAM_CODE_MT7922_1.bin WIFI_RAM_CODE_MT7902_1.bin

# Also create symlinks in main directory for compatibility
echo "[3/4] Creating firmware symlinks in $FIRMWARE_DIR..."
cd "$FIRMWARE_DIR"
ln -sf WIFI_MT7922_patch_mcu_1_1_hdr.bin WIFI_MT7902_patch_mcu_1_1_hdr.bin
ln -sf WIFI_RAM_CODE_MT7922_1.bin WIFI_RAM_CODE_MT7902_1.bin

echo "[4/4] Verifying firmware files..."
ls -lh "$MT7902_DIR"

echo ""
echo "========================================="
echo "Firmware setup completed successfully!"
echo "========================================="
echo ""
echo "MT7902 firmware files are now linked to MT7922 firmware."
echo "Next step: Run ./build-driver.sh to build and install the driver."
