#!/bin/bash
# MT7902 WiFi - Uninstaller
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "========================================="
echo "  MT7902 WiFi Uninstaller"
echo "========================================="
echo ""

if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}Error: Run as root (sudo ./uninstall.sh)${NC}"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DRIVER_DIR="$SCRIPT_DIR/driver"

echo -e "${YELLOW}[1/4] Unloading driver...${NC}"
rmmod mt7902e 2>/dev/null || true

echo -e "${YELLOW}[2/4] Removing driver module...${NC}"
if [ -d "$DRIVER_DIR" ]; then
    cd "$DRIVER_DIR"
    make uninstall 2>/dev/null || true
    make uninstall_fw 2>/dev/null || true
fi

# Also remove from any kernel version
find /lib/modules/ -path '*/mt7902e*' -delete 2>/dev/null || true
depmod -a

echo -e "${YELLOW}[3/4] Removing boot configs...${NC}"
rm -f /etc/modules-load.d/mt7902e.conf
rm -f /etc/modprobe.d/mt7902.conf

echo -e "${YELLOW}[4/4] Updating initramfs...${NC}"
update-initramfs -u 2>&1 | tail -1

echo ""
echo -e "${GREEN}Uninstalled. Reboot to complete.${NC}"
