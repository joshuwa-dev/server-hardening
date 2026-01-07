#!/bin/bash

################################################################################
# Server Hardening Verification Script
# Author: Joshua Oyebode
# Description: Verifies security hardening configuration
# Version: 1.0.0
# Usage: sudo ./verify.sh
################################################################################

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PASS_COUNT=0
FAIL_COUNT=0
WARN_COUNT=0

pass() { echo -e "${GREEN}✓${NC} $1"; ((PASS_COUNT++)); }
fail() { echo -e "${RED}✗${NC} $1"; ((FAIL_COUNT++)); }
warn() { echo -e "${YELLOW}⚠${NC} $1"; ((WARN_COUNT++)); }
info() { echo -e "${BLUE}ℹ${NC} $1"; }

echo ""
info "╔════════════════════════════════════════════════════╗"
info "║   Server Security Hardening Verification v1.0.0   ║"
info "╚════════════════════════════════════════════════════╝"
echo ""

# SSH Configuration
echo -e "${BLUE}━━━ SSH Configuration ━━━${NC}"
SSH_PORT=$(grep "^Port" /etc/ssh/sshd_config 2>/dev/null | awk '{print $2}')
[[ -n "$SSH_PORT" && "$SSH_PORT" != "22" ]] && pass "SSH on custom port: $SSH_PORT" || warn "SSH on default port 22"

ROOT_LOGIN=$(grep "^PermitRootLogin" /etc/ssh/sshd_config 2>/dev/null | awk '{print $2}')
[[ "$ROOT_LOGIN" == "no" ]] && pass "Root login disabled" || fail "Root login enabled"

PASS_AUTH=$(grep "^PasswordAuthentication" /etc/ssh/sshd_config 2>/dev/null | awk '{print $2}')
[[ "$PASS_AUTH" == "no" ]] && pass "Password auth disabled" || fail "Password auth enabled"

echo ""

# Firewall
echo -e "${BLUE}━━━ Firewall ━━━${NC}"
if command -v ufw &>/dev/null; then
    UFW_STATUS=$(ufw status | head -1 | awk '{print $2}')
    [[ "$UFW_STATUS" == "active" ]] && pass "UFW active" || fail "UFW inactive"
else
    warn "UFW not installed"
fi

echo ""

# Fail2ban
echo -e "${BLUE}━━━ Fail2ban ━━━${NC}"
if command -v fail2ban-client &>/dev/null && systemctl is-active --quiet fail2ban; then
    pass "Fail2ban running"
    BANNED=$(fail2ban-client status sshd 2>/dev/null | grep "Currently banned" | awk '{print $4}')
    info "Banned IPs: $BANNED"
else
    warn "Fail2ban not running"
fi

echo ""

# Summary
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
info "Summary: ${GREEN}$PASS_COUNT passed${NC} | ${RED}$FAIL_COUNT failed${NC} | ${YELLOW}$WARN_COUNT warnings${NC}"
echo ""

if [[ $FAIL_COUNT -eq 0 ]]; then
    echo -e "${GREEN}🛡️  Server hardening looks good!${NC}"
    exit 0
else
    echo -e "${RED}⚠️  Security issues detected. Review failed checks.${NC}"
    exit 1
fi
