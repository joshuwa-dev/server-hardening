# Contributing to Server Hardening Script

First off, thank you for considering contributing! 🎉

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check existing issues. When creating a bug report, include:

- **Clear title and description**
- **Steps to reproduce**
- **Expected vs actual behavior**
- **OS version** (Ubuntu 20.04, 22.04, 24.04, etc.)
- **Script version**
- **Relevant logs** from `/var/log/server-hardening-*.log`

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, include:

- **Clear use case** - Why is this enhancement needed?
- **Describe the solution** - How would you like it to work?
- **Describe alternatives** - What other approaches have you considered?

### Pull Requests

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/amazing-feature`)
3. **Make your changes**
4. **Test thoroughly** (on a fresh Ubuntu instance)
5. **Commit with clear messages** (`git commit -m 'Add amazing feature'`)
6. **Push to your branch** (`git push origin feature/amazing-feature`)
7. **Open a Pull Request**

## Development Guidelines

### Code Style

- Use 4 spaces for indentation (no tabs)
- Keep lines under 100 characters
- Use descriptive variable names
- Add comments for complex logic
- Follow existing code structure

### Testing

**ALWAYS test on a fresh Ubuntu server before submitting!**

```bash
# Spin up a test VM/container
# Run your modified script
sudo ./harden.sh

# Verify everything works
ssh -p <custom-port> <user>@<server>
sudo fail2ban-client status sshd
sudo ufw status
```

### Commit Messages

Follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:

```
feat: add support for Debian 12
fix: resolve UFW port conflict issue
docs: update installation instructions
test: add Ubuntu 24.04 test suite
refactor: simplify SSH config logic
```

### Documentation

- Update README.md if adding features
- Add examples to docs/ if needed
- Update CHANGELOG.md

## Project Structure

```
server-hardening/
├── scripts/          # Main scripts
├── docs/            # Documentation
├── examples/        # Usage examples
└── tests/           # Test scripts
```

## Areas Needing Help

### High Priority
- [ ] Multi-OS support (Debian, CentOS)
- [ ] Automated test suite
- [ ] Config file support (non-interactive mode)

### Medium Priority
- [ ] IPv6 configuration
- [ ] 2FA/MFA support
- [ ] Cloud provider integrations
- [ ] Web dashboard

### Low Priority
- [ ] Translations
- [ ] Video tutorials
- [ ] GUI version

## Code of Conduct

This project follows the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). By participating, you agree to uphold this code.

## Questions?

- Open an issue with the "question" label
- Reach out on LinkedIn: [joshuwa-dev](https://linkedin.com/in/joshuwa-dev)

## Recognition

Contributors will be:
- Listed in README.md
- Acknowledged in release notes
- Credited in commit history

Thank you for making server security more accessible! 🛡️
