#!/bin/bash
# Quick test - run this right after reboot
echo "Checking for WiFi interface..."
echo ""
echo "=== Using ip address ==="
ip address | grep -A 5 "wl"
echo ""
echo "=== Using ip link show ==="
ip link show | grep "wl"
echo ""
echo "=== Or check for wlan0 specifically ==="
if ip link show wlan0 &>/dev/null; then
    echo "✓ Found wlan0!"
    ip address show wlan0
else
    echo "Checking for other wireless interfaces..."
    ip link show | grep "^\(2\|3\|4\|5\):"
fi
