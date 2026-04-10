# Fallback Repos for MT7902 WiFi

These are mirrors of community repos cloned on 2026-04-10, in case the
originals go down. They are NOT needed for the main install — only use
these if the primary driver (`../driver/`) stops working or you need
an alternative approach.

## Repo Index

### 1. bluetooth-backport/ (RECOMMENDED for Bluetooth)
- **Source:** https://github.com/hmtheboy154/mt7902 (branch: bluetooth_backport)
- **What:** Backported btusb driver with MT7902 Bluetooth support
- **Use when:** You need Bluetooth on the MT7902
- **Install:**
  ```bash
  cd bluetooth-backport
  make -j$(nproc)
  sudo make install && sudo make install_fw
  # Blacklist stock btusb:
  echo -e "blacklist btusb\nblacklist btmtk" | sudo tee /etc/modprobe.d/blacklist-btusb.conf
  sudo rmmod btusb btmtk 2>/dev/null; sudo modprobe btusb_mt7902
  ```

### 2. gen4-mt7902/ (ARCHIVED — last resort)
- **Source:** https://github.com/hmtheboy154/gen4-mt7902
- **What:** MediaTek's own out-of-tree driver extracted from Xiaomi BSP
- **Status:** Archived (Feb 2026). Replaced by the mainline backport.
- **Limitations:** 2.4GHz only, ~100MB compiled, suspend issues, WPA3 broken with iwd
- **Use when:** Primary driver completely fails and you just need *any* WiFi
- **Install:**
  ```bash
  cd gen4-mt7902
  make -j$(nproc)
  sudo make install && sudo make install_fw
  sudo modprobe mt7902
  ```

### 3. mt7902-linux-wifi/ (DID NOT WORK for us)
- **Source:** https://github.com/alphingj/mt7902-linux-wifi
- **What:** Patches mt7921e to recognize MT7902 via PCI ID stub + MT7922 firmware symlinks
- **Status:** Did not work on our hardware — mt7921e probe returned -EIO
- **Note:** Kept as reference. The approach (stub + symlinks) is documented in DOCS.md.

### 4. mt7902_driver/ (UNTESTED)
- **Source:** https://github.com/abdullaabdullazade/mt7902_driver
- **What:** Bundled WiFi + Bluetooth driver package
- **Status:** Not tested on our hardware. May be worth trying if other options fail.
