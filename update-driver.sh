#!/bin/bash
# MT7902 WiFi - Rebuild after kernel upgrade
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "========================================="
echo "  MT7902 Driver Rebuild (kernel upgrade)"
echo "========================================="
echo ""

if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}Error: Run as root (sudo ./update-driver.sh)${NC}"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DRIVER_DIR="$SCRIPT_DIR/driver"

echo "Kernel: $(uname -r)"
echo ""

# Check for headers
if [ ! -d "/lib/modules/$(uname -r)/build" ]; then
    echo -e "${YELLOW}Installing kernel headers...${NC}"
    apt-get install -y linux-headers-$(uname -r) 2>&1 | tail -3
fi

cd "$DRIVER_DIR"

echo -e "${YELLOW}[1/4] Pulling latest driver updates...${NC}"
git pull 2>/dev/null || echo "  (not a git repo or offline, using existing source)"

echo -e "${YELLOW}[2/4] Building...${NC}"
make clean 2>/dev/null || true
make -j$(nproc) 2>&1 | tail -3

echo -e "${YELLOW}[3/4] Installing...${NC}"
make install -j$(nproc) 2>&1 | tail -3

echo -e "${YELLOW}[4/4] Updating initramfs...${NC}"
update-initramfs -u 2>&1 | tail -1

echo ""
echo -e "${GREEN}Done. Reboot or run: sudo modprobe mt7902e${NC}"
