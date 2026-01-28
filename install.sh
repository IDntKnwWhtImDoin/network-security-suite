#!/bin/bash

echo "Installing Network Security Suite..."

# Detect OS
if [[ "$OSTYPE" != "linux-gnu"* ]]; then
    echo "Unsupported OS. This installer currently supports Linux only."
    exit 1
fi

# Clone repo
git clone https://github.com/IDntKnwWhtImDoin/network-security-suite.git
cd network-security-suite/pro

# Make scripts executable
chmod +x *.sh

# Run installer
./install_security_tools.sh

echo ""
echo "✓ Installation complete!"
echo ""
echo "Quick start:"
echo "  cd network-security-suite/pro"
echo "  sudo ./quick_security_check.sh"
echo ""
