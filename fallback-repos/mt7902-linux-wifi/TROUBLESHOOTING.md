# MT7902 Driver Troubleshooting Guide

## Quick Diagnostics

Run these commands to diagnose your WiFi issue:

```bash
# Check if MT7902 card is detected
lspci -nnk | grep -iA3 "Network controller"

# Check if driver is loaded
lsmod | grep mt79

# Check kernel messages
dmesg | grep -i "mt7\|wifi\|firmware"

# Check if wireless interface exists
ip link show | grep wlan

# Check rfkill status
rfkill list all
```

## Common Issues and Solutions

### Issue 1: "No wireless interface (wlan0) appears"

**Symptoms:**
- `ip link show` doesn't show wlan0 or wlp2s0
- WiFi not working after installation

**Solutions:**

1. **Reboot the system** (most common solution):
   ```bash
   sudo reboot
   ```

2. **Check if driver is actually loaded:**
   ```bash
   lsmod | grep mt7921e
   ```
   If not loaded:
   ```bash
   sudo modprobe mt7921e
   ```

3. **Check kernel messages for firmware errors:**
   ```bash
   dmesg | grep -i firmware
   ```

4. **Verify firmware files exist:**
   ```bash
   ls -la /lib/firmware/mediatek/mt7902/
   ls -la /lib/firmware/mediatek/WIFI_MT7922*
   ```

5. **Reinstall firmware:**
   ```bash
   sudo ./setup-firmware.sh
   ```

### Issue 2: "Firmware loading failed" errors in dmesg

**Symptoms:**
- `dmesg` shows "Direct firmware load for mediatek/WIFI_MT7902..."
- "firmware: failed to load" messages

**Solutions:**

1. **Install firmware package:**
   ```bash
   # Debian/Ubuntu/Kali
   sudo apt-get install firmware-misc-nonfree
   
   # Fedora
   sudo dnf install linux-firmware
   
   # Arch
   sudo pacman -S linux-firmware
   ```

2. **Manually create firmware symlinks:**
   ```bash
   sudo ./setup-firmware.sh
   ```

3. **Check firmware file permissions:**
   ```bash
   ls -la /lib/firmware/mediatek/
   # Should be readable by root
   ```

### Issue 3: "DKMS build failed"

**Symptoms:**
- Error during `./build-driver.sh`
- "Module build for kernel X failed"

**Solutions:**

1. **Install kernel headers:**
   ```bash
   # Debian/Ubuntu/Kali
   sudo apt-get install linux-headers-$(uname -r)
   
   # Fedora
   sudo dnf install kernel-devel-$(uname -r)
   
   # Arch
   sudo pacman -S linux-headers
   ```

2. **Install build tools:**
   ```bash
   # Debian/Ubuntu/Kali
   sudo apt-get install build-essential dkms
   
   # Fedora
   sudo dnf install gcc make dkms
   
   # Arch
   sudo pacman -S base-devel dkms
   ```

3. **Check DKMS status:**
   ```bash
   dkms status
   ```

4. **Clean and rebuild:**
   ```bash
   sudo dkms remove mt7921e-mt7902/1.0 --all
   sudo ./build-driver.sh
   ```

### Issue 4: "WiFi is slow or unstable"

**Symptoms:**
- WiFi connects but is very slow
- Frequent disconnections
- Poor signal strength

**Solutions:**

1. **Disable ASPM (already done by install script):**
   ```bash
   # Check if it's disabled
   cat /etc/modprobe.d/mt7902.conf
   ```

2. **Update system firmware:**
   ```bash
   # Debian/Ubuntu
   sudo apt-get update && sudo apt-get upgrade
   
   # Fedora
   sudo dnf update
   ```

3. **Try different power management settings:**
   ```bash
   sudo iw dev wlan0 set power_save off
   ```

4. **Check signal strength:**
   ```bash
   iw dev wlan0 link
   ```

### Issue 5: "Driver loads but WiFi still not working after reboot"

**Symptoms:**
- WiFi works initially but not after reboot
- wlan0 doesn't appear on boot

**Solutions:**

1. **Check if module is blacklisted:**
   ```bash
   grep -r "blacklist.*mt7921" /etc/modprobe.d/
   ```

2. **Ensure DKMS module loads on boot:**
   ```bash
   dkms status
   # Should show: mt7921e-mt7902/1.0: installed
   ```

3. **Add to /etc/modules:**
   ```bash
   echo "mt7921e" | sudo tee -a /etc/modules
   ```

4. **Update initramfs:**
   ```bash
   sudo update-initramfs -u -k all
   ```

