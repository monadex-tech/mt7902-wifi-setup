#!/bin/bash
# MT7902 WiFi Status Checker
# Quick diagnostic script to verify MT7902 WiFi status

echo "========================================="
echo "MT7902 WiFi Status Checker"
echo "========================================="
echo ""

# Check if MT7902 card is detected
echo "[1/8] Checking if MT7902 card is detected..."
if lspci -nn | grep -q "14c3:7902"; then
    echo "✓ MT7902 card detected:"
    lspci -nn | grep "14c3:7902"
else
    echo "✗ MT7902 card NOT detected"
    echo "  Your card may be a different model or disabled in BIOS"
fi

echo ""

# Check if driver is loaded
echo "[2/8] Checking if mt7921e driver is loaded..."
if lsmod | grep -q "mt7921e"; then
    echo "✓ mt7921e driver is loaded"
    lsmod | grep mt7921e
else
    echo "✗ mt7921e driver NOT loaded"
    echo "  Try: sudo modprobe mt7921e"
fi

echo ""

# Check if stub driver is loaded
echo "[3/8] Checking if mt7902_stub driver is loaded..."
if lsmod | grep -q "mt7902_stub"; then
    echo "✓ mt7902_stub driver is loaded"
else
    echo "  mt7902_stub driver not loaded (may not be needed)"
fi

echo ""

# Check DKMS status
echo "[4/8] Checking DKMS module status..."
if command -v dkms &> /dev/null; then
    DKMS_STATUS=$(dkms status | grep mt7921e-mt7902)
    if [ -n "$DKMS_STATUS" ]; then
        echo "✓ DKMS module installed:"
        echo "  $DKMS_STATUS"
    else
        echo "✗ DKMS module NOT installed"
        echo "  Try: sudo ./build-driver.sh"
    fi
else
    echo "  DKMS not available"
fi

echo ""

# Check firmware files
echo "[5/8] Checking firmware files..."
if [ -L "/lib/firmware/mediatek/mt7902/WIFI_MT7902_patch_mcu_1_1_hdr.bin" ]; then
    echo "✓ MT7902 firmware symlinks exist:"
    ls -lh /lib/firmware/mediatek/mt7902/
else
    echo "✗ MT7902 firmware NOT found"
    echo "  Try: sudo ./setup-firmware.sh"
fi

echo ""

# Check wireless interface
echo "[6/8] Checking for wireless interface..."
WLAN_IF=$(ip link show | grep -o "wl[^ ]*:" | tr -d ':' | head -1)
if [ -n "$WLAN_IF" ]; then
    echo "✓ Wireless interface found: $WLAN_IF"
    ip link show "$WLAN_IF"
    echo ""
    echo "  Status:"
    iw dev "$WLAN_IF" info 2>/dev/null || echo "    (interface may be down)"
else
    echo "✗ No wireless interface found"
    echo "  This is the main issue - WiFi interface not created"
    echo ""
    echo "  Common solutions:"
    echo "  1. Reboot the system"
    echo "  2. Check dmesg for errors: dmesg | grep mt7"
    echo "  3. Manually load driver: sudo modprobe mt7921e"
fi

echo ""

# Check rfkill status
echo "[7/8] Checking rfkill status..."
if command -v rfkill &> /dev/null; then
    RFKILL_OUT=$(rfkill list wifi)
    if [ -n "$RFKILL_OUT" ]; then
        echo "$RFKILL_OUT"
        if echo "$RFKILL_OUT" | grep -q "Soft blocked: yes"; then
            echo "  ⚠ WiFi is soft-blocked. Unblock with: sudo rfkill unblock wifi"
        elif echo "$RFKILL_OUT" | grep -q "Hard blocked: yes"; then
            echo "  ⚠ WiFi is hard-blocked. Check hardware WiFi switch or BIOS"
        fi
    else
        echo "  No WiFi devices found in rfkill"
    fi
else
    echo "  rfkill not available"
fi

echo ""

# Check recent kernel messages
echo "[8/8] Recent kernel messages..."
DMESG_OUT=$(dmesg | grep -i "mt7\|firmware.*mediatek" | tail -5)
if [ -n "$DMESG_OUT" ]; then
    echo "$DMESG_OUT"
else
    echo "  No recent MT7 messages in dmesg"
fi

echo ""
echo "========================================="
echo "Diagnosis Complete"
echo "========================================="
echo ""

# Summary
if [ -n "$WLAN_IF" ]; then
    echo "✓ SUCCESS: WiFi appears to be working!"
    echo ""
    echo "To connect to WiFi:"
    echo "  nmcli device wifi connect <SSID> password <PASSWORD>"
    echo ""
    echo "To scan networks:"
    echo "  nmcli device wifi list"
    echo "  OR"
    echo "  sudo iw dev $WLAN_IF scan | grep SSID"
else
    echo "⚠ WiFi is not yet working"
    echo ""
    echo "Next steps:"
    echo "  1. Reboot your system (most important!):"
    echo "     sudo reboot"
    echo ""
    echo "  2. After reboot, run this script again to check status"
    echo ""
    echo "  3. If still not working, check TROUBLESHOOTING.md"
    echo ""
    echo "  4. Get detailed logs:"
    echo "     dmesg | grep -i 'mt7\\|wifi\\|firmware'"
fi

echo ""
