#!/bin/bash

################################################################################
# Ubuntu Server Hardening Script
# Author: Joshua Oyebode
# Description: Automated security hardening for fresh Ubuntu servers
# Version: 1.0.0
# License: MIT
#
# This script automates common security hardening steps:
# - Creates non-root user with sudo access
# - Configures SSH key authentication
# - Disables root SSH login
# - Changes SSH port
# - Configures UFW firewall
# - Installs and configures Fail2ban
# - Sets proper file permissions
#
# Usage: sudo ./harden.sh
################################################################################

set -e  # Exit on any error
set -u  # Exit on undefined variable

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Log file
LOG_FILE="/var/log/server-hardening-$(date +%Y%m%d-%H%M%S).log"

################################################################################
# Helper Functions
################################################################################

log() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $*" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}[ERROR]${NC} $*" | tee -a "$LOG_FILE" >&2
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $*" | tee -a "$LOG_FILE"
}

info() {
    echo -e "${BLUE}[INFO]${NC} $*" | tee -a "$LOG_FILE"
}

confirm() {
    local prompt="$1"
    local response
    while true; do
        read -p "$(echo -e ${YELLOW}${prompt}${NC}) [y/N]: " response
        case "$response" in
            [yY][eE][sS]|[yY]) return 0 ;;
            [nN][oO]|[nN]|"") return 1 ;;
            *) echo "Please answer yes or no." ;;
        esac
    done
}

check_root() {
    if [[ $EUID -ne 0 ]]; then
        error "This script must be run as root. Use: sudo ./harden.sh"
        exit 1
    fi
}

check_ubuntu() {
    if ! grep -q "Ubuntu" /etc/os-release; then
        warning "This script is designed for Ubuntu. Your OS: $(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)"
        if ! confirm "Continue anyway?"; then
            exit 1
        fi
    fi
}

backup_file() {
    local file=$1
    if [[ -f "$file" ]]; then
        cp "$file" "${file}.backup-$(date +%Y%m%d-%H%M%S)"
        log "Backed up $file"
    fi
}

################################################################################
# Configuration Collection
################################################################################

collect_config() {
    info "=== Server Hardening Configuration ==="
    echo ""
    
    # Non-root username
    while true; do
        read -p "Enter new non-root username: " NEW_USER
        if [[ "$NEW_USER" =~ ^[a-z_][a-z0-9_-]*$ ]]; then
            break
        else
            error "Invalid username. Use lowercase letters, numbers, hyphens, and underscores only."
        fi
    done
    
    # SSH Port
    while true; do
        read -p "Enter custom SSH port [1024-65535] (recommended: 2222): " SSH_PORT
        SSH_PORT=${SSH_PORT:-2222}
        if [[ "$SSH_PORT" =~ ^[0-9]+$ ]] && [ "$SSH_PORT" -ge 1024 ] && [ "$SSH_PORT" -le 65535 ]; then
            break
        else
            error "Invalid port. Must be between 1024 and 65535."
        fi
    done
    
    # SSH public key
    echo ""
    info "You need to provide your SSH public key for authentication."
    info "This is typically found at ~/.ssh/id_ed25519.pub on your local machine."
    echo ""
    echo "Paste your SSH public key (entire line, starts with 'ssh-ed25519' or 'ssh-rsa'):"
    read -r SSH_PUBLIC_KEY
    
    if [[ ! "$SSH_PUBLIC_KEY" =~ ^(ssh-rsa|ssh-ed25519|ecdsa-sha2-nistp256).+ ]]; then
        error "Invalid SSH public key format."
        exit 1
    fi
    
    # Fail2ban settings
    read -p "Fail2ban: Ban time in seconds (default 3600 = 1 hour): " FAIL2BAN_BANTIME
    FAIL2BAN_BANTIME=${FAIL2BAN_BANTIME:-3600}
    
    read -p "Fail2ban: Max retry attempts (default 3): " FAIL2BAN_MAXRETRY
    FAIL2BAN_MAXRETRY=${FAIL2BAN_MAXRETRY:-3}
    
    # Confirmation
    echo ""
    info "=== Configuration Summary ==="
    echo "New User: $NEW_USER"
    echo "SSH Port: $SSH_PORT"
    echo "SSH Key: ${SSH_PUBLIC_KEY:0:50}..."
    echo "Fail2ban Ban Time: $FAIL2BAN_BANTIME seconds"
    echo "Fail2ban Max Retry: $FAIL2BAN_MAXRETRY attempts"
    echo ""
    
    if ! confirm "Proceed with these settings?"; then
        error "Configuration cancelled by user."
        exit 1
    fi
}

