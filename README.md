# 🛡️ Ubuntu Server Hardening Script

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Bash](https://img.shields.io/badge/Shell-Bash-green.svg)](https://www.gnu.org/software/bash/)
[![Ubuntu](https://img.shields.io/badge/OS-Ubuntu-E95420.svg)](https://ubuntu.com/)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

**Automated security hardening for fresh Ubuntu servers**

A comprehensive, beginner-friendly bash script that automates critical security hardening steps for Ubuntu servers. Born from real-world experience securing production systems.

## 🔒 What This Script Does

1. ✅ **System Updates** - Updates all packages
2. 👤 **Non-Root User** - Creates user with sudo access
3. 🔑 **SSH Keys** - Configures key-based authentication
4. 🚫 **SSH Hardening** - Disables root login, changes port
5. 🔥 **UFW Firewall** - Enables firewall with custom rules
6. 🛡️ **Fail2ban** - Blocks brute force attacks
7. ⚙️ **Kernel Hardening** - Applies security optimizations
8. 🔄 **Auto Updates** - (Optional) Security patches

## 🚀 Quick Start

### 1. Generate SSH Keys (Local Machine)

```bash
ssh-keygen -t ed25519 -C "your_email@example.com"
```

### 2. Run on Server

```bash
wget https://raw.githubusercontent.com/your-repo/harden.sh
chmod +x harden.sh
sudo ./harden.sh
```

### 3. Test Connection (New Terminal)

```bash
ssh -p YOUR_PORT username@server-ip
```

## 📖 Usage

The script will prompt you for:
- New username
- SSH port (1024-65535)
- SSH public key
- Fail2ban settings

## ⚙️ Configuration

Update your local `~/.ssh/config`:

```
Host my-server
    HostName server-ip
    User username
    Port custom-port
    IdentityFile ~/.ssh/id_ed25519
```

## 🔧 What Gets Changed

### SSH Config
- Custom port (default 2222)
- Root login disabled
- Password authentication disabled
- Key-based auth only

### Firewall
- All incoming blocked by default
- Custom SSH port allowed
- Optional HTTP/HTTPS

### Fail2ban
- 3 failed attempts = ban
- 1 hour ban time (configurable)

## 🛠️ Troubleshooting

### Can't Connect After Running

1. Check you're using correct port:
```bash
ssh -p 2222 user@server-ip
```

2. Verify firewall allows your port:
```bash
sudo ufw status
```

3. Check SSH is running:
```bash
sudo systemctl status ssh
```

### Locked Out Completely

Use your cloud provider's console access:
- Linode: LISH Console
- DigitalOcean: Droplet Console
- AWS: EC2 Serial Console

Then restore SSH config:
```bash
sudo cp /etc/ssh/sshd_config.backup-* /etc/ssh/sshd_config
sudo systemctl restart ssh
```

## 📊 Verify Setup

```bash
# Check SSH config
sudo grep "^Port\|^PermitRootLogin\|^PasswordAuthentication" /etc/ssh/sshd_config

# Check firewall
sudo ufw status numbered

# Check Fail2ban
sudo fail2ban-client status sshd

# View security logs
sudo tail -f /var/log/fail2ban.log
```

## 🔒 Security Best Practices

After running this script:

1. ✅ **Backup your SSH key** - Store `~/.ssh/id_ed25519` securely
2. ✅ **Use SSH agent** - Avoid typing passphrase repeatedly
3. ✅ **Keep system updated** - Run `sudo apt update && sudo apt upgrade` monthly
4. ✅ **Monitor logs** - Check `/var/log/auth.log` for suspicious activity
5. ✅ **Regular backups** - Use snapshots/backups from your provider
6. ✅ **Strong passphrases** - Protect your SSH private key
7. ✅ **2FA for sudo** - Consider Google Authenticator for sudo commands

## 🤝 Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Test thoroughly on a fresh Ubuntu instance
4. Submit a pull request

## 📝 License

MIT License - See LICENSE file

## 👤 Author

**Joshua Oyebode**
- LinkedIn: [joshuwa-dev](https://linkedin.com/in/joshuwa-dev)
- GitHub: [joshuwa-dev](https://github.com/joshuwa-dev)

## ⭐ Support

If this script helped secure your server, please:
- ⭐ Star the repository
- 🐛 Report issues
- 💡 Suggest improvements
- 📢 Share with others

## ⚠️ Disclaimer

This script modifies critical system security settings. Always:
- Test on a disposable server first
- Keep your root/console access handy
- Backup important data before running
- Understand what each step does

**Use at your own risk.** The author is not responsible for any misconfiguration or loss of access.

## 📚 Additional Resources

- [SSH Key Authentication Guide](https://www.ssh.com/academy/ssh/keygen)
- [UFW Essentials](https://www.digitalocean.com/community/tutorials/ufw-essentials-common-firewall-rules-and-commands)
- [Fail2ban Documentation](https://www.fail2ban.org/)
- [Ubuntu Server Security](https://ubuntu.com/security)

---

**Hardening your server shouldn't be hard. This script makes it easy.** 🚀🔒

![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)
![Bash](https://img.shields.io/badge/Shell-Bash-green.svg)
![Ubuntu](https://img.shields.io/badge/OS-Ubuntu-E95420.svg)
