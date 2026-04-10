#!/bin/bash
# MT7902 WiFi Setup - One-shot installer
# Works on Ubuntu 24.04 / Debian-based systems
# Tested on kernel 6.6 - 6.19
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "========================================="
echo "  MT7902 WiFi Installer"
echo "========================================="
echo ""

# Must run as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}Error: Run as root (sudo ./install.sh)${NC}"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DRIVER_DIR="$SCRIPT_DIR/driver"

if [ ! -d "$DRIVER_DIR/src" ]; then
    echo -e "${RED}Error: driver/ directory not found. Make sure the folder structure is intact.${NC}"
    exit 1
fi

# Detect distro
if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO=$ID
else
    DISTRO="unknown"
fi

echo "System: $PRETTY_NAME"
echo "Kernel: $(uname -r)"
echo "Distro: $DISTRO"
echo ""

# ─── Step 1: Prerequisites ───────────────────────────────────────────
echo -e "${YELLOW}[1/7] Installing build prerequisites...${NC}"
case $DISTRO in
    ubuntu|debian|linuxmint|pop|kali)
        apt-get update -qq
        apt-get install -y -qq build-essential dkms linux-headers-$(uname -r) 2>&1 | tail -3
        ;;
    fedora|rhel|centos)
        dnf install -y dkms kernel-devel-$(uname -r) gcc make
        ;;
    arch|manjaro|endeavouros)
        pacman -S --noconfirm --needed dkms linux-headers base-devel
        ;;
    *)
        echo -e "${YELLOW}Unknown distro '$DISTRO'. Make sure you have: build-essential, dkms, linux-headers${NC}"
        read -p "Press Enter to continue or Ctrl+C to abort..."
        ;;
esac
echo -e "${GREEN}  Done.${NC}"

# ─── Step 2: Clean conflicting firmware ──────────────────────────────
echo ""
echo -e "${YELLOW}[2/7] Cleaning conflicting firmware (MT7922 symlinks)...${NC}"
# Remove any stale symlinks that point to MT7922 firmware
# These cause "Failed to start WM firmware" because the kernel
# prefers uncompressed .bin over .bin.zst
for f in /lib/firmware/mediatek/WIFI_MT7902_patch_mcu_1_1_hdr.bin \
         /lib/firmware/mediatek/WIFI_RAM_CODE_MT7902_1.bin; do
    if [ -L "$f" ]; then
        echo "  Removing stale symlink: $f -> $(readlink "$f")"
        rm -f "$f"
    fi
done
rm -rf /lib/firmware/mediatek/mt7902/
echo -e "${GREEN}  Done.${NC}"

# ─── Step 3: Build driver ────────────────────────────────────────────
echo ""
echo -e "${YELLOW}[3/7] Building mt7902e driver...${NC}"
cd "$DRIVER_DIR"
make clean 2>/dev/null || true
make -j$(nproc) 2>&1 | tail -5
echo -e "${GREEN}  Done.${NC}"

# ─── Step 4: Install driver ──────────────────────────────────────────
echo ""
echo -e "${YELLOW}[4/7] Installing driver module...${NC}"
make install -j$(nproc) 2>&1 | tail -3
echo -e "${GREEN}  Done.${NC}"

# ─── Step 5: Install firmware ────────────────────────────────────────
echo ""
echo -e "${YELLOW}[5/7] Installing MT7902 firmware...${NC}"
make install_fw 2>&1
echo -e "${GREEN}  Done.${NC}"

# ─── Step 6: Configure auto-load ─────────────────────────────────────
echo ""
echo -e "${YELLOW}[6/7] Configuring auto-load at boot...${NC}"

# Auto-load the module
echo "mt7902e" > /etc/modules-load.d/mt7902e.conf

# Modprobe config
cat > /etc/modprobe.d/mt7902.conf << 'EOF'
# MT7902 WiFi - out-of-tree mt7902e driver
# Blacklist the non-working stub if it was ever installed
blacklist mt7902_stub
EOF

echo -e "${GREEN}  Done.${NC}"

# ─── Step 7: Load driver now ─────────────────────────────────────────
echo ""
echo -e "${YELLOW}[7/7] Loading driver...${NC}"

# Unload any conflicting modules
for mod in mt7921e mt7925e mt7902_stub mt7921_common mt7925_common \
           mt792x_lib mt76_connac_lib mt76 mac80211 cfg80211; do
    rmmod "$mod" 2>/dev/null || true
done

modprobe mt7902e

# Wait a moment for the interface to appear
sleep 2

echo -e "${GREEN}  Done.${NC}"

# ─── Verify ──────────────────────────────────────────────────────────
echo ""
echo "========================================="

WLAN=$(ip -o link show | grep -oP 'wl\S+' | head -1 | tr -d ':')

if [ -n "$WLAN" ]; then
    echo -e "${GREEN}  SUCCESS! WiFi interface: $WLAN${NC}"
    echo "========================================="
    echo ""
    echo "Connect to WiFi:"
    echo "  nmcli device wifi list"
    echo "  nmcli device wifi connect \"SSID\" password \"PASSWORD\""
    echo ""
    echo "Update initramfs for persistence:"
    echo "  sudo update-initramfs -u"
    echo ""
else
    echo -e "${RED}  WiFi interface not found yet.${NC}"
    echo "========================================="
    echo ""
    echo "Try rebooting: sudo reboot"
    echo ""
    echo "After reboot, check:"
    echo "  ip link show"
    echo "  sudo dmesg | grep mt7902"
    echo ""
    echo "If you see 'Failed to start WM firmware', check:"
    echo "  ls -la /lib/firmware/mediatek/*MT7902*"
    echo "  (should be .zst files only, NO symlinks to MT7922)"
fi

echo "Full documentation: $SCRIPT_DIR/DOCS.md"
echo ""
