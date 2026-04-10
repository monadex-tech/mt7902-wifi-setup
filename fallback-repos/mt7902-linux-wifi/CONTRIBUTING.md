# Contributing to MT7902 Linux Driver

Thank you for your interest in contributing! This project helps many users with MT7902 WiFi cards.

## How to Contribute

### 1. Report Success Stories

If the driver works for you, please share:

**Create an issue with:**
- Title: "Success: [Your laptop model]"
- Your hardware: Laptop model, MT7902 card variant
- Your system: Distribution, kernel version
- Any modifications you made

This helps others know which systems work!

### 2. Report Issues

If something doesn't work:

**Create an issue with:**
- Title: Clear description of the problem
- Your hardware details
- Error messages from `dmesg | grep mt7`
- Steps you've tried from TROUBLESHOOTING.md

**Before reporting:**
- Check existing issues
- Try all troubleshooting steps
- Collect diagnostic information

### 3. Improve Documentation

Found something unclear? Documentation improvements are very welcome!

**Good documentation contributions:**
- Fix typos or unclear instructions
- Add missing troubleshooting steps
- Improve installation instructions
- Add distribution-specific notes
- Translate to other languages

### 4. Test on Different Systems

Help test the driver on:
- Different Linux distributions
- Different kernel versions
- Different laptop models with MT7902

### 5. Code Improvements

**If you can improve the code:**
- Fix bugs in installation scripts
- Improve DKMS configuration
- Add better error handling
- Improve compatibility

## Pull Request Process

1. **Fork the repository**

2. **Create a branch:**
   ```bash
   git checkout -b feature/your-improvement
   ```

3. **Make your changes:**
   - Follow the existing code style
   - Test your changes thoroughly
   - Update documentation if needed

4. **Commit your changes:**
   ```bash
   git commit -m "Description of your changes"
   ```

5. **Push to your fork:**
   ```bash
   git push origin feature/your-improvement
   ```

6. **Open a Pull Request:**
   - Describe what you changed and why
   - Reference any related issues
   - Explain how you tested it

## Code Style

- **Shell scripts:** Follow ShellCheck recommendations
- **Comments:** Add comments for complex logic
- **Error handling:** Use `set -e` and check important operations
- **Messages:** Use clear, helpful user messages

## Testing Checklist

Before submitting code changes, test:

- [ ] Installation on fresh system
- [ ] Uninstallation completely removes everything
- [ ] Scripts work with different distributions
- [ ] Error messages are helpful
- [ ] WiFi works after reboot
- [ ] No errors in dmesg

## Community Guidelines

- Be respectful and constructive
- Help other users when you can
- Share your knowledge
- Give credit where due

## Questions?

- Open an issue for discussion
- Check existing issues and PRs
- Read the documentation first

## Recognition

Contributors will be:
- Listed in the README (optional)
- Credited in release notes
- Thanked in the community

## License

By contributing, you agree that your contributions will be licensed under the MIT License (for scripts) and respect the original mt76 driver licenses.

---

**Thank you for helping make MT7902 WiFi work on Linux!**
