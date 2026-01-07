#!/bin/bash

################################################################################
# Server Hardening Rollback Script
# Author: Joshua Oyebode
# Description: Rolls back changes made by harden.sh
# Version: 1.0.0
#
# WARNING: This will restore original security settings
# Use only if you need to undo the hardening changes
#
# Usage: sudo ./uninstall.sh
################################################################################

set -e

RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

error() {
    echo -e "${RED}[ERROR]${NC} $*" >&2
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $*"
}

if [[ $EUID -ne 0 ]]; then
    error "This script must be run as root"
    exit 1
fi

echo ""
warning "╔═══════════════════════════════════════════════════════════╗"
warning "║  SERVER HARDENING ROLLBACK - USE WITH EXTREME CAUTION    ║"
warning "╚═══════════════════════════════════════════════════════════╝"
echo ""
warning "This will:"
warning "  • Restore SSH to port 22"
warning "  • Re-enable root login"
warning "  • Re-enable password authentication"
warning "  • Disable UFW firewall"
warning "  • Stop Fail2ban"
echo ""

read -p "Are you ABSOLUTELY SURE you want to continue? [yes/NO]: " response
if [[ "$response" != "yes" ]]; then
    echo "Rollback cancelled."
    exit 0
fi

echo "Starting rollback..."

# Restore SSH config
if ls /etc/ssh/sshd_config.backup-* 1> /dev/null 2>&1; then
    latest_backup=$(ls -t /etc/ssh/sshd_config.backup-* | head -1)
    cp "$latest_backup" /etc/ssh/sshd_config
    echo "✓ SSH config restored from backup"
else
    sed -i "s/^Port .*/Port 22/" /etc/ssh/sshd_config
    sed -i "s/^PermitRootLogin .*/PermitRootLogin yes/" /etc/ssh/sshd_config
    sed -i "s/^PasswordAuthentication .*/PasswordAuthentication yes/" /etc/ssh/sshd_config
    echo "✓ SSH config reset to defaults"
fi

# Restart SSH
systemctl restart ssh
echo "✓ SSH restarted"

# Disable UFW
ufw --force disable
echo "✓ UFW disabled"

# Stop Fail2ban
systemctl stop fail2ban
systemctl disable fail2ban
echo "✓ Fail2ban stopped"

# Remove security sysctl settings
rm -f /etc/sysctl.d/99-security-hardening.conf
sysctl -p &>/dev/null
echo "✓ Kernel hardening settings removed"

echo ""
warning "Rollback complete. Your server is back to default settings."
warning "⚠️  Your server is now LESS SECURE!"
echo ""
