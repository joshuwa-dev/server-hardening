# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.0.x   | :white_check_mark: |

## Reporting a Vulnerability

**Please do NOT report security vulnerabilities through public GitHub issues.**

If you discover a security vulnerability in this script, please send an email to:

**joshuwa.dev@gmail.com**

Include:
- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

You should receive a response within 48 hours. We'll work with you to:

1. Confirm the vulnerability
2. Determine the severity
3. Develop and test a fix
4. Coordinate disclosure

## Security Considerations

### This Script Modifies Critical Security Settings

**Before running:**
- ✅ Test on a disposable server first
- ✅ Keep console access (LISH, droplet console, etc.) available
- ✅ Backup important data
- ✅ Understand each step the script performs

### Potential Risks

1. **Lockout Risk**
   - Changing SSH port without updating firewall → locked out
   - Disabling password auth without valid SSH key → locked out
   - **Mitigation**: Script validates config and warns before applying

2. **Service Disruption**
   - SSH restart required
   - Brief disconnection during restart
   - **Mitigation**: Script keeps existing session alive during restart

3. **Configuration Errors**
   - Typos in SSH port or key
   - Invalid firewall rules
   - **Mitigation**: Script validates all inputs before applying

### What This Script Does NOT Protect Against

- ❌ Zero-day vulnerabilities in SSH/kernel
- ❌ Compromised SSH private keys
- ❌ Application-level vulnerabilities
- ❌ Social engineering attacks
- ❌ Physical server access
- ❌ Supply chain attacks

### Best Practices After Hardening

1. **Keep System Updated**
   ```bash
   sudo apt update && sudo apt upgrade
   ```

2. **Monitor Logs**
   ```bash
   sudo tail -f /var/log/auth.log
   sudo fail2ban-client status sshd
   ```

3. **Backup SSH Keys**
   - Store private key securely
   - Keep backup in encrypted storage
   - Never email or upload to cloud

4. **Regular Security Audits**
   ```bash
   sudo ss -tlnp     # Check listening ports
   sudo ufw status   # Check firewall rules
   sudo lynis audit system  # (optional) full security audit
   ```

5. **Use Strong Passphrases**
   - Protect SSH private keys with passphrases
   - Use unique, complex passwords for user accounts
   - Consider password managers

## Disclosure Policy

- Security issues will be disclosed after a fix is available
- Credit will be given to reporters (unless requested otherwise)
- We aim for responsible disclosure within 90 days

## Security Updates

Subscribe to:
- GitHub releases for this repository
- Security advisories (Watch → Custom → Security alerts)

## Contact

For security concerns: joshuwa.dev@gmail.com

For general issues: [GitHub Issues](https://github.com/joshuwa-dev/server-hardening/issues)
