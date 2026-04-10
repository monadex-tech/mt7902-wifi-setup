#!/bin/bash
# Build and install mt7921e with MT7902 PCI ID support

set -euo pipefail

KVER=$(uname -r)
KBUILD="/lib/modules/${KVER}/build"
WORK_DIR_BASE="/tmp/mt7902-driver-build"
SRC_DIR="${WORK_DIR_BASE}/src"
PATCH_DIR="$(pwd)/patches"
PATCH_FILE="${PATCH_DIR}/mt7902-pci-id.patch"

usage() {
  echo "Usage: sudo ./build.sh [--uninstall]"
  exit 1
}

if [[ ${EUID} -ne 0 ]]; then
  echo "Error: run as root (sudo)."
  exit 1
fi

if [[ ! -d "${KBUILD}" ]]; then
  echo "Error: kernel headers not found at ${KBUILD}"
  exit 1
fi

if [[ ! -f "${PATCH_FILE}" ]]; then
  echo "Error: patch file missing: ${PATCH_FILE}"
  exit 1
fi

if [[ "${1:-}" == "--uninstall" ]]; then
  echo "[1/2] Removing installed modules..."
  rm -f "/lib/modules/${KVER}/updates/mt76.ko" \
        "/lib/modules/${KVER}/updates/mt76_connac_lib.ko" \
        "/lib/modules/${KVER}/updates/mt792x_lib.ko" \
        "/lib/modules/${KVER}/updates/mt7921_common.ko" \
        "/lib/modules/${KVER}/updates/mt7921e.ko" \
        "/lib/modules/${KVER}/updates/mt7921e.ko.xz" 2>/dev/null || true
  echo "[2/2] Running depmod..."
  depmod -a
  echo "Uninstall complete. Reboot recommended."
  exit 0
fi

echo "[1/6] Preparing source..."
rm -rf "${WORK_DIR_BASE}"
mkdir -p "${SRC_DIR}"

# Copy mt76 driver source from kernel headers if available
if [[ -d "${KBUILD}/drivers/net/wireless/mediatek/mt76" ]]; then
  cp -a "${KBUILD}/drivers/net/wireless/mediatek/mt76"/* "${SRC_DIR}/"
elif [[ -d "/usr/src/linux-headers-${KVER}/drivers/net/wireless/mediatek/mt76" ]]; then
  cp -a "/usr/src/linux-headers-${KVER}/drivers/net/wireless/mediatek/mt76"/* "${SRC_DIR}/"
else
  LINUX_SOURCE_TAR=$(ls /usr/src/linux-source-*.tar.* 2>/dev/null | head -1 || true)
  if [[ -n "${LINUX_SOURCE_TAR}" ]]; then
    echo "Kernel headers do not include mt76 source."
    echo "Extracting ${LINUX_SOURCE_TAR}..."
    LINUX_SOURCE_DIR="/tmp/mt7902-linux-source"
    rm -rf "${LINUX_SOURCE_DIR}"
    mkdir -p "${LINUX_SOURCE_DIR}"
    tar -xf "${LINUX_SOURCE_TAR}" -C "${LINUX_SOURCE_DIR}"
    SOURCE_TREE=$(find "${LINUX_SOURCE_DIR}" -maxdepth 2 -type d -name 'linux-source-*' | head -1 || true)
    if [[ -n "${SOURCE_TREE}" && -d "${SOURCE_TREE}/drivers/net/wireless/mediatek/mt76" ]]; then
      cp -a "${SOURCE_TREE}/drivers/net/wireless/mediatek/mt76"/* "${SRC_DIR}/"
    else
      echo "Failed to locate mt76 in linux-source."
      echo "Cloning mt76 from upstream..."
      rm -rf "${SRC_DIR}"
      git clone --depth=1 https://github.com/openwrt/mt76.git "${SRC_DIR}"
    fi
  else
    echo "Kernel headers do not include mt76 source, and linux-source is not installed."
    echo "Cloning mt76 from upstream..."
    rm -rf "${SRC_DIR}"
    git clone --depth=1 https://github.com/openwrt/mt76.git "${SRC_DIR}"
  fi
fi

echo "[2/6] Applying MT7902 patch..."
if ! patch -d "${SRC_DIR}" -p1 < "${PATCH_FILE}"; then
  echo "Patch did not apply cleanly. Falling back to inline edit..."
  if [[ -f "${SRC_DIR}/mt7921/pci.c" ]] && ! grep -q "0x7902" "${SRC_DIR}/mt7921/pci.c"; then
    perl -0777 -i -pe 's/(\{\s*PCI_DEVICE\(PCI_VENDOR_ID_MEDIATEK,\s*0x7922\),\s*\n\s*\.driver_data\s*=\s*\(kernel_ulong_t\)MT7922_FIRMWARE_WM\s*\},)/$1\n\t{ PCI_DEVICE(PCI_VENDOR_ID_MEDIATEK, 0x7902),\n\t\t.driver_data = (kernel_ulong_t)MT7922_FIRMWARE_WM },/s' "${SRC_DIR}/mt7921/pci.c"
  fi
fi

# Ensure linux/version.h is included (needed for LINUX_VERSION_CODE/KERNEL_VERSION)
if [[ -f "${SRC_DIR}/mt76.h" ]]; then
  if ! grep -q "linux/version.h" "${SRC_DIR}/mt76.h"; then
    sed -i '0,/^#include/{s/^#include/#include <linux\/version.h>\n#include/}' "${SRC_DIR}/mt76.h"
  fi
fi

echo "[3/6] Building modules..."
make -C "${KBUILD}" M="${SRC_DIR}" modules

echo "[4/6] Installing modules..."
make -C "${KBUILD}" M="${SRC_DIR}" modules_install

echo "[5/6] Updating module dependencies..."
depmod -a

echo "[6/6] Done. Reboot recommended."

echo "If wlan interface still missing after reboot, check:"

echo "  dmesg | grep -i mt7"
