#!/bin/bash
# MT7902 Driver Loader Script
# Loads the patched mt7921e driver and configures the system

set -e

echo "========================================="
echo "MT7902 Driver Loader"
echo "========================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Error: This script must be run as root (use sudo)"
    exit 1
fi

# Create modprobe configuration
echo "[1/5] Creating modprobe configuration..."
cat > /etc/modprobe.d/mt7902.conf << 'EOCONF'
# MT7902 WiFi Configuration
# Force mt7921e to load for MT7902 devices

# Disable ASPM for stability
options mt7921e disable_aspm=1

# Alias for MT7902 PCI device
alias pci:v000014C3d00007902sv*sd*bc*sc*i* mt7921e

# Load mt7902_stub before mt7921e
softdep mt7921e pre: mt7902_stub

# Blacklist conflicting drivers (if any)
# blacklist mt7603e
# blacklist mt7615e
EOCONF

echo "[2/5] Unloading existing WiFi drivers..."
rmmod mt7921e 2>/dev/null || true
rmmod mt7921_common 2>/dev/null || true
rmmod mt7925e 2>/dev/null || true
rmmod mt7925_common 2>/dev/null || true
rmmod mt792x_lib 2>/dev/null || true
rmmod mt76_connac_lib 2>/dev/null || true
rmmod mt76 2>/dev/null || true

sleep 1

echo "[3/5] Loading mt7902_stub module..."
modprobe mt7902_stub || echo "Note: mt7902_stub may not be required"

echo "[4/5] Loading mt7921e driver..."
modprobe mt7921e

sleep 2

echo "[5/5] Checking driver status..."
if lsmod | grep -q mt7921e; then
    echo "✓ mt7921e driver loaded successfully"
else
    echo "✗ Warning: mt7921e driver not loaded"
fi

# Check if wireless interface appeared
echo ""
echo "Checking for wireless interface..."
if ip link show | grep -q "wlan"; then
    WLAN_IF=$(ip link show | grep "wlan" | awk '{print $2}' | tr -d ':' | head -1)
    echo "✓ Wireless interface found: $WLAN_IF"
    ip link set "$WLAN_IF" up 2>/dev/null || true
    echo ""
    echo "========================================="
    echo "SUCCESS! WiFi is working!"
    echo "========================================="
    echo ""
    echo "Interface: $WLAN_IF"
    echo ""
    echo "To scan for networks:"
    echo "  sudo iw dev $WLAN_IF scan | grep SSID"
    echo "  OR"
    echo "  nmcli device wifi list"
else
    echo "✗ No wireless interface found yet"
    echo ""
    echo "Checking kernel messages..."
    dmesg | grep -i "mt7\|wifi\|firmware" | tail -10
    echo ""
    echo "If you see firmware errors, try:"
    echo "  1. Reboot the system: sudo reboot"
    echo "  2. Check firmware: ls -la /lib/firmware/mediatek/mt7902/"
    echo "  3. Check dmesg: dmesg | grep mt7"
fi

echo ""
echo "Driver loading complete."
