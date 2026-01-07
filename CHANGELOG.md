# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-01-06

### Added
- Initial release of server hardening script
- Interactive configuration prompts
- Non-root user creation with sudo access
- SSH key-based authentication setup
- SSH hardening (custom port, disabled root login, disabled password auth)
- UFW firewall configuration
- Fail2ban installation and configuration
- Kernel security hardening (sysctl)
- Automatic security updates (optional)
- Comprehensive logging system
- Backup functionality for all modified files
- Color-coded output for better user experience
- Rollback script (uninstall.sh)
- Safety checks and validation
- Support for Ubuntu 20.04, 22.04, and 24.04

### Security
- All passwords disabled in favor of SSH keys
- Root login completely disabled
- Custom SSH port to avoid automated attacks
- Fail2ban configured to block brute force attempts
- Network stack hardened against common attacks
- Minimal attack surface (only necessary ports open)

## [Unreleased]

### Planned
- Non-interactive mode with config file support
- Multi-OS support (Debian, CentOS, RHEL)
- Docker integration
- Automated testing suite
- Web dashboard for monitoring
- Email notifications for security events
- Integration with cloud provider APIs
