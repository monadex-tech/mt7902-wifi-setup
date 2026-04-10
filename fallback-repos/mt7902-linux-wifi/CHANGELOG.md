# Changelog

All notable changes to this MT7902 Linux Driver project are documented here.

## [2.0] - 2026-02-01

### ✨ Major Release - Official Firmware Support

#### Added
- Full MT7902 firmware support documentation
- `RELEASE_NOTES.md` with comprehensive version info
- Updated `OPEN_SOURCE_STATUS.md` reflecting February 2026 firmware availability
- Production-ready installation suite
- Enhanced diagnostics for official firmware validation

#### Changed
- Updated all documentation to reflect that MT7902 is now fully supported
- `README.md` updated with current status (Feb 2026)
- Installation scripts now point to official firmware packages
- `monitor-firmware.sh` updated to verify official firmware files

#### Fixed
- Firmware configuration now points to official MT7902 files
- Documentation timeframes updated from "Q1-Q2 2026" to "Now Available"
- Known limitations section updated to reflect firmware availability

#### Verified On
- Kali Linux 6.17.10+kali-amd64
- firmware-misc-nonfree 20251111-1
- ASUS Vivobook E1404FA with MT7902 chipset

### Notes
This is the production-ready release following official MT7902 firmware availability.

---

## [1.0] - 2025-10-15

### 🚀 Initial Release - Beta Testing Phase

#### Added
- Initial DKMS-based driver package
- MT7902 PCI ID (14c3:7902) support patch
- Firmware fallback symlink configuration (MT7922 fallback)
- Installation scripts:
  - `install.sh` - Master installer
  - `setup-firmware.sh` - Firmware configuration
  - `build-driver.sh` - DKMS module builder
  - `load-driver.sh` - Driver loader
  - `uninstall.sh` - Clean removal
- Diagnostic and monitoring tools:
  - `check-status.sh` - 8-point WiFi health check
  - `monitor-firmware.sh` - Firmware availability tracker
- Comprehensive documentation:
  - `README.md` - Installation and usage guide
  - `TROUBLESHOOTING.md` - Issue resolution guide
  - `OPEN_SOURCE_STATUS.md` - Firmware/source status
  - `CONTRIBUTING.md` - Contribution guidelines
- From-source build infrastructure:
  - `mt7902-driver/build.sh` - Kernel source build
  - `mt7902-driver/patches/mt7902-pci-id.patch` - PCI ID patch
- MIT License

#### Known Limitations (v1.0)
- ⚠️ Official MT7902 firmware not yet available
- Device detected but wireless interface not created
- Firmware fallback causes "Failed to get patch semaphore" errors
- Expected resolution: Q1-Q2 2026

#### Tested On
- Kali Linux 6.17.10+kali-adev64
- ASUS Vivobook E1404FA with MT7902 chipset

#### Notes
This was the initial release created during the firmware availability gap.
Provided infrastructure and documentation for immediate deployment once firmware became available.

---

## Roadmap

### Completed
- ✅ MT7902 PCI ID support in driver
- ✅ DKMS module automation
- ✅ Official firmware support (Feb 2026)
- ✅ Production-ready distribution

### Future Enhancements
- 📋 Mainline kernel integration (when available)
- 📋 Official mt76 upstream support
- 📋 Extended device compatibility matrix
- 📋 Performance optimization documentation

---

## Support & Issues

For problems or questions:
1. Run `./check-status.sh` for diagnostics
2. Check [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
3. Review [OPEN_SOURCE_STATUS.md](OPEN_SOURCE_STATUS.md)
4. Open GitHub issue with diagnostic output

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on:
- Reporting issues
- Submitting pull requests
- Testing procedures
- Code standards

---

## License

MIT License - All files in this repository