################################################################################
# System Update
################################################################################

update_system() {
    log "Step 1: Updating system packages..."
    apt-get update -qq
    apt-get upgrade -y -qq
    log "System updated successfully"
}

################################################################################
# User Creation
################################################################################

create_user() {
    log "Step 2: Creating non-root user '$NEW_USER'..."
    
    if id "$NEW_USER" &>/dev/null; then
        warning "User '$NEW_USER' already exists. Skipping creation."
    else
        adduser --gecos "" --disabled-password "$NEW_USER"
        log "User '$NEW_USER' created"
    fi
    
    # Add to sudo group
    usermod -aG sudo "$NEW_USER"
    log "User '$NEW_USER' added to sudo group"
    
    # Allow sudo without password (optional - can be removed for extra security)
    if confirm "Allow '$NEW_USER' to use sudo without password?"; then
        echo "$NEW_USER ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/$NEW_USER
        chmod 440 /etc/sudoers.d/$NEW_USER
        log "Passwordless sudo enabled for '$NEW_USER'"
    fi
}

################################################################################
# SSH Key Setup
################################################################################

setup_ssh_keys() {
    log "Step 3: Setting up SSH key authentication..."
    
    local ssh_dir="/home/$NEW_USER/.ssh"
    local auth_keys="$ssh_dir/authorized_keys"
    
    # Create .ssh directory
    mkdir -p "$ssh_dir"
    
    # Add public key
    echo "$SSH_PUBLIC_KEY" > "$auth_keys"
    
    # Set proper permissions
    chown -R "$NEW_USER:$NEW_USER" "$ssh_dir"
    chmod 700 "$ssh_dir"
    chmod 600 "$auth_keys"
    
    log "SSH key configured for '$NEW_USER'"
}

################################################################################
# SSH Hardening
################################################################################

harden_ssh() {
    log "Step 4: Hardening SSH configuration..."
    
    backup_file "/etc/ssh/sshd_config"
    
    # Create /run/sshd directory if it doesn't exist (privilege separation)
    mkdir -p /run/sshd
    
    # Modify SSH config
    sed -i "s/^#*Port .*/Port $SSH_PORT/" /etc/ssh/sshd_config
    sed -i "s/^#*PermitRootLogin .*/PermitRootLogin no/" /etc/ssh/sshd_config
    sed -i "s/^#*PasswordAuthentication .*/PasswordAuthentication no/" /etc/ssh/sshd_config
    sed -i "s/^#*PubkeyAuthentication .*/PubkeyAuthentication yes/" /etc/ssh/sshd_config
    sed -i "s/^#*ChallengeResponseAuthentication .*/ChallengeResponseAuthentication no/" /etc/ssh/sshd_config
    sed -i "s/^#*UsePAM .*/UsePAM yes/" /etc/ssh/sshd_config
    
    # Add additional security settings if not present
    grep -q "^PermitEmptyPasswords" /etc/ssh/sshd_config || echo "PermitEmptyPasswords no" >> /etc/ssh/sshd_config
    grep -q "^X11Forwarding" /etc/ssh/sshd_config || echo "X11Forwarding no" >> /etc/ssh/sshd_config
    grep -q "^MaxAuthTries" /etc/ssh/sshd_config || echo "MaxAuthTries 3" >> /etc/ssh/sshd_config
    
    # Test SSH config
    if sshd -t 2>/dev/null; then
        log "SSH configuration validated"
    else
        error "SSH configuration has errors. Restoring backup..."
        cp /etc/ssh/sshd_config.backup-* /etc/ssh/sshd_config
        exit 1
    fi
    
    # Disable socket activation that might interfere with custom port
    systemctl stop ssh.socket 2>/dev/null || true
    systemctl disable ssh.socket 2>/dev/null || true
    systemctl mask ssh.socket 2>/dev/null || true
    
    # Reload systemd and restart SSH
    systemctl daemon-reload
    systemctl restart ssh
    
    log "SSH hardened: Port $SSH_PORT, Root login disabled, Password auth disabled"
}

