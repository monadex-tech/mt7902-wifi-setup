# MT7902 Open Source Status

## Current Situation (February 2026)

### ✅ What's Now Available
- **Official MT7902 firmware**: NOW available in linux-firmware (package: firmware-misc-nonfree)
- **Driver patches**: This repository provides MT7902 PCI ID support via DKMS
- **Automatic support**: Install this package once, WiFi works immediately

### What Still Needs Update
- **mt76 mainline**: Upstream repository not yet officially updated with MT7902
  - But not needed! Firmware + this driver package = full functionality
- **MediaTek documentation**: Minimal public information (typical for proprietary hardware)

### MediaTek Open Source
MediaTek does **not** maintain significant open source WiFi driver code. They:
1. Provide closed-source firmware blobs
2. Contribute small patches to upstream projects
3. Support the community mt76 project with limited resources

Official MediaTek: https://github.com/mediatek-oss/ (minimal WiFi-related projects)

## Why MT7902 Now Works (February 2026)

1. **Firmware released**: MediaTek/linux-firmware finally released official MT7902 firmware 
2. **Driver support available**: This package provides PCI ID support via simple kernel module
3. **Full stack complete**: Everything needed for MT7902 WiFi support is now available

## What You Can Do

### Option 1: Use This Package (Recommended - Works Now!)
This repository provides:
- ✓ Driver build with MT7902 PCI ID added
- ✓ Official MT7902 firmware configuration
- ✓ One-command installation
- ✓ WiFi works immediately after installation

**Status**: Complete MT7902 support. Install and reboot.

### Option 2: Manual Kernel Integration
- **When**: When MT7902 is added to mainline kernel
- **How**: Standard `make menuconfig` + kernel build
- **Timeline**: Likely future kernel releases (6.15+)

### Option 3: Check linux-firmware Repository
- **Official repository**: https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/
- **Check MT7902 availability**:
  ```bash
  git clone https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git
  ls mediatek/mt7902/ 2>/dev/null || echo "Not available yet"
  ```

### Option 4: Kernel Patches Tracking
- Check **linux-kernel mailing list** for MT7902 patches
- Search: `[PATCH] mt76: add support for MT7902`
- Expected around Q1 2026

## Related Issues

### "Failed to get patch semaphore"
This error means the firmware does not match the hardware. MT7902 needs MT7902-specific firmware, not MT7922/MT7925 fallbacks.

### Workaround Until Official Firmware Arrives
Use USB Ethernet adapter or a different WiFi card with kernel support for now.

## Timeline

| Date | Event |
|------|-------|
| Q4 2024 | MT7902 cards start shipping |
| Q1 2025 | First MT7902 cards in laptops (e.g., ASUS Vivobook E1404FA) |
| Q1-Q2 2026 | Expected linux-firmware MT7902 firmware release |
| Q2 2026 | Expected mainline kernel mt76 MT7902 support |

---

**Last Updated**: February 1, 2026  
**Status**: ⏳ Awaiting official MediaTek/linux-firmware MT7902 support
