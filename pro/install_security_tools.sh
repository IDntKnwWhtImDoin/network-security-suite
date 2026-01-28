#!/bin/bash

echo "=== Installing Network Security Tools ==="
echo ""

START_DIR="$(pwd)"

# Update package list
echo "[1/6] Updating package list..."
sudo apt update -qq

# Install nmap
echo "[2/6] Installing nmap..."
sudo apt install -y nmap

# Install arp-scan
echo "[3/6] Installing arp-scan..."
sudo apt install -y arp-scan

# Install nikto
echo "[4/6] Installing nikto..."
sudo apt install -y nikto

# Install masscan
echo "[5/6] Installing masscan..."
sudo apt install -y masscan

# Install testssl.sh
echo "[6/6] Installing testssl.sh..."
if [ ! -d "$HOME/testssl.sh" ]; then
    cd "$HOME" || exit 1
    if git clone --depth 1 https://github.com/drwetter/testssl.sh.git; then
        sudo ln -sf "$HOME/testssl.sh/testssl.sh" /usr/local/bin/testssl.sh
    else
        echo "Failed to clone testssl.sh"
    fi
    cd "$START_DIR" || exit 1
    echo "testssl.sh installed"
else
    echo "testssl.sh already installed"
fi

echo ""
echo "=== Installation Complete ==="
echo "Verifying tool installation..."

MISSING=0
for tool in nmap arp-scan nikto masscan testssl.sh; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Missing: $tool"
        MISSING=$((MISSING+1))
    fi
done

if [ $MISSING -ne 0 ]; then
    echo "Installation incomplete. Please install missing tools and re-run."
    exit 1
fi

echo "Tools installed successfully!"