################################################################################
# UFW Firewall Setup
################################################################################

setup_firewall() {
    log "Step 5: Configuring UFW firewall..."
    
    # Install UFW if not present
    apt-get install -y -qq ufw
    
    # Reset UFW to defaults
    ufw --force reset
    
    # Default policies
    ufw default deny incoming
    ufw default allow outgoing
    
    # Allow SSH on custom port
    ufw allow "$SSH_PORT/tcp" comment "SSH"
    
    # Ask about additional ports
    if confirm "Allow HTTP (port 80)?"; then
        ufw allow 80/tcp comment "HTTP"
    fi
    
    if confirm "Allow HTTPS (port 443)?"; then
        ufw allow 443/tcp comment "HTTPS"
    fi
    
    # Enable UFW
    ufw --force enable
    
    log "UFW firewall configured and enabled"
}

################################################################################
# Fail2ban Setup
################################################################################

setup_fail2ban() {
    log "Step 6: Installing and configuring Fail2ban..."
    
    # Install Fail2ban
    apt-get install -y -qq fail2ban
    
    # Create jail.local
    cat > /etc/fail2ban/jail.local <<EOF
[DEFAULT]
bantime = $FAIL2BAN_BANTIME
findtime = 600
maxretry = $FAIL2BAN_MAXRETRY

[sshd]
enabled = true
port = $SSH_PORT
logpath = /var/log/auth.log
backend = systemd
EOF
    
    # Test Fail2ban config
    if fail2ban-client -t &>/dev/null; then
        log "Fail2ban configuration validated"
    else
        error "Fail2ban configuration has errors"
        exit 1
    fi
    
    # Start and enable Fail2ban
    systemctl restart fail2ban
    systemctl enable fail2ban
    
    log "Fail2ban installed and configured"
}

################################################################################
# Security Optimizations
################################################################################

apply_security_optimizations() {
    log "Step 7: Applying additional security optimizations..."
    
    # Disable unused filesystems
    cat > /etc/modprobe.d/disable-filesystems.conf <<EOF
install cramfs /bin/true
install freevxfs /bin/true
install jffs2 /bin/true
install hfs /bin/true
install hfsplus /bin/true
install udf /bin/true
EOF
    
    # Kernel hardening via sysctl
    cat > /etc/sysctl.d/99-security-hardening.conf <<EOF
# IP Forwarding (disable if not a router)
net.ipv4.ip_forward = 0
net.ipv6.conf.all.forwarding = 0

# Ignore ICMP redirects
net.ipv4.conf.all.accept_redirects = 0
net.ipv6.conf.all.accept_redirects = 0

# Ignore send redirects
net.ipv4.conf.all.send_redirects = 0

# Disable source packet routing
net.ipv4.conf.all.accept_source_route = 0
net.ipv6.conf.all.accept_source_route = 0

# Log Martians
net.ipv4.conf.all.log_martians = 1

# Ignore ICMP ping requests
net.ipv4.icmp_echo_ignore_all = 0

# Ignore Broadcast Request
net.ipv4.icmp_echo_ignore_broadcasts = 1

# SYN flood protection
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_max_syn_backlog = 2048
net.ipv4.tcp_synack_retries = 2
net.ipv4.tcp_syn_retries = 5

# Disable IPv6 if not used
# net.ipv6.conf.all.disable_ipv6 = 1
# net.ipv6.conf.default.disable_ipv6 = 1
EOF
    
    sysctl -p /etc/sysctl.d/99-security-hardening.conf &>/dev/null
    
    log "Security optimizations applied"
}

