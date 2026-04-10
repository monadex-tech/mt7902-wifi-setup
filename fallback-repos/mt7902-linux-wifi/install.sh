#!/bin/bash
# MT7902 WiFi Driver - Complete Installation Script

set -e

echo "========================================="
echo "MT7902 WiFi Driver Installer"
echo "========================================="
echo ""
echo "This will install MT7902 WiFi support for your"
echo "MediaTek MT7902 802.11ax WiFi card."
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Error: This script must be run as root"
    echo "Please run: sudo ./install.sh"
    exit 1
fi

# Detect distribution
if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO=$ID
else
    DISTRO="unknown"
fi

echo "Detected distribution: $DISTRO"
echo ""

# Install prerequisites
echo "[1/4] Installing prerequisites..."
case $DISTRO in
    ubuntu|debian|kali)
        apt-get update
        apt-get install -y dkms build-essential linux-headers-$(uname -r) firmware-misc-nonfree
        ;;
    fedora|rhel|centos)
        dnf install -y dkms kernel-devel-$(uname -r) gcc make linux-firmware
        ;;
    arch|manjaro)
        pacman -S --noconfirm dkms linux-headers base-devel linux-firmware
        ;;
    *)
        echo "Warning: Unknown distribution. Please install manually:"
        echo "  - dkms"
        echo "  - build-essential / kernel-devel"
        echo "  - linux-headers-$(uname -r)"
        echo "  - linux-firmware / firmware-misc-nonfree"
        read -p "Press Enter to continue or Ctrl+C to abort..."
        ;;
esac

# Setup firmware
echo ""
echo "[2/4] Setting up firmware..."
./setup-firmware.sh

# Build driver
echo ""
echo "[3/4] Building driver module..."
./build-driver.sh

# Load driver
echo ""
echo "[4/4] Loading driver..."
./load-driver.sh

echo ""
echo "========================================="
echo "Installation Complete!"
echo "========================================="
echo ""

# Final check
if ip link show | grep -q "wlan"; then
    WLAN_IF=$(ip link show | grep "wlan" | awk '{print $2}' | tr -d ':' | head -1)
    echo "✓ WiFi is working! Interface: $WLAN_IF"
    echo ""
    echo "To connect to WiFi:"
    echo "  1. GUI: Use your network manager"
    echo "  2. CLI: nmcli device wifi connect <SSID> password <PASSWORD>"
    echo ""
    echo "To scan networks:"
    echo "  nmcli device wifi list"
else
    echo "Note: WiFi interface not detected yet."
    echo ""
    echo "Please REBOOT your system for changes to take effect:"
    echo "  sudo reboot"
    echo ""
    echo "After reboot, verify with:"
    echo "  ip link show | grep wlan"
    echo "  lsmod | grep mt7921e"
fi

echo ""
echo "For troubleshooting, see README.md"
echo "If this helped you, please star this repository!"
echo ""