### Issue 6: "rfkill blocks WiFi"

**Symptoms:**
- `rfkill list` shows "Soft blocked: yes" or "Hard blocked: yes"

**Solutions:**

1. **Check rfkill status:**
   ```bash
   rfkill list all
   ```

2. **Unblock WiFi:**
   ```bash
   sudo rfkill unblock wifi
   sudo rfkill unblock all
   ```

3. **Check hardware WiFi switch:**
   - Some laptops have a physical WiFi switch or Fn key combination (like Fn+F2)
   - ASUS laptops often use Fn+F2 to toggle WiFi

4. **Check BIOS settings:**
   - Ensure WiFi is not disabled in BIOS/UEFI settings

### Issue 7: "MT7902 PCI device not detected"

**Symptoms:**
- `lspci` doesn't show MT7902 card
- No network controller with ID 14c3:7902

**Solutions:**

1. **Check if card is properly seated:**
   - If this is a desktop PCIe card, ensure it's fully inserted
   - For laptops, the card may need to be reseated (requires disassembly)

2. **Check BIOS settings:**
   - Some laptops can disable PCIe WiFi cards in BIOS
   - Look for "Wireless" or "Network" settings in BIOS

3. **Try PCIe rescan:**
   ```bash
   echo 1 | sudo tee /sys/bus/pci/rescan
   lspci -nnk | grep -iA3 "Network controller"
   ```

## Advanced Troubleshooting

### Issue: "Failed to get patch semaphore" / "hardware init failed"

If you see:

```
mt7921e 0000:02:00.0: Failed to get patch semaphore
mt7921e 0000:02:00.0: hardware init failed
```

This indicates the **firmware does not match MT7902**. The MT7922/MT7925 firmware symlinks are only a fallback and can still fail. The device needs **official MT7902 firmware** from linux-firmware.

**What to do:**

1. Watch for MT7902 firmware in linux-firmware updates.
2. When available, place the files in:
   - `/lib/firmware/mediatek/mt7902/`
3. Reboot and test again.

### Enable detailed logging

```bash
# Enable mt76 debug messages
sudo modprobe mt7921e dyndbg=+p

# Check detailed kernel messages
sudo dmesg -w | grep mt7
```

### Check module parameters

```bash
modinfo mt7921e
```

### Manual firmware loading test

```bash
# Unload driver
sudo modprobe -r mt7921e

# Load with verbose output
sudo modprobe mt7921e

# Check dmesg immediately
dmesg | tail -50
```

### Test with older kernel

If your current kernel doesn't work, try booting with an older kernel version from GRUB menu.

## System-Specific Issues

### ASUS Vivobook E1404FA

- **Known working kernel:** 6.17.10+
- **Special considerations:** None, works out of the box with this driver

### Other laptops with MT7902

If your laptop model has specific quirks, please report them as GitHub issues.

## Getting Help

If none of these solutions work:

1. **Collect diagnostic information:**
   ```bash
   # Create a diagnostic report
   echo "=== System Info ===" > mt7902-diag.txt
   uname -a >> mt7902-diag.txt
   echo -e "\n=== PCI Devices ===" >> mt7902-diag.txt
   lspci -nnk | grep -iA5 "Network controller" >> mt7902-diag.txt
   echo -e "\n=== Loaded Modules ===" >> mt7902-diag.txt
   lsmod | grep mt >> mt7902-diag.txt
   echo -e "\n=== DKMS Status ===" >> mt7902-diag.txt
   dkms status >> mt7902-diag.txt
   echo -e "\n=== Firmware Files ===" >> mt7902-diag.txt
   ls -laR /lib/firmware/mediatek/mt7902/ >> mt7902-diag.txt 2>&1
   echo -e "\n=== Kernel Messages ===" >> mt7902-diag.txt
   dmesg | grep -i "mt7\|wifi\|firmware" >> mt7902-diag.txt
   echo -e "\n=== rfkill ===" >> mt7902-diag.txt
   rfkill list all >> mt7902-diag.txt
   ```

2. **Open a GitHub issue** with:
   - Your laptop model
   - Distribution and kernel version
   - The diagnostic report above
   - Steps you've already tried

3. **Community support:**
   - Check existing GitHub issues
   - Search Linux forums for MT7902
   - Ask in distribution-specific forums

## Success Stories

Share your success story by opening a GitHub issue with "Success:" in the title!

Example:
- **Title:** "Success: Working on Ubuntu 24.04 with MT7902"
- **Details:** Laptop model, kernel version, any special steps needed

---

**Last Updated:** February 2026  
**For more help:** Check README.md or open a GitHub issue
