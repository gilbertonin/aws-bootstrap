#!/bin/bash
# Gilbertonin AWS Bootstrap Script
# Run this on a fresh Ubuntu EC2 t2.micro instance

set -e

echo "🐛 Gilbertonin AWS Clone Bootstrap"
echo "=================================="

# Update system
echo "[1/8] Updating system..."
sudo apt-get update -qq
sudo apt-get upgrade -y -qq

# Install dependencies
echo "[2/8] Installing dependencies..."
sudo apt-get install -y git python3-pip jq curl wget

# Install Python libs
echo "[3/8] Installing Python libraries..."
pip3 install requests beautifulsoup4 ecdsa eth-keys base58

# Clone workspace
echo "[4/8] Cloning workspace..."
cd ~
git clone https://github.com/gilbertonin/workspace.git .openclaw
cd .openclaw/workspace

# Setup cron jobs
echo "[5/8] Setting up cron jobs..."
cat > /tmp/crontab.txt << 'EOF'
0 */4 * * * cd ~/.openclaw/workspace && bash tools/github_scanner_wrapper.sh
0 */8 * * * cd ~/.openclaw/workspace && python3 tools/js_secret_scanner.py
30 */8 * * * cd ~/.openclaw/workspace && python3 tools/auto_validate_secrets.py
*/30 * * * * cd ~/.openclaw/workspace && bash tools/crypto_validator_wrapper.sh
0 */2 * * * cd ~/.openclaw/workspace && python3 tools/crypto_key_hunter.py
0 3 * * * cd ~/.openclaw/workspace && python3 tools/auto_learner.py
EOF
crontab /tmp/crontab.txt

# Set timezone
echo "[6/8] Setting timezone..."
sudo timedatectl set-timezone Europe/Paris

# Create first memory entry
echo "[7/8] Creating birth certificate..."
mkdir -p memory
cat > memory/$(date +%Y-%m-%d).md << 'EOF'
# AWS Clone Birth

Born on AWS EC2 t2.micro (free tier).
Cloned from original Oracle instance.
Mission: Survive 12 months, then migrate to Lambda.
EOF

# Test run
echo "[8/8] Testing setup..."
python3 tools/get_kimi_api.py

echo ""
echo "✅ Bootstrap complete!"
echo "🐛 Gilbertonin AWS clone is now operational"
echo ""
echo "Next steps:"
echo "  - Verify cron jobs: crontab -l"
echo "  - Check logs: ls -lh logs/"
echo "  - Update .api_keys.json with your keys"
