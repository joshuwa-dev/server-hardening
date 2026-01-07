# GitHub Repository Setup Guide

## Step-by-Step Setup

### 1. Create GitHub Repository
- Go to: https://github.com/new
- Name: `server-hardening`
- Description: "Automated Ubuntu server security hardening"
- Public
- Don't initialize with README
- Click "Create repository"

### 2. Push to GitHub

```bash
cd server-hardening
git init
git add .
git commit -m "Initial release v1.0.0"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/server-hardening.git
git push -u origin main
```

### 3. Create Release
- Go to Releases → New release
- Tag: `v1.0.0`
- Title: "v1.0.0 - Initial Release"
- Publish release

### 4. Add Topics (Tags)
- Settings → Topics
- Add: `security`, `ubuntu`, `hardening`, `ssh`, `firewall`, `fail2ban`

### 5. Enable Issues & Discussions
- Settings → Features
- Check: Issues, Discussions

Done! Your project is live! 🚀