################################################################################
# Automatic Security Updates
################################################################################

setup_auto_updates() {
    log "Step 8: Configuring automatic security updates..."
    
    if confirm "Enable automatic security updates?"; then
        apt-get install -y -qq unattended-upgrades
        
        cat > /etc/apt/apt.conf.d/50unattended-upgrades <<EOF
Unattended-Upgrade::Allowed-Origins {
    "\${distro_id}:\${distro_codename}-security";
};
Unattended-Upgrade::AutoFixInterruptedDpkg "true";
Unattended-Upgrade::MinimalSteps "true";
Unattended-Upgrade::Remove-Unused-Kernel-Packages "true";
Unattended-Upgrade::Remove-Unused-Dependencies "true";
Unattended-Upgrade::Automatic-Reboot "false";
EOF
        
        cat > /etc/apt/apt.conf.d/20auto-upgrades <<EOF
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF
        
        log "Automatic security updates enabled"
    else
        log "Automatic security updates skipped"
    fi
}

################################################################################
# Final Report
################################################################################

generate_report() {
    log "=== Server Hardening Complete ==="
    echo ""
    info "╔════════════════════════════════════════════════════════════════╗"
    info "║           SERVER HARDENING COMPLETED SUCCESSFULLY              ║"
    info "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    info "Configuration Details:"
    echo "  • New User: $NEW_USER (with sudo access)"
    echo "  • SSH Port: $SSH_PORT"
    echo "  • Root Login: DISABLED"
    echo "  • Password Auth: DISABLED (SSH keys only)"
    echo "  • UFW Firewall: ENABLED"
    echo "  • Fail2ban: ACTIVE (ban after $FAIL2BAN_MAXRETRY attempts)"
    echo ""
    warning "╔════════════════════════════════════════════════════════════════╗"
    warning "║                    IMPORTANT NEXT STEPS                        ║"
    warning "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    warning "1. TEST SSH CONNECTION BEFORE CLOSING THIS SESSION!"
    echo ""
    echo "   Open a NEW terminal and run:"
    echo "   ${GREEN}ssh -p $SSH_PORT $NEW_USER@$(hostname -I | awk '{print $1}')${NC}"
    echo ""
    warning "2. Update your ~/.ssh/config on your LOCAL machine:"
    echo ""
    echo "   ${BLUE}Host $(hostname)${NC}"
    echo "   ${BLUE}    HostName $(hostname -I | awk '{print $1}')${NC}"
    echo "   ${BLUE}    User $NEW_USER${NC}"
    echo "   ${BLUE}    Port $SSH_PORT${NC}"
    echo "   ${BLUE}    IdentityFile ~/.ssh/your_private_key${NC}"
    echo ""
    warning "3. Verify Fail2ban status:"
    echo "   ${GREEN}sudo fail2ban-client status sshd${NC}"
    echo ""
    warning "4. Check UFW rules:"
    echo "   ${GREEN}sudo ufw status numbered${NC}"
    echo ""
    info "Log file saved to: $LOG_FILE"
    info "Backup files saved with .backup-* extension"
    echo ""
    warning "⚠️  DO NOT CLOSE THIS SESSION UNTIL YOU VERIFY SSH ACCESS WORKS!"
    echo ""
}

################################################################################
# Main Execution
################################################################################

main() {
    clear
    echo ""
    info "╔════════════════════════════════════════════════════════════════╗"
    info "║        Ubuntu Server Security Hardening Script v1.0.0         ║"
    info "║                    by Joshua Oyebode                           ║"
    info "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    
    # Pre-flight checks
    check_root
    check_ubuntu
    
    # Collect configuration
    collect_config
    
    echo ""
    log "Starting server hardening process..."
    echo ""
    
    # Execute hardening steps
    update_system
    create_user
    setup_ssh_keys
    harden_ssh
    setup_firewall
    setup_fail2ban
    apply_security_optimizations
    setup_auto_updates
    
    # Generate final report
    generate_report
}

# Run main function
main "$@"